% Tests unitaires : chaque fonction de la chaine est verifiee isolement sur des signaux synthetiques.
% Affiche OK / ECHEC pour chaque test (aucun fichier audio requis).
clear; rng(1);
P = parametres();  Fs = 8000;
global NOK NTOT; NOK = 0;  NTOT = 0;

%% spectrogramme_db : une sinusoide a 1000 Hz doit donner un maximum au canal k = 1000*N/Fs + 1
t = (0:Fs*4-1)'/Fs;  s = sin(2*pi*1000*t);
[SdB, t_s, f_hz] = spectrogramme_db(s, Fs, P.N);
[~, kmax] = max(SdB(:, 10));
check(size(SdB,1) == P.N/2 + 1, 'spectrogramme_db : K = N/2+1 canaux');
check(abs(f_hz(kmax) - 1000) < Fs/P.N, 'spectrogramme_db : pic a 1000 Hz');

%% propriete (1) : decalage de m0 trames -> translation du spectrogramme
x = randn(Fs*6, 1);  m0 = 10;
Sx = spectrogramme_db(x, Fs, P.N);
Sy = spectrogramme_db(x(m0*P.H+1:end), Fs, P.N);
check(max(abs(Sy(:, 1:20) - Sx(:, m0+1:m0+20)), [], 'all') < 1e-6, 'propriete (1) : translation du spectrogramme');

%% detecter_pics : invariance au gain (positions identiques) et densite proche de rho
SdB = spectrogramme_db(x, Fs, P.N);
[k1, m1] = detecter_pics(SdB, Fs, P.N, P.dk, P.dm, P.rho);
[k2, m2] = detecter_pics(SdB + 20*log10(0.1), Fs, P.N, P.dk, P.dm, P.rho);  % gain 0,1 = decalage de -20 dB
check(isequal(sortrows([k1 m1]), sortrows([k2 m2])), 'detecter_pics : invariant au gain');
rho_mes = numel(k1) / (size(SdB,2)*P.H/Fs);
check(rho_mes <= 1.2*P.rho, sprintf('detecter_pics : densite %.1f pics/s <= rho = %d', rho_mes, P.rho));
check(all(k1 >= 1 & k1 <= size(SdB,1)), 'detecter_pics : canaux dans la grille');

%% creer_cles : cles dans [0, M-1], invariance par translation temporelle des pics
[u, mm, M] = creer_cles(k1, m1, P.F, P.gamma_f);
check(all(u >= 0 & u < M & u == round(u)), 'creer_cles : cles entieres dans [0, M-1]');
[u2, mm2] = creer_cles(k1, m1 + 100, P.F, P.gamma_f);
check(isequal(u, u2) && all(mm2 - mm == 100), 'creer_cles : cle invariante par translation, instant d''ancre decale');
check(M == ceil(513/P.gamma_f)^2 * 30, 'creer_cles : M = Nf^2 * Nt');

%% creer_index : toutes les entrees d'une cle sont retrouvees
Uc = {[3; 5; 3], [5; 7]};  Mc = {[1; 2; 3], [4; 5]};
idx = creer_index(Uc, Mc, 10, {'a'; 'b'});
e3 = double(idx.debut(4)) : double(idx.debut(5)) - 1;   % cle 3
e5 = double(idx.debut(6)) : double(idx.debut(7)) - 1;   % cle 5
check(numel(e3) == 2 && numel(e5) == 2 && idx.Nu == 5, 'creer_index : toutes les occurrences d''une cle (pas une seule)');

%% identifier : bon morceau, bon decalage, invariance au gain, requete negative plus faible
nbm = 3;  sig = cell(nbm, 1);  U = sig;  M1 = sig;
for i = 1:nbm
    sig{i} = randn(Fs*15, 1);
    [U{i}, M1{i}, M] = calculer_empreinte(sig{i}, Fs, P);
end
index = creer_index(U, M1, M, {'s1'; 's2'; 's3'});
m0 = 40;  q = sig{2}(m0*P.H+1 : m0*P.H + 5*Fs);
[id, score, info] = identifier(q, Fs, index, P, 0);
check(id == 2, 'identifier : bon morceau (extrait exact)');
check(abs(info.delta - m0) <= 1, sprintf('identifier : delta = %d (attendu %d)', info.delta, m0));
id_g = identifier(0.05*q, Fs, index, P, 0);
check(id_g == 2, 'identifier : invariant au gain');
yneg = randn(5*Fs, 1);
[~, score_neg] = identifier(yneg, Fs, index, P, 0);
check(score_neg < score, sprintf('identifier : score negatif (%d) < score positif (%d)', score_neg, score));
id_inc = identifier(yneg, Fs, index, P, score_neg + 1);   % meme requete negative, seuil juste au-dessus de son score
check(id_inc == -1, 'identifier : "inconnu" si score < seuil');

%% seuils
check(seuil_calibre([1 2 5 3], 'max', 3) == 8, 'seuil_calibre : max + marge');
check(seuil_theorique(300, 1e6, 1e6, 100, 3000, 2, 0.01) >= 1, 'seuil_theorique : seuil >= 1');

fprintf('\n%d / %d tests reussis.\n', NOK, NTOT);

function check(cond, msg)
global NOK NTOT;
NTOT = NTOT + 1;  NOK = NOK + cond;
fprintf('%-6s %s\n', ternaire(cond), msg);
end

function s = ternaire(c)
if c, s = 'OK'; else, s = 'ECHEC'; end
end
