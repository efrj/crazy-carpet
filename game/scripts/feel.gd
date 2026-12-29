extends Node
## Feel central: trauma da câmera e dono único do time-scale (hit-stop).
## Lê game/feel/feedback.json. Uso: game cria, chama setup(camera).

const PROFILE_PATH: String = "res://feel/feedback.json"

var profile: Dictionary = {}
var _camera: Camera2D
var _base_offset: Vector2 = Vector2.ZERO
var _trauma: float = 0.0
var _stop_remaining: float = 0.0


func _ready() -> void:
	profile = _load_profile()
	set_process(false)


func setup(camera: Camera2D) -> void:
	_camera = camera
	_base_offset = camera.offset
	set_process(true)


func tier(name: String) -> Dictionary:
	return profile["tiers"][name]


func trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func hit_stop(duration: float) -> void:
	if duration > _stop_remaining:
		_stop_remaining = duration
		Engine.time_scale = 0.05


func reset() -> void:
	_trauma = 0.0
	_stop_remaining = 0.0
	Engine.time_scale = 1.0
	if _camera:
		_camera.offset = _base_offset


func _process(delta: float) -> void:
	var real_delta: float = delta / maxf(Engine.time_scale, 0.001)
	if _stop_remaining > 0.0:
		_stop_remaining -= real_delta
		if _stop_remaining <= 0.0:
			_stop_remaining = 0.0
			Engine.time_scale = 1.0
	if _trauma > 0.0:
		_trauma = maxf(0.0, _trauma - float(profile["camera"]["decay_per_s"]) * real_delta)
	if _camera:
		if _trauma <= 0.0:
			_camera.offset = _base_offset
		else:
			var max_o: float = float(profile["camera"]["max_offset"])
			var s: float = _trauma * _trauma * max_o
			_camera.offset = _base_offset + Vector2(randf_range(-s, s), randf_range(-s, s))


## Pisca o sprite de branco (luminância, não matiz: seguro p/ daltônicos).
func flash(sprite: CanvasItem, duration: float) -> void:
	if not is_instance_valid(sprite) or not sprite.is_inside_tree():
		return
	var tween: Tween = sprite.create_tween()
	sprite.modulate = Color(3.0, 3.0, 3.0)
	tween.tween_property(sprite, "modulate", Color.WHITE, duration)


func _load_profile() -> Dictionary:
	var text: String = FileAccess.get_file_as_string(PROFILE_PATH)
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_error("feedback.json invalido")
		return {"tiers": {}, "camera": {"max_offset": 10.0, "decay_per_s": 1.5}}
	return parsed
