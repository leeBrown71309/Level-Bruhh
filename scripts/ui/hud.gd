## On-screen UI overlay (CanvasLayer child), drawn above the world.
##
## Renders the HUD (deaths + "Niveau X/Y", never the level name — that would spoil
## the troll), the delayed hint, the death taunt, the neutral ground text, the troll
## narrator bubble, the win screen, and the full-screen death/clear flash. Pure view:
## it only reads state from [code]game[/code].
extends Control

var game # the Game controller (untyped: members resolved dynamically)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if game == null:
		return
	if game.is_won():
		_draw_won_screen()
	else:
		_draw_hud()
		_draw_hint()
		_draw_taunt()
		_draw_ground_message()
		_draw_narrator()
	_draw_flash() # always topmost


func _font() -> Font:
	return ThemeDB.fallback_font


func _draw_hud() -> void:
	var font := _font()
	DrawUtils.text_left(self, font, Vector2(16, 26), "Morts: %d" % game.deaths, 14, GameConst.COL_HUD)
	DrawUtils.text_left(self, font, Vector2(16, 44),
			"Niveau %d/%d" % [game.current_level + 1, game.defs.size()], 14, GameConst.COL_HUD)
	DrawUtils.text_right(self, font, Vector2(GameConst.VIEW_W - 14, GameConst.VIEW_H - 12),
			"←/→ ou Q/D · Espace/↑ = saut · souris = UI", 11, Color(0.29, 0.33, 0.51, 0.7))


func _draw_hint() -> void:
	var hint = game.level.get("hint", null)
	if hint == null or game.attempts < int(game.level.get("hint_threshold", 3)):
		return
	DrawUtils.text_center(self, _font(), Vector2(GameConst.VIEW_W / 2.0, GameConst.VIEW_H - 28),
			hint, 16, Color(0.235, 0.275, 0.471, 0.6))


func _draw_taunt() -> void:
	if game.taunt_timer <= 0.0:
		return
	var a := minf(1.0, game.taunt_timer / 700.0)
	var c := GameConst.COL_TAUNT
	DrawUtils.text_center(self, _font(), Vector2(GameConst.VIEW_W / 2.0, 92), game.taunt_text, 24,
			Color(c.r, c.g, c.b, a))


func _draw_ground_message() -> void:
	var g: Typer = game.ground
	if not g.is_active():
		return
	var a := g.alpha(150.0, 500.0)
	var shown := g.visible_text() + _cursor(g)
	var font := _font()
	var w := font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var pos := Vector2(GameConst.VIEW_W / 2.0 - w / 2.0, 514)
	# White text with a dark outline so it stays readable on the bright stage.
	font.draw_string_outline(get_canvas_item(), pos, shown, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 5,
			Color(0.04, 0.047, 0.11, 0.9 * a))
	font.draw_string(get_canvas_item(), pos, shown, HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
			Color(1, 1, 1, a))


func _draw_narrator() -> void:
	var nar: Typer = game.narrator
	if not nar.is_active():
		return
	var font := _font()
	var a := nar.alpha(180.0, 450.0)
	var t := GameConst.now_ms() / 1000.0

	var av_r := 26.0
	var av_x := 904.0 - av_r
	var av_y := 86.0 + sin(t * 2.0) * 3.0

	const MAX_W := 300.0
	const PAD_X := 12.0
	const PAD_Y := 9.0
	const LINE_H := 19.0

	# Bubble sized from the FULL text (stable); content is the typed-so-far prefix.
	var lines_full := DrawUtils.wrap_text(font, nar.full, MAX_W, 14)
	var tw := 0.0
	for ln in lines_full:
		tw = maxf(tw, font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
	var bw := maxf(130.0, minf(MAX_W, tw) + PAD_X * 2.0)
	var bh := lines_full.size() * LINE_H + PAD_Y * 2.0
	var bx := maxf(12.0, av_x - av_r - 14.0 - bw)
	var by := maxf(12.0, av_y - bh / 2.0)

	var bubble_col := Color(0.992, 0.992, 1.0, a)
	var bubble := Rect2(bx, by, bw, bh)
	DrawUtils.fill_round_rect(self, bubble, 10.0, bubble_col)
	DrawUtils.stroke_round_outline(self, bubble, 10.0, Color(0.47, 0.353, 0.784, 0.55 * a), 2.0)
	# Tail pointing at the avatar.
	var tail := PackedVector2Array([
		Vector2(bx + bw, by + bh / 2.0 - 8.0),
		Vector2(bx + bw + 16.0, by + bh / 2.0),
		Vector2(bx + bw, by + bh / 2.0 + 8.0),
	])
	draw_colored_polygon(tail, bubble_col)

	var shown := DrawUtils.wrap_text(font, nar.visible_text() + _cursor(nar), MAX_W, 14)
	var text_col := Color(0.133, 0.106, 0.2, a)
	for i in shown.size():
		DrawUtils.text_left(self, font, Vector2(bx + PAD_X, by + PAD_Y + LINE_H * (i + 1) - 5.0),
				shown[i], 14, text_col)

	DrawUtils.narrator_face(self, Vector2(av_x, av_y), av_r, a)


func _draw_won_screen() -> void:
	var font := _font()
	draw_rect(Rect2(0, 0, GameConst.VIEW_W, GameConst.VIEW_H), Color(0.039, 0.039, 0.086, 0.9))
	DrawUtils.text_center(self, font, Vector2(GameConst.VIEW_W / 2.0, 196), "BRAVO !", 36,
			GameConst.COL_GOAL)
	DrawUtils.text_center(self, font, Vector2(GameConst.VIEW_W / 2.0, 246),
			"Tu as survécu aux mensonges de l'UI.", 18, Color("eef0ff"))
	DrawUtils.text_center(self, font, Vector2(GameConst.VIEW_W / 2.0, 308),
			"Morts totales : %d" % game.deaths, 22, Color("eef0ff"))
	DrawUtils.glossy_button(self, font, GameConst.REPLAY_BTN, Color("43c46a"), Color("2c8f48"),
			Color("1f5e30"), "Rejouer", 18)
	DrawUtils.text_center(self, font,
			Vector2(GameConst.VIEW_W / 2.0, GameConst.REPLAY_BTN.position.y + GameConst.REPLAY_BTN.size.y + 26.0),
			"(ou touche ENTRÉE)", 13, Color("8890c0"))


func _draw_flash() -> void:
	if game.flash_timer <= 0.0 or game.reduce_effects:
		return
	var a: float = (game.flash_timer / game.flash_dur) * 0.5
	var c: Color = game.flash_color
	draw_rect(Rect2(0, 0, GameConst.VIEW_W, GameConst.VIEW_H), Color(c.r, c.g, c.b, a))


## Blinking type cursor while a channel is still revealing characters.
func _cursor(typer: Typer) -> String:
	if typer.is_typing() and int(GameConst.now_ms() / 300.0) % 2 == 0:
		return "▌"
	return ""
