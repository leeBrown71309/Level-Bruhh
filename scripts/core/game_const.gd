## Shared, immutable game constants for the "The UI Is Lying" port.
##
## The logical world is a fixed 960x540 space (Godot scales it to the window via
## the project "canvas_items" stretch mode). All physics constants are expressed
## per fixed 60 FPS tick, exactly like the original reference implementation, so
## the platforming feel is preserved 1:1.
class_name GameConst


# --- Logical world ---
const VIEW_W := 960.0
const VIEW_H := 540.0
const GROUND_Y := 480.0 ## Top of the ground band (480 -> 540).

# --- Physics (per 60 FPS tick) ---
const GRAVITY := 0.8
const MOVE_ACCEL := 0.9
const MAX_VX := 5.0
const FRICTION := 0.82
const JUMP_FORCE := -14.0
const MAX_FALL := 16.0

# --- Player ---
const PLAYER_SIZE := 30.0
const GOAL_VALIDATE_DIST := 24.0
const JUMP_BUFFER_FRAMES := 6

# --- Sprite draw box, relative to the 30x30 hitbox (display only) ---
const SPR_W := 42.0
const SPR_H := 42.0
const SPR_DX := -6.0
const SPR_DY := -10.0
const IDLE_FPS := 12.0
const WALK_FPS := 18.0

# --- Messaging / effects ---
const TAUNT_MS := 2400.0 ## Troll taunt lingers, then fades.

# --- Niveau 1 : cage de chargement ---
const CAGE_STUCK_AT := 0.98 ## Loading bar freezes here (looks crashed).
const CAGE_REVEAL_MS := 10000.0 ## "ATTENDRE" appears this long after the freeze.
const CAGE_IDLE_NUDGE_MS := 7000.0 ## Narrator pokes if the freed player just stands there.

# --- Won screen replay button (logical coords) ---
const REPLAY_BTN := Rect2(VIEW_W / 2.0 - 90.0, 392.0, 180.0, 48.0)


# --- Palette (numeric so the values stay valid constant expressions) ---
const COL_STAGE_TOP := Color(0.984, 0.988, 1.0) # #fbfcff
const COL_STAGE_BOTTOM := Color(0.902, 0.922, 0.965) # #e6ebf6
const COL_FRAME := Color(0.47, 0.55, 0.82, 0.55)
const COL_PLATFORM := Color(0.2, 0.231, 0.4) # #333b66
const COL_GOAL := Color(0.957, 0.761, 0.051) # #f4c20d
const COL_PLAYER_FALLBACK := Color(0.227, 0.627, 1.0) # #3aa0ff
const COL_PARTICLE := Color(0.227, 0.627, 1.0) # #3aa0ff
const COL_HUD := Color(0.29, 0.329, 0.514) # #4a5483
const COL_TAUNT := Color(0.902, 0.224, 0.275) # #e63946
const COL_FLASH_DEATH := Color(0.902, 0.224, 0.275) # #e63946
const COL_FLASH_WIN := Color(0.486, 0.988, 0.0) # #7cfc00
const COL_METAL := Color(0.271, 0.302, 0.439) # #454d70
const COL_NARRATOR_A := Color(0.69, 0.42, 1.0) # #b06bff
const COL_NARRATOR_B := Color(0.353, 0.176, 0.69) # #5a2db0


## Axis-aligned overlap, strict (matches the reference `aabb`: touching edges do not count).
static func overlaps(a: Rect2, b: Rect2) -> bool:
	return a.intersects(b, false)


## Distance between the centers of two rects.
static func center_dist(a: Rect2, b: Rect2) -> float:
	return a.get_center().distance_to(b.get_center())


## Wall-clock milliseconds, used for purely visual timing (animation frames, pulses, cursor blink).
static func now_ms() -> float:
	return float(Time.get_ticks_msec())
