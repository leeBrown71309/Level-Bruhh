## The player avatar — "Ninja Frog".
##
## Physics state (position / velocity / grounded) is owned here but integrated by
## [code]game.gd[/code] so the whole simulation stays in one place and matches the
## reference 1:1. This node is responsible for state storage plus drawing the
## animated sprite (idle / walk / jump / fall) with crisp nearest-neighbor scaling.
##
## The 30x30 hitbox is the source of truth; the 42x42 sprite is display-only.
class_name PlayerBody
extends Node2D

const SPRITE_DIR := "res://assets/player/ninja_frog/"

var game # the Game controller (untyped: members resolved dynamically)

# --- Physics state (logical world units, per-tick velocity) ---
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var on_ground := false
var facing := 1 # 1 = right, -1 = left
var size := Vector2(GameConst.PLAYER_SIZE, GameConst.PLAYER_SIZE)

# --- Sprite frames (loaded at runtime, bypassing the import pipeline) ---
var _idle: Array[Texture2D] = []
var _walk: Array[Texture2D] = []
var _jump: Texture2D
var _fall: Texture2D


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in range(1, 12):
		_idle.append(_load_frame("idle_%03d.png" % i))
	for i in range(1, 11):
		_walk.append(_load_frame("walk_%03d.png" % i))
	_jump = _load_frame("Jump (32x32).png")
	_fall = _load_frame("Fall (32x32).png")


func _process(_delta: float) -> void:
	# Redraw every frame so the animation advances even when physics is paused.
	queue_redraw()


## Reset to a level spawn point.
func reset(spawn: Vector2) -> void:
	pos = spawn
	vel = Vector2.ZERO
	on_ground = false
	facing = 1
	position = pos


## Current hitbox in world space.
func rect() -> Rect2:
	return Rect2(pos, size)


func _draw() -> void:
	var reduce = game != null and game.reduce_effects

	# Soft ground shadow for depth.
	if on_ground and not reduce:
		draw_circle(Vector2(size.x / 2.0, size.y - 1.0), size.x / 2.0 + 2.0, Color(0.08, 0.094, 0.188, 0.22))

	# Facing follows movement, persists when idle.
	if vel.x > 0.3:
		facing = 1
	elif vel.x < -0.3:
		facing = -1

	var tex := _current_frame()
	if tex == null:
		# Fallback while frames are unavailable.
		DrawUtils.fill_round_rect(self, Rect2(Vector2.ZERO, size), 7.0, GameConst.COL_PLAYER_FALLBACK)
		return

	if facing == -1:
		# Mirror horizontally around the sprite box.
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
		draw_texture_rect(tex, Rect2(-(GameConst.SPR_DX + GameConst.SPR_W), GameConst.SPR_DY,
				GameConst.SPR_W, GameConst.SPR_H), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect(tex, Rect2(GameConst.SPR_DX, GameConst.SPR_DY,
				GameConst.SPR_W, GameConst.SPR_H), false)


## Selects the animation frame for the current motion state.
func _current_frame() -> Texture2D:
	var now := GameConst.now_ms()
	if not on_ground:
		return _jump if vel.y < 0.0 else _fall
	if absf(vel.x) > 0.3:
		return _pick(_walk, GameConst.WALK_FPS, now)
	return _pick(_idle, GameConst.IDLE_FPS, now)


func _pick(frames: Array[Texture2D], fps: float, now_ms: float) -> Texture2D:
	if frames.is_empty():
		return null
	var idx := int(now_ms / (1000.0 / fps)) % frames.size()
	return frames[idx]


## Loads an imported sprite frame as a resource (works in the editor and in
## exported builds). Returns null if the resource is missing.
func _load_frame(file_name: String) -> Texture2D:
	var tex := load(SPRITE_DIR + file_name) as Texture2D
	if tex == null:
		push_warning("Player sprite introuvable : " + file_name)
	return tex
