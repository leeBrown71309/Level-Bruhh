## Main game controller — owns the whole simulation for "The UI Is Lying".
##
## Holds run state (deaths, current level, win state), integrates the player with
## a fixed 60 FPS manual AABB solver (identical feel to the reference), drives the
## Level 1 cage mechanic, the troll narrator / ground-text channels, and screen
## effects (death flash, shake, particles, taunt). The render layers and HUD read
## this node's state; they never mutate it.
extends Node2D

enum State { PLAYING, WON }

# --- Input (keycodes; A/Q and W/Z cover both QWERTY and AZERTY) ---
const LEFT_KEYS := [KEY_LEFT, KEY_A, KEY_Q]
const RIGHT_KEYS := [KEY_RIGHT, KEY_D]
const JUMP_KEYS := [KEY_SPACE, KEY_UP, KEY_W, KEY_Z]

# --- Run state ---
var defs: Array[Dictionary] = []
var current_level := 0
var deaths := 0
var attempts := 0
var state: State = State.PLAYING

# --- Active level / mechanics ---
var level: Dictionary = {}
var cage: LoadingCage = null

# --- Player control state ---
var input_locked := false
var prev_jump := false
var jump_buffer := 0
var idle_timer := 0.0

# --- Effects ---
var particles: Array[Dictionary] = []
var flash_timer := 0.0
var flash_dur := 1.0
var flash_color := GameConst.COL_FLASH_DEATH
var shake_timer := 0.0
var taunt_timer := 0.0
var taunt_text := ""

# --- Two typewriter message channels ---
var narrator := Typer.new()
var ground := Typer.new()

# --- Options ---
var muted := false
var reduce_effects := false

# The player is strongly typed so value-type sub-property writes (player.vel.x = ...,
# player.pos.x += ...) reliably write back. The render/UI layers are untyped because
# their scripts' members aren't visible through the base Node types.
@onready var player: PlayerBody = $World/Player
@onready var world = $World
@onready var front = $World/Front
@onready var hud = $UI/Hud
@onready var control_bar = $UI/ControlBar


func _ready() -> void:
	defs = Levels.defs()
	world.game = self
	player.game = self
	front.game = self
	hud.game = self
	control_bar.game = self
	Beeper.muted = muted
	restart_game()


func _process(_delta: float) -> void:
	# Screen shake offsets the whole world layer (the HUD stays steady).
	if shake_timer > 0.0 and not reduce_effects:
		world.position = Vector2(randf_range(-4.5, 4.5), randf_range(-4.5, 4.5))
	else:
		world.position = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if state != State.PLAYING:
		return
	var dt_ms := delta * 1000.0
	_step_messages(dt_ms)

	# Niveau 1 cage: entry slams the gate, the bar fills then freezes, ATTENDRE reveals.
	if cage != null:
		if cage.update(dt_ms, player.rect().get_center()):
			trigger_shake(120)
			Beeper.gate_slam()

	var left := _key(LEFT_KEYS)
	var right := _key(RIGHT_KEYS)
	var jump := _key(JUMP_KEYS)
	if not left and not right and not jump:
		idle_timer += dt_ms
	else:
		idle_timer = 0.0

	# Once freed, standing idle pokes the narrator again.
	if cage != null and cage.unlocked and not cage.idle_shown and idle_timer > GameConst.CAGE_IDLE_NUDGE_MS:
		narrate_event("idle")
		cage.idle_shown = true

	# Rising-edge jump with a short buffer (one press = one jump).
	var jump_edge := jump and not prev_jump
	prev_jump = jump
	if jump_edge:
		jump_buffer = GameConst.JUMP_BUFFER_FRAMES
	elif jump_buffer > 0:
		jump_buffer -= 1

	if not input_locked:
		var dir := (1 if right else 0) - (1 if left else 0)
		if dir != 0:
			player.vel.x = clampf(player.vel.x + dir * GameConst.MOVE_ACCEL,
					-GameConst.MAX_VX, GameConst.MAX_VX)
		else:
			player.vel.x *= GameConst.FRICTION
			if absf(player.vel.x) < 0.05:
				player.vel.x = 0.0
		if jump_buffer > 0 and player.on_ground:
			player.vel.y = GameConst.JUMP_FORCE
			player.on_ground = false
			jump_buffer = 0
	else:
		jump_buffer = 0
		player.vel.x *= GameConst.FRICTION
		if absf(player.vel.x) < 0.05:
			player.vel.x = 0.0

	player.vel.y = minf(player.vel.y + GameConst.GRAVITY, GameConst.MAX_FALL)

	player.on_ground = false
	player.pos.x += player.vel.x
	_resolve_axis("x")
	player.pos.y += player.vel.y
	_resolve_axis("y")
	player.pos.x = clampf(player.pos.x, 0.0, GameConst.VIEW_W - player.size.x)

	if player.pos.y > GameConst.VIEW_H + 80.0:
		_die()
		return

	var g: Rect2 = level["goal"]
	if GameConst.overlaps(player.rect(), g) \
			or GameConst.center_dist(player.rect(), g) < GameConst.GOAL_VALIDATE_DIST:
		_complete()
		return

	_step_effects(dt_ms)
	player.position = player.pos


## One-axis swept resolution against every solid (matches the reference resolveAxis).
func _resolve_axis(axis: String) -> void:
	for s in level["solids"]:
		if not s["solid"]:
			continue
		if not GameConst.overlaps(player.rect(), s["rect"]):
			continue
		var r: Rect2 = s["rect"]
		if axis == "x":
			if player.vel.x > 0.0:
				player.pos.x = r.position.x - player.size.x
			elif player.vel.x < 0.0:
				player.pos.x = r.position.x + r.size.x
			player.vel.x = 0.0
		else:
			if player.vel.y > 0.0:
				player.pos.y = r.position.y - player.size.y
				player.on_ground = true
			elif player.vel.y < 0.0:
				player.pos.y = r.position.y + r.size.y
			player.vel.y = 0.0


# --- Level lifecycle ---

func restart_game() -> void:
	deaths = 0
	state = State.PLAYING
	flash_timer = 0.0
	shake_timer = 0.0
	taunt_timer = 0.0
	particles.clear()
	clear_messages()
	enter_level(0)


func enter_level(index: int) -> void:
	current_level = clampi(index, 0, defs.size() - 1)
	attempts = 0
	_load_level()


func _load_level() -> void:
	var def: Dictionary = defs[current_level]
	level = {
		"def": def,
		"name": def["name"],
		"solids": [],
		"goal": def["goal"],
		"hint": def.get("hint", null),
		"hint_threshold": def.get("hint_threshold", 3),
		"taunt": def.get("taunt", "Raté !"),
	}
	for p in def["platforms"]:
		level["solids"].append(p)

	cage = null
	if def.has("cage"):
		cage = LoadingCage.new(def["cage"])
		for w in cage.walls():
			level["solids"].append(w)

	player.reset(def["spawn"])
	input_locked = false
	particles.clear()
	idle_timer = 0.0
	prev_jump = false
	jump_buffer = 0


func _die() -> void:
	deaths += 1
	attempts += 1
	_spawn_particles(player.rect().get_center())
	trigger_flash(GameConst.COL_FLASH_DEATH, 120.0)
	trigger_shake(180.0)
	Beeper.death()
	show_taunt(level["taunt"])
	_load_level()
	narrate_event("death")


func is_won() -> bool:
	return state == State.WON


func _complete() -> void:
	trigger_flash(GameConst.COL_FLASH_WIN, 90.0)
	Beeper.level_clear()
	if current_level >= defs.size() - 1:
		state = State.WON
		Beeper.victory()
	else:
		enter_level(current_level + 1)


# --- Effects ---

func trigger_flash(color: Color, ms: float) -> void:
	if reduce_effects:
		return
	flash_color = color
	flash_dur = ms
	flash_timer = ms


func trigger_shake(ms: float) -> void:
	if reduce_effects:
		return
	shake_timer = ms


func show_taunt(text: String) -> void:
	taunt_text = text
	taunt_timer = GameConst.TAUNT_MS


func _spawn_particles(center: Vector2) -> void:
	if reduce_effects:
		return
	for i in 18:
		var ang := (TAU * i) / 18.0 + randf() * 0.4
		var spd := 2.0 + randf() * 4.5
		particles.append({
			"pos": center,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 2.0),
			"life": 460.0,
			"max_life": 460.0,
		})


func _step_effects(dt_ms: float) -> void:
	if flash_timer > 0.0:
		flash_timer = maxf(0.0, flash_timer - dt_ms)
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - dt_ms)
	if taunt_timer > 0.0:
		taunt_timer = maxf(0.0, taunt_timer - dt_ms)
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		var v: Vector2 = p["vel"]
		p["pos"] = p["pos"] + v
		v.y += 0.3
		p["vel"] = v
		p["life"] = p["life"] - dt_ms
		if p["life"] <= 0.0:
			particles.remove_at(i)


# --- Message channels ---

func narrate(text: String, delay_ms: float, dur_ms: float = 4800.0) -> void:
	narrator.say(text, delay_ms, dur_ms, 28.0)


func narrate_event(key: String) -> void:
	var def: Dictionary = level.get("def", {})
	var nar: Dictionary = def.get("narrator", {})
	if nar.has(key):
		var c: Dictionary = nar[key]
		narrate(c["text"], c["delay"], c["dur"])


func say_ground(text: String, delay_ms: float, dur_ms: float = 5000.0) -> void:
	ground.say(text, delay_ms, dur_ms, 30.0)


func _step_messages(dt_ms: float) -> void:
	narrator.step(dt_ms)
	ground.step(dt_ms)


func clear_messages() -> void:
	narrator.clear()
	ground.clear()


# --- Input ---

func _key(list: Array) -> bool:
	for k in list:
		if Input.is_key_pressed(k):
			return true
	return false


func _unhandled_input(event) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_on_click(get_global_mouse_position())
			get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		if event.pressed and not event.echo:
			if state == State.WON and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE):
				restart_game()


func _on_click(p: Vector2) -> void:
	if state == State.WON:
		restart_game()
		return
	# Cage buttons are active only while trapped and not yet unlocked.
	if cage != null and cage.entered and not cage.unlocked:
		if cage.btn_skip.has_point(p):
			_die() # trap: instant death
			return
		if cage.wait_visible and cage.btn_wait.has_point(p):
			cage.unlocked = true # silent gameplay unlock (no "you're free" feedback)
			idle_timer = 0.0
			say_ground("Il ne se passe rien. Qu'allez-vous faire ?", 400.0, 5500.0)
			narrate_event("wait")
