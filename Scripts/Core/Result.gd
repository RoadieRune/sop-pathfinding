class_name Result
extends RefCounted

var found := false
var path: Array[Vector2i] = []
var visited: Dictionary = {} # Vector2i - true (udvidede felter)
var g: Dictionary = {} # Vector2i - g-cost
var h: Dictionary = {} # Vector2i - h-cost
var total_cost := 0
var nodes_visited := 0
