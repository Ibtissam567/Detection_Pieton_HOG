%% Auteure : Ibtissam EDDADSI — ENSEM Nancy, ISN 3A (Systèmes Autonomes)
%% TP Traitement d'images : détection de piétons par HOG
clc; clear; close all;

% --- Chemins (le script fonctionne quel que soit le dossier courant) ---
racine  = fileparts(fileparts(mfilename('fullpath')));
dataDir = fullfile(racine, 'data');
addpath(fileparts(mfilename('fullpath')));
%% ===================== PARTIE 1 : calcul des gradients =====================
% Filtres passe-haut (derivees centrees) comme dans le TD
hx = [1 0 -1];
hy = [1; 0; -1];

%% ---------- 1.1 Image carre1.png ----------
Im = imread(fullfile(dataDir, 'Carre1.png'));
if size(Im,3) == 3, Im = rgb2gray(Im); end
I = double(Im);

% Filtrage par conv2 (bords completes par des 0 : option 'same')
Ix = conv2(I, hx, 'same');
Iy = conv2(I, hy, 'same');
G  = sqrt(Ix.^2 + Iy.^2);

figure('Name','carre1 : gradients','NumberTitle','off');
subplot(2,2,1); imshow(Im);                          title('Image carre1');
subplot(2,2,2); imshow(abs(Ix)/max(abs(Ix(:))));     title('|Ix| (derivee en x)');
subplot(2,2,3); imshow(abs(Iy)/max(abs(Iy(:))));     title('|Iy| (derivee en y)');
subplot(2,2,4); imshow(G/max(G(:)));                 title('Norme du gradient');
sauverFig('p1_carre1_gradients');

% Orientation du gradient
Or = atan2(Iy, Ix);                          % dans [-pi, pi]
figure('Name','carre1 : orientations','NumberTitle','off');
subplot(1,2,1);
imagesc(Or); axis image off; colormap(hsv); colorbar;
title('Orientation (rad) - toute l''image');
% Orientation modulo pi, uniquement la ou le gradient est significatif
seuil = 0.2*max(G(:));
Or_pi = mod(Or, pi);
subplot(1,2,2);
imagesc(Or_pi, 'AlphaData', G > seuil); axis image off; colormap(hsv); colorbar;
title('Orientation mod \pi (gradient fort uniquement)');
sauverFig('p1_carre1_orientations');

%% ---------- 1.2 Image person.png ----------
Im = imread(fullfile(dataDir, 'person.png'));
if size(Im,3) == 3, Im = rgb2gray(Im); end   % passage en niveaux de gris
I = double(Im);

% (a) SANS replication des bords : effets de bord dus aux 0 ajoutes
Ix0 = conv2(I, hx, 'same');
Iy0 = conv2(I, hy, 'same');
G0  = sqrt(Ix0.^2 + Iy0.^2);

% (b) AVEC replication des bords (adaptee a la taille du filtre)
p  = floor(length(hx)/2);                    % 1 pour un filtre de longueur 3
Ip = [repmat(I(:,1),1,p), I, repmat(I(:,end),1,p)];      % colonnes
Ip = [repmat(Ip(1,:),p,1); Ip; repmat(Ip(end,:),p,1)];   % lignes
Ix = conv2(Ip, hx, 'same');
Iy = conv2(Ip, hy, 'same');
% Retirer la bordure ajoutee pour retrouver la taille d'origine
Ix = Ix(p+1:end-p, p+1:end-p);
Iy = Iy(p+1:end-p, p+1:end-p);
G  = sqrt(Ix.^2 + Iy.^2);

figure('Name','person : gradients','NumberTitle','off');
subplot(2,3,1); imshow(Im);                          title('Image person (gris)');
subplot(2,3,2); imshow(abs(Ix)/max(abs(Ix(:))));     title('|Ix|');
subplot(2,3,3); imshow(abs(Iy)/max(abs(Iy(:))));     title('|Iy|');
subplot(2,3,4); imshow(G0/max(G0(:)));               title('Norme SANS replication');
subplot(2,3,5); imshow(G/max(G(:)));                 title('Norme AVEC replication');
subplot(2,3,6); imshow(abs(G-G0)/max(G(:))+eps);     title('Difference (bords)');
sauverFig('p1_person_gradients');

% Orientations : seulement pour les grandes valeurs du gradient
Or = mod(atan2(Iy, Ix), pi);
seuil = 0.2*max(G(:));
figure('Name','person : orientations','NumberTitle','off');
subplot(1,2,1); imagesc(Or); axis image off; colormap(hsv); colorbar;
title('Orientation mod \pi - toute l''image');
subplot(1,2,2); imagesc(Or, 'AlphaData', G > seuil); axis image off; colormap(hsv); colorbar;
title('Orientation mod \pi - gradients forts (> 20% du max)');
sauverFig('p1_person_orientations');

fprintf('Partie 1 terminee.\n');
