extends SceneTree
## Runner de testes headless: conta falhas e sai com exit code real.
## Uso: godot --headless --path game --script res://tests/test_runner.gd

const Fonts := preload("res://fonts/font_loader.gd")
const Bank := preload("res://scripts/audio_bank.gd")
const Boss := preload("res://scripts/boss.gd")
const Game := preload("res://scripts/game.gd")
const Explosion := preload("res://scripts/explosion.gd")
const Feel := preload("res://scripts/feel.gd")
const EnemyDefs := preload("res://scripts/enemy_defs.gd")
const StageDefs := preload("res://scripts/stage_defs.gd")

var passed: int = 0
var failed: int = 0
var skipped: int = 0
var _audio_done: bool = false
var _gameplay_done: bool = false
var _screens_done: bool = false
var _fixes_done: bool = false
var _fixes2_done: bool = false
var _ship_done: bool = false
var _move_done: bool = false

const EXPECTED_ACTIONS: Array[String] = [
	"move_left", "move_right", "move_up", "move_down",
	"confirm", "pause", "help", "restart", "title", "mute",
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
		"test_feel_unit",
		"test_physics_interp",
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
	await _test_screens()
	if not _screens_done:
		failed += 1
		push_error("FAIL screens: nao terminou (runtime error?)")
	await _test_wave1_fixes()
	if not _fixes_done:
		failed += 1
		push_error("FAIL wave1_fixes: nao terminou (runtime error?)")
	await _test_wave2_fixes()
	if not _fixes2_done:
		failed += 1
		push_error("FAIL wave2_fixes: nao terminou (runtime error?)")
	await _test_ship_fixes()
	if not _ship_done:
		failed += 1
		push_error("FAIL ship_fixes: nao terminou (runtime error?)")
	await _test_movement()
	if not _move_done:
		failed += 1
		push_error("FAIL movement: nao terminou (runtime error?)")
	print("Results: %d passed, %d failed, %d skipped" % [passed, failed, skipped])
	quit(1 if failed > 0 else 0)


func _action_event(action: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	return ev


func _test_screens() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	assert_eq(game.state, 0, "boot_title")
	assert_true(game.screens._title.visible, "title_visible")
	assert_true(not game.hud._top_margin.visible, "hud_hidden_title")
	game._unhandled_input(_action_event("help"))
	assert_true(game.screens._help.visible, "help_toggle_on")
	game._unhandled_input(_action_event("help"))
	assert_true(not game.screens._help.visible, "help_toggle_off")
	game._unhandled_input(_action_event("confirm"))
	await process_frame
	assert_eq(game.state, 1, "confirm_starts_run")
	assert_true(not game.screens._title.visible, "title_hidden_run")
	assert_true(game.hud._top_margin.visible, "hud_visible_run")
	game._unhandled_input(_action_event("pause"))
	assert_true(game.is_paused(), "pause_on")
	var pclock: float = game.stage.clock
	Input.action_press("move_right")
	for i in 10:
		await process_frame
		await physics_frame
	assert_eq(game.stage.clock, pclock, "pause_freezes_clock")
	var px: float = game.player.position.x
	for i in 10:
		await process_frame
		await physics_frame
	assert_eq(game.player.position.x, px, "pause_freezes_player")
	Input.action_release("move_right")
	game._unhandled_input(_action_event("pause"))
	assert_true(not game.is_paused(), "pause_off")
	game.stage.clock = 10.0
	game._unhandled_input(_action_event("pause"))
	game._unhandled_input(_action_event("restart"))
	await process_frame
	assert_true(game.is_paused(), "restart_single_noop")
	assert_eq(game.stage.clock, 10.0, "restart_single_keeps_clock")
	game._unhandled_input(_action_event("restart"))
	await process_frame
	assert_true(not game.is_paused(), "restart_unpauses")
	assert_true(game.stage.clock < 1.0, "restart_resets_clock")
	game.stage.clock = 10.0
	game._unhandled_input(_action_event("pause"))
	var rb: Button = null
	for b: Node in game.hud._pause_box.find_children("*", "Button", true, false):
		if (b as Button).text == "Recomeçar":
			rb = b as Button
	assert_true(rb != null, "restart_button_exists")
	rb.pressed.emit()
	await process_frame
	assert_true(game.stage.clock < 1.0, "restart_button_works")
	game.score = 500
	game._game_over()
	await process_frame
	assert_eq(game.state, 5, "game_over_state")
	assert_true(game.screens._end.visible, "end_visible")
	assert_true(not game.stage.active, "end_freezes_stage")
	assert_true(paused, "end_freezes_tree")
	game._unhandled_input(_action_event("confirm"))
	await process_frame
	assert_eq(game.state, 1, "confirm_continues")
	assert_eq(game.stage_index, 0, "continue_same_stage")
	assert_true(not game.screens._end.visible, "continue_hides_end")
	assert_true(not paused, "continue_unpauses")
	assert_eq(game.score, 0, "continue_resets_score")
	game.hud.set_mute_visible(true)
	assert_true(game.hud._mute.visible, "mute_indicator_on")
	game.hud.set_mute_visible(false)
	assert_true(not game.hud._mute.visible, "mute_indicator_off")
	game.hud.show_hint("A")
	game.hud.hide_hint_matching("B")
	assert_true(game.hud._hint.visible, "hint_match_keeps")
	game.hud.hide_hint_matching("A")
	assert_true(not game.hud._hint.visible, "hint_match_hides")
	assert_true(game.hud._progress.value >= 0.0 and game.hud._progress.value <= 1.0, "progress_bar_range")
	game.to_title()
	await process_frame
	assert_eq(game.state, 0, "back_to_title")
	assert_true(game.screens._title.visible, "title_visible_again")
	game.start_run()
	game._win_run()
	await process_frame
	assert_eq(game.state, 6, "win_state")
	assert_true(game.screens._end.visible, "win_visible")
	game._unhandled_input(_action_event("confirm"))
	await process_frame
	assert_eq(game.state, 1, "win_restarts")
	assert_eq(game.score, 0, "win_fresh_score")
	game.start_stage(1)
	await process_frame
	await process_frame
	assert_eq(get_nodes_in_group("player").size(), 1, "single_player_after_switch")
	assert_eq(get_nodes_in_group("stage").size(), 1, "single_stage_after_switch")
	root.remove_child(game)
	game.free()
	var game2: Node = scene.instantiate()
	root.add_child(game2)
	await process_frame
	game2.start_run()
	await process_frame
	assert_eq(game2.guide_beat, -1, "beat_armed")
	game2.stage.clock = 0.6
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 0, "beat0_move")
	assert_true(game2.hud._hint.visible, "beat0_hint")
	game2.player.position.x += 70.0
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 10, "beat0_done_on_move")
	game2.stage.clock = 4.5
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 1, "beat1_autofire")
	game2.guide_left = -1.0
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 20, "beat1_timeout")
	game2.spawn_pickup(Vector2(600, 400))
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 2, "beat2_pickup")
	game2._on_pickup(null)
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 30, "beat2_collected")
	game2.stage.clock = 25.5
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 3, "beat3_group")
	game2.guide_left = -1.0
	await process_frame
	await process_frame
	assert_eq(game2.guide_beat, 99, "beat3_done")
	root.remove_child(game2)
	game2.free()
	_screens_done = true


func _user_writable() -> bool:
	var probe := ConfigFile.new()
	if probe.save("user://.cc_wtest") != OK:
		return false
	DirAccess.remove_absolute("user://.cc_wtest")
	return true


func _test_movement() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.start_run()
	await process_frame
	var x0: float = game.player.position.x
	Input.action_press("move_right")
	var prev: float = x0
	var exact_count: int = 0
	for i in 6:
		await physics_frame
		var cur: float = game.player.position.x
		var s: float = cur - prev
		prev = cur
		print("move_sample i=%d dx=%.4f" % [i, s])
		if absf(s - 420.0 / 60.0) < 0.01:
			exact_count += 1
	Input.action_release("move_right")
	assert_true(exact_count >= 5, "move_exact_first_step")
	Input.action_press("move_up")
	await physics_frame
	Input.action_release("move_up")
	assert_true(game.player.position.y < 360.0, "move_up_negative_y")
	assert_true(absf(game.player.rotation + 0.2) < 0.01, "tilt_follows_wish")
	root.remove_child(game)
	game.free()
	_move_done = true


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
	assert_true(not InputMap.has_action("fire"), "fire_removed")
	assert_eq(InputMap.action_get_events("help").size(), 3, "help_keys_pad")
	return true


func test_physics_interp() -> bool:
	assert_eq(ProjectSettings.get_setting("physics/common/physics_interpolation"), false, "interp_off")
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
]
const ART_NEAR: Array[String] = [
	"res://assets/art/bg_f1_near.jpg",
	"res://assets/art/bg_f2_near.jpg",
	"res://assets/art/bg_f3_near.jpg",
	"res://assets/art/bg_f4_near.jpg",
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
	for path: String in ART_NEAR:
		var ntex: Texture2D = load(path)
		assert_true(ntex != null, "art_load:" + path)
		if ntex != null:
			assert_true(ntex.get_width() == 1536 and ntex.get_height() == 512, "art_strip:" + path)
	return true


func test_feel_unit() -> bool:
	var feel: Node = Feel.new()
	feel.profile = feel._load_profile()
	feel.hit_stop(0.05)
	assert_eq(Engine.time_scale, 0.05, "stop_freezes")
	feel._process(1.0)
	assert_eq(Engine.time_scale, 1.0, "stop_restores")
	feel.trauma(0.5)
	feel._process(1.0)
	assert_true(feel._trauma <= 0.0, "trauma_decays")
	feel.free()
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
	assert_eq((a["sfx_ids"] as Array).size(), 9, "sfx_count")
	assert_true(bool(a["players_always"]), "players_always")
	assert_eq(Bank.STING_STREAMS.size(), 3, "sting_count")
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
	for sting: String in ["win", "lose", "clear"]:
		bank.play_sting(sting)
		assert_true(true, "sting_play:" + sting)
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
	var score0: int = game.score
	var enemy: Area2D = game.spawn_enemy("scarab", game.player.global_position + Vector2(300, 0))
	for i in 900:
		if not is_instance_valid(enemy):
			break
		await process_frame
	assert_true(not is_instance_valid(enemy), "shots_kill")
	assert_true(game.score > score0, "kill_scores")
	assert_true(int(game.bank.played_counts.get("enemy_die", 0)) > 0, "sfx_enemy_die")
	game.player.power = 1
	game.spawn_pickup(game.player.global_position)
	for i in 30:
		await process_frame
	assert_eq(game.player.power, 2, "pickup_powers")
	assert_true(int(game.bank.played_counts.get("powerup", 0)) > 0, "sfx_powerup")
	game.player.invuln = 0.0
	var php: int = game.player.hp
	game.player.take_hit(null)
	assert_eq(game.player.hp, php - 1, "player_takes_hit")
	assert_true(int(game.bank.played_counts.get("player_hit", 0)) > 0, "sfx_player_hit")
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
	assert_true(int(game.bank.played_counts.get("boss_die", 0)) > 0, "sfx_boss_die")
	root.remove_child(game)
	game.free()
	_gameplay_done = true


func _test_wave1_fixes() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.start_run()
	await process_frame
	assert_true(game.player.invuln > 0.9, "spawn_grace")
	assert_true(load("res://scripts/fade_top.gdshader") != null, "fade_shader_load")
	assert_true(game.stage._strips[1]["sprites"][0].material != null, "near_fade_material")
	game.lives = 2
	game.player.hp = 1
	game.player.invuln = 0.0
	game.player.take_hit(null)
	game.restartstage()
	await create_timer(1.8).timeout
	assert_eq(get_nodes_in_group("player").size(), 1, "respawn_single_gen")
	var genie: Area2D = game.spawn_enemy("genie", Vector2(1100, 400))
	genie.hp = 999
	await create_timer(3.4).timeout
	assert_eq(genie._hops, 1, "genie_one_hop")
	assert_true(not genie._leaving, "genie_stays")
	var diver: Area2D = game.spawn_enemy("parrot", Vector2(600, 830))
	diver._diving = true
	diver._dive_dir = Vector2(0.1, 1.0).normalized()
	for i in 12:
		await process_frame
	assert_true(not is_instance_valid(diver) or diver.is_queued_for_deletion(), "diver_frees_offscreen")
	var boss: Area2D = Boss.new()
	game.get_node("World/Actors").add_child(boss)
	boss.setup("witch", game, "magenta")
	await create_timer(0.4).timeout
	assert_true(boss.position.x > 1050.0 and boss.position.x < 1420.0, "boss_slides_in")
	game.get_node("World/Actors").remove_child(boss)
	boss.free()
	game.toggle_mute()
	assert_true(AudioServer.is_bus_mute(0), "mute_on")
	game.toggle_mute()
	assert_true(not AudioServer.is_bus_mute(0), "mute_off")
	game.score = 777
	game.best = 0
	game.to_title()
	if _user_writable():
		var cfg := ConfigFile.new()
		cfg.load(Game.SAVE_PATH)
		assert_eq(int(cfg.get_value("game", "best", 0)), 777, "title_saves_best")
	else:
		skipped += 1
		print("SKIP title_saves_best: user:// unwritable")
	assert_true(FileAccess.file_exists("res://assets/audio/sting_lose.wav"), "sting_lose_file")
	assert_true(FileAccess.file_exists("res://assets/audio/sting_clear.wav"), "sting_clear_file")
	root.remove_child(game)
	game.free()
	_fixes_done = true


func _test_wave2_fixes() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.start_run()
	await process_frame
	game.score = 500
	game.restartstage()
	assert_eq(game.score, 0, "restart_resets_score")
	game.toggle_mute()
	game._save_best()
	if _user_writable():
		var cfg := ConfigFile.new()
		cfg.load(Game.SAVE_PATH)
		assert_true(bool(cfg.get_value("audio", "muted", false)), "save_keeps_mute")
	else:
		skipped += 1
		print("SKIP save_keeps_mute: user:// unwritable")
	game.toggle_mute()
	var before: int = int(game.bank.played_counts.get("enemy_shoot", 0))
	game.spawn_enemy_shot(Vector2(900, 400), Vector2(-200, 0), "magenta")
	game.spawn_enemy_shot(Vector2(900, 420), Vector2(-200, 0), "magenta")
	assert_eq(int(game.bank.played_counts.get("enemy_shoot", 0)), before + 1, "enemy_shoot_throttled")
	var boom: Node2D = Explosion.spawn(game.get_node("World"), Vector2(600, 400), Color.RED, 8)
	var parts: GPUParticles2D = null
	var flash: Sprite2D = null
	for child: Node in boom.get_children():
		if child is GPUParticles2D:
			parts = child
		if child is Sprite2D:
			flash = child
	assert_true(parts != null and parts.emitting and parts.amount == 8, "explosion_particles")
	assert_true(flash != null and flash.scale.x >= 3.0, "explosion_flash")
	boom.queue_free()
	game.best = 500
	game.score = 500
	game._game_over()
	assert_true(not game.screens._end_record.visible, "tie_no_record")
	game.confirm_continue()
	await process_frame
	assert_eq(game.continues_left, 4, "continue_decrements")
	game.guide_beat = 20
	game.stage.clock = 25.0
	await process_frame
	await process_frame
	assert_eq(game.guide_beat, 3, "guide_time_fallback")
	game.continues_left = 0
	game.lives = 0
	game._game_over()
	assert_true(game.screens._end_primary.text == "Voltar ao título", "no_continue_title")
	game.confirm_continue()
	await process_frame
	assert_eq(game.state, 0, "no_continue_goes_title")
	var strips: Array = game.stage._strips if is_instance_valid(game.stage) else []
	game.start_stage(0)
	await process_frame
	strips = game.stage._strips
	assert_eq(strips.size(), 3, "three_layers")
	assert_true(float(strips[0]["speed"]) < float(strips[1]["speed"]), "mid_faster_than_far")
	assert_true(float(strips[1]["speed"]) < float(strips[2]["speed"]), "near_faster_than_mid")
	assert_eq(InputMap.action_get_events("mute").size(), 2, "mute_key_pad")
	assert_true(FileAccess.file_exists("res://assets/audio/sfx_enemy_shoot.wav"), "enemy_shoot_file")
	root.remove_child(game)
	game.free()
	_fixes2_done = true


func _test_ship_fixes() -> void:
	var swings: Dictionary = {"witch": 70.0, "snake": 0.0, "skull": 40.0, "lips": 110.0}
	for id: String in EnemyDefs.BOSSES:
		var def: Dictionary = EnemyDefs.BOSSES[id]
		var tex: Texture2D = load(String(def["tex"]))
		var half_w: float = tex.get_width() * float(def["scale"]) / 2.0
		var edge: float = float(def["anchor_x"]) + float(swings[id]) + half_w
		assert_true(edge <= 1280.0, "boss_inside:" + id)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.start_run()
	await process_frame
	assert_eq(game.player.z_index, 10, "hero_on_top")
	var guard: Area2D = game.spawn_enemy("scarab", Vector2(1300, 400))
	guard._fire_cd = 0.0
	for i in 6:
		await process_frame
	assert_eq(get_nodes_in_group("enemy_shot").size(), 0, "no_offscreen_fire")
	guard.position.x = 1200.0
	for i in 6:
		await process_frame
	assert_true(get_nodes_in_group("enemy_shot").size() > 0, "onscreen_fires")
	var boss: Area2D = Boss.new()
	game.get_node("World/Actors").add_child(boss)
	boss.setup("skull", game, "cyan")
	boss.take_damage(99999, boss.global_position)
	assert_eq(boss.hp, 0, "boss_hp_clamped")
	game.get_node("World/Actors").remove_child(boss)
	boss.free()
	game.start_stage(3)
	await process_frame
	game._spawn_boss()
	await process_frame
	await process_frame
	game._boss.take_damage(99999, game._boss.global_position)
	await process_frame
	assert_eq(game.state, 6, "f4_kill_wins")
	assert_true(game.screens._end.visible, "win_shown_flow")
	assert_true(game.screens._end_primary.text == "Jogar de novo", "win_replay")
	game._unhandled_input(_action_event("confirm"))
	await process_frame
	assert_eq(game.state, 1, "win_confirm_restarts")
	root.remove_child(game)
	game.free()
	_ship_done = true
