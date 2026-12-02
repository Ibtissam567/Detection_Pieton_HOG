function hogs = hogfeatures(I, h, B, nbins)
% Auteure : Ibtissam EDDADSI — ENSEM Nancy, ISN 3A
% HOGFEATURES  Histogrammes de gradients orientes (HOG) d'une image.
%   hogs = hogfeatures(I, h, B, nbins)
%
%   I     : image (niveaux de gris, ou couleur -> convertie)
%           taille H x W, H et W doivent etre divisibles par B
%   h     : filtre passe-haut 1D, identique en x et en y (ex : [1 0 -1])
%   B     : taille des cellules (fenetres B x B, sans recouvrement)
%   nbins : nombre de bins d'orientation sur [0, pi[
%   hogs  : vecteur ligne de taille nbins * (H/B) * (W/B)
%
%   Etapes (sujet TP + Dalal & Triggs, version cellules sans recouvrement) :
%     1. replication des bords (adaptee a la taille de h)
%     2. gradients Ix, Iy par conv2, norme G, orientation modulo pi
%     3. histogramme pondere par G dans chaque cellule B x B
%     4. normalisation L2 de chaque histogramme (si norme non nulle)

%% 0. Preparation de l'image
I = double(I);
if size(I,3) == 3
    I = rgb2gray(uint8(I));
    I = double(I);
end
[H, W] = size(I);
if mod(H,B) ~= 0 || mod(W,B) ~= 0
    error('La taille de l''image (%dx%d) doit etre divisible par B=%d', H, W, B);
end

%% 1. Filtres horizontal et vertical a partir de h (comme dans le TD)
hx = h(:)';          % vecteur ligne  -> derivation selon x (colonnes)
hy = h(:);           % vecteur colonne -> derivation selon y (lignes)

%% 2. Replication des bords, adaptee a la taille du filtre
% Pour h = [1 0 -1], p = 1 : on colle 1 colonne a gauche/droite et 1 ligne
% en haut/bas (meme idee que I = [I(:,1), I, I(:,end)] du TD).
p = floor(numel(h)/2);
if p > 0
    Ip = [repmat(I(:,1),1,p), I, repmat(I(:,end),1,p)];
    Ip = [repmat(Ip(1,:),p,1); Ip; repmat(Ip(end,:),p,1)];
else
    Ip = I;
end

%% 3. Gradients, norme et orientation
Ix = conv2(Ip, hx, 'same');
Iy = conv2(Ip, hy, 'same');
if p > 0
    Ix = Ix(p+1:end-p, p+1:end-p);
    Iy = Iy(p+1:end-p, p+1:end-p);
end
G  = sqrt(Ix.^2 + Iy.^2);

% Orientation modulo pi : on ne distingue pas "noir->blanc" et "blanc->noir",
% seule l'orientation du contour compte. Valeurs dans [0, pi[.
Or = mod(atan2(Iy, Ix), pi);

%% 4. Numero de bin de chaque pixel (largeur de bin = pi/nbins = 20 deg si nbins=9)
idx = floor(Or / (pi/nbins)) + 1;
idx(idx < 1) = 1;
idx(idx > nbins) = nbins;      % securite numerique (Or ~ pi)

%% 5. Parcours des cellules B x B (sans recouvrement)
nL = H/B;  nC = W/B;
hogs = zeros(1, nL*nC*nbins);
c = 0;                          % compteur de cellules (parcours ligne par ligne)
for i = 1:nL
    for j = 1:nC
        rows = (i-1)*B+1 : i*B;
        cols = (j-1)*B+1 : j*B;
        Gc = G(rows, cols);                 % normes dans la cellule
        Ic = idx(rows, cols);               % bins dans la cellule
        % histogramme pondere par la norme du gradient
        hc = accumarray(Ic(:), Gc(:), [nbins 1])';
        % normalisation L2 (sujet : "par la norme", si non nulle)
        n = norm(hc);
        if n > 0
            hc = hc / n;
        end
        hogs(c*nbins+1 : (c+1)*nbins) = hc;
        c = c + 1;
    end
end
end
