%% Auteure : Ibtissam EDDADSI — ENSEM Nancy, ISN 3A (Systèmes Autonomes)
%% TP Traitement d'images : détection de piétons par HOG
clc; clear; close all;

% --- Chemins (le script fonctionne quel que soit le dossier courant) ---
racine  = fileparts(fileparts(mfilename('fullpath')));
dataDir = fullfile(racine, 'data');
addpath(fileparts(mfilename('fullpath')));
%% ===================== PARTIE 3 : evaluation des caracteristiques =====================

dossier_pos = fullfile(dataDir, 'pos');
dossier_neg = fullfile(dataDir, 'neg');
h = [1 0 -1];  B = 8;  nbins = 9;

%% 1. Extraction des HOG pour chaque image des deux dossiers
cache = fullfile(dataDir, 'hog_data.mat');
if exist(cache, 'file')
    fprintf('Chargement du cache %s ...\n', cache);
    load(cache, 'Xpos', 'Xneg');
else
    fprintf('Extraction HOG (peut prendre 1-2 min) ...\n');
    Xpos = extraire(dossier_pos, h, B, nbins);      % N x M
    Xneg = extraire(dossier_neg, h, B, nbins);      % N x M
    save(cache, 'Xpos', 'Xneg', '-v7.3');
end
fprintf('Positives : %d images, %d caracteristiques\n', size(Xpos,1), size(Xpos,2));
fprintf('Negatives : %d images, %d caracteristiques\n', size(Xneg,1), size(Xneg,2));

X = [Xpos; Xneg];
y = [ ones(size(Xpos,1),1); -ones(size(Xneg,1),1) ];

%% 2. ACP : on garde les 3 premieres composantes
mu = mean(X, 1);
Xc = X - mu;                              % donnees centrees
[~, S, V] = svd(Xc, 'econ');              % ACP par SVD
lambda = diag(S).^2 / (size(X,1)-1);      % variances des composantes
part = 100*lambda/sum(lambda);
fprintf('Variance expliquee par les 3 premieres composantes : %.1f %%, %.1f %%, %.1f %%\n', ...
    part(1), part(2), part(3));
fprintf('Variance expliquee cumulee (3 CP) : %.1f %%\n', sum(part(1:3)));
score = Xc * V(:,1:3);                    % projection dans l'espace 3D

figure('Name','ACP 3D','NumberTitle','off');
scatter3(score(y==1,1),  score(y==1,2),  score(y==1,3),  12, 'b', 'filled'); hold on;
scatter3(score(y==-1,1), score(y==-1,2), score(y==-1,3), 12, 'r', 'filled');
xlabel('CP 1'); ylabel('CP 2'); zlabel('CP 3'); grid on;
legend('Positives (pietons)', 'Negatives (fond)');
title('Nuage des HOG projete sur les 3 premieres composantes');
sauverFig('p3_acp3d');

nbar = min(20, numel(part));
figure('Name','Variance expliquee','NumberTitle','off');
bar(part(1:nbar)); xlabel('Composante'); ylabel('% de variance');
title(sprintf('Variance expliquee par les %d premieres composantes', nbar));
sauverFig('p3_variance_acp');

%% 3. Separation apprentissage / test (70 % / 30 %, tirage stratifie)
rng(1);
cv  = cvpartition(y, 'HoldOut', 0.3);
Xtr = X(training(cv), :);   ytr = y(training(cv));
Xte = X(test(cv), :);       yte = y(test(cv));
fprintf('Apprentissage : %d images / Test : %d images\n', numel(ytr), numel(yte));

%% 4. Classification sur TOUTES les caracteristiques HOG (1152)
% (a) SVM lineaire
svmLin = fitcsvm(Xtr, ytr, 'KernelFunction', 'linear', 'Standardize', true);
[yp_lin, sc_lin] = predict(svmLin, Xte);
evaluer('SVM lineaire (1152 HOG)', yte, yp_lin);

% (b) SVM a noyau gaussien
svmRbf = fitcsvm(Xtr, ytr, 'KernelFunction', 'rbf', 'KernelScale', 'auto', 'Standardize', true);
[yp_rbf, ~] = predict(svmRbf, Xte);
evaluer('SVM noyau gaussien (1152 HOG)', yte, yp_rbf);

% (c) Analyse discriminante lineaire (pseudo-inverse car M peut depasser N)
lda = fitcdiscr(Xtr, ytr, 'DiscrimType', 'pseudoLinear');
yp_lda = predict(lda, Xte);
evaluer('Analyse discriminante (1152 HOG)', yte, yp_lda);

%% 5. Courbe DET du SVM lineaire (taux de faux negatifs vs taux de faux positifs)
[fpr, tpr, ~, auc] = perfcurve(yte, sc_lin(:,2), 1);
figure('Name','Courbe DET','NumberTitle','off');
loglog(fpr, 1-tpr, 'b-', 'LineWidth', 1.5); grid on;
xlabel('Taux de faux positifs'); ylabel('Taux de faux negatifs (miss rate)');
title(sprintf('Courbe DET - SVM lineaire (AUC = %.4f)', auc));
sauverFig('p3_courbe_DET');

%% 6. Complement : selection de 30 caracteristiques (score de Fisher)
% Score de Fisher de chaque caracteristique j :
%   F(j) = (mu_pos(j) - mu_neg(j))^2 / (var_pos(j) + var_neg(j))
% Plus F est grand, plus la caracteristique separe bien les deux classes.
% ATTENTION : le score est calcule sur l'APPRENTISSAGE uniquement.
nsel = 30;
mu1 = mean(Xtr(ytr==1,:), 1);    mu2 = mean(Xtr(ytr==-1,:), 1);
v1  = var(Xtr(ytr==1,:), 0, 1);  v2  = var(Xtr(ytr==-1,:), 0, 1);
score_f = (mu1 - mu2).^2 ./ (v1 + v2 + eps);
[score_tri, ordre] = sort(score_f, 'descend');
sel = ordre(1:nsel);

nC = 64/B;                                   % nombre de cellules par ligne (image 64x128)
cellule = ceil(sel/nbins);
bin     = mod(sel-1, nbins) + 1;
fprintf('\n%d meilleures caracteristiques (score de Fisher) :\n', nsel);
for k = 1:nsel
    fprintf('  #%2d : var %4d | cellule (ligne %2d, col %d) | bin %d (%3d deg) | score %.3f\n', ...
        k, sel(k), ceil(cellule(k)/nC), mod(cellule(k)-1,nC)+1, bin(k), (bin(k)-1)*20+10, score_tri(k));
end
figure('Name','Scores de Fisher','NumberTitle','off');
plot(score_tri, 'b-'); hold on; xline(nsel, 'r--', sprintf('%d', nsel));
xlabel('Rang de la caracteristique'); ylabel('Score de Fisher');
title('Scores de Fisher tries (decroissants)');
sauverFig('p3_fisher');

Xtr30 = Xtr(:, sel);
Xte30 = Xte(:, sel);
svm30 = fitcsvm(Xtr30, ytr, 'KernelFunction', 'linear', 'Standardize', true);
yp30  = predict(svm30, Xte30);
evaluer('SVM lineaire (30 Fisher)', yte, yp30);

fprintf('\nPartie 3 terminee.\n');

%% ================= Fonctions locales =================
function X = extraire(dossier, h, B, nbins)
    fichiers = [dir(fullfile(dossier,'*.png')); dir(fullfile(dossier,'*.jpg')); ...
                dir(fullfile(dossier,'*.jpeg'))];
    N = numel(fichiers);
    if N == 0, error('Aucune image dans %s', dossier); end
    for k = 1:N
        I = imread(fullfile(dossier, fichiers(k).name));
        if size(I,3) == 3, I = rgb2gray(I); end
        I = imresize(I, [128 64]);               % taille 64 (larg) x 128 (haut)
        v = hogfeatures(I, h, B, nbins);
        if k == 1, X = zeros(N, numel(v)); end
        X(k,:) = v;
        if mod(k,100)==0, fprintf('  %s : %d / %d\n', dossier, k, N); end
    end
end

function evaluer(nom, ytrue, ypred)
    TP = sum(ypred ==  1 & ytrue ==  1);
    TN = sum(ypred == -1 & ytrue == -1);
    FP = sum(ypred ==  1 & ytrue == -1);
    FN = sum(ypred == -1 & ytrue ==  1);
    fprintf('\n--- %s ---\n', nom);
    fprintf('Matrice de confusion : TP=%d  FN=%d  FP=%d  TN=%d\n', TP, FN, FP, TN);
    fprintf('Faux positifs : %d (%.2f %% des negatifs)\n', FP, 100*FP/(FP+TN+eps));
    fprintf('Faux negatifs : %d (%.2f %% des positifs)\n', FN, 100*FN/(FN+TP+eps));
    fprintf('Taux de bonne classification : %.2f %%\n', 100*(TP+TN)/numel(ytrue));
end
