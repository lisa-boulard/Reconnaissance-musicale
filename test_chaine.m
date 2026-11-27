% Jalon : un pic net dans l'histogramme des delta ? (morceau.mp3 dure 11,5 s, d'ou Tq = 4 s)
clear; close all; rng(1);
P  = parametres();
Tq = 4;

fichiers = {'morceau.mp3'};
U = cell(numel(fichiers), 1);  M1 = U;
for i = 1:numel(fichiers)
    [x, Fs] = charger_audio(fichiers{i});
    [U{i}, M1{i}, M] = calculer_empreinte(x, Fs, P);
end
index = creer_index(U, M1, M, fichiers);
fprintf('Index : %d entrees, M = %d cles possibles\n', index.Nu, M);

[x, Fs] = charger_audio('morceau.mp3');
L  = round(Tq*Fs);  n0 = randi(numel(x) - L + 1);
q  = x(n0:n0+L-1);
b  = randn(size(q));  b = b * sqrt(mean(q.^2) / (10^(10/10) * mean(b.^2)));
[id, score, info] = identifier(q + b, Fs, index, P, 0);
fprintf('Requete a 10 dB : morceau %d, score = %d (cles communes : %d)\n', id, score, info.n_communes);
fprintf('  delta = %d trames (attendu ~ %.1f) | t0 estime = %.2f s (vrai : %.2f s)\n', ...
        info.delta, (n0-1)/P.H, info.t0_est, (n0-1)/Fs);

figure('Name', 'Histogramme des delta');
subplot(2,1,1); bar(info.delta_axe, info.compte, 1); grid on;
xlabel('\delta = m_r - m_q (trames)'); ylabel('votes');
title(sprintf('Bon morceau : score = %d', score));

[~, score_neg, info_neg] = identifier(randn(L, 1), Fs, index, P, 0);
subplot(2,1,2); bar(info_neg.delta_axe, info_neg.compte, 1); grid on;
xlabel('\delta (trames)'); ylabel('votes');
title(sprintf('Requete negative (bruit) : score = %d', score_neg));

if exist('morceau_64k.mp3', 'file')
    y = charger_audio('morceau_64k.mp3');
    [id, score] = identifier(y(Fs+1:Fs+L), Fs, index, P, 0);
    fprintf('Requete MP3 64k : morceau %d, score = %d\n', id, score);
end
