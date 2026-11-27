function liste = liste_base(n)
% Renvoie au plus n chemins de morceaux de la BASE (liste_morceaux.txt) qui existent sur le disque.
% Repli : {'morceau.mp3'} si la liste est absente ou si aucun chemin n'est valide.
liste = {};
if exist('liste_morceaux.txt', 'file')
    txt = strip(readlines('liste_morceaux.txt'));
    ib = find(txt == "BASE", 1);  ia = find(txt == "ABSENTS", 1);
    if isempty(ia), ia = numel(txt) + 1; end
    if ~isempty(ib)
        c = cellstr(txt(ib+1:ia-1));  c = c(~cellfun(@isempty, c));
        c = c(cellfun(@(f) exist(f, 'file') == 2, c));
        liste = c(1:min(n, numel(c)));
    end
end
if isempty(liste), liste = {'morceau.mp3'}; end
end
