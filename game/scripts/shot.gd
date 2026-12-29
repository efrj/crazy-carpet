extends Area2D
## Projétil do jogador (dardo amarelo) ou do inimigo (orbe magenta/ciano).
## Texturas procedurais compartilhadas (GradientTexture2D radial).

static var _tex_cache: Dictionary = {}
static var _add_material: CanvasItemMaterial

var velocity: Vector2 = Vector2(900, 0)
var hostile: bool = false
var damage: int = 1
var shot_gravity: float = 0.0
var homing: float = 0.0
var life: float = 4.0
var _target: Node2D


static func dart_texture() -> Texture2D:
	return _orb(Color(1, 1, 1), Color("ffd21f"), 56, 22, 0.55, 0.78, 0.8)


static func orb_texture(kind: String) -> Texture2D:
	if kind == "cyan":
		return _orb(Color(1, 1, 1), Color("7df9ff"), 40, 40, 0.42, 0.68, 0.75)
	return _orb(Color(1, 1, 1), Color("ff4fd8"), 40, 40, 0.42, 0.68, 0.75)


static func _orb(core: Color, mid: Color, w: int, h: int, core_stop: float = 0.42, ring_stop: float = 0.68, ring_dark: float = 0.6) -> Texture2D:
	var key: String = "%s_%d_%d_%f_%f" % [mid.to_html(), w, h, core_stop, ring_stop]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var ring: Color = mid.darkened(ring_dark)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, core_stop, ring_stop, 1.0])
	grad.colors = PackedColorArray([core, mid, ring, Color(ring.r, ring.g, ring.b, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = w
	tex.height = h
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	_tex_cache[key] = tex
	return tex


func setup(pos: Vector2, vel: Vector2, is_hostile: bool, kind: String = "dart", dmg: int = 1) -> void:
	position = pos
	velocity = vel
	hostile = is_hostile
	damage = dmg
	var sprite := Sprite2D.new()
	if hostile:
		collision_layer = 8
		collision_mask = 1
		sprite.texture = orb_texture(kind)
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 9.0
		shape.shape = circle
		add_child(shape)
	else:
		collision_layer = 2
		collision_mask = 4
		sprite.texture = dart_texture()
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 10.0
		shape.shape = circle
		add_child(shape)
	add_child(sprite)
	if not hostile:
		if _add_material == null:
			_add_material = CanvasItemMaterial.new()
			_add_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		sprite.material = _add_material
		sprite.scale = Vector2(1.35, 1.35)
		var pulse: Tween = sprite.create_tween()
		pulse.tween_property(sprite, "scale", Vector2.ONE, 0.12)
	area_entered.connect(_on_area)


func _process(delta: float) -> void:
	if shot_gravity != 0.0:
		velocity.y += shot_gravity * delta
	if homing > 0.0 and is_instance_valid(_target):
		var want: Vector2 = (_target.global_position - global_position).normalized() * velocity.length()
		velocity = velocity.lerp(want, clampf(homing * delta, 0.0, 1.0))
	position += velocity * delta
	life -= delta
	if life <= 0.0 or position.x < -80.0 or position.x > 1420.0 or position.y < -80.0 or position.y > 800.0:
		queue_free()


func despawn() -> void:
	position = Vector2(-5000, -5000)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	call_deferred("queue_free")


func _on_area(area: Area2D) -> void:
	if hostile and area.is_in_group("player"):
		area.take_hit(self)
		despawn()
	elif not hostile and area.is_in_group("enemy"):
		area.take_damage(damage, global_position)
		despawn()
