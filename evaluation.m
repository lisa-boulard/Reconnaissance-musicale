% Evaluation complete : index, histogrammes, seuils, TBD/TFD, TBD vs RSB et vs debit MP3, cout, tableau gamma_f.
% Prerequis : dossier de MP3 (ex. fma_small) avec au moins nb_base + nb_abs morceaux.
clear; close all; rng(1);
dossier = 'fma_small';
nb_base = 100;  nb_abs = 50;  nq_neg = 2;
Tq_liste = [3 5 10];  Tq_ref = 5;  snr_liste = [20 15 10 5 0];  snr_ref = 10;
marge = 3;
alpha = 0.01;
[st_ff, ~] = system('ffmpeg -version');  faire_mp3 = (st_ff == 0);
faire_gamma = true;
P = parametres();

%% 1. Base, absents, index
f = dir(fullfile(dossier, '**', '*.mp3'));
chemins = fullfile({f.folder}, {f.name});
assert(numel(chemins) >= nb_base + nb_abs, 'Pas assez de morceaux dans %s', dossier);
chemins = chemins(randperm(numel(chemins)));
base    = chemins(1:nb_base);
absents = chemins(nb_base+1 : nb_base+nb_abs);

fid = fopen('liste_morceaux.txt', 'w');
fprintf(fid, 'BASE\n');     fprintf(fid, '%s\n', base{:});
fprintf(fid, '\nABSENTS\n'); fprintf(fid, '%s\n', absents{:});
fclose(fid);

sig_base = cell(nb_base, 1);  sig_abs = cell(nb_abs, 1);
U = sig_base;  M1 = sig_base;
for i = 1:nb_base
    [sig_base{i}, Fs] = charger_audio(base{i});
    [U{i}, M1{i}, M] = calculer_empreinte(sig_base{i}, Fs, P);
end
for i = 1:nb_abs, sig_abs{i} = charger_audio(absents{i}); end
index = creer_index(U, M1, M, base);
s = whos('index');
fprintf('Index : %d morceaux, %d entrees, %.1f Mo\n', nb_base, index.Nu, s.bytes/2^20);
ncases = mean(cellfun(@numel, sig_base)) / P.H;

%% 2. Requetes de reference : histogrammes, seuils, courbe TBD(TFD)
[sp, ip, ~]              = tirer_requetes(sig_base, nb_base, 1, Fs, index, P, Tq_ref, snr_ref);
[sn, ~, morceau_n, nq_n] = tirer_requetes(sig_abs, nb_abs, nq_neg, Fs, index, P, Tq_ref, snr_ref);
vrai = (1:nb_base)';

cal = mod(morceau_n, 2) == 0;                       % calibration / test separes par morceau
s_cal  = seuil_calibre(sn(cal), 'max', marge);
s_theo = seuil_theorique(nq_n, index.Nu, M, nb_base, ncases, P.largeur_delta, alpha);
s_thr  = s_cal;
fprintf('Seuil theorique (alpha=%.2g) = %d | seuil calibre (max neg + %d) = %d\n', alpha, s_theo, marge, s_cal);
for t = [s_theo s_cal]
    fprintf('  s_thr=%3d : TBD=%.3f | TFD(test)=%.3f | TFD(tout)=%.3f\n', t, ...
            mean(ip == vrai & sp >= t), mean(sn(~cal) >= t), mean(sn >= t));
end
fprintf('Tq=%d s, RSB=%d dB : max neg=%d | mediane pos=%d | min pos=%d\n', Tq_ref, snr_ref, max(sn), median(sp), min(sp));

save('index_demo.mat', 'index', 'P', 's_thr', '-v7.3');

echecs = find(~(ip == vrai & sp >= s_thr));
fprintf('\nEchecs au seuil retenu (%d) :\n', numel(echecs));
for j = echecs(:)'
    fprintf('  %s | score=%d | morceau predit=%d\n', base{j}, sp(j), ip(j));
end
fprintf('\n');

figure('Name', 'Histogrammes des scores');
bins = unique(round(logspace(0, log10(max([sp; sn]) + 2), 30)));
histogram(sp + 1, bins); hold on; histogram(sn + 1, bins); set(gca, 'XScale', 'log'); grid on;
xline(s_thr + 1, 'k--', 's_{thr}'); xline(s_theo + 1, 'r:', 's_{theo}');
xlabel('score + 1'); ylabel('nb de requetes'); legend('positives', 'negatives');

seuils = 0:max([sp; sn]);
tfd = arrayfun(@(t) mean(sn >= t), seuils);
tbd = arrayfun(@(t) mean(ip == vrai & sp >= t), seuils);
figure('Name', 'TBD en fonction du TFD'); plot(tfd, tbd, '.-'); grid on;
xlabel('TFD'); ylabel('TBD');

%% 3. TBD en fonction du RSB, une courbe par Tq (seuil recalibre pour chaque Tq)
TBD_rsb = zeros(numel(Tq_liste), numel(snr_liste));
for a = 1:numel(Tq_liste)
    [snc, ~, mn, nqc] = tirer_requetes(sig_abs, nb_abs, nq_neg, Fs, index, P, Tq_liste(a), snr_ref);
    st = seuil_calibre(snc(mod(mn,2) == 0), 'max', marge);
    fprintf('Tq=%2d s : s_thr=%d (theo=%d) | TFD(test)=%.3f\n', Tq_liste(a), st, ...
            seuil_theorique(nqc, index.Nu, M, nb_base, ncases, P.largeur_delta, alpha), mean(snc(mod(mn,2) == 1) >= st));
    for c = 1:numel(snr_liste)
        [sc, ic] = tirer_requetes(sig_base, nb_base, 1, Fs, index, P, Tq_liste(a), snr_liste(c));
        TBD_rsb(a,c) = mean(ic == vrai & sc >= st);
    end
end
figure('Name', 'TBD vs RSB'); plot(snr_liste, TBD_rsb', 'o-'); grid on; set(gca, 'XDir', 'reverse');
xlabel('RSB (dB)'); ylabel('TBD'); legend(arrayfun(@(t) sprintf('T_q = %d s', t), Tq_liste, 'UniformOutput', false));

%% 4. TBD en fonction du debit MP3
if faire_mp3
    debits = [128 64 32];  TBD_mp3 = zeros(size(debits));
    for d = 1:numel(debits)
        ok = 0;
        for i = 1:nb_base
            duree = numel(sig_base{i}) / Fs;  t0 = rand * (duree - Tq_ref);
            id = identifier(degrader_mp3(base{i}, t0, Tq_ref, debits(d)), Fs, index, P, s_thr);
            ok = ok + (id == i);
        end
        TBD_mp3(d) = ok / nb_base;
    end
    fprintf('TBD MP3 (Tq=%d s, s_thr=%d) : ', Tq_ref, s_thr); fprintf('%d kbit/s -> %.3f ; ', [debits; TBD_mp3]); fprintf('\n');
    figure('Name', 'TBD vs debit MP3'); semilogx(debits, TBD_mp3, 'o-'); grid on;
    xlabel('debit (kbit/s)'); ylabel('TBD'); ylim([0 1.05]); xticks(sort(debits)); xticklabels(string(sort(debits)));
else
    fprintf('MP3 saute : ffmpeg introuvable dans le PATH.\n');
end

%% 5. Temps de requete et taille de l'index selon le nombre de morceaux
tailles = round(linspace(10, nb_base, 5));  temps_req = zeros(size(tailles));  taille_mo = temps_req;
for j = 1:numel(tailles)
    idx = creer_index(U(1:tailles(j)), M1(1:tailles(j)), M, base(1:tailles(j)));
    s = whos('idx');  taille_mo(j) = s.bytes / 2^20;
    q = sig_base{1}(1:Tq_ref*Fs);  tic;
    for r = 1:10, identifier(q, Fs, idx, P, s_thr); end
    temps_req(j) = toc / 10;
end
figure('Name', 'Cout');
yyaxis left;  plot(tailles, temps_req*1e3, 'o-'); ylabel('temps de requete (ms)');
yyaxis right; plot(tailles, taille_mo, 's-');     ylabel('taille de l''index (Mo)');
xlabel('nb de morceaux'); grid on;

%% 6. Tableau gamma_f (seuil recalibre pour chaque valeur)
if faire_gamma
    fprintf('\ngamma_f |      M |     Nu | parasites | s_thr | identif. sans seuil | TBD (avec seuil) | TFD(test)\n');
    for g = [1 2 4 8]
        Pg = P;  Pg.gamma_f = g;  Ug = U;  Mg = M1;
        for i = 1:nb_base, [Ug{i}, Mg{i}, M_g] = calculer_empreinte(sig_base{i}, Fs, Pg); end
        idx_g = creer_index(Ug, Mg, M_g, base);
        [sg, ig, ~, nq_moy] = tirer_requetes(sig_base, nb_base, 1, Fs, idx_g, Pg, Tq_ref, snr_ref);
        [sng, ~, mng]       = tirer_requetes(sig_abs, nb_abs, nq_neg, Fs, idx_g, Pg, Tq_ref, snr_ref);
        s_g = seuil_calibre(sng(mod(mng,2) == 0), 'max', marge);
        fprintf('%7d | %6.3g | %6d | %9.1f | %5d | %19.3f | %16.3f | %.3f\n', g, M_g, idx_g.Nu, nq_moy*idx_g.Nu/M_g, ...
                s_g, mean(ig == vrai), mean(ig == vrai & sg >= s_g), mean(sng(mod(mng,2) == 1) >= s_g));
    end
end

%% Fonction locale
function [score, id_best, morceau, nq_moy] = tirer_requetes(signaux, nb, nrep, Fs, index, P, Tq, snr)
% Tire nrep extraits de Tq s par signal, ajoute du bruit blanc (Px calculee sur l'extrait), identifie sans seuil.
n = nb * nrep;
score = zeros(n,1);  id_best = zeros(n,1);  morceau = zeros(n,1);  nqs = zeros(n,1);
L = round(Tq * Fs);  k = 0;
for i = 1:nb
    for r = 1:nrep
        k = k + 1;
        n0 = randi(numel(signaux{i}) - L + 1);
        q = signaux{i}(n0:n0+L-1);
        b = randn(size(q));  b = b * sqrt(mean(q.^2) / (10^(snr/10) * mean(b.^2)));
        [~, score(k), info] = identifier(q + b, Fs, index, P, 0);
        id_best(k) = info.id_best;  morceau(k) = i;  nqs(k) = info.nq;
    end
end
nq_moy = mean(nqs);
end
