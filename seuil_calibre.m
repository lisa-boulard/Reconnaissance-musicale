function s_thr = seuil_calibre(scores_neg, methode, param)
% Seuil de decision calcule sur les scores de requetes negatives de calibration.
%   'max'   : max(scores_neg) + marge      (param = marge, defaut 3)
%   'gauss' : moyenne + k * ecart-type     (param = k, defaut 6)
% A valider sur d'autres requetes negatives.
if nargin < 2, methode = 'max'; end
switch methode
    case 'max'
        if nargin < 3, param = 3; end
        s_thr = max(scores_neg) + param;
    case 'gauss'
        if nargin < 3, param = 6; end
        s_thr = mean(scores_neg) + param * std(scores_neg);
    otherwise
        error('methode inconnue : %s', methode);
end
end
