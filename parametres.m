function P = parametres()
% Parametres uniques, partages par l'indexation et l'identification.
P.N             = 1024;     % longueur de fenetre (Hann)
P.H             = P.N/2;    % avance entre trames (64 ms a 8 kHz)
P.dk            = 7;        % demi-voisinage frequentiel des maxima (canaux)
P.dm            = 4;        % demi-voisinage temporel des maxima (trames)
P.rho           = 30;       % densite cible de pics (pics/s)
P.F             = 10;       % cibles par ancre
P.gamma_f       = 2;        % canaux regroupes par classe de frequence
P.largeur_delta = 2;        % largeur (cases) de la fenetre de vote sur delta
end
