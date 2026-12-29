extends SceneTree
## Runner de testes headless: conta falhas e sai com exit code real.
## Uso: godot --headless --path game --script res://tests/test_runner.gd

const Fonts := preload("res://fonts/font_loader.gd")

var passed: int = 0
var failed: int = 0

const EXPECTED_ACTIONS: Array[String] = [
	"move_left", "move_right", "move_up", "move_down",
	"confirm", "pause", "help", "fire",
]


func _initialize() -> void:
	var tests: Array[String] = [
		"test_project_name",
		"test_rendering_method",
		"test_main_scene_loads",
		"test_input_actions",
		"test_fonts_load",
		"test_fonts_packaging",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: nao terminou (runtime error?)" % t)
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: esperado %s, veio %s" % [label, str(expected), str(actual)])


func assert_true(value: bool, label: String) -> void:
	assert_eq(value, true, label)


func test_project_name() -> bool:
	assert_eq(ProjectSettings.get_setting("application/config/name"), "Crazy Carpet", "project_name")
	return true


func test_rendering_method() -> bool:
	assert_eq(
		ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		"gl_compatibility",
		"rendering_method"
	)
	return true


func test_main_scene_loads() -> bool:
	var packed: PackedScene = load("res://scenes/main.tscn")
	assert_true(packed != null, "main_scene_load")
	assert_true(packed.can_instantiate(), "main_scene_instantiable")
	return true


func test_input_actions() -> bool:
	for action: String in EXPECTED_ACTIONS:
		assert_true(InputMap.has_action(action), "has_action:" + action)
		if InputMap.has_action(action):
			assert_true(not InputMap.action_get_events(action).is_empty(), "has_events:" + action)
	return true


func test_fonts_load() -> bool:
	for id: String in ["almendra-bold", "alegreya-sans", "alegreya-sans-bold", "jetbrainsmono-bold", "symbols", "symbols-b"]:
		assert_true(Fonts.get_font(id) != null, "font_load:" + id)
	var body: FontFile = Fonts.get_font("alegreya-sans")
	assert_true(body.fallbacks.size() == 2, "font_fallbacks")
	return true


func test_fonts_packaging() -> bool:
	assert_true(not FileAccess.file_exists("res://fonts/files/.gdignore"), "fonts_no_gdignore")
	assert_true(FileAccess.file_exists("res://fonts/FONT_LICENSES.txt"), "font_licenses")
	return true
