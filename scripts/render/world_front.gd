## Front render layer (child of the "World" node, drawn above the player).
##
## Draws death particles and the front of the loading cage: the dark console panel,
## the fake progress bar (climbs then freezes at 98%), and the buttons — "PASSER"
## (always present, the trap) and "ATTENDRE" (revealed 10s after the freeze).
extends Node2D

var game # the Game controller (untyped: members resolved dynamically)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if game == null or game.level.is_empty():
		return

	_draw_particles()

	if game.cage != null:
		_draw_cage_front(game.cage)


func _draw_particles() -> void:
	for p in game.particles:
		var a: float = clampf(p["life"] / p["max_life"], 0.0, 1.0)
		var c := GameConst.COL_PARTICLE
		var pos: Vector2 = p["pos"]
		draw_rect(Rect2(pos.x - 3.0, pos.y - 3.0, 6.0, 6.0), Color(c.r, c.g, c.b, a))


func _draw_cage_front(cg: LoadingCage) -> void:
	var font := ThemeDB.fallback_font
	var cx := cg.rect.get_center().x

	# Dark console panel (keeps the light loading text readable on the bright stage).
	var panel := Rect2(358, 276, 220, 62)
	DrawUtils.fill_round_rect(self, panel, 8.0, Color(0.071, 0.086, 0.165, 0.93))
	DrawUtils.stroke_round_outline(self, panel, 8.0, Color(0.47, 0.59, 1.0, 0.5), 1.5)

	DrawUtils.text_center(self, font, Vector2(cx, 297), "CHARGEMENT…", 15, Color("e6ebff"))

	# Progress bar: track, clipped fill, outline, percentage.
	var bar := cg.bar
	DrawUtils.fill_round_rect(self, bar, 5.0, Color(0, 0, 0, 0.45))
	var fill_w := maxf(4.0, bar.size.x * cg.load_progress)
	DrawUtils.fill_round_rect(self, Rect2(bar.position, Vector2(fill_w, bar.size.y)), 5.0,
			Color("2bbd6a"))
	DrawUtils.stroke_round_outline(self, bar, 5.0, Color(1, 1, 1, 0.3), 1.5)
	DrawUtils.text_center(self, font, Vector2(cx, bar.position.y + bar.size.y - 5.0),
			"%d%%" % int(round(cg.load_progress * 100.0)), 13, Color.WHITE)

	# PASSER is always present (the trap); ATTENDRE only after the 98% freeze.
	DrawUtils.glossy_button(self, font, cg.btn_skip, Color("ff5a4d"), Color("c0291c"),
			Color("7b1d14"), "PASSER", 15)
	if cg.wait_visible:
		DrawUtils.glossy_button(self, font, cg.btn_wait, Color("3aa0ff"), Color("1c5fd0"),
				Color("13407e"), "ATTENDRE", 15)
