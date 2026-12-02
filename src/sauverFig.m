function sauverFig(nom)
% SAUVERFIG  Enregistre la figure courante dans le dossier figures/ du projet.
%   sauverFig('p1_carre1_gradients') -> figures/p1_carre1_gradients.png
% Auteure : Ibtissam EDDADSI — ENSEM Nancy, ISN 3A

dossier = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'figures');
if ~exist(dossier, 'dir'), mkdir(dossier); end
fichier = fullfile(dossier, [nom '.png']);
if exist('exportgraphics', 'file')          % MATLAB R2020a et plus
    exportgraphics(gcf, fichier, 'Resolution', 200);
else
    saveas(gcf, fichier);
end
end
