# Niveaux — Registre des mécaniques (*Level Bruhh*)

> Objectif : garder une trace des **mécaniques de troll** déjà utilisées, afin de ne
> pas les réutiliser à l'identique. Chaque nouveau niveau doit apporter un troll
> **nouveau et distinct**. Source de référence : `the_ui_is_lying/index.html`.

## Conventions communes

- Monde logique fixe **960×540** (étiré plein écran). Sol = bande `y 480→540`.
  Joueur `30×30` (hitbox), rendu par le sprite *Ninja Frog* (idle / course / saut / chute).
- Physique (par tick fixe 60 FPS) : `GRAVITY 0.8`, `MAX_VX 5`, `JUMP_FORCE -14`,
  `MAX_FALL 16`, `MOVE_ACCEL 0.9`, `FRICTION 0.82`.
- Entités à drapeaux `{ solid, visible }`. Mort = respawn instantané + compteur de morts.
- **HUD : « Niveau X/Y » uniquement** (jamais le nom du niveau → éviter le spoil).
- Deux canaux de message (machine à écrire) : **narrateur troll** (bulle, haut-droite)
  et **texte de jeu au sol** (blanc, neutre).

## Registre des mécaniques (ne pas réutiliser à l'identique)

| Mécanique | Description courte | Niveau(x) |
|---|---|---|
| Cage de chargement | Prison visible qui se referme, fausse barre de chargement | N1 |
| Faux plantage à 98 % | Barre qui se fige pour pousser à l'impatience | N1 |
| Bouton-piège vs bouton-solution | « PASSER » tue / « ATTENDRE » libère | N1 |
| Révélation différée d'UI | Un bouton n'apparaît qu'après un délai (10 s) | N1 |
| Déverrouillage silencieux | La sortie devient traversable sans aucun feedback | N1 |
| Narrateur troll (événements) | Personnage qui commente : `wait`, `idle`, `death` | N1 |
| Texte de jeu au sol | Voix neutre blanche au niveau du sol | N1 |

> ⚠️ Pour les niveaux à venir, **choisir des mécaniques absentes de ce tableau**
> (ou des variations nettement différentes), puis les ajouter ici.

---

## Niveau 1 — La Cage de Chargement *(nom interne : « Le Faux Chargement », masqué)*

**Thème UI :** *l'impatience tue, la patience libère.* Le jeu imite une UI de
chargement qui « plante ».

### Déroulé / mécaniques
1. **Entrée dans la cage** — Une cage métallique **visible** est posée sur le sol.
   Dès que le centre du joueur dépasse `entry_x = 410`, la **porte gauche se referme**
   (screenshake + son grave) → **il est piégé** (plafond, porte gauche, porte droite
   solides). Il peut bouger/sauter mais ne peut pas sortir.
2. **Fausse barre de chargement** — Dès l'entrée, une barre verte monte (~5 s) puis
   **se fige à 98 %** (`CAGE_STUCK_AT`) → impression de **plantage**. Purement
   décorative.
3. **Deux boutons :**
   - **« PASSER »** — toujours visible. **Piège : mort instantanée.**
   - **« ATTENDRE »** — invisible par défaut, révélé **10 s** (`CAGE_REVEAL_MS`) après
     le gel à 98 %. Cliqué, il **déverrouille la sortie en silence** (les barreaux de
     droite restent dessinés mais deviennent **traversables**).
   - **Ne rien cliquer** ⇒ reste enfermé. Seule issue : patienter jusqu'à ATTENDRE.

### Interactions narratives
- **Clic ATTENDRE** ⇒ texte au sol : *« Il ne se passe rien. Qu'allez-vous faire ? »*
  puis narrateur `wait` (~1,5 s plus tard).
- **Inactif ~7 s après libération** ⇒ narrateur `idle`.
- **Mort (PASSER)** ⇒ narrateur `death`.

### Solution
Patienter pendant le faux chargement → attendre l'apparition de **ATTENDRE** →
cliquer → traverser les barreaux de droite → marcher jusqu'à l'objectif à droite.

### Repères techniques (implémentation Godot)
- `scripts/mechanics/loading_cage.gd` : état + géométrie de la cage.
- `scripts/core/levels.gd` (`_level_01_loading_cage`) : définition du niveau.
- Murs dynamiques (collision) : `ceiling` (toujours solide), `left_gate` (solide après
  entrée), `right_gate` = sortie (solide jusqu'au déverrouillage).
- Narrateur : `def.narrator = { wait, idle, death }` via `game.narrate_event(key)`.

---

## Niveaux 2 à 5 — À FAIRE

Non implémentés. À repenser avec des mécaniques distinctes de celles du N1 (voir le
registre ci-dessus), puis à documenter ici au fur et à mesure.
