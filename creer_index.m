function index = creer_index(U, M1, M, noms)
% Index inverse trie par cle : pour chaque cle, tous les couples (id_morceau, instant d'ancre).
%   U{i}, M1{i} : cles et instants d'ancre du morceau i      M : nombre de cles possibles
% Les entrees de la cle c sont index.id / index.t (debut(c+1) : debut(c+2)-1).
nb  = numel(U);
cle = vertcat(U{:});
t   = vertcat(M1{:});
id  = repelem((1:nb)', cellfun(@numel, U(:)));
cle = cle(:);  t = t(:);  id = id(:);

[cle, o] = sort(cle);
id = id(o);  t = t(o);

cnt = accumarray(cle + 1, 1, [M 1]);
index.debut = uint32([1; 1 + cumsum(cnt)]);
index.id    = uint32(id);
index.t     = int32(t);
index.M     = M;
index.Nu    = numel(cle);
index.noms  = noms(:);
end
