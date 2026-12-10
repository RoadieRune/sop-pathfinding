extends Control

var grid: Grid

var _path_set := {}
var _step_of := {} # Vector2i - hvilket trin feltet blev udvidet i
var total_steps := 0

var shown := 0:
	set(value):
		shown = value
		queue_redraw()

var result: Result:
	set(value):
		result = value
		_path_set.clear()
		_step_of.clear()
		total_steps = 0
		if value != null:
			for p in value.path:
				_path_set[p] = true
			# Dictionary bevarer rækkefølgen så keys er i den orden felterne blev udvidet
			var i := 0
			for p in value.visited:
				_step_of[p] = i
				i += 1
			total_steps = i
		shown = total_steps
		queue_redraw()

var col_start := true
var col_path := true
var col_explored := true
var show_terrain := true
var rainbow_steps := false

var side_margin := 220.0
var bottom_margin := 60.0
var cell_size := 32.0
var offset := Vector2.ZERO

func _ready() -> void:
	resized.connect(queue_redraw)

func _update_layout() -> void:
	var avail := Vector2(size.x - 2.0 * side_margin, size.y - bottom_margin)
	cell_size = floor(min(avail.x / grid.width, avail.y / grid.height))
	offset = Vector2(side_margin, 0) + (avail - Vector2(grid.width, grid.height) * cell_size) / 2.0

func _draw() -> void:
	if grid == null:
		return
	_update_layout()
	var lines := cell_size >= 8.0
	for x in grid.width:
		for y in grid.height:
			var p := Vector2i(x, y)
			var rect := Rect2(offset + Vector2(p) * cell_size, Vector2(cell_size, cell_size))
			draw_rect(rect, _cell_color(p))
			if lines:
				draw_rect(rect, Color(0, 0, 0, 0.25), false)
	if col_start:
		_draw_marker(grid.start, "S")
		_draw_marker(grid.goal, "G")

func _draw_marker(p: Vector2i, symbol: String) -> void:
	var rect := Rect2(offset + Vector2(p) * cell_size, Vector2(cell_size, cell_size))

	var font := ThemeDB.fallback_font
	var font_size := maxi(8, int(cell_size * 0.55))
	var baseline := rect.position.y + (cell_size + font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
	var text_position := Vector2(rect.position.x, baseline)
	draw_string_outline(font, text_position, symbol, HORIZONTAL_ALIGNMENT_CENTER, cell_size, font_size, 2, Color.BLACK)
	draw_string(font, text_position, symbol, HORIZONTAL_ALIGNMENT_CENTER, cell_size, font_size, Color.WHITE)

func _terrain_color(w: int) -> Color:
	# vægt 2 = lys sandfarve, vægt 9 = mørk brun
	return Color.BURLYWOOD.lerp(Color(0.35, 0.2, 0.08), (w - 2) / 7.0)

func _cell_color(p: Vector2i) -> Color:
	if grid.walls.has(p):
		return Color.DIM_GRAY
	if col_start and p == grid.start:
		return Color.GREEN
	if col_start and p == grid.goal:
		return Color.RED

	var idx: int = _step_of.get(p, -1)
	if result != null and col_explored and rainbow_steps and idx >= 0:
		var hue := float(idx) / float(maxi(total_steps - 1, 1)) * (5.0 / 6.0)
		return Color.from_hsv(hue, 1.0, 1.0)

	var base := Color.WHITE
	var w := grid.get_weight(p)
	var terrain := show_terrain and w > 1
	if terrain:
		base = _terrain_color(w)

	if result != null:
		var at_end := shown >= total_steps
		if col_path and at_end and _path_set.has(p):
			return Color.GOLD
		if col_explored and idx >= 0 and idx < shown:
			if not at_end and idx == shown - 1:
				return Color.ORANGE # feltet der lige er udvidet
			if terrain:
				return base.lerp(Color.CORNFLOWER_BLUE, 0.6)
			return Color.CORNFLOWER_BLUE
	return base
