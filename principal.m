clc; clear; close all;
fichier = 'morceau.mp3';
assert(exist(fichier, 'file') == 2, 'Fichier "%s" introuvable.', fichier);

P = parametres();
[x, Fs] = charger_audio(fichier);
[SdB, t_s, f_hz] = spectrogramme_db(x, Fs, P.N);
[pics_k, pics_m] = detecter_pics(SdB, Fs, P.N, P.dk, P.dm, P.rho);
cles = creer_cles(pics_k, pics_m, P.F, P.gamma_f);

fprintf('Fs = %d Hz | %d echantillons\n', Fs, numel(x));
fprintf('Pics : %d (%.1f pics/s) | cles : %d\n\n', numel(pics_k), numel(pics_k)/max(t_s), numel(cles));

bords_hz = 200 * (4000/200).^((0:6)/6);
bords_k = round(bords_hz * P.N / Fs) + 1;
for b = 1:6
    nb_b = sum(pics_k >= bords_k(b) & pics_k < bords_k(b+1) + (b==6));
    fprintf('Bande %d [%4.0f - %4.0f Hz] : %3d pics (%.1f %%)\n', b, bords_hz(b), bords_hz(b+1), nb_b, 100*nb_b/numel(pics_k));
end

figure('Name', 'Etapes 1 a 3', 'Position', [100 100 1200 800]);
tiledlayout(3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile; periodogram(x, [], [], Fs); grid on;
title('Periodogramme du signal pretraite');

nexttile; imagesc(t_s, f_hz, SdB); axis xy; colormap jet; colorbar;
title('Spectrogramme S_{dB}'); xlabel('Temps (s)'); ylabel('Frequence (Hz)');

nexttile; imagesc(t_s, f_hz, SdB); axis xy; colormap jet; colorbar; hold on;
plot(t_s(pics_m), f_hz(pics_k), 'wo', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
title('Carte de constellation'); xlabel('Temps (s)'); ylabel('Frequence (Hz)');
