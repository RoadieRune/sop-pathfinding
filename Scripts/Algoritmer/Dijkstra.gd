class_name Dijkstra
extends RefCounted

static func run(grid: Grid, diagonals: bool) -> Result:
	var result := Result.new()
	var open := PriorityQueue.new()
	var came_from := {}
	var g := {grid.start: 0}
	open.push(grid.start, 0)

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
			if not g.has(n) or new_g < g[n]: # hvis g ikke har værdi ELLER hvis den nye pris er mindre end den hidtil kendte pris
				g[n] = new_g
				came_from[n] = current
				open.push(n, new_g) # tilføj til prio kø med ny pris

	result.g = g
	for p in g: # Fjern al heuristik (dijkstra har ingen!)
		result.h[p] = 0 # h sættes lig 0

	if result.found:
		result.total_cost = g[grid.goal]
		var path: Array[Vector2i] = [] # opret tomt path dictionary
		var p := grid.goal
		while p != grid.start: # udfylder path dictionary
			path.append(p) # tilføj p til dictionary
			p = came_from[p] # går et skridt tilbage
		path.append(grid.start)
		path.reverse() # vend det om da vi gik baglæns
		result.path = path # send til result objekt

	return result
