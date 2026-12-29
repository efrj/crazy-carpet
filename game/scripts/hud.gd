extends CanvasLayer
## HUD ligado ao estado vivo: placar, vidas, poder, fase, barra do chefe, banner, dica, pausa.

const Fonts := preload("res://fonts/font_loader.gd")

var _score: Label
var _stage: Label
var _lives: Label
var _power: Label
var _boss_plate: PanelContainer
var _boss_box: VBoxContainer
var _boss_name: Label
var _boss_bar: ProgressBar
var _banner_title: Label
var _banner_sub: Label
var _banner_box: VBoxContainer
var _hint: Label
var _mute: Label
var _progress: ProgressBar
var _pause_box: Control
var _pause_first: Button
var _pause_resume: Label
var _hint_kept: bool = false
var _banner_tween: Tween
var _top_margin: MarginContainer
var _game: Node


func set_hud_visible(value: bool) -> void:
	_top_margin.visible = value
	if not value:
		if _banner_tween and _banner_tween.is_valid():
			_banner_tween.kill()
		_banner_box.visible = false
		_boss_plate.visible = false
		_hint.visible = false
		_hint_kept = false
		_pause_box.visible = false


func setup(game: Node) -> void:
	_game = game
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	set_process(true)
	game.score_changed.connect(_on_score)
	game.hp_changed.connect(_on_hp)
	game.power_changed.connect(_on_power)
	game.stage_changed.connect(_on_stage)
	game.boss_show.connect(_on_boss_show)
	game.boss_hp_changed.connect(_on_boss_hp)
	game.boss_hide.connect(_on_boss_hide)
	game.banner_asked.connect(show_banner)
	game.hint_asked.connect(show_hint)
	game.hint_hidden.connect(hide_hint)


func _process(_delta: float) -> void:
	if is_instance_valid(_progress) and is_instance_valid(_game.stage):
		_progress.value = _game.stage.progress()


func set_pause_visible(value: bool) -> void:
	_pause_box.visible = value
	if value:
		hide_banner()
		_hint_kept = _hint.visible
		_hint.visible = false
		if is_instance_valid(_pause_first):
			_pause_first.grab_focus()
	elif _hint_kept and _hint.text != "":
		_hint.visible = true
		_hint_kept = false


func set_pause_armed(armed: bool) -> void:
	if not is_instance_valid(_pause_resume):
		return
	if armed:
		_pause_resume.text = "Aperte R DE NOVO para recomeçar!"
	else:
		_pause_resume.text = "ESC continuar • R 2x recomeçar • T título • F1 ajuda • M mudo"


func set_mute_visible(value: bool) -> void:
	_mute.visible = value


func hide_banner() -> void:
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_box.visible = false


func show_banner(text: String, sub: String, hold: float = 2.0) -> void:
	_banner_title.text = text
	_banner_sub.text = sub
	_banner_box.visible = true
	_banner_box.modulate.a = 0.0
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner_box, "modulate:a", 1.0, 0.3)
	_banner_tween.tween_interval(hold)
	_banner_tween.tween_property(_banner_box, "modulate:a", 0.0, 0.5)
	_banner_tween.tween_callback(_banner_box.hide)


func show_hint(text: String) -> void:
	_hint.text = text
	_hint.visible = true


func hide_hint() -> void:
	_hint_kept = false
	_hint.visible = false


func hide_hint_matching(text: String) -> void:
	if _hint.visible and _hint.text == text:
		_hint_kept = false
		_hint.visible = false


func _on_score(score: int) -> void:
	_score.text = "SCORE %07d" % score


func _on_hp(hp: int, lives: int) -> void:
	var hearts: String = ""
	for i in 3:
		hearts += "♥" if i < hp else "♡"
	_lives.text = "%s  x%d" % [hearts, lives]


func _on_power(power: int) -> void:
	_power.text = "Poder %d/3" % power


func _on_stage(_index: int, stage_name: String) -> void:
	_stage.text = stage_name


func _on_boss_show(boss_name: String, hp: int, max_hp: int) -> void:
	_boss_name.text = boss_name
	_boss_bar.max_value = max_hp
	_boss_bar.value = hp
	_boss_plate.visible = true


func _on_boss_hp(hp: int, _max_hp: int) -> void:
	_boss_bar.value = hp


func _on_boss_hide() -> void:
	_boss_plate.visible = false


func _plate(alpha: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.03, 0.1, alpha)
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_left = 10
	sb.corner_radius_bottom_right = 10
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _label(text: String, font_id: String, px: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.label_settings = Fonts.label_settings(font_id, px, color, 4)
	return label


func _button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_ALL
	btn.add_theme_font_override("font", Fonts.get_font(Fonts.BODY_BOLD_ID))
	btn.add_theme_font_size_override("font_size", 22)
	btn.add_theme_color_override("font_color", Color("fff7e6"))
	btn.add_theme_color_override("font_hover_color", Color("ffe45c"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("7a1f2b")
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 20
	normal.content_margin_right = 20
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	normal.border_width_bottom = 3
	normal.border_color = Color("3d0f16")
	var hover := normal.duplicate()
	hover.bg_color = Color("a52a3a")
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.pressed.connect(func() -> void: _game.bank.play_sfx("ui_confirm"))
	return btn


func _build() -> void:
	var margin := MarginContainer.new()
	_top_margin = margin
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	margin.add_child(top)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 4)
	left.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(left)
	var left_plate := PanelContainer.new()
	left_plate.add_theme_stylebox_override("panel", _plate(0.75))
	left.add_child(left_plate)
	var left_inner := VBoxContainer.new()
	left_inner.add_theme_constant_override("separation", 2)
	left_plate.add_child(left_inner)
	_score = _label("SCORE 0000000", Fonts.NUMERIC_ID, 28, Color("fff7e6"))
	left_inner.add_child(_score)
	_stage = _label("", Fonts.BODY_BOLD_ID, 20, Color("f5b301"))
	left_inner.add_child(_stage)
	_progress = ProgressBar.new()
	_progress.min_value = 0.0
	_progress.max_value = 1.0
	_progress.value = 0.0
	_progress.custom_minimum_size = Vector2(220, 8)
	_progress.show_percentage = false
	var ptrack := StyleBoxFlat.new()
	ptrack.bg_color = Color("241a20")
	ptrack.set_corner_radius_all(4)
	var pfill := StyleBoxFlat.new()
	pfill.bg_color = Color("f5b301")
	pfill.set_corner_radius_all(4)
	_progress.add_theme_stylebox_override("background", ptrack)
	_progress.add_theme_stylebox_override("fill", pfill)
	left_inner.add_child(_progress)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	_boss_plate = PanelContainer.new()
	_boss_plate.add_theme_stylebox_override("panel", _plate(0.75))
	_boss_plate.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_boss_plate.visible = false
	top.add_child(_boss_plate)
	_boss_box = VBoxContainer.new()
	_boss_box.add_theme_constant_override("separation", 2)
	_boss_plate.add_child(_boss_box)
	_boss_name = _label("", Fonts.BODY_BOLD_ID, 22, Color("fff7e6"))
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_box.add_child(_boss_name)
	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(360, 18)
	_boss_bar.show_percentage = false
	var track := StyleBoxFlat.new()
	track.bg_color = Color("1a0d12")
	track.set_corner_radius_all(9)
	track.border_width_left = 2
	track.border_width_right = 2
	track.border_width_top = 2
	track.border_width_bottom = 2
	track.border_color = Color("000000")
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("c1272d")
	fill.set_corner_radius_all(9)
	_boss_bar.add_theme_stylebox_override("background", track)
	_boss_bar.add_theme_stylebox_override("fill", fill)
	_boss_box.add_child(_boss_bar)
	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer2)
	var right_plate := PanelContainer.new()
	right_plate.add_theme_stylebox_override("panel", _plate(0.75))
	right_plate.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(right_plate)
	var right_inner := VBoxContainer.new()
	right_inner.add_theme_constant_override("separation", 2)
	right_plate.add_child(right_inner)
	_lives = _label("♥♥♥  x3", Fonts.BODY_BOLD_ID, 24, Color("ff8a9e"))
	_lives.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right_inner.add_child(_lives)
	_power = _label("Poder 1/3", Fonts.BODY_ID, 20, Color("ffe45c"))
	_power.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right_inner.add_child(_power)
	var banner_center := CenterContainer.new()
	banner_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner_center)
	_banner_box = VBoxContainer.new()
	_banner_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_banner_box.visible = false
	_banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_center.add_child(_banner_box)
	_banner_title = _label("", Fonts.DISPLAY_ID, 64, Color("fff7e6"))
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_box.add_child(_banner_title)
	_banner_sub = _label("", Fonts.BODY_BOLD_ID, 28, Color("f5b301"))
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_box.add_child(_banner_sub)
	var hint_column := VBoxContainer.new()
	hint_column.set_anchors_preset(Control.PRESET_FULL_RECT)
	hint_column.alignment = BoxContainer.ALIGNMENT_END
	hint_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint_column)
	var hint_row := HBoxContainer.new()
	hint_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hint_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_column.add_child(hint_row)
	_hint = _label("", Fonts.BODY_BOLD_ID, 24, Color("fff7e6"))
	_hint.visible = false
	hint_row.add_child(_hint)
	var hint_pad := Control.new()
	hint_pad.custom_minimum_size = Vector2(1, 70)
	hint_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_column.add_child(hint_pad)
	_pause_box = Control.new()
	_pause_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_box.visible = false
	add_child(_pause_box)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_box.add_child(dim)
	var pause_center := CenterContainer.new()
	pause_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_box.add_child(pause_center)
	var pause_plate := PanelContainer.new()
	pause_plate.add_theme_stylebox_override("panel", _plate(0.92))
	pause_center.add_child(pause_plate)
	_mute = _label("MUDO (M)", Fonts.BODY_BOLD_ID, 20, Color("ff8a9e"))
	_mute.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_mute.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mute.offset_left = -220.0
	_mute.offset_top = -64.0
	_mute.offset_right = -16.0
	_mute.offset_bottom = -16.0
	_mute.visible = false
	add_child(_mute)
	var pause_inner := VBoxContainer.new()
	pause_plate.add_child(pause_inner)
	var paused := _label("PAUSADO", Fonts.DISPLAY_ID, 56, Color("fff7e6"))
	paused.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_inner.add_child(paused)
	var resume := _label("ESC continuar • R 2x recomeçar • T título • F1 ajuda • M mudo", Fonts.BODY_ID, 22, Color("f5b301"))
	_pause_resume = resume
	resume.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_inner.add_child(resume)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 12)
	pause_inner.add_child(prow)
	var b_resume := _button("Continuar")
	b_resume.pressed.connect(func() -> void: _game.set_paused(false))
	_pause_first = b_resume
	prow.add_child(b_resume)
	var b_restart := _button("Recomeçar")
	b_restart.pressed.connect(func() -> void: _game.restartstage())
	prow.add_child(b_restart)
	var b_title := _button("Título")
	b_title.pressed.connect(func() -> void: _game.to_title())
	prow.add_child(b_title)
