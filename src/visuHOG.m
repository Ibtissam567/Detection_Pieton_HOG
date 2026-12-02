function visuHOG(hogs, H, W, B, nbins)
% Auteure : Ibtissam EDDADSI — ENSEM Nancy, ISN 3A
% VISUHOG  Dessine les HOG : un petit segment par bin et par cellule.
%   Le segment est oriente selon le CONTOUR (perpendiculaire au gradient),
%   sa longueur est proportionnelle a la valeur du bin.
%   A appeler APRES imshow(I) ; hold on.
%
%   Idee (documentation extractHOGFeatures) : on visualise la direction
%   des contours, pas celle du gradient.

nL = H/B;  nC = W/B;
X = [];  Y = [];
c = 0;
for i = 1:nL
    for j = 1:nC
        hc = hogs(c*nbins+1 : (c+1)*nbins);
        cx = (j-0.5)*B;                 % centre de la cellule (x = colonne)
        cy = (i-0.5)*B;                 % centre de la cellule (y = ligne)
        for k = 1:nbins
            theta = (k-0.5)*pi/nbins;   % orientation du gradient (centre du bin)
            d = theta + pi/2;           % direction du contour
            L = 0.45*B*hc(k);           % demi-longueur du segment
            X = [X, cx - L*cos(d), cx + L*cos(d), NaN];
            Y = [Y, cy - L*sin(d), cy + L*sin(d), NaN];
        end
        c = c + 1;
    end
end
plot(X, Y, 'w-', 'LineWidth', 1.2);
end
