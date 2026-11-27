function [id_pred, score, info] = identifier(y, Fs, index, P, s_thr)
% Identifie un extrait y (mono, 8 kHz) : cles -> index -> histogramme des delta -> decision.
%   s_thr   : seuil de decision (defaut 0 : renvoie toujours le meilleur morceau)
%   id_pred : morceau reconnu, ou -1 ("inconnu") si score < s_thr
%   score   : hauteur du pic de l'histogramme des delta du meilleur morceau
%   info    : scores, id_best, delta, t0_est (s), n_communes, nq, delta_axe, compte
if nargin < 5, s_thr = 0; end
w  = P.largeur_delta;
nb = numel(index.noms);

[uq, mq] = calculer_empreinte(y, Fs, P);
info = struct('scores', zeros(nb,1), 'id_best', 0, 'delta', NaN, 't0_est', NaN, ...
    'n_communes', 0, 'nq', numel(uq), 'delta_axe', [], 'compte', []);
id_pred = -1;  score = 0;
if isempty(uq), return; end

% Toutes les entrees de l'index pour chaque cle de la requete
a   = double(index.debut(uq + 1));
n   = double(index.debut(uq + 2)) - a;
tot = sum(n);
info.n_communes = tot;
if tot == 0, return; end
dec = cumsum([0; n(1:end-1)]);
pos = (1:tot)' - repelem(dec, n) - 1 + repelem(a, n);

% Votes : delta = m_ref - m_requete pour chaque appariement
id_morceau = double(index.id(pos));  id_morceau = id_morceau(:);
delta = double(index.t(pos));        delta = delta(:) - repelem(mq(:), n);
dmin  = min(delta);
col   = delta - dmin + 1;
ncol  = max(col) + w - 1;
Hs = accumarray([id_morceau col], 1, [nb ncol], [], 0, true);

% Fenetre glissante de w cases : le debut de la requete n'est pas aligne sur la grille
% d'analyse de la reference, les bons votes se repartissent sur delta0 et delta0+1.
Hw = Hs;
for s = 1:w-1
    Hw = Hw + [sparse(nb, s), Hs(:, 1:ncol-s)];
end
[sc, cmax] = max(Hw, [], 2);
sc = full(sc);

[score, id_best] = max(sc);
c = cmax(id_best);
info.scores    = sc;
info.id_best   = id_best;
info.delta     = dmin + (c - w + 1) - 1;
info.t0_est    = info.delta * P.H / Fs;
info.delta_axe = (dmin : dmin + ncol - 1)';
info.compte    = full(Hs(id_best, :))';
if score >= s_thr, id_pred = id_best; end
end
