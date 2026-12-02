%% Auteure : Ibtissam EDDADSI — ENSEM Nancy, ISN 3A (Systèmes Autonomes)
%% TP Traitement d'images : détection de piétons par HOG
clc; clear; close all;

% --- Chemins (le script fonctionne quel que soit le dossier courant) ---
racine  = fileparts(fileparts(mfilename('fullpath')));
dataDir = fullfile(racine, 'data');
addpath(fileparts(mfilename('fullpath')));
%% ===================== PARTIE 2 : calcul et visualisation des HOG =====================
h     = [1 0 -1];     % filtre utilise (meme dans les deux directions)
B     = 8;            % taille des cellules
nbins = 9;            % bins de 20 degres sur [0, 180[

noms = {'person.png', 'gantrycrane.png'};
for n = 1:numel(noms)
    Im = imread(fullfile(dataDir, noms{n}));
    if size(Im,3) == 3, Ig = rgb2gray(Im); else, Ig = Im; end
    % on recadre pour obtenir des dimensions multiples de B
    [H, W] = size(Ig);
    H = floor(H/B)*B;  W = floor(W/B)*B;
    Ig = Ig(1:H, 1:W);

    % --- Notre fonction ---
    hogs = hogfeatures(Ig, h, B, nbins);
    fprintf('%s : image %dx%d, %d valeurs HOG (attendu %d)\n', ...
        noms{n}, H, W, numel(hogs), nbins*(H/B)*(W/B));

    % --- Fonction MATLAB : une cellule = un bloc (BlockSize 1x1) ---
    [hogM, visM] = extractHOGFeatures(Ig, 'CellSize', [B B], ...
        'BlockSize', [1 1], 'BlockOverlap', [0 0], 'NumBins', nbins);

    figure('Name', ['HOG - ' noms{n}], 'NumberTitle', 'off');
    subplot(1,3,1); imshow(Ig); title('Image');
    subplot(1,3,2); imshow(Ig); hold on; visuHOG(hogs, H, W, B, nbins);
    title('Notre hogfeatures');
    subplot(1,3,3); imshow(Ig); hold on; plot(visM);
    title('extractHOGFeatures (MATLAB)');
    sauverFig(['p2_hog_' erase(noms{n}, '.png')]);
end

%% Histogramme d'une cellule particuliere (sur person.png)
Ig = imread(fullfile(dataDir, 'person.png'));
if size(Ig,3) == 3, Ig = rgb2gray(Ig); end
[H, W] = size(Ig);  H = floor(H/B)*B;  W = floor(W/B)*B;  Ig = Ig(1:H,1:W);
hogs = hogfeatures(Ig, h, B, nbins);
nC = W/B;
i = round(H/B/2);  j = round(nC/2);          % cellule situee au centre de l'image
c = (i-1)*nC + (j-1);
hc = hogs(c*nbins+1 : (c+1)*nbins);
figure('Name','Histogramme d''une cellule','NumberTitle','off');
bar(10:20:170, hc);
xlabel('Orientation du gradient (degres)'); ylabel('Valeur normalisee L2');
title(sprintf('Histogramme de la cellule (ligne %d, col %d)', i, j));
sauverFig('p2_histo_cellule');

fprintf('Partie 2 terminee.\n');
