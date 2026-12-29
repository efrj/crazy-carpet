extends CanvasLayer
## Telas: título, ajuda, fim/vitória. Teclado + mouse, foco no primeiro botão.

const Fonts := preload("res://fonts/font_loader.gd")
const FadeTop := preload("res://scripts/fade_top.gdshader")

var _game: Node
var _title: Control
var _title_center: Control
var _help: Control
var _end: Control
var _last_win: bool = false
var _press: Label
var _best_label: Label
var _end_title: Label
var _end_info: Label
var _end_record: Label
var _end_primary: Button
var _pulse: float = 0.0


func setup(game: Node) -> void:
	_game = game
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_title()
	_build_help()
	_build_end()
	show_title()


func show_title() -> void:
	_title.visible = true
	_help.visible = false
	_end.visible = false
	_title_center.visible = true
	_best_label.text = "Recorde: %d" % _game.best
	_title.get_node("Center/Box/Buttons/Play").grab_focus()


func hide_all() -> void:
	_title.visible = false
	_help.visible = false
	_end.visible = false


func toggle_help() -> void:
	_game.bank.play_sfx("ui_confirm")
	_help.visible = not _help.visible
	if _title.visible:
		_title_center.visible = not _help.visible
	if _help.visible:
		_help.get_node("Center/Panel/Box/Row/Close").grab_focus()


func show_end(win: bool, score: int, best: int, stage_index: int) -> void:
	_last_win = win
	_title.visible = false
	_help.visible = false
	_end.visible = true
	if win:
		_end_title.text = "VOCÊ VENCEU!"
		_end_info.text = "As 4 fases limpas! Placar: %07d" % score
		_end_primary.text = "Jogar de novo"
	elif _game.continues_left > 0:
		_end_title.text = "FIM DE JOGO"
		_end_info.text = "Fase %d — Placar: %07d\n(continuar: o placar volta ao início da fase)" % [stage_index + 1, score]
		_end_primary.text = "Continuar (%d restantes)" % _game.continues_left
	else:
		_end_title.text = "FIM DE JOGO"
		_end_info.text = "Sem continues! Fase %d — Placar: %07d" % [stage_index + 1, score]
		_end_primary.text = "Voltar ao título"
	_end_record.visible = _game._last_record and score > 0
	_end_primary.grab_focus()


func _process(delta: float) -> void:
	_pulse += delta
	if _title.visible:
		_press.modulate.a = 0.55 + 0.45 * sin(_pulse * 4.0)


func _label(text: String, font_id: String, px: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.label_settings = Fonts.label_settings(font_id, px, color, 4)
	return label


func _button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_ALL
	btn.add_theme_font_override("font", Fonts.get_font(Fonts.BODY_BOLD_ID))
	btn.add_theme_font_size_override("font_size", 26)
	btn.add_theme_color_override("font_color", Color("fff7e6"))
	btn.add_theme_color_override("font_hover_color", Color("ffe45c"))
	btn.add_theme_color_override("font_focus_color", Color("ffe45c"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("7a1f2b")
	normal.set_corner_radius_all(12)
	normal.content_margin_left = 28
	normal.content_margin_right = 28
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12
	normal.border_width_bottom = 4
	normal.border_color = Color("3d0f16")
	var hover := normal.duplicate()
	hover.bg_color = Color("a52a3a")
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.pressed.connect(func() -> void: _game.bank.play_sfx("ui_confirm"))
	return btn


func _panel() -> PanelContainer:
	var plate := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.03, 0.1, 0.92)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = 36
	sb.content_margin_right = 36
	sb.content_margin_top = 28
	sb.content_margin_bottom = 28
	plate.add_theme_stylebox_override("panel", sb)
	return plate


func _build_title() -> void:
	_title = Control.new()
	_title.name = "Title"
	_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_title)
	var far := TextureRect.new()
	far.texture = load("res://assets/art/bg_f1_far.jpg")
	far.set_anchors_preset(Control.PRESET_FULL_RECT)
	far.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	far.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_title.add_child(far)
	var near := TextureRect.new()
	near.texture = load("res://assets/art/bg_f1_near.jpg")
	near.set_anchors_preset(Control.PRESET_FULL_RECT)
	near.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	near.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var fade := ShaderMaterial.new()
	fade.shader = FadeTop
	near.material = fade
	_title.add_child(near)
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title.add_child(center)
	_title_center = center
	var box := VBoxContainer.new()
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	center.add_child(box)
	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/art/hero.png")
	emblem.custom_minimum_size = Vector2(300, 150)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(emblem)
	var word := Control.new()
	word.custom_minimum_size = Vector2(760, 130)
	box.add_child(word)
	var shadow := _label("CRAZY CARPET", Fonts.DISPLAY_ID, 104, Color(0, 0, 0, 0.7))
	shadow.position = Vector2(5, 7)
	shadow.size = Vector2(760, 130)
	word.add_child(shadow)
	var mark := _label("CRAZY CARPET", Fonts.DISPLAY_ID, 104, Color("fff7e6"))
	mark.size = Vector2(760, 130)
	word.add_child(mark)
	box.add_child(_label("Um tributo moderno ao Magic Carpet do NES", Fonts.BODY_ID, 24, Color("ffe9d2")))
	_press = _label("Pressione ENTER / ESPAÇO / A", Fonts.BODY_BOLD_ID, 30, Color("fff7e6"))
	box.add_child(_press)
	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	box.add_child(buttons)
	var play := _button("Jogar")
	play.name = "Play"
	play.pressed.connect(_game.start_run)
	buttons.add_child(play)
	var help := _button("Como jogar")
	help.pressed.connect(toggle_help)
	buttons.add_child(help)
	_best_label = _label("Recorde: 0", Fonts.NUMERIC_ID, 24, Color("fff7e6"))
	box.add_child(_best_label)
	box.add_child(_label("Setas/WASD move  •  Tiro automático  •  ESC pausa  •  F1 ajuda  •  M mudo", Fonts.BODY_ID, 20, Color("f5b301")))


func _build_help() -> void:
	_help = Control.new()
	_help.name = "Help"
	_help.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help.visible = false
	add_child(_help)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help.add_child(dim)
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help.add_child(center)
	var plate := _panel()
	plate.name = "Panel"
	center.add_child(plate)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 10)
	plate.add_child(box)
	box.add_child(_label("COMO JOGAR", Fonts.DISPLAY_ID, 48, Color("fff7e6")))
	for line: String in [
		"Mover: Setas ou WASD (gamepad: direcional/analógico)",
		"Tiro: automático, mire desviando",
		"Pegue o P para fortalecer (até 3); dano reduz o poder",
		"Desvie dos tiros coloridos; chefão no fim de cada fase",
		"Pausa: ESC   •   Ajuda: F1   •   Mudo: M",
		"Na pausa: R 2x recomeça a fase, T volta ao título",
		"Corações = vida atual • ×N = vidas • 5 continues por run",
	]:
		box.add_child(_label(line, Fonts.BODY_ID, 24, Color("fff7e6")))
	var close := _button("Fechar")
	close.name = "Close"
	close.pressed.connect(toggle_help)
	var row := HBoxContainer.new()
	row.name = "Row"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(close)
	box.add_child(row)


func _build_end() -> void:
	_end = Control.new()
	_end.name = "End"
	_end.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end.visible = false
	add_child(_end)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end.add_child(dim)
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end.add_child(center)
	var plate := _panel()
	plate.name = "Panel"
	center.add_child(plate)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 12)
	plate.add_child(box)
	_end_title = _label("", Fonts.DISPLAY_ID, 64, Color("fff7e6"))
	box.add_child(_end_title)
	_end_record = _label("NOVO RECORDE!", Fonts.BODY_BOLD_ID, 30, Color("ffe45c"))
	box.add_child(_end_record)
	_end_info = _label("", Fonts.BODY_ID, 26, Color("fff7e6"))
	box.add_child(_end_info)
	var row := HBoxContainer.new()
	row.name = "Buttons"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	_end_primary = _button("Continuar")
	_end_primary.pressed.connect(_on_end_primary)
	row.add_child(_end_primary)
	var to_title := _button("Título")
	to_title.pressed.connect(_game.to_title)
	row.add_child(to_title)


func _on_end_primary() -> void:
	if _last_win:
		_game.start_run()
	else:
		_game.confirm_continue()
