%% RUN_ALL  Lance les trois parties du TP dans l'ordre.
% Auteure : Ibtissam EDDADSI — ENSEM Nancy, ISN 3A
%
% Partie 1 : gradients (norme, orientation, réplication des bords)
% Partie 2 : calcul et visualisation des HOG
% Partie 3 : ACP + classification piétons / fond (SVM, analyse discriminante)
% Les figures sont enregistrées dans le dossier figures/.

% (chaque script commence par "clear", d'où le chemin recalculé à chaque ligne)
run(fullfile(fileparts(mfilename('fullpath')), 'tp_partie1_gradients.m'));
run(fullfile(fileparts(mfilename('fullpath')), 'tp_partie2_hog.m'));
run(fullfile(fileparts(mfilename('fullpath')), 'tp_partie3_classification.m'));
