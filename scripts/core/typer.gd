## A typewriter-reveal text channel (mirrors the reference `makeTyper`).
##
## Supports an optional start delay and a lifetime, and reveals characters one at
## a time. The game uses two instances: the troll narrator (bubble, top-right) and
## the neutral ground text (white, near the floor).
class_name Typer
extends RefCounted

var full := "" ## The complete message currently being revealed.
var chars := 0 ## How many characters are visible so far.
var char_timer := 0.0
var type_ms := 30.0 ## Milliseconds per revealed character.
var life := 0.0 ## Remaining on-screen time, in ms.
var dur := 0.0 ## Total on-screen time, used for fade in/out.
var delay := 0.0 ## Remaining pre-roll delay before the queued message starts.
var _q_text := ""
var _q_dur := 0.0


## Queue or immediately start a message. A positive [delay_ms] defers the start.
func say(text: String, delay_ms: float, dur_ms: float, type_speed_ms: float = 30.0) -> void:
	type_ms = type_speed_ms
	if delay_ms <= 0.0:
		full = text
		chars = 0
		char_timer = 0.0
		life = dur_ms
		dur = dur_ms
		_q_text = ""
		delay = 0.0
	else:
		_q_text = text
		_q_dur = dur_ms
		delay = delay_ms


func step(dt_ms: float) -> void:
	if delay > 0.0:
		delay -= dt_ms
		if delay <= 0.0 and _q_text != "":
			full = _q_text
			chars = 0
			char_timer = 0.0
			life = _q_dur
			dur = _q_dur
			_q_text = ""
	if life > 0.0:
		if chars < full.length():
			char_timer += dt_ms
			while char_timer >= type_ms and chars < full.length():
				chars += 1
				char_timer -= type_ms
		life = maxf(0.0, life - dt_ms)


func clear() -> void:
	full = ""
	chars = 0
	life = 0.0
	delay = 0.0
	_q_text = ""


func is_active() -> bool:
	return life > 0.0 and full != ""


## Visible prefix revealed so far.
func visible_text() -> String:
	return full.substr(0, chars)


## True while characters are still being typed (used to blink a cursor).
func is_typing() -> bool:
	return chars < full.length()


## Fade factor [0..1]: quick fade-in, fade-out over the tail of its lifetime.
func alpha(fade_in_ms: float, fade_out_ms: float) -> float:
	var elapsed := dur - life
	return clampf(minf(elapsed / fade_in_ms, life / fade_out_ms), 0.0, 1.0)
