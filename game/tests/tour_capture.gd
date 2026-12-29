extends Node2D
## Ferramenta dev: tour pelas 4 fases + 4 chefes com piloto automático e bench.
## Uso: godot --path game res://tests/tour_capture.tscn --quit-after 7000 --resolution 1280x720

const StageDefs := preload("res://scripts/stage_defs.gd")

var _game: Node
var _t: float = 0.0
var _plan: Array = []
var _bench_cd: float = 0.0


func _ready() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	_game = scene.instantiate()
	add_child(_game)
	for i in 4:
		var base: float = 2.0 + i * 26.0
		_plan.append([base, "start", i])
		_plan.append([base + 12.0, "cap_play", i])
		_plan.append([base + 13.0, "jump", i])
		_plan.append([base + 21.0, "cap_boss", i])


func _process(delta: float) -> void:
	_t += delta
	_autopilot()
	if is_instance_valid(_game.player):
		_game.player.hp = 3
	_bench_cd -= delta
	if _bench_cd <= 0.0:
		_bench_cd = 1.0
		_bench()
	while not _plan.is_empty() and _t >= float(_plan[0][0]):
		var step: Array = _plan.pop_front()
		_run_step(String(step[1]), int(step[2]))


func _run_step(kind: String, i: int) -> void:
	match kind:
		"start":
			if i == 0:
				_game.start_run()
			else:
				_game.start_stage(i)
			print("TOUR stage=%d" % (i + 1))
		"cap_play":
			_capture("tour_f%d_play" % (i + 1))
		"jump":
			_game.stage.clock = float(StageDefs.STAGES[i]["duration"]) - 0.3
		"cap_boss":
			_capture("tour_f%d_boss" % (i + 1))
			print("TOUR boss_f%d state=%d (esperado 3)" % [i + 1, _game.state])


func _autopilot() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	if sin(_t * 0.7) > 0.0:
		Input.action_press("move_up", 0.8)
	else:
		Input.action_press("move_down", 0.8)
	if sin(_t * 0.23) > 0.3:
		Input.action_press("move_right", 0.7)
	elif sin(_t * 0.23) < -0.3:
		Input.action_press("move_left", 0.7)


func _bench() -> void:
	var actors: int = 0
	var shots: int = 0
	var parts: int = 0
	if is_instance_valid(_game) and _game.get_node_or_null("World/Actors"):
		for node: Node in _game.get_node("World/Actors").get_children():
			actors += 1
			if node.is_in_group("player_shot") or node.is_in_group("enemy_shot"):
				shots += 1
	parts = _count_parts(_game)
	print("BENCH t=%.0f fps=%.0f draw=%d prim=%d proc=%.2fms actors=%d shots=%d pnodes=%d" % [
		_t,
		Performance.get_monitor(Performance.TIME_FPS),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		actors, shots, parts,
	])


func _count_parts(node: Node) -> int:
	if node == null:
		return 0
	var n: int = 0
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is GPUParticles2D:
			n += 1
		stack.append_array(cur.get_children())
	return n


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var err: Error = img.save_png("res://tests/" + name + ".png")
	print("CAPTURE %s err=%s" % [name, str(err)])
