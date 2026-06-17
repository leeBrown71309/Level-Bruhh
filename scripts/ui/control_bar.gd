## Floating top-right control bar: Mute, Reduce effects, Reset.
##
## These mirror the reference HTML overlay controls. Built in code (real Godot
## buttons) so the scene tree stays minimal. The container ignores mouse events so
## clicks in empty areas still reach the game; only the buttons themselves capture.
extends Control

var game # the Game controller (untyped: members resolved dynamically)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bar := HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_PASS # only the buttons capture clicks
	bar.add_theme_constant_override("separation", 12)
	bar.anchor_left = 1.0
	bar.anchor_right = 1.0
	bar.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bar.offset_top = 8.0
	bar.offset_right = -12.0
	add_child(bar)

	var mute := CheckButton.new()
	mute.text = "Muet"
	mute.toggled.connect(_on_mute_toggled)
	bar.add_child(mute)

	var reduce := CheckButton.new()
	reduce.text = "Réduire les effets"
	reduce.toggled.connect(_on_reduce_toggled)
	bar.add_child(reduce)

	var reset := Button.new()
	reset.text = "Reset"
	reset.pressed.connect(_on_reset_pressed)
	bar.add_child(reset)


func _on_mute_toggled(pressed: bool) -> void:
	game.muted = pressed
	Beeper.muted = pressed


func _on_reduce_toggled(pressed: bool) -> void:
	game.reduce_effects = pressed


func _on_reset_pressed() -> void:
	game.restart_game()
