## Stateless 2D drawing helpers that reproduce the reference game's stylized canvas
## look (rounded panels, beveled "3D" blocks, metal cage bars, glossy buttons, the
## narrator face). Every method draws onto an explicit [CanvasItem] so the helpers
## can be shared by every layer that needs them.
class_name DrawUtils


## Returns [c] with its alpha multiplied by [mult] (for fading without modulate).
static func with_alpha(c: Color, mult: float) -> Color:
	return Color(c.r, c.g, c.b, c.a * mult)


## Filled rounded rectangle (cross of rects + four corner circles).
static func fill_round_rect(ci: CanvasItem, r: Rect2, radius: float, col: Color) -> void:
	var rad := minf(radius, minf(r.size.x / 2.0, r.size.y / 2.0))
	if rad <= 0.5:
		ci.draw_rect(r, col)
		return
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	ci.draw_rect(Rect2(x + rad, y, w - 2.0 * rad, h), col)
	ci.draw_rect(Rect2(x, y + rad, rad, h - 2.0 * rad), col)
	ci.draw_rect(Rect2(x + w - rad, y + rad, rad, h - 2.0 * rad), col)
	ci.draw_circle(Vector2(x + rad, y + rad), rad, col)
	ci.draw_circle(Vector2(x + w - rad, y + rad), rad, col)
	ci.draw_circle(Vector2(x + rad, y + h - rad), rad, col)
	ci.draw_circle(Vector2(x + w - rad, y + h - rad), rad, col)


## Rectangle outline (sharp corners; good enough for the subtle reference strokes).
static func stroke_rect(ci: CanvasItem, r: Rect2, col: Color, width: float = 1.0) -> void:
	ci.draw_rect(r, col, false, width)


## Beveled "3D" block: flat base + light top/left edges + dark bottom/right edges.
static func block_3d(ci: CanvasItem, r: Rect2, base: Color) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	ci.draw_rect(r, base)
	ci.draw_rect(Rect2(x, y, w, 3), Color(1, 1, 1, 0.22))
	ci.draw_rect(Rect2(x, y, 3, h), Color(1, 1, 1, 0.10))
	ci.draw_rect(Rect2(x, y + h - 3, w, 3), Color(0, 0, 0, 0.30))
	ci.draw_rect(Rect2(x + w - 3, y, 3, h), Color(0, 0, 0, 0.16))


## Glossy rounded button: darker base, lighter top half, stroke, centered label.
static func glossy_button(ci: CanvasItem, font: Font, r: Rect2, top: Color, bottom: Color,
		stroke: Color, label: String, font_size: int) -> void:
	fill_round_rect(ci, r, 8.0, bottom)
	fill_round_rect(ci, Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)), 8.0, top)
	stroke_round_outline(ci, r, 8.0, stroke, 2.0)
	text_center(ci, font, Vector2(r.get_center().x, r.get_center().y + font_size * 0.35), label,
			font_size, Color.WHITE)


## Approximate rounded outline (straight edges, no corner arc — visually negligible).
static func stroke_round_outline(ci: CanvasItem, r: Rect2, _radius: float, col: Color,
		width: float) -> void:
	ci.draw_rect(r, col, false, width)


# --- Cage metalwork ---

static func metal_v(ci: CanvasItem, x: float, y: float, w: float, h: float) -> void:
	ci.draw_rect(Rect2(x, y, w, h), GameConst.COL_METAL)
	ci.draw_rect(Rect2(x, y, 2, h), Color(1, 1, 1, 0.28))
	ci.draw_rect(Rect2(x + w - 1.5, y, 1.5, h), Color(0, 0, 0, 0.25))


static func metal_h(ci: CanvasItem, x: float, y: float, w: float, h: float) -> void:
	ci.draw_rect(Rect2(x, y, w, h), GameConst.COL_METAL)
	ci.draw_rect(Rect2(x, y, w, 2), Color(1, 1, 1, 0.28))


## A row of [n] evenly spaced vertical bars inside the [x,y,w,h] region.
static func cage_bars(ci: CanvasItem, x: float, y: float, w: float, h: float, n: int) -> void:
	var bw := 5.0
	var gap := (w - n * bw) / float(n + 1)
	for i in n:
		metal_v(ci, x + gap + i * (bw + gap), y, bw, h)


# --- Goal star ---

static func draw_star(ci: CanvasItem, center: Vector2, radius: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var ang := PI / 5.0 * i - PI / 2.0
		var rad := radius if i % 2 == 0 else radius * 0.45
		pts.append(center + Vector2(cos(ang), sin(ang)) * rad)
	ci.draw_colored_polygon(pts, col)


# --- Narrator avatar (purple rounded square + eyes + smirk) ---

static func narrator_face(ci: CanvasItem, center: Vector2, r: float, a: float = 1.0) -> void:
	var cx := center.x
	var cy := center.y
	var white := Color(1, 1, 1, a)
	var dark := with_alpha(Color("1b1b2e"), a)
	fill_round_rect(ci, Rect2(cx - r, cy - r, 2 * r, 2 * r), r * 0.5,
			with_alpha(GameConst.COL_NARRATOR_A, a))
	# Eye whites.
	ci.draw_rect(Rect2(cx - r * 0.5, cy - r * 0.18, r * 0.4, r * 0.2), white)
	ci.draw_rect(Rect2(cx + r * 0.1, cy - r * 0.18, r * 0.4, r * 0.2), white)
	# Pupils.
	ci.draw_rect(Rect2(cx - r * 0.18, cy - r * 0.16, r * 0.14, r * 0.16), dark)
	ci.draw_rect(Rect2(cx + r * 0.34, cy - r * 0.16, r * 0.14, r * 0.16), dark)
	# Smirk.
	ci.draw_line(Vector2(cx - r * 0.32, cy + r * 0.38), Vector2(cx + r * 0.4, cy + r * 0.2),
			white, 2.2)


# --- Text helpers (the reference uses a monospace face; Godot's fallback font is fine) ---

static func text_left(ci: CanvasItem, font: Font, baseline: Vector2, s: String, size: int,
		col: Color) -> void:
	ci.draw_string(font, baseline, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func text_center(ci: CanvasItem, font: Font, baseline_center: Vector2, s: String, size: int,
		col: Color) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(font, Vector2(baseline_center.x - w / 2.0, baseline_center.y), s,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func text_right(ci: CanvasItem, font: Font, baseline_right: Vector2, s: String, size: int,
		col: Color) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(font, Vector2(baseline_right.x - w, baseline_right.y), s,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Word-wrap [text] to a maximum pixel width, returning the resulting lines.
static func wrap_text(font: Font, text: String, max_w: float, size: int) -> PackedStringArray:
	var words := text.split(" ")
	var lines := PackedStringArray()
	var cur := ""
	for word in words:
		var test := word if cur == "" else cur + " " + word
		if font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > max_w and cur != "":
			lines.append(cur)
			cur = word
		else:
			cur = test
	if cur != "":
		lines.append(cur)
	return lines
