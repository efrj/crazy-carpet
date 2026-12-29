extends Node2D
## Fase: fundos em rolagem manual + linha do tempo de spawns.

const Defs := preload("res://scripts/stage_defs.gd")
const FadeTop := preload("res://scripts/fade_top.gdshader")

var index: int = 0
var clock: float = 0.0
var active: bool = false
var scroll_locked: bool = false

var _def: Dictionary = {}
var _game: Node
var _pending: Array = []
var _queue: Array = []
var _scroll_factor: float = 1.0
var _strips: Array = []


func setup(stage_index: int, game: Node) -> void:
	add_to_group("stage")
	index = stage_index
	_game = game
	_def = Defs.STAGES[index]
	_build_back()
	_pending = (_def["timeline"] as Array).duplicate()


func _build_back() -> void:
	var far_tex: Texture2D = load(String(_def["far"]))
	var far_scale: float = maxf(1280.0 / far_tex.get_size().x, 720.0 / far_tex.get_size().y)
	_strips.append(_make_strip(far_tex, far_scale, 4, float(_def["scroll"]), 360.0, 0.0, Color(0.88, 0.86, 0.92)))
	var near_tex: Texture2D = load(String(_def["near"]))
	var near_y: float = 720.0 - near_tex.get_size().y / 2.0 + 40.0
	var mid_speed: float = (float(_def["scroll"]) + float(_def["near_scroll"])) / 2.0
	_strips.append(_make_strip(near_tex, 1.0, 4, mid_speed, near_y - 70.0, 256.0, Color(0.72, 0.68, 0.8)))
	_strips.append(_make_strip(near_tex, 1.0, 4, float(_def["near_scroll"]), near_y, 256.0, Color(String(_def.get("near_tint", "#ffffff")))))
	_layout_all()


func _make_strip(tex: Texture2D, sprite_scale: float, count: int, speed: float, y: float, overlap: float, tint: Color) -> Dictionary:
	var sprites: Array[Sprite2D] = []
	var fade: ShaderMaterial = null
	if overlap > 0.0:
		fade = ShaderMaterial.new()
		fade.shader = FadeTop
		fade.set_shader_parameter("fade_edge", overlap / (tex.get_size().x * sprite_scale))
	for i in count:
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = true
		spr.scale = Vector2(sprite_scale, sprite_scale)
		spr.modulate = tint
		if fade != null:
			spr.material = fade
		add_child(spr)
		sprites.append(spr)
	return {"sprites": sprites, "w": tex.get_size().x * sprite_scale, "speed": speed, "y": y, "overlap": overlap}


func _layout_all() -> void:
	for strip: Dictionary in _strips:
		var w: float = strip["w"]
		var step: float = w - float(strip["overlap"])
		var period: float = step * 2.0
		var off: float = -clock * float(strip["speed"]) * _scroll_factor
		var m: float = off - floor(off / period) * period
		var sprites: Array = strip["sprites"]
		for i in sprites.size():
			var spr: Sprite2D = sprites[i]
			spr.position = Vector2(m - step + i * step + 640.0 - step / 2.0 - 768.0, float(strip["y"]))
			spr.flip_h = (i % 2) == 1


func _process(delta: float) -> void:
	if scroll_locked:
		_scroll_factor = maxf(0.0, _scroll_factor - delta * 1.5)
	if not active:
		return
	clock += delta
	_spawn_due()
	_tick_queue(delta)
	_layout_all()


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
