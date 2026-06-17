# Level Bruhh — *The UI Is Lying* (portage Godot)

Portage Godot 4.6 du platformer troll **« The UI Is Lying »**. Ce dépôt implémente
**uniquement le Niveau 1 — « La Cage de Chargement »**, tout en conservant le
framework complet (narrateur troll, HUD, effets, contrôles) pour pouvoir ajouter
les niveaux suivants sans toucher au moteur.

> Le jeu de référence est un canvas 2D (`the_ui_is_lying/index.html`). La physique,
> les constantes et le ressenti du platforming sont reproduits **à l'identique**.

## Lancer le jeu

1. Ouvrir le dossier du projet dans **Godot 4.6** (renderer *GL Compatibility*).
2. Appuyer sur **F5** (la scène principale est `res://scenes/main.tscn`).

Les sprites PNG sont chargés à l'exécution via `Image.load()`, donc le jeu
fonctionne dès la première ouverture dans l'éditeur, sans étape d'import manuelle.

## Commandes

| Action | Touches |
| --- | --- |
| Se déplacer | `←` / `→`, `Q` / `D` (AZERTY) ou `A` / `D` (QWERTY) |
| Sauter | `Espace`, `↑`, `W` ou `Z` |
| Cliquer l'UI | Souris |
| Rejouer (écran de victoire) | `Entrée` / `Espace` ou clic |

La barre en haut à droite : **Muet**, **Réduire les effets**, **Reset**.

## Niveau 1 — La Cage de Chargement

Thème : *l'impatience tue, la patience libère.* En entrant dans la cage, la porte se
referme. Une fausse barre de chargement monte puis **se fige à 98 %**. Le bouton
**« PASSER »** (toujours visible) est un **piège mortel**. Le bouton **« ATTENDRE »**
n'apparaît que **10 s après** le gel ; cliqué, il **déverrouille la sortie en
silence** (les barreaux restent dessinés mais deviennent traversables — *l'UI ment*).
Un **narrateur troll** commente l'attente, l'inactivité et la mort. Voir
[`docs/LEVELS.md`](docs/LEVELS.md) pour le détail des mécaniques.

## Organisation du projet

```
level-bruhh/
├── project.godot              # config (scène principale, étirement 960×540, autoload)
├── icon.svg
├── README.md
├── docs/
│   └── LEVELS.md              # registre des mécaniques de troll (par niveau)
├── assets/
│   └── player/ninja_frog/     # sprites du joueur (idle / walk / jump / fall)
├── scenes/
│   └── main.tscn              # arbre de scène (Game ▸ World ▸ Player/Front ▸ UI)
└── scripts/
    ├── autoload/
    │   └── beeper.gd          # synth SFX procédural (autoload « Beeper »)
    ├── core/
    │   ├── game.gd            # contrôleur principal : état, physique, effets, entrées
    │   ├── game_const.gd      # constantes + palette + helpers (class_name GameConst)
    │   ├── levels.gd          # définitions de niveaux (seul le N1 est rempli)
    │   └── typer.gd           # canal de texte à machine à écrire (class_name Typer)
    ├── entities/
    │   └── player.gd          # joueur Ninja Frog (class_name PlayerBody)
    ├── mechanics/
    │   └── loading_cage.gd    # mécanique du N1 (class_name LoadingCage)
    ├── render/
    │   ├── draw_utils.gd      # helpers de dessin stylisé (class_name DrawUtils)
    │   ├── world_back.gd      # couche arrière : stage, plateformes, cage, objectif
    │   └── world_front.gd     # couche avant : particules, console de chargement
    └── ui/
        ├── hud.gd             # HUD, indice, taunt, texte au sol, narrateur, victoire
        └── control_bar.gd     # barre Muet / Réduire les effets / Reset
```

### Architecture de rendu

Le monde logique fait **960×540** ; Godot l'étire à la fenêtre via le mode
d'étirement `canvas_items` (`aspect = keep`, letterbox automatique). Le rendu est
organisé en trois couches pour respecter l'ordre de la référence (barreaux de cage
derrière le joueur, console devant) :

```
World (world_back)   → stage, plateformes, arrière de la cage, objectif
 ├── Player           → sprite animé (dessiné au-dessus de l'arrière)
 └── Front (world_front) → particules, console + boutons (au-dessus du joueur)
UI (CanvasLayer)      → HUD + barre de contrôle (jamais secouée par l'effet shake)
```

## Ajouter un niveau

1. Ajouter une définition dans `scripts/core/levels.gd` (voir `_level_01_loading_cage`).
2. Choisir une **mécanique de troll absente** du registre de `docs/LEVELS.md`, puis
   l'y documenter.
3. Le HUD (« Niveau X/Y ») et l'écran de victoire s'adaptent automatiquement au
   nombre de niveaux.
