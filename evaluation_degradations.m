% Evaluation des degradations du tableau de la section 7 non traitees par evaluation.m :
% brouhaha (RSB 10, 5, 0 dB), filtrage passe-bande 300-3400 Hz, reverberation T60 = 0,3 et 1 s.
% Prerequis : index_demo.mat et liste_morceaux.txt (crees par evaluation.m), morceaux accessibles.
% Resultat : TBD (100 positives) et TFD (negatives degradees de la meme facon) au seuil s_thr retenu.
clear; close all; rng(1);
load('index_demo.mat', 'index', 'P', 's_thr');
Tq = 5;  Fs = 8000;  L = Tq*Fs;
base = index.noms(:);  nb = numel(base);
txt = strip(readlines('liste_morceaux.txt'));
absents = cellstr(txt(find(txt == "ABSENTS", 1)+1 : end));  absents = absents(~cellfun(@isempty, absents));
sig_base = cellfun(@(f) charger_audio(f), base, 'UniformOutput', false);
sig_abs  = cellfun(@(f) charger_audio(f), absents, 'UniformOutput', false);
na = numel(sig_abs);

cas = {'brouhaha', 10; 'brouhaha', 5; 'brouhaha', 0; 'passebande', NaN; 'reverb', 0.3; 'reverb', 1};
TBD = zeros(size(cas,1), 1);  TFD = TBD;
for c = 1:size(cas,1)
    typ = cas{c,1};  par = cas{c,2};
    ok = 0;
    for i = 1:nb
        q = tirer(sig_base{i}, L);
        ok = ok + (identifier(ajouter_degradation(q, Fs, typ, par, brouhaha(sig_abs, L)), Fs, index, P, s_thr) == i);
    end
    fa = 0;
    for j = 1:na
        q = tirer(sig_abs{j}, L);
        fa = fa + (identifier(ajouter_degradation(q, Fs, typ, par, brouhaha(sig_abs, L)), Fs, index, P, s_thr) > 0);
    end
    TBD(c) = ok/nb;  TFD(c) = fa/na;
    fprintf('%-10s param=%5.1f : TBD = %.3f | TFD = %.3f  (Tq=%d s, s_thr=%d)\n', typ, par, TBD(c), TFD(c), Tq, s_thr);
end
noms = arrayfun(@(c) sprintf('%s %g', cas{c,1}, cas{c,2}), 1:size(cas,1), 'UniformOutput', false);
figure('Name', 'Degradations'); bar([TBD TFD]); grid on; xticklabels(noms); xtickangle(30);
ylabel('taux'); legend('TBD', 'TFD'); title(sprintf('T_q = %d s, s_{thr} = %d', Tq, s_thr));

function q = tirer(x, L)
n0 = randi(numel(x) - L + 1);  q = x(n0:n0+L-1);
end
function b = brouhaha(sigs, L)
% Brouhaha : somme de 4 extraits de morceaux absents (colore, non stationnaire).
b = zeros(L, 1);
for r = 1:4, s = sigs{randi(numel(sigs))};  n0 = randi(numel(s) - L + 1);  b = b + s(n0:n0+L-1); end
end
