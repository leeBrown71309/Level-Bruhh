## Back render layer (the "World" node).
##
## Draws everything behind the player: the bright stage, solid platforms, the back
## of the loading cage, and the pulsing goal. The player draws on top of this node;
## the "Front" child draws on top of the player. This three-layer ordering matches
## the reference render sequence (cage bars behind the player, console in front).
extends Node2D

var game # the Game controller (untyped: members resolved dynamically)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	_draw_stage()
	if game == null or game.level.is_empty():
		return

	# Real, visible platforms only (cage walls are visible:false and drawn below).
	for s in game.level["solids"]:
		if s["solid"] and s.get("visible", true):
			DrawUtils.block_3d(self, s["rect"], GameConst.COL_PLATFORM)

	if game.cage != null:
		_draw_cage_back(game.cage)

	_draw_goal(game.level["goal"])


## Bright minimalist stage: vertical gradient (approximated by two bands), floor
## depth band, glossy frame.
func _draw_stage() -> void:
	draw_rect(Rect2(0, 0, GameConst.VIEW_W, GameConst.VIEW_H / 2.0), GameConst.COL_STAGE_TOP)
	draw_rect(Rect2(0, GameConst.VIEW_H / 2.0, GameConst.VIEW_W, GameConst.VIEW_H / 2.0),
			GameConst.COL_STAGE_BOTTOM)
	draw_rect(Rect2(0, 430, GameConst.VIEW_W, 50), Color(0.157, 0.196, 0.353, 0.10))
	DrawUtils.stroke_rect(self, Rect2(2, 2, GameConst.VIEW_W - 4, GameConst.VIEW_H - 4),
			GameConst.COL_FRAME, 4.0)


## Back of the cage: faint inner fill, top beam, decorative ceiling bars, the right
## wall (always) and the left gate (only once it has slammed shut).
func _draw_cage_back(cg: LoadingCage) -> void:
	var inner_x := cg.rect.position.x + 16.0
	var inner_w := cg.rect.size.x - 32.0
	var top := cg.rect.position.y + 18.0
	var bot_y := GameConst.GROUND_Y

	draw_rect(Rect2(inner_x, top, inner_w, bot_y - top), Color(0.141, 0.165, 0.290, 0.06))
	DrawUtils.metal_h(self, cg.rect.position.x, cg.rect.position.y, cg.rect.size.x, 18.0)
	DrawUtils.cage_bars(self, inner_x, cg.rect.position.y + 18.0, inner_w, 12.0, 6)
	DrawUtils.cage_bars(self, cg.rect.position.x + cg.rect.size.x - 16.0, top, 16.0, bot_y - top, 2)
	if cg.entered:
		DrawUtils.cage_bars(self, cg.rect.position.x, top, 16.0, bot_y - top, 2)


## Pulsing gold goal with a soft glow.
func _draw_goal(g: Rect2) -> void:
	var reduce = game.reduce_effects
	var now := GameConst.now_ms()
	var pulse: float = 0.7 if reduce else 0.55 + 0.45 * (0.5 + 0.5 * sin(now / 260.0))
	var center := g.get_center()
	if not reduce:
		draw_circle(center, g.size.x, Color(GameConst.COL_GOAL.r, GameConst.COL_GOAL.g,
				GameConst.COL_GOAL.b, 0.18 * pulse))
	DrawUtils.fill_round_rect(self, g, 6.0, GameConst.COL_GOAL)
