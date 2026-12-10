class_name Heuristics
extends RefCounted

static func estimate(a: Vector2i, b: Vector2i, diagonals: bool) -> int:
	var dx := absi(a.x - b.x)
	var dy := absi(a.y - b.y)
	if diagonals:
		# Octile
		return Grid.COST_STRAIGHT * (dx + dy) + (Grid.COST_DIAGONAL - 2 * Grid.COST_STRAIGHT) * mini(dx, dy) # lige cost gange antal lige felt ryk. plusser med (giver negativ værdi) diagonal cost minus 2 gange straight cost (diagonal koster 6 mindre) og ganger med minimum antal af dy og dx (svarer til antallet af diagonale skridt)
	# Manhattan
	return Grid.COST_STRAIGHT * (dx + dy) # køres kun hvis diagonals er false (fordi ellers havde den jo returnet)
