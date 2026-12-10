class_name PriorityQueue
extends RefCounted

var _heap: Array = [] # elementer: [prioritet, tæller, item]
var _count := 0

func is_empty() -> bool:
	return _heap.is_empty()

func size() -> int:
	return _heap.size()

func push(item, priority) -> void:
	_heap.append([priority, _count, item])
	_count += 1
	_sift_up(_heap.size() - 1)

func pop():
	var top = _heap[0]
	var last = _heap.pop_back()
	if not _heap.is_empty():
		_heap[0] = last
		_sift_down(0)
	return top[2]

func _less(a: Array, b: Array) -> bool:
	if a[0] != b[0]:
		return a[0] < b[0]
	return a[1] < b[1]

func _sift_up(i: int) -> void:
	while i > 0:
		var parent := (i - 1) / 2
		if _less(_heap[i], _heap[parent]):
			var tmp = _heap[i]
			_heap[i] = _heap[parent]
			_heap[parent] = tmp
			i = parent
		else:
			break

func _sift_down(i: int) -> void:
	var n := _heap.size()
	while true:
		var smallest := i
		var l := 2 * i + 1
		var r := 2 * i + 2
		if l < n and _less(_heap[l], _heap[smallest]):
			smallest = l
		if r < n and _less(_heap[r], _heap[smallest]):
			smallest = r
		if smallest == i:
			break
		var tmp = _heap[i]
		_heap[i] = _heap[smallest]
		_heap[smallest] = tmp
		i = smallest
