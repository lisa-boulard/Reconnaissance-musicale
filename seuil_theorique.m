function s_thr = seuil_theorique(nq, Nu, M, nb, ncases, w, alpha)
% Seuil theorique : un mauvais morceau depasse s_thr avec une probabilite <= alpha (cles supposees uniformes).
%   nq : cles de la requete     Nu : entrees de l'index     M : cles possibles
%   nb : morceaux indexes       ncases : cases delta par morceau     w : largeur de vote
% Modele : votes par fenetre ~ Poisson(lambda), borne de l'union sur nb*ncases fenetres.
% Les cles reelles ne sont pas uniformes : c'est un minimum a comparer au seuil calibre.
if nargin < 7, alpha = 0.01; end
lambda = w * (nq * (Nu/nb) / M) / ncases;
s_thr = 1;
while nb * ncases * gammainc(lambda, s_thr, 'lower') > alpha && s_thr < 1e5
    s_thr = s_thr + 1;
end
end
