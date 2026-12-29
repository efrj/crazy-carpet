extends Node2D
## Ferramenta dev: roda o jogo com piloto automático e salva capturas.
## Uso: godot --path game res://tests/play_capture.tscn --quit-after 2600 --resolution 1280x720
## As PNGs saem em res://tests/cap_N.png (mover p/ fora e apagar após julgar).

var _game: Node
var _t: float = 0.0
var _marks: Array = [[5.0, "cap_05"], [15.0, "cap_15"], [30.0, "cap_30"], [42.0, "cap_boss"]]
var _jumped: bool = false


func _ready() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	_game = scene.instantiate()
	add_child(_game)
	_game.start_run()


func _process(delta: float) -> void:
	_t += delta
	_autopilot()
	if not _jumped and _t >= 33.0:
		_jumped = true
		_game._stage.clock = 69.0
	while not _marks.is_empty() and _t >= float(_marks[0][0]):
		var mark: Array = _marks.pop_front()
		_capture(String(mark[1]))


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


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var err: Error = img.save_png("res://tests/" + name + ".png")
	print("CAPTURE %s err=%s t=%.1f estado=%s" % [name, str(err), _t, str(_game.state)])
