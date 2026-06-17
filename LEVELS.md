# Niveaux — Historique des mécaniques (*the_ui_is_lying*)

> But de ce document : garder une trace des **mécaniques de troll** déjà utilisées dans chaque niveau,
> afin de **ne pas les réutiliser / copier-coller** dans les niveaux suivants. Chaque niveau doit apporter
> un troll **nouveau et distinct**. Le code de référence est [index.html](index.html), la spec est
> [prompt.txt](prompt.txt).

## Conventions communes (rappel)

- Monde logique fixe **960×540** (mis à l'échelle plein écran). Sol = bande `y 480→540`. Joueur `30×30` (hitbox),
  rendu par le sprite animé *Ninja Frog* (idle / course / saut / chute).
- Physique : `GRAVITY 0.8`, `MAX_VX 5`, `JUMP_FORCE -14`, `MAX_FALL 16`, pas de temps fixe 60 FPS.
  Portée de saut ≈ 170 px horizontal / ≈ 116 px vertical → tout trou ≤ 120 px.
- Entités à drapeaux `{ solid, lethal, visible }`. Mort = respawn instantané + compteur de morts.
- **HUD : « Niveau X/Y » uniquement** (jamais le nom du niveau → éviter le spoil).
- Deux canaux de message (typing) : **narrateur troll** (bulle, haut-droite) et **texte de jeu au sol** (blanc).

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

> ⚠️ Pour les niveaux à venir, **choisir des mécaniques absentes de ce tableau** (ou des variations
> nettement différentes), puis les ajouter ici.

---

## Niveau 1 — La Cage de Chargement *(nom interne : « Le Faux Chargement », masqué en jeu)*

**Thème UI :** *l'impatience tue, la patience libère.* Le jeu imite une UI de chargement qui « plante ».

### Déroulé / mécaniques
1. **Entrée dans la cage** — Une cage métallique **visible** est posée sur le sol (centre de l'écran).
   Le joueur y entre par la gauche ; dès que son centre dépasse `entryX = 410`, la **porte gauche se referme**
   derrière lui (petit screenshake + « clang ») → **il est piégé** (murs solides : plafond, porte gauche, porte
   droite). Il n'est **pas gelé** : il peut bouger/sauter, mais ne peut pas sortir.
2. **Fausse barre de chargement** — Dès l'entrée, une barre verte monte (~5 s) puis **se fige à 98 %**
   (`CAGE_STUCK_AT`) → impression de **plantage**. Purement décorative : elle n'ouvre jamais la sortie et
   **n'accélère pas** quand on clique.
3. **Deux boutons :**
   - **« PASSER »** — toujours visible. **Piège : mort instantanée.** (réflexe de l'impatient qui veut « passer »
     le chargement bloqué.)
   - **« ATTENDRE »** — **invisible par défaut**. Il n'apparaît que **10 s** (`CAGE_REVEAL_MS`) **après** que la
     barre s'est figée à 98 %. Une fois cliqué, il **déverrouille la sortie en silence** (aucun feedback ; les
     barreaux de sortie restent dessinés mais deviennent **traversables** — « l'UI ment »).
   - **Ne rien cliquer** ⇒ le joueur reste enfermé. Seule issue : patienter jusqu'à ATTENDRE.

### Interactions narratives (vivant, pas intrusif)
- **Clic ATTENDRE** ⇒ (a) **texte de jeu au sol** : *« Il ne se passe rien. Qu'allez-vous faire ? »*
  ET (b) **narrateur** `wait` (~1,5 s plus tard) : *« Sérieux ? Tu cliques ATTENDRE… et tu attends vraiment ? »*
- **Inactif ~7 s après s'être libéré** ⇒ narrateur `idle` : *« Toujours planté là ? Le sol ne bougera pas… »*
- **Mort (PASSER)** ⇒ narrateur `death` : *« PASSER. Audacieux. Stupide, mais audacieux. »*

### Solution
Patienter pendant le faux chargement → attendre l'apparition de **ATTENDRE** → cliquer dessus → traverser les
barreaux de sortie (devenus non solides) → marcher jusqu'à l'objectif à droite.

### Repères techniques
- `special.cage` : `{ x:340, y:250, w:260, entryX:410, fillRate:1/5000, bar, btnWait, btnSkip }`.
- Murs dynamiques (collision) : `ceiling` (toujours solide), `leftGate` (solide après entrée),
  `rightGate` = sortie (solide jusqu'au déverrouillage).
- État runtime : `cageEntered`, `cageUnlocked`, `loadProgress`, `stuckTimer`, `waitVisible`, `waitIdleShown`.
- Narrateur : `level.def.narrator = { wait, idle, death }` (via `narrateEvent(key)`).

### Idées NON retenues (réservées pour plus tard)
- Indice texte « ne fais pas confiance à l'écran » → **retiré**, réservé à un futur niveau (troll de l'illusion
  visuelle / faux éléments traversables).

---

## Niveaux 2 à 5 — À REFAIRE

Non documentés pour l'instant : ces niveaux seront **repensés** avec des mécaniques distinctes de celles du N1
(voir le registre ci-dessus). Documenter chaque niveau ici au fur et à mesure de sa refonte.
