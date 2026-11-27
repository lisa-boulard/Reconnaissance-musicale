function [pics_k, pics_m] = detecter_pics(SdB, Fs, N, dk, dm, rho)
% Carte de constellation : maxima locaux, avec un quota de pics par bande (6 bandes geometriques, 200-4000 Hz).
%   dk, dm : demi-voisinage en canaux / en trames     rho : densite visee (pics/s)
if nargin < 4, dk = 7; end
if nargin < 5, dm = 4; end
if nargin < 6, rho = 30; end

voisinage = ones(2*dk + 1, 2*dm + 1);
SdB_max = ordfilt2(SdB, numel(voisinage), voisinage, 'symmetric');
est_max_local = (SdB == SdB_max);

nb_bandes = 6;
bords_hz = 200 * (4000/200).^((0:nb_bandes)/nb_bandes);
bords_k = round(bords_hz * N / Fs) + 1;
bords_k(end) = min(bords_k(end), size(SdB, 1));

duree_s = size(SdB, 2) * (N/2) / Fs;
quota = max(1, round(rho / nb_bandes * duree_s));

pics_k = [];
pics_m = [];
for b = 1:nb_bandes
    k1 = bords_k(b);
    k2 = bords_k(b+1) - 1;
    if b == nb_bandes, k2 = bords_k(b+1); end

    masque = est_max_local(k1:k2, :);
    [kb, mb] = find(masque);
    if isempty(kb), continue; end

    bande = SdB(k1:k2, :);
    niveaux = bande(sub2ind(size(masque), kb, mb));
    [~, ordre] = sort(niveaux, 'descend');
    garde = ordre(1:min(quota, numel(ordre)));

    pics_k = [pics_k; kb(garde) + k1 - 1]; %#ok<AGROW>
    pics_m = [pics_m; mb(garde)];          %#ok<AGROW>
end
end
