# PS5-OS pour NumWorks

PS5-OS remplace l'écran d'accueil de la NumWorks (**n0110**, **n0115** ou **n0120**) par un
menu façon **PlayStation 5** : écran de démarrage, choix du profil, ruban d'icônes avec anneau
lumineux, bouton *Play*, centre de contrôle, deux hubs de widgets (batterie, trophées, dés 3D,
pièce 3D, chronomètre…) et une manette DualSense en fond d'écran.

Projet personnel, sans lien avec Sony ni NumWorks. Il s'installe dans le **slot B** : le
système officiel (slot A) n'est jamais modifié. Un Reset au dos de la calculatrice ramène sur
le système officiel ; il suffit de relancer l'installeur pour retrouver PS5-OS.

![aperçu](docs/apercu-ps5-os.png)

*Aperçus simulés sur PC avec les vraies icônes de la calculatrice : ce ne sont pas des photos.*

## Démonstrations (simulation)

| | |
|---|---|
| Démarrage et choix du profil | ![démarrage](docs/demo-demarrage.gif) |
| Navigation : ruban, Play, widgets | ![navigation](docs/demo-navigation.gif) |
| Dés 3D (d6, d8, d20, d10) | ![dés](docs/demo-des.gif) |
| Pièce 3D (or, argent, cuivre) | ![pièce](docs/demo-piece.gif) |
| Centre de contrôle | ![centre de contrôle](docs/demo-centre-controle.gif) |

Tout en une vidéo : [`docs/demo-ps5-os.mp4`](docs/demo-ps5-os.mp4). Ces animations sont calculées
sur PC à 6-10 images par seconde ; sur la calculatrice la fluidité dépend du rafraîchissement
(voir « Fluidité »).

## Installer

1. Crée un dépôt GitHub **privé** avec le contenu de ce dossier (*Use this template* > *Private*
   si ce dépôt est un modèle). Dans un dépôt public le workflow refuse de tourner.
2. Mets tes jeux `.nwa` dans `games/` (facultatif, voir `games/LISEZMOI.md`).
3. Onglet **Actions** > *Build PS5-OS* > *Run workflow* : choisis le modèle (**n0110**, **n0115**
   ou **n0120** ; la n0115 se compile comme une n0110) et le rafraîchissement (`refresh_ms`).
4. Télécharge l'installateur (*PS5-OS-Windows* ou *PS5-OS-Mac*), branche la calculatrice,
   appuie sur **Reset** au dos, choisis tes réglages dans la page et clique sur *Installer*.

L'installation ne marche pas ? Essaie de retirer un jeu : la place est limitée.

## Utilisation (flèches uniquement)

| Touche | Action |
|---|---|
| Flèches | Se déplacer (barre du haut, ruban, bas de l'écran) |
| OK / EXE | Valider |
| Back | Revient au ruban, puis à la première icône |
| Toolbox | Action secondaire (fond d'écran, remise à zéro d'un widget…) |
| Shift | Ouvre / ferme le centre de contrôle |

La touche **Home** est gérée par le système de la calculatrice (retour à l'accueil) : elle ne
sert pas dans PS5-OS.

- **Barre du haut** : onglets *Games* (applis) et *Media* (outils), bouton du centre de contrôle,
  loupe (lance la Calculatrice), engrenage (Réglages), avatar (retour au choix du profil),
  batterie avec pourcentage.
- **Ruban** : la sélection est tout à gauche (*Welcome Hub*), les applis défilent à sa droite.
  Chaque appli a son icône dessinée en couleur, nette à toutes les tailles.
- **Sur une appli** : titre, bouton **Play** (lance l'appli) et bouton **...** (fond d'écran
  suivant : Astro, Midnight, Sunset, Aurora).

## Fonctionnalités

**Démarrage** : l'écran passe au noir, une lueur bleue grandit, le logo PlayStation et les
lettres « PS5 » s'allument, des symboles ○△✕□ flottent, puis « Press OK to start ». OK mène au
choix du profil : 4 profils avec leur image (Player 1, 2, 3, Guest), chacun avec son fond
d'écran de départ. Plus bas : la case **Startup animation** (rejouer l'animation à chaque
rallumage avec la touche on/off) et **Replay intro**.

**Centre de contrôle** (Shift, ou le bouton à gauche de la loupe : monte avec Haut puis OK) :
deux cartes (batterie ; session avec apps lancées, trophées, tick et temps de dessin) et un dock de
6 boutons (accueil, Calculatrice, Réglages, fond d'écran suivant, changer de profil, rejouer
l'animation). Back ou Shift le referme.

**Welcome Hub** (première icône) : *Battery* (anneau, OK = pourcentage / tension), *Trophies* (8
trophées à débloquer en utilisant le menu ; Gauche/Droite parcourt la liste et chacun dit ce qu'il
faut faire ; Toolbox = remise à zéro), *Recently played* (Bas pour y entrer, Gauche/Droite pour
choisir l'appli, OK la relance, Haut pour sortir), *Wallpaper* (Gauche/Droite choisit, OK applique).

**Media Hub** (onglet *Media*) : *Stopwatch* (OK départ / arrêt, Toolbox remise à zéro), *Timer*
(OK départ / pause, Toolbox change la durée : 1, 5, 10, 25 min), *Dice* (Gauche/Droite choisit le dé
d4, d6, d8, d10, d12 ou d20, Toolbox change la couleur, OK lance : le dé saute puis affiche le
résultat), *Coin flip* (OK lance : la pièce monte et tourne, Toolbox change le métal).

## Jeux cachés

Les jeux `.nwa` n'apparaissent **pas** dans le menu. Tape ce code sur l'écran d'accueil :

**↑ ↑ ↓ ↓ ← → ← →**

Le message « Game Base unlocked » s'affiche et les jeux rejoignent le ruban. Pour les recacher
vite : **Back 3 fois de suite** en moins de 1,5 s (ou retape le code). Ils disparaissent aussi de
*Recently played*. Au redémarrage à froid de la calculatrice, ils sont de nouveau cachés.

## Réglages de l'installeur

Deux cases de l'installeur sont écrites dans la calculatrice et restent après un redémarrage :

- **Cacher mes jeux** derrière le code ↑ ↑ ↓ ↓ ← → ← → (décoché : jeux visibles tout de suite).
- **Animation de démarrage PS5** (décoché : la calculatrice va directement au choix du profil).

La calculatrice ne peut pas écrire en mémoire permanente : ces réglages sont ceux du démarrage à
froid (Reset, batterie). Pour les changer pour de bon, réinstalle avec l'installeur. La case
**Startup animation** du choix du profil ne vaut que tant que la calculatrice garde son courant : à
chaque rallumage avec la touche on/off, l'animation se rejoue, puis « Press OK to start » te ramène
là où tu étais.

## Fluidité

Epsilon réveille le menu une fois par « tick » (`Timer::TickDuration`), **300 ms** d'origine, d'où
des animations par paliers. À la compilation, le champ **refresh_ms** (50, 100, 150 ou 300 ; 100 par
défaut) règle ce tick. Le script modifie la définition de `TickDuration` dans les sources d'Epsilon ;
les autres minuteries d'Epsilon sont écrites en millisecondes divisées par ce tick, elles gardent
donc leur durée réelle. Si la définition n'est pas trouvée, rien n'est changé et le journal le dit
(« ATTENTION »).

Limites : un tick de 1 ms est impossible (l'écran, l'USB, le processeur et le temps de dessin d'une
image, plusieurs dizaines de ms, ne suivent pas). Un tick plus court que le temps de dessin ne rend
rien de plus fluide et consomme de la batterie. Le centre de contrôle affiche « Tick N/draw M » :
choisis un `refresh_ms` proche de M. Toutes les animations (dés, pièce, anneau lumineux,
notifications) utilisent l'heure réelle : leur durée ne dépend pas du tick.

## Place pour les jeux (exacte)

PS5-OS prend plus de place que le système d'origine, il en reste donc moins pour les jeux :

- À la fin de la compilation, le journal (et le résumé de l'onglet *Actions*) affiche **« Place MAX
  pour les jeux : N octets = X Ko »** ; le détail est dans `installer/firmware/games-capacity.json`.
- Chaque jeu occupe un multiple de 64 Ko, et 64 Ko restent réservés à la fin de la liste.
- L'installeur affiche la place utilisée et restante, et **refuse** d'ajouter un jeu (ou de lancer
  l'installation) quand ça ne rentre plus. La taille est exacte quand les jeux ont été préparés par
  la compilation GitHub ou avec la chaîne ARM installée ; sinon c'est une estimation prudente.
- La compilation échoue avec un message clair si les `.nwa` de `games/` ne rentrent pas.

**Un jeu fait redémarrer la calculatrice ?** Réinstalle PS5-OS sans ce jeu.

## Fichiers du projet

- `patches/ps5-os-epsilon.patch` : le menu (`epsilon/apps/home/win/shell.cpp`). Le dossier garde
  le nom `win/` pour réutiliser le moteur de dessin d'origine.
- `scripts/build-ps5-os.sh` : compile le firmware à partir des sources officielles d'Epsilon.
- `installer/` : l'installeur (page web animée + serveur local).
- `docs/` : aperçus, démonstrations et instructions d'installation Mac / Windows.

## Limites

- L'écran fait 320×240 : l'interface est une interprétation, pas une copie de la PS5.
- Pas d'horloge interne sur la NumWorks : la batterie remplace l'heure en haut à droite.
- Les aperçus sont simulés ; si la compilation ou l'installation échoue, donne le message d'erreur.

## Licence et droits

Le projet est publié sous **CC BY-NC-SA 4.0** (voir `LICENSE`). Il est basé sur le travail de
**derim00** (même licence) : l'attribution et le « ShareAlike » sont obligatoires, donc la licence
ne peut pas être changée et rien ne peut être vendu. Epsilon appartient à NumWorks et n'est pas
inclus : chacun le télécharge. **Ne sont pas couverts par la licence** : le logo PlayStation, les
lettres « PS5 » et les symboles (marques de Sony), l'image de la manette DualSense et les trois
images de profil (à leurs propriétaires). Garde ton dépôt privé ou retire ces images avant de
publier le dépôt ou le firmware compilé.
