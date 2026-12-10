extends Control

const CASE_PATHS := [
	"res://Resources/Cases/case1.tres",
	"res://Resources/Cases/case2.tres",
	"res://Resources/Cases/case3.tres",
	"res://Resources/Cases/case4.tres",
	"res://Resources/Cases/case5.tres",
]

const BENCH_RUNS := 10000
const BENCH_BATCH := 250 # antal kørsler mellem hver opdatering af skærmen

var cases: Array = []
var grid: Grid
var current_case := 0
var _playing := false
var _acc := 0.0

func _ready() -> void:
	for path in CASE_PATHS:
		if ResourceLoader.exists(path):
			cases.append(load(path))
	_build_case_buttons()

	%Algo.clear()
	%Algo.add_item("Dijkstra")
	%Algo.add_item("A*")
	%Algo.item_selected.connect(func(_i: int) -> void: _clear_result())

	%ColStart.toggled.connect(func(on: bool) -> void:
		%GridView.col_start = on
		%GridView.queue_redraw())
	%ColPath.toggled.connect(func(on: bool) -> void:
		%GridView.col_path = on
		%GridView.queue_redraw())
	%ColExplored.toggled.connect(func(on: bool) -> void:
		%GridView.col_explored = on
		%GridView.queue_redraw())
	%ShowTerrain.toggled.connect(func(on: bool) -> void:
		%GridView.show_terrain = on
		%GridView.queue_redraw())
	%RainbowSteps.toggled.connect(func(on: bool) -> void:
		%GridView.rainbow_steps = on
		%GridView.queue_redraw())
	%Diagonals.toggled.connect(func(_on: bool) -> void: _clear_result())
	%Run.pressed.connect(_run)
	%RunBench.pressed.connect(_run_benchmark)

	# Kontrol af trin
	%StepSlider.step = 1
	%StepSlider.value_changed.connect(_on_step_slider)
	%StepBack.pressed.connect(func() -> void: _step_by(-1))
	%StepFwd.pressed.connect(func() -> void: _step_by(1))
	%Play.toggled.connect(_on_play_toggled)

	# GridView starter med præcis de værdier, checkboxene har
	%GridView.col_start = %ColStart.button_pressed
	%GridView.col_path = %ColPath.button_pressed
	%GridView.col_explored = %ColExplored.button_pressed
	%GridView.show_terrain = %ShowTerrain.button_pressed
	%GridView.rainbow_steps = %RainbowSteps.button_pressed

	if not cases.is_empty():
		_load_case(0)

func _build_case_buttons() -> void:
	var group := ButtonGroup.new()
	for i in cases.size():
		var b := Button.new()
		b.text = cases[i].case_name
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = (i == 0)
		b.pressed.connect(_load_case.bind(i))
		%CaseList.add_child(b)

func _load_case(i: int) -> void:
	current_case = i
	grid = Grid.from_layout(cases[i].layout)
	%GridView.grid = grid
	_clear_result()

func _clear_result() -> void:
	%GridView.result = null
	%Info.text = ""
	_sync_steps()
	%GridView.queue_redraw()

# Vælger algoritme
func _solve(algo: int, diag: bool) -> Result:
	match algo:
		0:
			return Dijkstra.run(grid, diag)
		1:
			return AStarSearch.run(grid, diag)
	return Dijkstra.run(grid, diag) # fallback

func _algo_name() -> String:
	return %Algo.get_item_text(%Algo.selected)

# Trin-visning
func _sync_steps() -> void: # Kaldes når resultatet er skiftet: slideren får nyt maks og står på sidste trin
	var total: int = %GridView.total_steps
	%StepSlider.max_value = total
	%StepSlider.editable = total > 0
	_set_playing(false)
	_set_step(total)

func _set_step(n: int) -> void:
	n = clampi(n, 0, %GridView.total_steps) # value, min, max
	%StepSlider.set_value_no_signal(n)
	%GridView.shown = n
	_update_step_label()

func _update_step_label() -> void:
	%StepLabel.text = "Trin %d / %d" % [%GridView.shown, %GridView.total_steps]

func _on_step_slider(v: float) -> void:
	%GridView.shown = int(v)
	_update_step_label()

func _step_by(d: int) -> void:
	_set_playing(false)
	_set_step(%GridView.shown + d)

func _set_playing(on: bool) -> void:
	_playing = on
	_acc = 0.0
	%Play.set_pressed_no_signal(on)
	%Play.text = "Pause" if on else "Afspil"

func _on_play_toggled(on: bool) -> void:
	if on and %GridView.shown >= %GridView.total_steps:
		_set_step(0)   # står den på slutningen, starter afspilningen forfra
	_set_playing(on)

func _process(delta: float) -> void:
	if not _playing:
		return
	_acc += delta * %Speed.value
	var n := int(_acc)
	if n > 0:
		_acc -= n
		_set_step(%GridView.shown + n)
		if %GridView.shown >= %GridView.total_steps:
			_set_playing(false)

# Én kørsel
func _run() -> void:
	var algo: int = %Algo.selected
	var diag: bool = %Diagonals.button_pressed
	var t0 := Time.get_ticks_usec()
	var r: Result = _solve(algo, diag)
	var dt := Time.get_ticks_usec() - t0

	%GridView.result = r
	_sync_steps()
	%GridView.queue_redraw()
	_print_result(r, dt, diag)

	if r.found:
		%Info.text = "Tid: %d µs\nTotal cost: %d\nBesøgte: %d" % [dt, r.total_cost, r.nodes_visited]
	else:
		%Info.text = "Ingen rute\nTid: %d µs\nBesøgte: %d" % [dt, r.nodes_visited]

func _print_result(r: Result, dt: int, diag: bool) -> void:
	print("--- Kørsel ---")
	print("Case: %s | Algoritme: %s | Diagonaler: %s" % [cases[current_case].case_name, _algo_name(), "ja" if diag else "nej"])
	print("Køretid: %d µs" % dt)
	if r.found:
		var gc: int = r.g[grid.goal]
		var hc: int = r.h[grid.goal]
		print("g-cost (mål): %d" % gc)
		print("f-cost (mål): %d" % (gc + hc))
		print("Total cost: %d" % r.total_cost)
	else:
		print("Ingen rute fundet")
	print("Besøgte felter: %d" % r.nodes_visited)
	print("Opdagede felter: %d" % r.g.size())

# 10k kørsler
func _run_benchmark() -> void:
	var algo: int = %Algo.selected
	var diag: bool = %Diagonals.button_pressed
	%Run.disabled = true
	%RunBench.disabled = true

	var total := 0
	var done := 0
	var last: Result
	while done < BENCH_RUNS:
		var batch := mini(BENCH_BATCH, BENCH_RUNS - done)
		# Kun selve kørslerne måles. Opdatering af skærmen ligger uden for tiden.
		var t0 := Time.get_ticks_usec()
		for i in batch:
			last = _solve(algo, diag)
		total += Time.get_ticks_usec() - t0
		done += batch
		%Info.text = "Kører... %d / %d" % [done, BENCH_RUNS]
		await get_tree().process_frame

	var avg := float(total) / BENCH_RUNS
	print("=== BENCHMARK ===")
	print("Case: %s | Algoritme: %s | Diagonaler: %s" % [cases[current_case].case_name, _algo_name(), "ja" if diag else "nej"])
	print("Kørsler: %d" % BENCH_RUNS)
	print("Samlet tid: %.1f ms" % (total / 1000.0))
	print("Gennemsnit: %.2f µs pr. kørsel" % avg)
	if last.found:
		print("Total cost: %d" % last.total_cost)
	print("Besøgte felter: %d" % last.nodes_visited)

	%Info.text = "Gns: %.2f µs\nSamlet: %.1f ms" % [avg, total / 1000.0]
	%Run.disabled = false
	%RunBench.disabled = false
