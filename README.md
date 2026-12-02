<div align="center">

# 🚶 Détection de piétons par HOG

**Histogrammes de gradients orientés (Dalal & Triggs) programmés en MATLAB, puis évalués par ACP et classification SVM.**

![MATLAB](https://img.shields.io/badge/MATLAB-R2020a+-E16737?logo=mathworks&logoColor=white)
![Image Processing](https://img.shields.io/badge/Traitement_d'images-HOG-2F5D8F)
![SVM](https://img.shields.io/badge/Classification-SVM-2E7D4F)
![LaTeX](https://img.shields.io/badge/Rapport-LaTeX-008080?logo=latex&logoColor=white)

| 🧩 Descripteur | 🎯 SVM noyau gaussien | 📈 SVM linéaire | ✂️ 30 caractéristiques |
|:---:|:---:|:---:|:---:|
| **1 152** valeurs HOG / image | **98,1 %** de bonne classification | **94,2 %** · AUC **0,991** | **87,7 %** |

<img src="figures/p2_hog_person.png" alt="HOG d'une image de piéton" height="300">
&nbsp;&nbsp;
<img src="figures/p3_hog_moyen.png" alt="HOG moyen piétons / fond" height="300">

[📄 Lire le compte rendu complet (PDF)](report/rapport.pdf)

</div>

---

## 📑 Sommaire

- [Présentation](#-présentation)
- [Partie 1 — Gradients](#-partie-1--gradients)
- [Partie 2 — Descripteurs HOG](#-partie-2--descripteurs-hog)
- [Partie 3 — Évaluation](#-partie-3--évaluation)
- [Ce qu'il faut retenir](#-ce-quil-faut-retenir)
- [Lancer le projet](#-lancer-le-projet)
- [Structure du dépôt](#-structure-du-dépôt)
- [Auteure](#-auteure)

---

## 🔎 Présentation

TP de **traitement d'images** réalisé en 3ᵉ année du cycle ingénieur à l'[ENSEM](https://ensem.univ-lorraine.fr/) Nancy
(Ingénierie des Systèmes Numériques, parcours Systèmes Autonomes).

L'objectif est de reproduire la chaîne de description proposée par **Dalal et Triggs (CVPR 2005)** pour la
détection de piétons, puis de vérifier que ces descripteurs permettent de distinguer des images de piétons
et des images de fond. La fonction de calcul des HOG, `hogfeatures.m`, est **entièrement programmée**,
sans utiliser la fonction toute faite de MATLAB.

```mermaid
flowchart LR
    A["🖼️ Imagette<br/>64×128"] --> B["Gradients<br/>Ix, Iy"]
    B --> C["Norme et<br/>orientation mod π"]
    C --> D["Histogrammes<br/>cellules 8×8, 9 bins"]
    D --> E["Vecteur<br/>1 152 valeurs"]
    E --> F["🧠 SVM<br/>piéton / fond"]
    style A fill:#EEF3F9,stroke:#14284B
    style B fill:#EEF3F9,stroke:#2F5D8F
    style C fill:#EEF3F9,stroke:#3B6EA5
    style D fill:#FDF4E1,stroke:#E0A526
    style E fill:#F1ECF6,stroke:#6C4E8F
    style F fill:#E9F5EE,stroke:#2E7D4F
```

---

## 📐 Partie 1 — Gradients

Le gradient est calculé avec le filtre à différences centrées `h = [1 0 -1]` et `conv2` :

$$I_x = I * h,\qquad I_y = I * h^\top,\qquad G = \sqrt{I_x^2 + I_y^2},\qquad \theta = \mathrm{atan2}(I_y, I_x) \bmod \pi$$

<p align="center">
  <img src="figures/p1_carre1_gradients.png" alt="Gradients de l'image carre1" width="90%">
</p>

- `Ix` ne voit que les **bords verticaux**, `Iy` que les **bords horizontaux**.
- L'orientation est prise **modulo π** : seule la direction du contour compte, pas le sens du contraste.
- Sans précaution, `conv2` complète l'image par des zéros et crée un **faux contour sur le bord**.
  La **réplication des bords** (adaptée à la taille du filtre) le supprime : sur `person.png`, l'écart
  atteint 147 niveaux de gris au bord et vaut **exactement 0 à l'intérieur**.

<p align="center">
  <img src="figures/p1_person_gradients.png" alt="Gradients de l'image person, avec et sans réplication" width="90%">
</p>

---

## 🧩 Partie 2 — Descripteurs HOG

| Étape | Choix |
|---|---|
| Cellules | 8 × 8 pixels, sans recouvrement |
| Orientations | 9 bins de 20° sur [0°, 180°[ |
| Vote | pondéré par la norme du gradient |
| Normalisation | norme L2 de chaque histogramme |
| Taille | `9 × (H/8) × (W/8)` → **1 152** pour 64 × 128 |

<p align="center">
  <img src="figures/p2_hog_gantrycrane.png" alt="HOG de l'image gantrycrane" width="85%">
</p>

Les segments sont tracés **perpendiculairement au gradient**, donc dans la direction du contour : les
poutres de la grue sont parfaitement retrouvées. Le script compare aussi le résultat à `extractHOGFeatures`
réglée sur les mêmes paramètres.

---

## 🧪 Partie 3 — Évaluation

**Base :** 800 imagettes de piétons et 800 imagettes de fond (64 × 128), soit une matrice
**1 600 × 1 152**. Séparation **70 % apprentissage / 30 % test**, stratifiée.

### Analyse en composantes principales

Les 3 premières composantes n'expliquent que **14,1 %** de la variance (6,77 + 3,83 + 3,52 %) :
les deux nuages se recouvrent largement en 3D.

<p align="center">
  <img src="figures/p3_variance_acp.png" alt="ACP des HOG" width="85%">
</p>

### Classification (480 images de test)

| Classifieur | Faux positifs | Faux négatifs | Bonne classification |
|---|:---:|:---:|:---:|
| SVM linéaire (1 152 HOG) | 10 (4,2 %) | 18 (7,5 %) | 94,2 % |
| **SVM noyau gaussien (1 152 HOG)** | **4 (1,7 %)** | **5 (2,1 %)** | **98,1 %** ✅ |
| Analyse discriminante linéaire | 84 (35,0 %) | 91 (37,9 %) | 63,5 % |
| SVM linéaire (30 composantes Fisher) | 27 (11,3 %) | 32 (13,3 %) | 87,7 % |

<p align="center">
  <img src="figures/p3_courbe_DET.png" alt="Courbe DET du SVM linéaire" width="48%">
  <img src="figures/p3_acp3d.png" alt="ACP 3D" width="40%">
</p>

### Sélection par score de Fisher

$$F(j) = \frac{\left(\mu_+(j) - \mu_-(j)\right)^2}{\sigma_+^2(j) + \sigma_-^2(j)}$$

Calculé sur l'apprentissage uniquement. Les 30 meilleures composantes sont **toutes sur la silhouette**
(tête, épaules, flancs, taille) :

<p align="center">
  <img src="figures/p3_fisher.png" alt="Scores de Fisher et cellules retenues" width="90%">
</p>

> ℹ️ Les résultats de la partie 3 dépendent du tirage aléatoire 70/30 et peuvent varier légèrement d'une exécution à l'autre.

---

## 💡 Ce qu'il faut retenir

- **Les HOG décrivent bien les piétons** : le HOG moyen dessine une silhouette, celui du fond est uniforme.
- **La vue 3D de l'ACP est trompeuse** : la séparation se fait dans l'espace complet, où un SVM linéaire dépasse déjà 94 %.
- **Le classifieur doit être adapté à la dimension** : avec 1 152 variables pour 1 120 images d'apprentissage, l'analyse discriminante surapprend, alors que le SVM généralise très bien.
- **L'information est localisée** : 30 composantes (2,6 % du vecteur) suffisent pour 87,7 %.

---

## 🚀 Lancer le projet

**Prérequis :** MATLAB R2020a ou plus récent avec les toolboxes
*Image Processing*, *Computer Vision* (`extractHOGFeatures`) et *Statistics and Machine Learning*
(`fitcsvm`, `fitcdiscr`, `cvpartition`, `perfcurve`).

```matlab
% depuis MATLAB, à la racine du dépôt
cd src
run_all            % lance les 3 parties dans l'ordre
```

Chaque partie peut aussi être lancée seule (`tp_partie1_gradients`, `tp_partie2_hog`,
`tp_partie3_classification`). Les figures sont enregistrées dans `figures/`.
Au premier lancement, la partie 3 extrait les HOG des 1 600 images et les met en cache dans
`data/hog_data.mat` (environ 1 à 2 minutes).

---

## 📁 Structure du dépôt

```text
detection-pietons-hog/
├── README.md
├── src/
│   ├── run_all.m                      # lance tout le TP
│   ├── tp_partie1_gradients.m         # partie 1 : gradients, réplication des bords
│   ├── tp_partie2_hog.m               # partie 2 : calcul et visualisation des HOG
│   ├── tp_partie3_classification.m    # partie 3 : ACP, SVM, ADL, DET, Fisher
│   ├── hogfeatures.m                  # ★ calcul du descripteur HOG
│   ├── visuHOG.m                      # visualisation des HOG
│   └── sauverFig.m                    # enregistrement des figures
├── data/
│   ├── Carre1.png, person.png, gantrycrane.png
│   ├── pos/                           # 800 imagettes de piétons (64×128)
│   └── neg/                           # 800 imagettes de fond (64×128)
├── figures/                           # figures générées
└── report/
    ├── rapport.pdf                    # compte rendu complet
    └── latex/                         # sources LaTeX (xelatex rapport.tex)
```

---

## 📚 Référence

N. Dalal et B. Triggs, *Histograms of Oriented Gradients for Human Detection*, IEEE CVPR, 2005.

---

## 👩‍💻 Auteure

**Ibtissam EDDADSI**
Élève ingénieure à l'ENSEM Nancy — Ingénierie des Systèmes Numériques, parcours Systèmes Autonomes

[![Portfolio](https://img.shields.io/badge/Portfolio-ibtissam--eddadsi.surge.sh-2F5D8F)](https://ibtissam-eddadsi.surge.sh/)
[![GitHub](https://img.shields.io/badge/GitHub-Ibtissam567-181717?logo=github)](https://github.com/Ibtissam567)
