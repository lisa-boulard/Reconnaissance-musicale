%% Question 2 : verifie que Sy,dB - Sx,dB = g(k), independant de la trame.


clear;   

fprintf('\n QUESTION 2 : \n');


N = 1024;
[x, Fs] = charger_audio('morceau.mp3');

[b, a] = butter(4, [300 3400]/(Fs/2), 'bandpass');
y = filter(b, a, x);

[SX, ~, f_hz] = spectrogramme_db(x, Fs, N);
SY = spectrogramme_db(y, Fs, N);
D    = SY - SX;
g_th = 20*log10(abs(freqz(b, a, f_hz, Fs)));

figure('Name', 'Q2 : Sy,dB - Sx,dB'); hold on; grid on;
trames = round(linspace(20, size(D,2)-20, 6));
for m = trames, plot(f_hz, D(:,m), 'Color', [0.6 0.6 0.95]); end
plot(f_hz, g_th, 'k', 'LineWidth', 2);
xlabel('Frequence (Hz)'); ylabel('S_{y,dB} - S_{x,dB} (dB)'); ylim([-60 10]);
legend([repmat({''}, 1, numel(trames)-1), {'6 trames'}, {'20log_{10}|H(f)|'}]);

bp = f_hz >= 500 & f_hz <= 3000;
fprintf('Bande passante 500-3000 Hz : ecart-type entre trames = %.2f dB | ecart median a g_th = %.2f dB\n', ...
    mean(std(D(bp,:), 0, 2)), median(abs(D(bp,:) - g_th(bp)), 'all'));
ba = f_hz <= 100;
fprintf('Bande attenuee < 100 Hz : ecart median a g_th = %.2f dB\n', median(abs(D(ba,:) - g_th(ba)), 'all'));
