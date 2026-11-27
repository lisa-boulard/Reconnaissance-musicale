function y = ajouter_degradation(q, Fs, type, param, bruit_ext)
% Degrade un extrait q (colonne, Fs) pour simuler la chaine (1) : y = alpha (h*x) + b.
%   type 'blanc'      : bruit blanc gaussien,  param = RSB (dB)
%   type 'brouhaha'   : bruit colore, non stationnaire (bruit_ext, meme longueur que q), param = RSB (dB)
%   type 'passebande' : Butterworth ordre 4, 300-3400 Hz (petit haut-parleur / telephone)
%   type 'reverb'     : reponse impulsionnelle synthetique de duree T60 = param (s)
% Le RSB est calcule avec Px mesure sur l'extrait q (pas sur le morceau entier).
q = q(:);
switch type
    case 'blanc'
        b = randn(size(q));
        y = q + b * sqrt(mean(q.^2) / (10^(param/10) * mean(b.^2)));
    case 'brouhaha'
        b = bruit_ext(:);  b = b(1:numel(q));
        y = q + b * sqrt(mean(q.^2) / (10^(param/10) * mean(b.^2)));
    case 'passebande'
        [b, a] = butter(4, [300 3400]/(Fs/2), 'bandpass');
        y = filter(b, a, q);
    case 'reverb'
        T60 = param;  L = round(T60 * Fs);  t = (0:L-1)'/Fs;
        h = 0.1 * randn(L, 1) .* 10.^(-3*t/T60);   % decroissance de 60 dB en T60 (amplitude 10^-3)
        h(1) = 1;                                  % trajet direct
        y = conv(q, h);  y = y(1:numel(q));
    otherwise
        error('type de degradation inconnu : %s', type);
end
end
