function interface_parametres()
% Interface de parametrage et d'identification (bonus).
%  - regler dk, dm, rho, F, gamma_f, s_thr ; charger un extrait (ou l'enregistrer au micro)
%  - voir spectrogramme + constellation, histogramme des delta, decision
%  - "Re-indexer" reconstruit l'index avec les parametres courants (n premiers morceaux de la base)
% Prerequis : index_demo.mat (cree par evaluation.m). Lancer : interface_parametres
S = load('index_demo.mat', 'index', 'P', 's_thr');
E.index = S.index;  E.P = S.P;  E.y = [];  E.Fs = 8000;  E.indexe_avec = S.P;
fig = uifigure('Name', 'Reconnaissance par empreintes audio', 'Position', [60 60 1150 720]);
g = uigridlayout(fig, [1 2]);  g.ColumnWidth = {290, '1x'};
pan = uigridlayout(g, [14 2]);  pan.RowHeight = repmat({28}, 1, 14);  pan.ColumnWidth = {120, '1x'};
champ = struct();
noms = {'dk', 'dm', 'rho', 'F', 'gamma_f', 'largeur_delta'};
etiq = {'dk (canaux)', 'dm (trames)', 'rho (pics/s)', 'F (cibles)', 'gamma_f', 'largeur delta'};
for i = 1:numel(noms)
    uilabel(pan, 'Text', etiq{i});
    champ.(noms{i}) = uieditfield(pan, 'numeric', 'Value', E.P.(noms{i}), 'Limits', [1 Inf], 'RoundFractionalValues', 'on');
end
uilabel(pan, 'Text', 's_thr');
champ.s_thr = uieditfield(pan, 'numeric', 'Value', S.s_thr, 'Limits', [0 Inf]);
uilabel(pan, 'Text', 'Tq micro (s)');
champ.Tq = uieditfield(pan, 'numeric', 'Value', 8, 'Limits', [1 30]);
uilabel(pan, 'Text', 'Morceaux a indexer');
champ.nidx = uieditfield(pan, 'numeric', 'Value', min(30, numel(E.index.noms)), 'Limits', [1 Inf], 'RoundFractionalValues', 'on');
b1 = uibutton(pan, 'Text', 'Charger un extrait', 'ButtonPushedFcn', @(~,~) charger());  b1.Layout.Column = [1 2];
b2 = uibutton(pan, 'Text', 'Enregistrer au micro', 'ButtonPushedFcn', @(~,~) enregistrer());  b2.Layout.Column = [1 2];
b3 = uibutton(pan, 'Text', 'Identifier', 'ButtonPushedFcn', @(~,~) identifier_ui());  b3.Layout.Column = [1 2];
b4 = uibutton(pan, 'Text', 'Re-indexer (parametres courants)', 'ButtonPushedFcn', @(~,~) reindexer());  b4.Layout.Column = [1 2];
etat = uilabel(pan, 'Text', 'Pret.', 'WordWrap', 'on');  etat.Layout.Column = [1 2];  pan.RowHeight{end} = 90;
droite = uigridlayout(g, [3 1]);
ax1 = uiaxes(droite);  ax2 = uiaxes(droite);  ax3 = uiaxes(droite);

    function Pc = lire_params()
        Pc = E.P;
        for n = 1:numel(noms), Pc.(noms{n}) = champ.(noms{n}).Value; end
    end
    function charger()
        [f, d] = uigetfile({'*.mp3;*.wav;*.m4a;*.flac', 'Audio'});  if isequal(f, 0), return; end
        [E.y, E.Fs] = charger_audio(fullfile(d, f));
        etat.Text = sprintf('Extrait charge : %s (%.1f s)', f, numel(E.y)/E.Fs);
    end
    function enregistrer()
        etat.Text = 'Enregistrement...';  drawnow;
        rec = audiorecorder(44100, 16, 1);  recordblocking(rec, champ.Tq.Value);
        E.Fs = 8000;  E.y = resample(getaudiodata(rec), E.Fs, 44100);
        etat.Text = 'Extrait enregistre.';
    end
    function reindexer()
        Pc = lire_params();  n = champ.nidx.Value;  n = min(n, numel(E.index.noms));
        fichiers = E.index.noms(1:n);  U = cell(n,1);  M1 = U;
        d = uiprogressdlg(fig, 'Title', 'Indexation', 'Message', 'Calcul des empreintes...');
        for i = 1:n
            d.Value = i/n;  x = charger_audio(fichiers{i});
            [U{i}, M1{i}, M] = calculer_empreinte(x, 8000, Pc);
        end
        close(d);
        E.index = creer_index(U, M1, M, fichiers);  E.indexe_avec = Pc;
        etat.Text = sprintf('Index reconstruit : %d morceaux, %d entrees.', n, E.index.Nu);
    end
    function identifier_ui()
        if isempty(E.y), etat.Text = 'Chargez ou enregistrez d''abord un extrait.';  return; end
        Pc = lire_params();
        if ~isequal(rmfield(Pc, 'largeur_delta'), rmfield(E.indexe_avec, 'largeur_delta'))
            etat.Text = 'Parametres modifies : cliquez sur "Re-indexer" avant d''identifier.';  return;
        end
        [id, score, info] = identifier(E.y, E.Fs, E.index, Pc, champ.s_thr.Value);
        [SdB, t_s, f_hz] = spectrogramme_db(E.y, E.Fs, Pc.N);
        [pk, pm] = detecter_pics(SdB, E.Fs, Pc.N, Pc.dk, Pc.dm, Pc.rho);
        imagesc(ax1, t_s, f_hz, SdB);  axis(ax1, 'xy');  title(ax1, 'Spectrogramme');  ylabel(ax1, 'Hz');
        imagesc(ax2, t_s, f_hz, SdB);  axis(ax2, 'xy');  hold(ax2, 'on');
        plot(ax2, t_s(pm), f_hz(pk), 'wo', 'MarkerFaceColor', 'k', 'MarkerSize', 4);  hold(ax2, 'off');
        title(ax2, sprintf('Constellation : %d pics (%.1f pics/s)', numel(pk), numel(pk)/max(t_s)));  ylabel(ax2, 'Hz');
        bar(ax3, info.delta_axe, info.compte, 1);  grid(ax3, 'on');
        title(ax3, sprintf('Histogramme des \\delta : score = %d', score));  xlabel(ax3, '\delta (trames)');
        if id > 0
            etat.Text = sprintf('RECONNU : %s | score %d | position ~ %.1f s', E.index.noms{id}, score, info.t0_est);
        else
            etat.Text = sprintf('INCONNU : score %d < seuil %d (meilleur : %s)', score, champ.s_thr.Value, E.index.noms{info.id_best});
        end
    end
end
