% Compare deux reglages de voisinage de bout en bout (meme protocole que evaluation.m) :
% (7,4) = parametres.m actuel, (3,2) = optimum de rho*p^2 mesure en Q3.
% Sortie : densite reelle, taille d'index, seuil calibre, TBD et TFD(test) a Tq = 5 s, RSB = 10 dB.
clear; close all; rng(1);
load('index_demo.mat', 'index', 'P');
Tq = 5;  snr = 10;  Fs = 8000;  nq_neg = 2;
base = index.noms(:);  nb = numel(base);
txt = strip(readlines('liste_morceaux.txt'));
absents = cellstr(txt(find(txt == "ABSENTS", 1)+1 : end));  absents = absents(~cellfun(@isempty, absents));  na = numel(absents);
sig_base = cellfun(@charger_audio, base,    'UniformOutput', false);
sig_abs  = cellfun(@charger_audio, absents, 'UniformOutput', false);
voisinages = [7 4; 3 2];
fprintf(' dk dm | pics/s | cles/morceau | index (Mo) | s_thr | TBD (seuil) | TFD(test)\n');
for v = 1:size(voisinages, 1)
    Pv = P;  Pv.dk = voisinages(v,1);  Pv.dm = voisinages(v,2);
    U = cell(nb,1);  M1 = U;  nb_pics = 0;  dur = 0;
    for i = 1:nb
        [U{i}, M1{i}, M, pk] = calculer_empreinte(sig_base{i}, Fs, Pv);
        nb_pics = nb_pics + numel(pk);  dur = dur + numel(sig_base{i})/Fs;
    end
    idx = creer_index(U, M1, M, base);  s = whos('idx');
    rng(1);
    [sp, ip] = tirer_requetes(sig_base, nb,  1,      Fs, idx, Pv, Tq, snr);
    [sn, ~, mn] = tirer_requetes(sig_abs,  na, nq_neg, Fs, idx, Pv, Tq, snr);
    cal = mod(mn, 2) == 0;
    s_thr = seuil_calibre(sn(cal), 'max', 3);
    fprintf('%3d %3d | %6.1f | %12.0f | %10.1f | %5d | %11.3f | %.3f\n', Pv.dk, Pv.dm, nb_pics/dur, idx.Nu/nb, ...
        s.bytes/2^20, s_thr, mean(ip == (1:nb)' & sp >= s_thr), mean(sn(~cal) >= s_thr));
end

function [score, id_best, morceau] = tirer_requetes(signaux, nb, nrep, Fs, index, P, Tq, snr)
n = nb*nrep;  score = zeros(n,1);  id_best = score;  morceau = score;  L = round(Tq*Fs);  k = 0;
for i = 1:nb
    for r = 1:nrep
        k = k + 1;  n0 = randi(numel(signaux{i}) - L + 1);  q = signaux{i}(n0:n0+L-1);
        b = randn(size(q));  b = b * sqrt(mean(q.^2) / (10^(snr/10) * mean(b.^2)));
        [~, score(k), info] = identifier(q + b, Fs, index, P, 0);
        id_best(k) = info.id_best;  morceau(k) = i;
    end
end
end
