extends Area2D
## Inimigo dirigido por enemy_defs: 5 comportamentos, tiro mirado ou radial.

const Defs := preload("res://scripts/enemy_defs.gd")

var type: String = "vulture"
var hp: int = 1

var _def: Dictionary = {}
var _game: Node
var _shot_kind: String = "magenta"
var _clock: float = 0.0
var _base_y: float = 0.0
var _fire_cd: float = 1.0
var _diving: bool = false
var _dive_dir: Vector2 = Vector2.LEFT
var _phase: float = 0.0
var _hops: int = 0
var _leaving: bool = false
var _hopped: bool = false
var _base_s: float = 0.3
var _sprite: Sprite2D


func setup(enemy_type: String, pos: Vector2, game: Node, shot_kind: String) -> void:
	type = enemy_type
	_game = game
	_shot_kind = shot_kind
	_def = Defs.ENEMIES[type]
	hp = int(_def["hp"])
	position = pos
	_base_y = pos.y
	_clock = randf() * 10.0
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 2
	_sprite = Sprite2D.new()
	_sprite.texture = load(String(_def["tex"]))
	var s: float = float(_def["scale"])
	_base_s = s
	_sprite.scale = Vector2(s, s)
	_sprite.flip_h = bool(_def.get("flip_h", false))
	add_child(_sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = float(_def["radius"])
	shape.shape = circle
	add_child(shape)


func is_boss() -> bool:
	return false


func despawn() -> void:
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	call_deferred("queue_free")


func take_damage(dmg: int, at_pos: Vector2) -> void:
	if hp <= 0:
		return
	hp -= dmg
	_game.feel.flash(_sprite, 0.06)
	_game.on_enemy_damaged(at_pos)
	if hp <= 0:
		_game.on_enemy_killed(self)


func _process(delta: float) -> void:
	_clock += delta
	var behavior: String = String(_def["behavior"])
	match behavior:
		"sine":
			position.x -= float(_def["speed"]) * delta
			position.y = _base_y + float(_def["amp"]) * sin(_clock * float(_def["waves"]))
		"tank":
			position.x -= float(_def["speed"]) * delta
			_tick_fire(delta)
		"hover":
			var hx: float = float(_def["hover_x"])
			if position.x > hx:
				position.x -= float(_def["speed"]) * 2.0 * delta
			else:
				position.y = _base_y + 50.0 * sin(_clock * 1.5)
				position.x = hx + 30.0 * sin(_clock * 0.7)
			_tick_fire(delta)
		"diver":
			if not _diving and position.x <= float(_def["dive_x"]):
				_diving = true
				var pp: Vector2 = _game.player_position()
				_dive_dir = (pp - global_position).normalized()
			if _diving:
				position += _dive_dir * float(_def["dive_speed"]) * delta
			else:
				position.x -= float(_def["speed"]) * delta
		"teleport":
			if _leaving:
				position.x -= 420.0 * delta
				return
			_phase += delta
			if _phase < 2.2:
				position.x -= float(_def["speed"]) * 0.4 * delta
				_tick_fire(delta)
			elif _phase < 2.5:
				_sprite.modulate.a = 1.0 - (_phase - 2.2) / 0.3
			elif _phase < 2.6:
				if not _hopped:
					_hopped = true
					_hops += 1
					if _hops >= 3:
						_leaving = true
						_sprite.modulate.a = 1.0
						return
					var spot := Vector2(randf_range(800, 1250), randf_range(200, 600))
					for attempt: int in 4:
						if spot.distance_to(_game.player_position()) >= 120.0:
							break
						spot = Vector2(randf_range(800, 1250), randf_range(200, 600))
					position = spot
					_base_y = position.y
				_sprite.modulate.a = 0.0
			elif _phase < 2.9:
				_sprite.modulate.a = (_phase - 2.6) / 0.3
			else:
				_phase = 0.0
				_hopped = false
				_sprite.modulate.a = 1.0
	_animate(behavior)
	if position.x < -140.0 or position.y < -140.0 or position.y > 860.0:
		queue_free()


func _animate(behavior: String) -> void:
	match behavior:
		"sine":
			_sprite.scale.y = _base_s * (1.0 + 0.14 * sin(_clock * 42.0))
			var vy: float = float(_def["amp"]) * float(_def["waves"]) * cos(_clock * float(_def["waves"]))
			_sprite.rotation = clampf(vy / 900.0, -0.22, 0.22)
		"diver":
			if _diving:
				_sprite.rotation = clampf(_dive_dir.y * 0.5, -0.5, 0.5)
			else:
				_sprite.scale.y = _base_s * (1.0 + 0.14 * sin(_clock * 44.0))
		"tank":
			_sprite.position.y = 3.0 * sin(_clock * 10.0)
			var breathe: float = 1.0 + 0.02 * sin(_clock * 5.0)
			_sprite.scale = Vector2(_base_s * breathe, _base_s / breathe)
		"hover":
			_sprite.rotation = 0.05 * sin(_clock * 3.0)
			_sprite.scale.y = _base_s * (1.0 + 0.03 * sin(_clock * 9.0))
		"teleport":
			_sprite.rotation = 0.1 * sin(_clock * 2.2)
			_sprite.scale.y = _base_s * (1.0 + 0.04 * sin(_clock * 3.1))


func _tick_fire(delta: float) -> void:
	_fire_cd -= delta
	if _fire_cd > 0.0 or position.x > 1320.0:
		return
	_fire_cd = float(_def["fire"])
	var from: Vector2 = global_position + Vector2(-30, 0)
	if String(_def["behavior"]) == "teleport":
		var n: int = int(_def.get("shots", 5))
		for i in n:
			var ang: float = PI + (i - (n - 1) / 2.0) * 0.35
			var vel: Vector2 = Vector2(cos(ang), sin(ang)) * float(_def["shot_speed"])
			_game.spawn_enemy_shot(from, vel, _shot_kind)
	else:
		var dir: Vector2 = (_game.player_position() - from).normalized()
		_game.spawn_enemy_shot(from, dir * float(_def["shot_speed"]), _shot_kind)
