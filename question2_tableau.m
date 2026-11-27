%% Question 2 (premiere partie) : tableau Tw, delta_f, trames/s pour N = 256, 512, 1024, 2048
% Fenetre de Hann : kappa_w = 1,44 (largeur equivalente de bruit), Hamming : 1,30. H = N/2.
Fs = 8000;  kappa = 1.44;  Nliste = [256 512 1024 2048];
fprintf('   N |  Tw (ms) | delta_f (Hz) | pas H (ms) | trames/s | Tw*delta_f\n');
for N = Nliste
    Tw = N/Fs;  df = kappa*Fs/N;  H = N/2;
    fprintf('%4d | %8.1f | %12.2f | %10.1f | %8.1f | %.2f\n', N, 1e3*Tw, df, 1e3*H/Fs, Fs/H, Tw*df);
end
f0 = 190;  fprintf('\nEcart d''un demi-ton a %d Hz : %.1f Hz\n', f0, f0*(2^(1/12)-1));
