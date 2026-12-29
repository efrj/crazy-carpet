extends SceneTree
## One-shot: grava o InputMap do jogo no project.godot com serialização exata do motor.
## Uso (uma vez, ou após mudar esta tabela): godot --headless --path game --script res://tests/bootstrap_input.gd
## Depois rode tests/test_runner.gd para provar que as ações existem.

const DEADZONE: float = 0.2


func _initialize() -> void:
	_add_key("move_left", [KEY_LEFT, KEY_A])
	_add_key("move_right", [KEY_RIGHT, KEY_D])
	_add_key("move_up", [KEY_UP, KEY_W])
	_add_key("move_down", [KEY_DOWN, KEY_S])
	_add_pad_buttons("move_left", [JOY_BUTTON_DPAD_LEFT])
	_add_pad_buttons("move_right", [JOY_BUTTON_DPAD_RIGHT])
	_add_pad_buttons("move_up", [JOY_BUTTON_DPAD_UP])
	_add_pad_buttons("move_down", [JOY_BUTTON_DPAD_DOWN])
	_add_pad_motion("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_pad_motion("move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_pad_motion("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_pad_motion("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_add_key("confirm", [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE])
	_add_pad_buttons("confirm", [JOY_BUTTON_A])
	_add_key("pause", [KEY_ESCAPE, KEY_P])
	_add_pad_buttons("pause", [JOY_BUTTON_START])
	_add_key("help", [KEY_F1, KEY_H])
	_add_pad_buttons("help", [JOY_BUTTON_BACK])
	_add_key("restart", [KEY_R])
	_add_key("title", [KEY_T])
	_add_key("mute", [KEY_M])
	_add_pad_buttons("mute", [JOY_BUTTON_RIGHT_SHOULDER])
	var err: Error = ProjectSettings.save()
	print("BOOTSTRAP-INPUT saved=%s" % str(err))
	quit(1 if err != OK else 0)


func _ensure(action: String) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, DEADZONE)


func _persist(action: String) -> void:
	ProjectSettings.set_setting("input/" + action, {
		"deadzone": DEADZONE,
		"events": InputMap.action_get_events(action),
	})


func _add_key(action: String, keys: Array) -> void:
	_ensure(action)
	for key: Key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		if not InputMap.action_has_event(action, ev):
			InputMap.action_add_event(action, ev)
	_persist(action)


func _add_pad_buttons(action: String, buttons: Array) -> void:
	_ensure(action)
	for button: JoyButton in buttons:
		var ev := InputEventJoypadButton.new()
		ev.button_index = button
		if not InputMap.action_has_event(action, ev):
			InputMap.action_add_event(action, ev)
	_persist(action)


func _add_pad_motion(action: String, axis: JoyAxis, value: float) -> void:
	_ensure(action)
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	if not InputMap.action_has_event(action, ev):
		InputMap.action_add_event(action, ev)
	_persist(action)
