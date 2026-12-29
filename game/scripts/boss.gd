extends Area2D
## Chefão dirigido por enemy_defs.BOSSES: movimento + 2 ataques alternados com telegrafada.

const Defs := preload("res://scripts/enemy_defs.gd")

signal died_boss(boss: Area2D)
signal hp_changed(hp: int, max_hp: int)

var boss_id: String = "witch"
var hp: int = 100
var max_hp: int = 100

var _def: Dictionary = {}
var _game: Node
var _shot_kind: String = "magenta"
var _clock: float = 0.0
var _next_a: float = 2.0
var _next_b: float = 4.0
var _flash_cd: float = 0.0
var _base_scale: float = 1.0
var _sprite: Sprite2D


func setup(id: String, game: Node, shot_kind: String) -> void:
	boss_id = id
	_game = game
	_shot_kind = shot_kind
	_def = Defs.BOSSES[id]
	hp = int(_def["hp"])
	max_hp = hp
	_base_scale = float(_def["scale"])
	position = Vector2(1420, 360)
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 2
	_sprite = Sprite2D.new()
	_sprite.texture = load(String(_def["tex"]))
	_sprite.scale = Vector2(_base_scale, _base_scale)
	_sprite.flip_h = bool(_def.get("flip_h", false))
	add_child(_sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = float(_def["radius"])
	shape.shape = circle
	add_child(shape)


func is_boss() -> bool:
	return true


func despawn() -> void:
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	call_deferred("queue_free")


func take_damage(dmg: int, _at_pos: Vector2) -> void:
	if hp <= 0:
		return
	hp = maxi(0, hp - dmg)
	if _flash_cd >= 0.15:
		_flash_cd = 0.0
		_game.feel.flash(_sprite, float(_game.feel.profile["boss"]["damage_flash_s"]))
	hp_changed.emit(hp, max_hp)
	if hp <= 0:
		died_boss.emit(self)


func _process(delta: float) -> void:
	_clock += delta
	_flash_cd += delta
	var behavior: String = String(_def["behavior"])
	var ax: float = float(_def.get("anchor_x", 1050.0))
	var target: Vector2 = position
	match behavior:
		"boss_witch":
			target = Vector2(ax + 70.0 * sin(_clock * 0.5), 360.0 + 140.0 * sin(_clock * 0.9))
			_attack_dual(delta, 2.2, 6.0, _witch_fan, _witch_summon)
		"boss_snake":
			target = Vector2(ax, 360.0 + 90.0 * sin(_clock * 1.1))
			_sprite.scale.y = _base_scale * (1.0 + 0.12 * sin(_clock * 3.0))
			_attack_dual(delta, 2.4, 5.0, _snake_arcs, _snake_burst)
		"boss_skull":
			target = Vector2(ax + 40.0 * sin(_clock * 0.8), _game.player_position().y)
			_attack_dual(delta, 2.4, 7.0, _skull_fan, _skull_minions)
		"boss_lips":
			var a: float = _clock * 0.8
			target = Vector2(ax + 110.0 * cos(a), 360.0 + 130.0 * sin(a))
			_attack_dual(delta, 2.6, 6.0, _lips_kiss, _lips_ring)
	position = position.lerp(target, 1.0 - exp(-2.5 * delta))
	_idle(behavior)


func _idle(behavior: String) -> void:
	match behavior:
		"boss_witch":
			_sprite.rotation = 0.06 * sin(_clock * 0.8)
			_sprite.scale.y = _base_scale * (1.0 + 0.03 * sin(_clock * 2.4))
		"boss_snake":
			_sprite.rotation = 0.05 * sin(_clock * 1.3)
		"boss_skull":
			var breathe: float = 1.0 + 0.025 * sin(_clock * 2.0)
			_sprite.scale = Vector2(_base_scale * breathe, _base_scale / breathe)
		"boss_lips":
			_sprite.scale = Vector2(
				_base_scale * (1.0 + 0.05 * sin(_clock * 4.0)),
				_base_scale * (1.0 - 0.04 * sin(_clock * 4.0))
			)


func _attack_dual(delta: float, cd_a: float, cd_b: float, atk_a: Callable, atk_b: Callable) -> void:
	_next_a -= delta
	_next_b -= delta
	if _next_a <= 0.0:
		_next_a = cd_a
		_telegraph(atk_a)
	if _next_b <= 0.0:
		_next_b = cd_b
		_telegraph(atk_b)


func _telegraph(attack: Callable) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_sprite, "scale", Vector2(_base_scale * 1.1, _base_scale * 1.1), 0.3)
	tween.tween_property(_sprite, "scale", Vector2(_base_scale, _base_scale), 0.3)
	tween.tween_callback(attack)


func _from() -> Vector2:
	return global_position + Vector2(-90, 0)


func _aimed(vel: float) -> Vector2:
	return (_game.player_position() - _from()).normalized() * vel


func _witch_fan() -> void:
	if not is_inside_tree():
		return
	var base: Vector2 = _aimed(300.0)
	for i in 5:
		var v: Vector2 = base.rotated((i - 2) * 0.18)
		_game.spawn_enemy_shot(_from(), v, _shot_kind)


func _witch_summon() -> void:
	if not is_inside_tree():
		return
	if _game.count_enemies() > 4:
		return
	for i in 2:
		_game.spawn_enemy("vulture", Vector2(1300, 200 + i * 320))


func _snake_arcs() -> void:
	if not is_inside_tree():
		return
	for i in 3:
		var v: Vector2 = Vector2(-320, -260 - i * 90.0)
		_game.spawn_enemy_shot(_from(), v, _shot_kind, 700.0)


func _snake_burst() -> void:
	if not is_inside_tree():
		return
	var base: Vector2 = _aimed(340.0)
	for i in 3:
		_game.spawn_enemy_shot(_from(), base.rotated((i - 1) * 0.12), _shot_kind)


func _skull_fan() -> void:
	if not is_inside_tree():
		return
	for i in 7:
		var ang: float = PI + (i - 3) * 0.22
		_game.spawn_enemy_shot(_from(), Vector2(cos(ang), sin(ang)) * 260.0, _shot_kind)


func _skull_minions() -> void:
	if not is_inside_tree():
		return
	if _game.count_enemies() > 4:
		return
	for i in 2:
		_game.spawn_enemy("mini_skull", Vector2(1250, 240 + i * 240))


func _lips_kiss() -> void:
	if not is_inside_tree():
		return
	_game.spawn_enemy_shot(_from(), _aimed(300.0), _shot_kind, 0.0, 1.2)


func _lips_ring() -> void:
	if not is_inside_tree():
		return
	for i in 12:
		var ang: float = TAU * i / 12.0
		_game.spawn_enemy_shot(global_position, Vector2(cos(ang), sin(ang)) * 180.0, _shot_kind)
