function [u, m1, M, pics_k, pics_m] = calculer_empreinte(x, Fs, P)
% Chaine commune indexation / identification : spectrogramme -> pics -> cles.
if nargin < 3, P = parametres(); end
SdB = spectrogramme_db(x, Fs, P.N);
[pics_k, pics_m] = detecter_pics(SdB, Fs, P.N, P.dk, P.dm, P.rho);
[u, m1, M] = creer_cles(pics_k, pics_m, P.F, P.gamma_f);
end
