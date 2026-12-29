extends Area2D
## Medalhão P: flutua, é puxado pelo imã e some após 8 s.

signal collected(pickup: Area2D)

const MAGNET_RADIUS: float = 54.0
const MAGNET_SPEED: float = 300.0
const LIFE: float = 8.0

var _player: Node2D
var _age: float = 0.0
var _base_y: float = 0.0


func setup(pos: Vector2, player: Node2D) -> void:
	position = pos
	_base_y = pos.y
	_player = player
	collision_layer = 16
	collision_mask = 1
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/art/pickup_p.png")
	sprite.scale = Vector2(0.22, 0.22)
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	add_child(shape)
	area_entered.connect(_on_area)


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFE:
		queue_free()
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(_player):
		var to: Vector2 = _player.global_position - global_position
		if to.length() < MAGNET_RADIUS:
			global_position += to.normalized() * MAGNET_SPEED * delta
			_base_y = global_position.y
			return
	global_position.y = _base_y + sin(_age * 3.0) * 8.0
	global_position.x -= 60.0 * delta


func despawn() -> void:
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	call_deferred("queue_free")


func _on_area(area: Area2D) -> void:
	if area.is_in_group("player"):
		collected.emit(self)
		despawn()
