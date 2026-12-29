extends Node2D
## Fase: fundos em rolagem manual + linha do tempo de spawns.

const Defs := preload("res://scripts/stage_defs.gd")

var index: int = 0
var clock: float = 0.0
var active: bool = false
var scroll_locked: bool = false

var _def: Dictionary = {}
var _game: Node
var _pending: Array = []
var _queue: Array = []
var _scroll_factor: float = 1.0
var _near_sprites: Array[Sprite2D] = []
var _near_w: float = 1536.0


func setup(stage_index: int, game: Node) -> void:
	add_to_group("stage")
	index = stage_index
	_game = game
	_def = Defs.STAGES[index]
	_build_back()
	_pending = (_def["timeline"] as Array).duplicate()


func _build_back() -> void:
	var far := Sprite2D.new()
	far.texture = load(String(_def["far"]))
	far.centered = true
	far.position = Vector2(640, 360)
	var fs: Vector2 = far.texture.get_size()
	far.scale = Vector2(maxf(1280.0 / fs.x, 720.0 / fs.y), maxf(1280.0 / fs.x, 720.0 / fs.y))
	add_child(far)
	var near_tex: Texture2D = load(String(_def["near"]))
	_near_w = near_tex.get_size().x
	for i in 4:
		var spr := Sprite2D.new()
		spr.texture = near_tex
		spr.centered = true
		add_child(spr)
		_near_sprites.append(spr)
	_layout_near(0.0)


func _layout_near(off: float) -> void:
	var period: float = _near_w * 2.0
	var m: float = off - floor(off / period) * period
	var y: float = 720.0 - _near_sprites[0].texture.get_size().y / 2.0 + 40.0
	for i in _near_sprites.size():
		var spr: Sprite2D = _near_sprites[i]
		spr.position = Vector2(m - _near_w + i * _near_w + 640.0 - _near_w / 2.0 - 768.0, y)
		spr.flip_h = (i % 2) == 1


func _process(delta: float) -> void:
	if scroll_locked:
		_scroll_factor = maxf(0.0, _scroll_factor - delta * 1.5)
	if not active:
		return
	clock += delta
	_spawn_due()
	_tick_queue(delta)
	_layout_near(-clock * float(_def["near_scroll"]) * _scroll_factor)


func progress() -> float:
	return clampf(clock / float(_def["duration"]), 0.0, 1.0)


func is_time_done() -> bool:
	return clock >= float(_def["duration"]) and _pending.is_empty() and _queue.is_empty()


func _spawn_due() -> void:
	while not _pending.is_empty() and float(_pending[0][0]) <= clock:
		var e: Array = _pending.pop_front()
		_queue.append({"type": String(e[1]), "y": float(e[2]), "n": int(e[3]), "gap": float(e[4]), "cd": 0.0})


func _tick_queue(delta: float) -> void:
	for q: Dictionary in _queue:
		q["cd"] = float(q["cd"]) - delta
		if float(q["cd"]) <= 0.0:
			var y: float = lerpf(Defs.PLAY_TOP, Defs.PLAY_BOTTOM, float(q["y"]))
			_game.spawn_enemy(String(q["type"]), Vector2(1380, y))
			q["n"] = int(q["n"]) - 1
			q["cd"] = float(q["gap"])
	_queue = _queue.filter(func(q: Dictionary) -> bool: return int(q["n"]) > 0)
