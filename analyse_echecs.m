% Analyse des cas d'echec : les morceaux mal identifies sont-ils differents des autres ?
% Calcule pour chaque morceau de la base : planeite spectrale mediane (200-4000 Hz), fraction de trames
% quasi silencieuses, densite de pics et nombre de cles ; compare les morceaux en echec a la base.
% Prerequis : index_demo.mat, liste_morceaux.txt. Optionnel : genres.csv (colonnes : numero_fma, genre)
% pour regrouper les echecs par genre (genre_top dans fma_metadata/tracks.csv).
clear; close all;
load('index_demo.mat', 'index', 'P');
base = index.noms(:);  nb = numel(base);
ids_echec = {'003263', '003264', '003265'};          % a adapter avec la sortie d'evaluation.m
est_echec = cellfun(@(f) any(cellfun(@(s) contains(f, s), ids_echec)), base);

planeite = zeros(nb,1);  silence = planeite;  densite = planeite;  nbcles = planeite;
for i = 1:nb
    x = charger_audio(base{i});
    SdB = spectrogramme_db(x, 8000, P.N);
    S   = 10.^(SdB/10);
    k   = round(200*P.N/8000)+1 : round(4000*P.N/8000)+1;
    gm  = exp(mean(log(S(k,:) + eps), 1));  am = mean(S(k,:) + eps, 1);
    planeite(i) = median(gm ./ am);                              % 0 = tonal, 1 = bruit
    e = 10*log10(mean(S, 1) + eps);  silence(i) = mean(e < max(e) - 60);
    [u, ~, ~, pk] = calculer_empreinte(x, 8000, P);
    densite(i) = numel(pk) / (numel(x)/8000);  nbcles(i) = numel(u);
end
T = table(base, planeite, silence, densite, nbcles, est_echec);
disp(T(est_echec, :));
fprintf('\nMediane de la base : planeite %.3f | silence %.3f | densite %.1f pics/s | cles %d\n', ...
    median(planeite), median(silence), median(densite), median(nbcles));
for nom = {'planeite', 'silence', 'densite', 'nbcles'}
    v = T.(nom{1});
    fprintf('%-9s : rang percentile des echecs = %s\n', nom{1}, mat2str(round(100*arrayfun(@(a) mean(v <= a), v(est_echec))')));
end
figure('Name', 'Echecs'); tiledlayout(1, 3);
nexttile; histogram(planeite); hold on; xline(planeite(est_echec), 'r'); title('Planeite spectrale');
nexttile; histogram(densite);  hold on; xline(densite(est_echec),  'r'); title('Densite de pics (pics/s)');
nexttile; histogram(nbcles);   hold on; xline(nbcles(est_echec),   'r'); title('Nombre de cles');

if exist('genres.csv', 'file')
    G = readtable('genres.csv');
    num = cellfun(@(f) str2double(regexp(f, '\d{6}(?=\.mp3)', 'match', 'once')), base);
    [~, loc] = ismember(num, G.numero_fma);
    genre = repmat({'?'}, nb, 1);  genre(loc > 0) = G.genre(loc(loc > 0));
    [g, ~, j] = unique(genre);
    fprintf('\ngenre | nb morceaux | nb echecs\n');
    for a = 1:numel(g), fprintf('%-14s | %3d | %d\n', g{a}, sum(j == a), sum(j == a & est_echec)); end
end
