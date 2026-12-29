extends Node2D
## Ferramenta dev: captura título, ajuda, pausa, fim e vitória.
## Uso: godot --path game res://tests/screens_capture.tscn --quit-after 900 --resolution 1280x720

var _game: Node
var _t: float = 0.0
var _step: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var scene: PackedScene = load("res://scenes/main.tscn")
	_game = scene.instantiate()
	add_child(_game)


func _process(delta: float) -> void:
	_t += delta
	match _step:
		0:
			if _t >= 1.5:
				_step = 1
				_capture("scr_title")
		1:
			if _t >= 2.0:
				_step = 2
				_game.screens.toggle_help()
		2:
			if _t >= 2.5:
				_step = 3
				_capture("scr_help")
		3:
			if _t >= 3.0:
				_step = 4
				_game.screens.toggle_help()
				_game.start_run()
		4:
			if _t >= 5.0:
				_step = 5
				_game.set_paused(true)
		5:
			if _t >= 5.5:
				_step = 6
				_capture("scr_pause")
		6:
			if _t >= 6.0:
				_step = 7
				_game.set_paused(false)
				_game._game_over()
		7:
			if _t >= 6.5:
				_step = 8
				_capture("scr_over")
		8:
			if _t >= 7.0:
				_step = 9
				_game.start_run()
				_game._win_run()
		9:
			if _t >= 7.5:
				_step = 10
				_capture("scr_win")


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var err: Error = img.save_png("res://tests/" + name + ".png")
	print("CAPTURE %s err=%s" % [name, str(err)])
