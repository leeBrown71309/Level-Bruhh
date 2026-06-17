## Tiny procedural sound-effects synth (autoload singleton "Beeper").
##
## The reference game generates all audio with WebAudio oscillators and no assets.
## Here we bake short square/triangle/sine tones into [AudioStreamWAV] buffers on
## demand and play them through a small pool of players. Everything is guarded so a
## missing audio device never affects gameplay.
extends Node

const RATE := 22050
const POOL_SIZE := 8

var muted := false

var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	for _i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


## Play a single tone. [type] is "square", "triangle", or "sine".
func tone(freq: float, dur_ms: float, type: String = "square", vol: float = 0.07) -> void:
	if muted or _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _make_tone(freq, dur_ms, type, vol)
	p.play()


# --- Reference sound cues ---

func death() -> void:
	tone(160, 90, "square")
	_after(0.055, func() -> void: self.tone(90, 150, "square"))


func click() -> void:
	tone(440, 50, "square", 0.05)


func level_clear() -> void:
	tone(520, 70, "square")
	_after(0.075, func() -> void: self.tone(720, 120, "square"))


func gate_slam() -> void:
	tone(110, 130, "square")


func victory() -> void:
	var notes := [523.0, 659.0, 784.0, 1046.0]
	for i in notes.size():
		var f: float = notes[i]
		_after(i * 0.12, func() -> void: self.tone(f, 170, "triangle", 0.06))


# --- Internals ---

func _after(seconds: float, cb: Callable) -> void:
	if seconds <= 0.0:
		cb.call()
		return
	get_tree().create_timer(seconds).timeout.connect(cb)


func _make_tone(freq: float, dur_ms: float, type: String, vol: float) -> AudioStreamWAV:
	var n := int(RATE * dur_ms / 1000.0)
	n = maxi(n, 1)
	var dur_s := dur_ms / 1000.0
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var phase := fmod(freq * t, 1.0)
		var s := 0.0
		match type:
			"square":
				s = 1.0 if phase < 0.5 else -1.0
			"triangle":
				s = 4.0 * absf(phase - 0.5) - 1.0
			_:
				s = sin(TAU * freq * t)
		# Exponential decay envelope (matches WebAudio's ramp toward 0.0001).
		var env := pow(0.0001, t / dur_s)
		var sample := int(clampf(s * vol * env, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav
