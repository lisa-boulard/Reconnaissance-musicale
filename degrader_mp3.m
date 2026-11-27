function y = degrader_mp3(fichier, t0, Tq, debit_kbps)
% Extrait de Tq s a partir de t0 (s), encode en MP3 a debit_kbps (ffmpeg requis), puis pretraite.
tmp = [tempname '.mp3'];
cmd = sprintf('ffmpeg -loglevel error -y -ss %.3f -t %.3f -i "%s" -ac 1 -b:a %dk "%s"', ...
              t0, Tq, fichier, debit_kbps, tmp);
[st, msg] = system(cmd);
if st ~= 0, error('ffmpeg a echoue : %s', msg); end
y = charger_audio(tmp);
delete(tmp);
end
