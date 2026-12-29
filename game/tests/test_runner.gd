extends SceneTree
## Runner de testes headless: conta falhas e sai com exit code real.
## Uso: godot --headless --path game --script res://tests/test_runner.gd

const Fonts := preload("res://fonts/font_loader.gd")
const Bank := preload("res://scripts/audio_bank.gd")
const Boss := preload("res://scripts/boss.gd")
const Feel := preload("res://scripts/feel.gd")
const EnemyDefs := preload("res://scripts/enemy_defs.gd")
const StageDefs := preload("res://scripts/stage_defs.gd")

var passed: int = 0
var failed: int = 0
var _audio_done: bool = false
var _gameplay_done: bool = false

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
		"test_art_assets",
		"test_design_tables",
		"test_feel_profile",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: nao terminou (runtime error?)" % t)
	await _test_audio_bank()
	if not _audio_done:
		failed += 1
		push_error("FAIL audio_bank: nao terminou (runtime error?)")
	await _test_gameplay()
	if not _gameplay_done:
		failed += 1
		push_error("FAIL gameplay: nao terminou (runtime error?)")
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


const ART_OPAQUE: Array[String] = [
	"res://assets/art/bg_f1_far.jpg",
	"res://assets/art/bg_f2_far.jpg",
	"res://assets/art/bg_f3_far.jpg",
	"res://assets/art/bg_f4_far.jpg",
]
const ART_KEYED: Array[String] = [
	"res://assets/art/hero.png",
	"res://assets/art/enemy_vulture.png",
	"res://assets/art/enemy_scarab.png",
	"res://assets/art/enemy_genie.png",
	"res://assets/art/enemy_parrot.png",
	"res://assets/art/enemy_automaton.png",
	"res://assets/art/boss_witch.png",
	"res://assets/art/boss_snake.png",
	"res://assets/art/boss_skull.png",
	"res://assets/art/boss_lips.png",
	"res://assets/art/pickup_p.png",
	"res://assets/art/bg_f1_near.png",
	"res://assets/art/bg_f2_near.png",
	"res://assets/art/bg_f3_near.png",
	"res://assets/art/bg_f4_near.png",
]


func test_art_assets() -> bool:
	for path: String in ART_OPAQUE:
		var tex: Texture2D = load(path)
		assert_true(tex != null, "art_load:" + path)
		if tex != null:
			assert_true(tex.get_width() >= 1280 and tex.get_height() >= 640, "art_size:" + path)
	for path: String in ART_KEYED:
		var tex: Texture2D = load(path)
		assert_true(tex != null, "art_load:" + path)
		if tex != null:
			var img: Image = tex.get_image()
			assert_true(img.detect_alpha() != Image.ALPHA_NONE, "art_alpha:" + path)
			assert_true(img.get_pixel(0, 0).a < 0.05, "art_corner:" + path)
			assert_true(img.get_pixel(img.get_width() - 1, 0).a < 0.05, "art_corner_tr:" + path)
	return true


func _test_audio_bank() -> void:
	var bank: Node = Bank.new()
	root.add_child(bank)
	await process_frame
	await process_frame
	var a: Dictionary = bank.audit()
	assert_true("Music" in a["buses"], "bus_music")
	assert_true("SFX" in a["buses"], "bus_sfx")
	assert_true(bool(a["master_limiter"]), "master_limiter")
	assert_eq(int(a["pool"]), 12, "sfx_pool_size")
	for b: String in a["pool_buses"]:
		assert_eq(b, "SFX", "pool_bus_sfx")
	var music: Dictionary = a["music"]
	assert_true(bool(music["main"]["loop"]), "music_main_loop")
	assert_true(bool(music["boss"]["loop"]), "music_boss_loop")
	assert_true(float(music["main"]["length"]) > 10.0, "music_main_length")
	assert_true(float(music["boss"]["length"]) > 10.0, "music_boss_length")
	assert_eq((a["sfx_ids"] as Array).size(), 8, "sfx_count")
	for id: String in Bank.SFX_STREAMS:
		bank.play_sfx(id)
		assert_true(true, "sfx_play:" + id)
	bank.play_music("main")
	await process_frame
	assert_eq(bank.current_music, "main", "music_switch_main")
	bank.play_music("boss")
	assert_eq(bank.current_music, "boss", "music_switch_boss")
	bank.stop_music()
	assert_eq(bank.current_music, "", "music_stop")
	bank.play_sting()
	root.remove_child(bank)
	bank.free()
	_audio_done = true


func test_design_tables() -> bool:
	assert_eq(StageDefs.STAGES.size(), 4, "four_stages")
	for st: Dictionary in StageDefs.STAGES:
		assert_true(EnemyDefs.BOSSES.has(String(st["boss"])), "boss_exists:" + String(st["boss"]))
		assert_true(String(st["shot_color"]) == "magenta" or String(st["shot_color"]) == "cyan", "shot_color")
		var last_t: float = -1.0
		for e: Array in st["timeline"]:
			assert_true(EnemyDefs.ENEMIES.has(String(e[1])), "enemy_exists:" + String(e[1]))
			assert_true(float(e[0]) >= last_t, "timeline_sorted")
			last_t = float(e[0])
	for id: String in EnemyDefs.BOSSES:
		var ttk: float = float(EnemyDefs.BOSSES[id]["hp"]) / (3.0 / 0.16)
		assert_true(ttk > 4.0 and ttk < 15.0, "boss_ttk:" + id)
	return true


func test_feel_profile() -> bool:
	var feel: Node = Feel.new()
	var profile: Dictionary = feel._load_profile()
	feel.free()
	assert_true(profile.has("tiers"), "feel_tiers")
	for id: String in EnemyDefs.ENEMIES:
		assert_true((profile["tiers"] as Dictionary).has(String(EnemyDefs.ENEMIES[id]["tier"])), "tier_enemy:" + id)
	for id: String in EnemyDefs.BOSSES:
		assert_true((profile["tiers"] as Dictionary).has(String(EnemyDefs.BOSSES[id]["tier"])), "tier_boss:" + id)
	assert_true((profile["tiers"] as Dictionary).has("player_hit"), "tier_player_hit")
	assert_true((profile["tiers"] as Dictionary).has("pickup"), "tier_pickup")
	return true


func _test_gameplay() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.start_run()
	await process_frame
	assert_eq(game.state, 1, "run_starts_play")
	var x0: float = game.player.position.x
	Input.action_press("move_right")
	for i in 30:
		await physics_frame
	Input.action_release("move_right")
	assert_true(game.player.position.x > x0 + 50.0, "player_moves_right")
	for i in 30:
		await process_frame
	assert_true(get_nodes_in_group("player_shot").size() > 0, "auto_fire")
	var enemy: Area2D = game.spawn_enemy("vulture", game.player.global_position + Vector2(300, 0))
	var hp0: int = enemy.hp
	for i in 120:
		await process_frame
	assert_true(not is_instance_valid(enemy) or enemy.hp < hp0, "shots_kill")
	game.player.power = 1
	game.spawn_pickup(game.player.global_position)
	for i in 30:
		await process_frame
	assert_eq(game.player.power, 2, "pickup_powers")
	var boss: Area2D = Boss.new()
	game.get_node("World").add_child(boss)
	var boss_dead: Array = [false]
	boss.setup("witch", game, "magenta")
	boss.died_boss.connect(func(_b: Area2D) -> void: boss_dead[0] = true)
	boss.died_boss.connect(game._on_boss_died)
	for i in 200:
		boss.take_damage(1, boss.global_position)
	assert_true(bool(boss_dead[0]), "boss_dies")
	assert_eq(game.state, 4, "stage_clear_state")
	root.remove_child(game)
	game.free()
	_gameplay_done = true
