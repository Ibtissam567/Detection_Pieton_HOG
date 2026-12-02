# Données

| Fichier / dossier | Contenu | Utilisé par |
|---|---|---|
| `Carre1.png` | image de test synthétique (carré + segment oblique) | partie 1 |
| `person.png` | imagette de piéton 64 × 128 | parties 1 et 2 |
| `gantrycrane.png` | photo d'une grue (contours nets) | partie 2 |
| `pos/` | 800 imagettes de piétons, 64 × 128 | partie 3 |
| `neg/` | 800 imagettes de fond sans piéton, 64 × 128 | partie 3 |

Les imagettes `pos/` et `neg/` sont celles fournies avec le sujet du TP.

Au premier lancement, `tp_partie3_classification.m` crée ici le fichier `hog_data.mat`
(descripteurs HOG des 1 600 images). Il est ignoré par Git et se régénère automatiquement.
