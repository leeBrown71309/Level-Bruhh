## Niveau 1 mechanic — "La Cage de Chargement".
##
## A visible metal cage sits on the ground. Crossing [member entry_x] slams the
## left gate shut (the player is trapped). A fake loading bar climbs then freezes
## at 98% (looks crashed). 10s after the freeze, an "ATTENDRE" button is revealed;
## clicking it silently unlocks the exit (the right gate becomes traversable while
## still drawn — "the UI is lying"). The "PASSER" button is always present and is
## an instant-death trap.
##
## This object holds only the runtime state + geometry; rendering lives in the
## world layers and reads these fields. The gate/ceiling collision rects are plain
## dictionaries shared by reference with the level's `solids` list, so toggling
## [code]solid[/code] here updates collision immediately.
class_name LoadingCage
extends RefCounted

# --- Geometry (logical world units) ---
var rect: Rect2
var entry_x: float
var fill_rate: float
var bar: Rect2
var btn_wait: Rect2
var btn_skip: Rect2

# --- Collision walls (same dict instances live in level.solids) ---
var ceiling: Dictionary
var left_gate: Dictionary
var right_gate: Dictionary

# --- Runtime state ---
var entered := false
var unlocked := false
var load_progress := 0.0
var stuck_timer := 0.0
var wait_visible := false
var idle_shown := false


func _init(def: Dictionary) -> void:
	rect = def.rect
	entry_x = def.entry_x
	fill_rate = def.fill_rate
	bar = def.bar
	btn_wait = def.btn_wait
	btn_skip = def.btn_skip

	var top := rect.position.y + 18.0
	var gate_h := GameConst.GROUND_Y - top
	ceiling = {
		"rect": Rect2(rect.position.x, rect.position.y, rect.size.x, 18.0),
		"solid": true, "visible": false,
	}
	left_gate = {
		"rect": Rect2(rect.position.x, top, 16.0, gate_h),
		"solid": false, "visible": false, # becomes solid on entry
	}
	right_gate = {
		"rect": Rect2(rect.position.x + rect.size.x - 16.0, top, 16.0, gate_h),
		"solid": true, "visible": false, # solid until ATTENDRE is pressed (the exit)
	}


## The collision walls to splice into the level's solids list.
func walls() -> Array:
	return [ceiling, left_gate, right_gate]


## Advance the cage simulation by [dt_ms] milliseconds, given the player's center.
## Returns true on the frame the player first enters (so the caller can shake/beep).
func update(dt_ms: float, player_center: Vector2) -> bool:
	var just_entered := false
	if not entered and player_center.x >= entry_x:
		entered = true
		left_gate.solid = true # slam shut behind the player
		just_entered = true
	if entered:
		load_progress = minf(GameConst.CAGE_STUCK_AT, load_progress + dt_ms * fill_rate)
		if load_progress >= GameConst.CAGE_STUCK_AT:
			stuck_timer += dt_ms
			if stuck_timer >= GameConst.CAGE_REVEAL_MS:
				wait_visible = true
	right_gate.solid = not unlocked
	return just_entered
