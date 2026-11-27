function [SdB, t_s, f_hz] = spectrogramme_db(x, Fs, N)
% Spectrogramme en dB (fenetre de Hann, recouvrement 50 %). SdB : K lignes x M colonnes.
if nargin < 3, N = 1024; end
H = N/2;
w = hann(N, 'periodic');
[X, f_hz, t_s] = spectrogram(x, w, N - H, N, Fs);
SdB = 10*log10(abs(X).^2 + eps);
end
