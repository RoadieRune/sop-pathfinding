class_name AStarSearch
extends RefCounted

const TIE := 100000

static func _priority(g: int, h: int) -> int:
	return (g + h) * TIE + h

static func run(grid: Grid, diagonals: bool) -> Result:
	var result := Result.new()
	var open := PriorityQueue.new()
	var came_from := {}
	var g := {grid.start: 0}
	var h_cost := {}

	h_cost[grid.start] = Heuristics.estimate(grid.start, grid.goal, diagonals) # h cost for startknuden
	open.push(grid.start, _priority(0, h_cost[grid.start])) # tilføj startknude til priokø

	while not open.is_empty():
		var current: Vector2i = open.pop()
		if result.visited.has(current):
			continue # forældet indgang i køen
		result.visited[current] = true
		result.nodes_visited += 1

		if current == grid.goal:
			result.found = true
			break

		for n in grid.get_neighbors(current, diagonals):
			var new_g: int = g[current] + grid.step_cost(current, n)
			if not g.has(n) or new_g < g[n]:
				g[n] = new_g
				came_from[n] = current
				if not h_cost.has(n):
					h_cost[n] = Heuristics.estimate(n, grid.goal, diagonals)
				open.push(n, _priority(new_g, h_cost[n]))

	result.g = g
	result.h = h_cost

	if result.found: # rekonstruer rute ligesom i dijkstras
		result.total_cost = g[grid.goal]
		var path: Array[Vector2i] = []
		var p := grid.goal
		while p != grid.start:
			path.append(p)
			p = came_from[p]
		path.append(grid.start)
		path.reverse()
		result.path = path

	return result
