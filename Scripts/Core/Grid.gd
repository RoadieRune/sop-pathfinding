class_name Grid
extends RefCounted

const COST_STRAIGHT := 10 # 1 * 10
const COST_DIAGONAL := 14 #sqrt(2) * 10

var width: int
var height: int
var walls: Dictionary = {} # Vector2i -> true
var weights: Dictionary = {} # Vector2i -> int (kun felter med vægt > 1)
var start: Vector2i
var goal: Vector2i

func _init(w: int = 25, h: int = 25) -> void:
	width = w
	height = h
	start = Vector2i(1, h / 2)
	goal = Vector2i(w - 2, h / 2)

func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < width and p.y < height

func is_walkable(p: Vector2i) -> bool:
	return in_bounds(p) and not walls.has(p)

func get_weight(p: Vector2i) -> int:
	var w: int = weights.get(p, 1)
	return w

# Pris for at gå fra a til b = grundpris x vægten på det felt, man går ind på
func step_cost(a: Vector2i, b: Vector2i) -> int:
	var base := COST_STRAIGHT
	if a.x != b.x and a.y != b.y:
		base = COST_DIAGONAL
	return base * get_weight(b)

func get_neighbors(p: Vector2i, diagonals: bool) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]: # køres altid lige meget om diagonals er true eller false
		var n: Vector2i = p + d
		if is_walkable(n):
			result.append(n)
	if diagonals: # køres kun hvis diagonals er true
		for d in [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var n: Vector2i = p + d
			# ingen "corner cutting". begge tilstødende felter skal være frie
			if is_walkable(n) and is_walkable(p + Vector2i(d.x, 0)) and is_walkable(p + Vector2i(0, d.y)):
				result.append(n)
	return result

# . frit | # væg | S start | G mål | 2-9 vægt (0 og 1 er normalt)
static func from_layout(text: String) -> Grid:
	var lines := text.strip_edges().split("\n")
	var g := Grid.new(lines[0].strip_edges().length(), lines.size())
	for y in lines.size():
		var line := lines[y].strip_edges()
		for x in line.length():
			var p := Vector2i(x, y)
			var ch := line[x]
			if ch == "#":
				g.walls[p] = true
			elif ch == "S":
				g.start = p
			elif ch == "G":
				g.goal = p
			elif ch.is_valid_int():
				var w := int(ch)
				if w > 1:
					g.weights[p] = w
	return g
