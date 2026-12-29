extends RefCounted
## Constrói explosões (partículas + clarão) com auto-limpeza.

const Shot := preload("res://scripts/shot.gd")

static var _dot: Texture2D


static func dot_texture() -> Texture2D:
	if _dot:
		return _dot
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	grad.colors = PackedColorArray([Color(1, 1, 1), Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 32
	tex.height = 32
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	_dot = tex
	return tex


static func spawn(parent: Node, pos: Vector2, color: Color, count: int, speed: float = 260.0) -> Node2D:
	var root := Node2D.new()
	root.position = pos
	parent.add_child(root)
	var mat := ParticleProcessMaterial.new()
	mat.direction = Vector3(1, 0, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = speed * 0.4
	mat.initial_velocity_max = speed
	mat.gravity = Vector3(0, 120, 0)
	mat.damping_min = 60.0
	mat.damping_max = 140.0
	mat.scale_min = 0.5
	mat.scale_max = 1.4
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(1, 1, 1), color, Color(color.r, color.g, color.b, 0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	var ramp_tex := GradientTexture1D.new()
	ramp_tex.gradient = ramp
	mat.color_ramp = ramp_tex
	var parts := GPUParticles2D.new()
	parts.amount = count
	parts.lifetime = 0.8
	parts.one_shot = true
	parts.explosiveness = 0.9
	parts.texture = dot_texture()
	parts.process_material = mat
	root.add_child(parts)
	var flash := Sprite2D.new()
	flash.texture = Shot._orb(Color(1, 1, 1), color, 64, 64, 0.3, 0.7, 0.75)
	flash.modulate = Color(1, 1, 1, 0.9)
	flash.scale = Vector2(3.0, 3.0)
	root.add_child(flash)
	parts.emitting = true
	var tween: Tween = root.create_tween()
	tween.set_parallel(true)
	tween.tween_property(flash, "scale", Vector2(6.0, 6.0), 0.35)
	tween.tween_property(flash, "modulate:a", 0.0, 0.35)
	root.get_tree().create_timer(1.5).timeout.connect(root.queue_free)
	return root
