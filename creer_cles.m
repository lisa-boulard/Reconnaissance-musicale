function [u, m1, M] = creer_cles(pics_k, pics_m, F, gamma_f)
% Paires ancre-cible -> cles entieres u dans [0, M-1], avec l'instant d'ancre m1.
%   u = (Qf(k1)*Nf + Qf(k2))*Nt + (dm - dm_min),   M = Nf^2 * Nt
if nargin < 3, F = 10; end
if nargin < 4, gamma_f = 2; end

K = 513;                                    % canaux (Nfft = 1024)
dm_min = 2; dm_max = 31; dk_max = 60;       % zone cible : 0,13 a 2 s, +-60 canaux
Nt = dm_max - dm_min + 1;
Nf = ceil(K / gamma_f);
M  = Nf^2 * Nt;

[~, o] = sortrows([pics_m(:), pics_k(:)]);  % ordre chrono puis frequentiel
pm = pics_m(o);
pk = pics_k(o) - 1;                         % k en base 0

n  = numel(pm);
u  = zeros(n*F, 1);
m1 = zeros(n*F, 1);
c  = 0;
for i = 1:n
    d    = pm - pm(i);
    cand = find(d >= dm_min & d <= dm_max & abs(pk - pk(i)) <= dk_max, F);
    nc   = numel(cand);
    if nc == 0, continue; end
    q1 = floor(pk(i)    / gamma_f);
    q2 = floor(pk(cand) / gamma_f);
    u(c+1:c+nc)  = (q1*Nf + q2) * Nt + (d(cand) - dm_min);
    m1(c+1:c+nc) = pm(i);
    c = c + nc;
end
u  = u(1:c);
m1 = m1(1:c);
end
