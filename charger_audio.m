function [x, Fs] = charger_audio(fichier)
% Lit un fichier audio, le passe en mono et le re-echantillonne a 8 kHz.
Fs = 8000;
[x, Fs0] = audioread(fichier);
if size(x, 2) > 1, x = mean(x, 2); end
x = resample(x, Fs, Fs0);       % filtre anti-repliement inclus
end
