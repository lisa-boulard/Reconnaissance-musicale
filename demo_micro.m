% Demo au micro, 2 distances. Enregistre Tq s, identifie le morceau et affiche
% spectrogramme, constellation et histogramme des delta.
% Prerequis : index_demo.mat (cree par evaluation.m).
clear; close all;
load('index_demo.mat', 'index', 'P', 's_thr');
Tq = 8;  Fs_mic = 44100;  Fs = 8000;
distances = {'proche (~20 cm du haut-parleur)', 'loin (~2 m)'};
nd = numel(distances);  res = cell(nd, 4);

for d = 1:nd
    input(sprintf('[%d/%d] source a la distance : %s  Entree pour demarrer ', d, nd, distances{d}), 's');
    rec = audiorecorder(Fs_mic, 16, 1);
    fprintf('Enregistrement de %d s, lancez la musique\n', Tq);
    recordblocking(rec, Tq);
    y_mic = getaudiodata(rec);
    audiowrite(sprintf('micro_%d.wav', d), y_mic, Fs_mic);
    if max(abs(y_mic)) < 0.02, warning('Niveau tres faible : micro coupe ou musique trop basse ?'); end
    y = resample(y_mic, Fs, Fs_mic);

    [id, score, info] = identifier(y, Fs, index, P, s_thr);
    if id > 0
        [~, nom] = fileparts(index.noms{id});           % nom du fichier sans chemin
        fprintf('Reconnu : %s | score = %d | position estimee = %.1f s\n', nom, score, info.t0_est);
    else
        nom = '(inconnu)';
        if info.id_best > 0
            [~, meilleur] = fileparts(index.noms{info.id_best});
        else
            meilleur = '(aucune cle commune)';
        end
        fprintf('Inconnu : score %d < seuil %g (meilleur candidat : %s)\n', score, s_thr, meilleur);
    end
    res(d,:) = {distances{d}, nom, score, info.t0_est};

    [SdB, t_s, f_hz] = spectrogramme_db(y, Fs, P.N);
    [pk, pm] = detecter_pics(SdB, Fs, P.N, P.dk, P.dm, P.rho);

    % --- diagnostic : a regarder dans la console ---
    % fprintf('  diagnostic : %d pics | %d cles de requete | %d cles communes | amplitude max = %.3f\n', ...
    %     numel(pk), info.nq, info.n_communes, max(abs(y_mic)));
    % 
    % figure('Name', ['Demo - ' distances{d}], 'Units', 'normalized', 'Position', [0.05 0.05 0.9 0.85]);
    % tiledlayout(3, 1);
    % 
    % nexttile; imagesc(t_s, f_hz, SdB); axis xy; colormap jet; colorbar;
    % title(['Spectrogramme de la requete - ' distances{d}]); ylabel('Frequence (Hz)');
    % 
    % nexttile; imagesc(t_s, f_hz, SdB); axis xy; hold on;
    % if ~isempty(pk)
    %     plot(t_s(pm), f_hz(pk), 'o', 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'w', ...
    %         'MarkerSize', 5, 'LineStyle', 'none');
    % end
    % title(sprintf('Carte de constellation (%d pics)', numel(pk))); ylabel('Frequence (Hz)');
    % 
    % nexttile;
    % if ~isempty(info.compte) && any(info.compte > 0)
    %     bar(info.delta_axe, info.compte, 1); grid on;
    %     title(sprintf('Histogramme des \\delta (score = %d, seuil = %g)', score, s_thr));
    %     xlabel('\delta = m_r - m_q (trames)'); ylabel('votes');
    % else
    %     text(0.5, 0.5, 'Aucune cle commune avec la base : enregistrement trop pauvre', ...
    %         'HorizontalAlignment', 'center'); axis off;
    %     title('Histogramme des \delta (vide)');
    % end
end