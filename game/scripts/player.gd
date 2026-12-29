extends Area2D
## O cavaleiro do tapete: movimento 8-way, tiro automático, 3 de casco por vida.

signal died
signal damaged(hp: int)

const SPEED: float = 420.0
const ACCEL: float = 2600.0
const DECEL: float = 3200.0
const FIRE_INTERVAL: float = 0.16
const MIN_X: float = 40.0
const MAX_X: float = 900.0
const MIN_Y: float = 195.0
const MAX_Y: float = 660.0
const HIT_RADIUS: float = 14.0

var power: int = 1
var hp: int = 3
var invuln: float = 0.0

var _vel: Vector2 = Vector2.ZERO
var _fire_cd: float = 0.0
var _bob: float = 0.0
var _game: Node
var _sprite: Sprite2D


func setup(game: Node, pos: Vector2) -> void:
	_game = game
	position = pos
	invuln = 1.0
	add_to_group("player")
	collision_layer = 1
	collision_mask = 28
	z_index = 10
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/art/hero.png")
	_sprite.scale = Vector2(0.3, 0.3)
	add_child(_sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = HIT_RADIUS
	shape.shape = circle
	add_child(shape)
	area_entered.connect(_on_area)


func _physics_process(delta: float) -> void:
	var wish: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if wish.length() > 0.05:
		_vel = _vel.move_toward(wish * SPEED, ACCEL * delta)
	else:
		_vel = _vel.move_toward(Vector2.ZERO, DECEL * delta)
	position += _vel * delta
	position.x = clampf(position.x, MIN_X, MAX_X)
	position.y = clampf(position.y, MIN_Y, MAX_Y)
	rotation = _vel.y / SPEED * 0.2


func _process(delta: float) -> void:
	_bob += delta
	_sprite.position.y = sin(_bob * 4.0) * 6.0
	if invuln > 0.0:
		invuln -= delta
		_sprite.modulate.a = 0.35 + 0.65 * absf(sin(_bob * 18.0))
		if invuln <= 0.0:
			_sprite.modulate.a = 1.0
	_fire_cd -= delta
	if _fire_cd <= 0.0:
		_fire_cd = FIRE_INTERVAL
		_fire()


func _fire() -> void:
	var origin: Vector2 = global_position + Vector2(60, 0)
	match power:
		1:
			_game.spawn_player_shot(origin, Vector2(900, 0))
		2:
			_game.spawn_player_shot(origin + Vector2(0, -10), Vector2(900, 0))
			_game.spawn_player_shot(origin + Vector2(0, 10), Vector2(900, 0))
		_:
			_game.spawn_player_shot(origin, Vector2(900, 0))
			_game.spawn_player_shot(origin, Vector2(880, -140))
			_game.spawn_player_shot(origin, Vector2(880, 140))
	_game.bank.play_sfx("shoot")


func despawn() -> void:
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	call_deferred("queue_free")


func take_hit(_shot: Node) -> void:
	if invuln > 0.0 or hp <= 0:
		return
	hp -= 1
	var dropped: bool = power > 1
	power = maxi(1, power - 1)
	invuln = float(_game.feel.profile["player"]["invuln_s"])
	damaged.emit(hp)
	_game.on_player_hit(global_position, dropped)
	if hp <= 0:
		died.emit()


func _on_area(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		if area.has_method("is_boss") and area.is_boss():
			take_hit(area)
		else:
			area.take_damage(99, global_position)
			take_hit(area)
