%% Question 4 : proportion p de pics survivants, tableau "1 pic / 1 paire", tableau gamma_f.
% Prerequis : morceau.mp3 et morceau_64k.mp3 (ffmpeg -i morceau.mp3 -b:a 64k morceau_64k.mp3).

clear; rng(1);

fprintf('\n QUESTION 4 : \n');

P = parametres();
Tq = 8;  gammas = [1 2 4 8];

[x, Fs] = charger_audio('morceau.mp3');
y64 = charger_audio('morceau_64k.mp3');
d = finddelay(x, y64);                              % retard du decodeur MP3
if d > 0, y64 = y64(d+1:end); else, y64 = [zeros(-d,1); y64]; end
y64 = y64(1:min(end, numel(x)));

b = randn(size(x));
b = b * sqrt(mean(x.^2) / (10^(10/10) * mean(b.^2)));
y10 = x + b;

[pk0, pm0] = pics_du_signal(x,   Fs, P);
[pkb, pmb] = pics_du_signal(y10, Fs, P);
[pkm, pmm] = pics_du_signal(y64, Fs, P);
rho = numel(pk0) / (numel(x)/Fs);

survie = @(pk, pm) nnz(ismember([pm0 pk0], [pm pk], 'rows')) / numel(pk0);
p_bruit = survie(pkb, pmb);  p_mp3 = survie(pkm, pmm);
fprintf('rho = %.1f pics/s | p(bruit 10 dB) = %.3f | p(MP3 64k) = %.3f\n', rho, p_bruit, p_mp3);

u0 = creer_cles(pk0, pm0, P.F, P.gamma_f);
F_reel = numel(u0) / numel(pk0);
for p = [p_bruit p_mp3]
    n1 = rho*Tq;  n2 = n1*F_reel;
    fprintf('p=%.2f : 1 pic -> %3.0f cles, %3.0f retrouvees | 1 paire -> %4.0f cles, %4.0f retrouvees (p^2=%.2f, F*p=%.2f)\n', ...
        p, n1, n1*p, n2, n2*p^2, p^2, P.F*p);
end

if exist('index_demo.mat', 'file')                  % Nu de l'index de la base complete (cree par evaluation.m)
    S_idx = load('index_demo.mat', 'index');  Nu = S_idx.index.Nu;
else
    Nu = numel(u0);  warning('index_demo.mat absent : Nu d''un seul morceau, parasites sous-estimes.');
end
nq = round(rho*Tq*F_reel);
fprintf('\ngamma_f |        M | parasites nq*Nu/M | survie paires bruit | survie paires MP3\n');
for g = gammas
    [u0, m0, M] = creer_cles(pk0, pm0, P.F, g);
    [ub, mb]    = creer_cles(pkb, pmb, P.F, g);
    [um, mm]    = creer_cles(pkm, pmm, P.F, g);
    sb = nnz(ismember([u0 m0], [ub mb], 'rows')) / numel(u0);
    sm = nnz(ismember([u0 m0], [um mm], 'rows')) / numel(u0);
    fprintf('%7d | %8.3g | %17.1f | %19.3f | %17.3f\n', g, M, nq*Nu/M, sb, sm);
end

function [pk, pm] = pics_du_signal(x, Fs, P)
SdB = spectrogramme_db(x, Fs, P.N);
[pk, pm] = detecter_pics(SdB, Fs, P.N, P.dk, P.dm, P.rho);
end
