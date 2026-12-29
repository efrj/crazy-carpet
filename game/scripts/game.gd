extends Node
## Crazy Carpet: estados, pontuação, vidas, fases, chefes e salvamento do recorde.

signal score_changed(score: int)
signal hp_changed(hp: int, lives: int)
signal power_changed(power: int)
signal stage_changed(index: int, name: String)
signal boss_show(boss_name: String, hp: int, max_hp: int)
signal boss_hp_changed(hp: int, max_hp: int)
signal boss_hide()
signal banner_asked(text: String, sub: String)
signal hint_asked(text: String)
signal hint_hidden()
signal run_ended(win: bool, score: int, best: int)

const Player := preload("res://scripts/player.gd")
const Enemy := preload("res://scripts/enemy.gd")
const Boss := preload("res://scripts/boss.gd")
const Shot := preload("res://scripts/shot.gd")
const Pickup := preload("res://scripts/pickup.gd")
const Stage := preload("res://scripts/stage.gd")
const Feel := preload("res://scripts/feel.gd")
const Bank := preload("res://scripts/audio_bank.gd")
const Hud := preload("res://scripts/hud.gd")
const Screens := preload("res://scripts/screens.gd")
const EnemyDefs := preload("res://scripts/enemy_defs.gd")
const StageDefs := preload("res://scripts/stage_defs.gd")
const Explosion := preload("res://scripts/explosion.gd")

const VERSION: String = "0.1.1"
const SAVE_PATH: String = "user://crazy_carpet.cfg"
const START_LIVES: int = 3
const KILLS_PER_DROP: int = 6
const MAX_CONTINUES: int = 5
const MAX_ENEMY_SHOTS: int = 60
const MAX_PLAYER_SHOTS: int = 24
const RESTART_ARM_MS: int = 1000

enum State { TITLE, PLAY, BOSS_WARN, BOSS, STAGE_CLEAR, GAME_OVER, WIN }

var state: int = State.TITLE
var score: int = 0
var lives: int = START_LIVES
var best: int = 0
var continues_left: int = MAX_CONTINUES
var _last_record: bool = false
var stage_index: int = 0

var feel: Node
var bank: Node
var hud: CanvasLayer
var screens: CanvasLayer
var player: Area2D

var _world: Node2D
var _actors: Node2D
var stage: Node2D
var _boss: Area2D
var _kills: int = 0
var _phase_timer: float = 0.0
var _paused: bool = false
var guide_beat: int = 99
var guide_left: float = 0.0
var guide_start: Vector2 = Vector2.ZERO
var _p_spawned: bool = false
var _p_collected: bool = false
var _death_tip: bool = false
var _power_tip: bool = false
var _stage_start_score: int = 0
var _run_gen: int = 0
var _restart_armed_msec: int = 0
var _pending_tip: String = ""
var _pending_tip_dur: float = 0.0


func _ready() -> void:
	_load_best()
	var camera := Camera2D.new()
	camera.position = Vector2(640, 360)
	camera.enabled = true
	add_child(camera)
	_world = Node2D.new()
	_world.name = "World"
	_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_world)
	_actors = Node2D.new()
	_actors.name = "Actors"
	_world.add_child(_actors)
	feel = Feel.new()
	feel.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(feel)
	feel.setup(camera)
	bank = Bank.new()
	add_child(bank)
	hud = Hud.new()
	add_child(hud)
	hud.setup(self)
	screens = Screens.new()
	add_child(screens)
	screens.setup(self)
	run_ended.connect(func(win: bool, end_score: int, end_best: int) -> void: screens.show_end(win, end_score, end_best, stage_index))
	hud.set_hud_visible(false)
	_apply_audio_pref()
	bank.play_music("main")
	process_mode = Node.PROCESS_MODE_ALWAYS


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and (state == State.PLAY or state == State.BOSS or state == State.BOSS_WARN):
		set_paused(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mute"):
		toggle_mute()
		return
	if event.is_action_pressed("help") and (state == State.TITLE or _paused):
		screens.toggle_help()
		return
	if _paused:
		if event.is_action_pressed("pause"):
			set_paused(false)
		elif event.is_action_pressed("restart"):
			_ask_restart()
		elif event.is_action_pressed("title"):
			to_title()
		return
	match state:
		State.TITLE:
			if event.is_action_pressed("confirm"):
				start_run()
		State.PLAY, State.BOSS, State.BOSS_WARN:
			if event.is_action_pressed("pause"):
				set_paused(true)
		State.GAME_OVER:
			if event.is_action_pressed("confirm"):
				confirm_continue()
			elif event.is_action_pressed("title"):
				to_title()
		State.WIN:
			if event.is_action_pressed("confirm"):
				start_run()
			elif event.is_action_pressed("title"):
				to_title()


func set_paused(value: bool) -> void:
	if value:
		if _paused:
			return
		_paused = true
		feel.reset()
		get_tree().paused = true
		hud.set_pause_visible(true)
	else:
		_paused = false
		_restart_armed_msec = 0
		get_tree().paused = false
		hud.set_pause_armed(false)
		hud.set_pause_visible(false)


func is_paused() -> bool:
	return _paused


func toggle_mute() -> void:
	var muted: bool = bank.toggle_mute()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("audio", "muted", muted)
	cfg.save(SAVE_PATH)
	hud.set_mute_visible(muted)


# ---------- fluxo ----------

func start_run() -> void:
	set_paused(false)
	score = 0
	lives = START_LIVES
	stage_index = 0
	_death_tip = false
	_power_tip = false
	continues_left = MAX_CONTINUES
	screens.hide_all()
	hud.set_hud_visible(true)
	start_stage(0)


func restartstage() -> void:
	set_paused(false)
	score = _stage_start_score
	score_changed.emit(score)
	screens.hide_all()
	hud.set_hud_visible(true)
	start_stage(stage_index)


func _ask_restart() -> void:
	var now: int = Time.get_ticks_msec()
	if now < _restart_armed_msec:
		_restart_armed_msec = 0
		hud.set_pause_armed(false)
		restartstage()
	else:
		_restart_armed_msec = now + RESTART_ARM_MS
		hud.set_pause_armed(true)


func confirm_continue() -> void:
	if continues_left > 0:
		continue_run()
	else:
		to_title()


func to_title() -> void:
	set_paused(false)
	_run_gen += 1
	_save_best()
	_clear_field()
	if is_instance_valid(stage):
		stage.queue_free()
		stage = null
	if is_instance_valid(player):
		player.queue_free()
		player = null
	state = State.TITLE
	bank.play_music("main")
	boss_hide.emit()
	hint_hidden.emit()
	hud.set_hud_visible(false)
	screens.show_title()


func continue_run() -> void:
	set_paused(false)
	continues_left = maxi(0, continues_left - 1)
	lives = START_LIVES
	score = _stage_start_score
	score_changed.emit(score)
	screens.hide_all()
	hud.set_hud_visible(true)
	start_stage(stage_index)


func start_stage(i: int) -> void:
	stage_index = i
	_run_gen += 1
	_stage_start_score = score
	_clear_field()
	if is_instance_valid(stage):
		stage.active = false
		stage.queue_free()
	if is_instance_valid(player):
		player.queue_free()
		player = null
	stage = Stage.new()
	_world.add_child(stage)
	_world.move_child(stage, 0)
	stage.setup(i, self)
	player = Player.new()
	_world.add_child(player)
	player.setup(self, Vector2(220, 360))
	player.died.connect(_on_player_died)
	player.damaged.connect(func(hp_value: int) -> void: hp_changed.emit(hp_value, lives))
	_kills = 0
	_p_spawned = false
	_p_collected = false
	guide_beat = -1 if i == 0 else 99
	_pending_tip = ""
	boss_hide.emit()
	hint_hidden.emit()
	state = State.PLAY
	stage.active = true
	bank.play_music("main")
	stage_changed.emit(i, String(StageDefs.STAGES[i]["name"]))
	score_changed.emit(score)
	hp_changed.emit(player.hp, lives)
	power_changed.emit(player.power)
	banner_asked.emit(String(StageDefs.STAGES[i]["name"]), "Desvie dos tiros!")


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if state == State.PLAY and stage_index == 0 and is_instance_valid(player):
		_tick_guide(delta)
	if state == State.PLAY and is_instance_valid(stage) and stage.is_time_done() and _boss == null:
		_begin_boss_warn()
	elif state == State.BOSS_WARN or state == State.STAGE_CLEAR:
		_phase_timer -= delta
		if _phase_timer <= 0.0:
			if state == State.BOSS_WARN:
				_spawn_boss()
			else:
				_advancestage()


func _show_beat(index: int, text: String, duration: float) -> void:
	guide_beat = index
	guide_left = duration
	hint_asked.emit(text)


func _hide_beat(next: int) -> void:
	guide_beat = next
	hint_hidden.emit()


func _tick_guide(delta: float) -> void:
	if guide_beat in [0, 1, 2, 3]:
		guide_left -= delta
	match guide_beat:
		-1:
			if stage.clock > 0.5:
				guide_start = player.global_position
				_show_beat(0, "Mova com SETAS ou WASD", 6.0)
		0:
			if player.global_position.distance_to(guide_start) > 60.0 or guide_left <= 0.0:
				_hide_beat(10)
		10:
			if stage.clock >= 4.0:
				_show_beat(1, "Seu tapete atira sozinho — desvie!", 4.0)
		1:
			if guide_left <= 0.0:
				_hide_beat(20)
		20:
			if _p_spawned:
				_show_beat(2, "Pegue o P (até 3!) — dano tira 1 nível", 9.0)
			elif stage.clock >= 25.0:
				_show_beat(3, "Inimigos vêm em grupo — fuja dos tiros COLORIDOS!", 5.0)
		2:
			if _p_collected or guide_left <= 0.0:
				_hide_beat(30)
		30:
			if stage.clock >= 25.0:
				_show_beat(3, "Inimigos vêm em grupo — fuja dos tiros COLORIDOS!", 5.0)
		3:
			if guide_left <= 0.0:
				_hide_beat(99)
				_flush_pending_tip()


func _begin_boss_warn() -> void:
	state = State.BOSS_WARN
	stage.scroll_locked = true
	_phase_timer = 2.5
	var boss_id: String = String(StageDefs.STAGES[stage_index]["boss"])
	bank.play_sfx("warning")
	bank.play_music("boss")
	hint_hidden.emit()
	hud.show_banner("CHEFÃO: " + String(EnemyDefs.BOSSES[boss_id]["name"]), "Fique no meio-esquerda — ESC pausa", 1.2)


func _spawn_boss() -> void:
	state = State.BOSS
	var boss_id: String = String(StageDefs.STAGES[stage_index]["boss"])
	_boss = Boss.new()
	_world.add_child(_boss)
	_boss.setup(boss_id, self, String(StageDefs.STAGES[stage_index]["shot_color"]))
	_boss.died_boss.connect(_on_boss_died)
	_boss.hp_changed.connect(func(hp_value: int, max_hp: int) -> void: boss_hp_changed.emit(hp_value, max_hp))
	boss_show.emit(String(EnemyDefs.BOSSES[boss_id]["name"]), _boss.hp, _boss.max_hp)


func _on_boss_died(boss: Area2D) -> void:
	var tier: Dictionary = feel.tier("boss_die")
	score += int(EnemyDefs.BOSSES[boss.boss_id]["score"])
	score_changed.emit(score)
	Explosion.spawn(_world, boss.global_position, Color("ffe45c"), int(tier["particles"]), 420.0)
	feel.trauma(float(tier["shake"]))
	feel.hit_stop(float(tier["stop"]))
	bank.play_sfx("boss_die")
	boss.despawn()
	_boss = null
	boss_hide.emit()
	_clear_shots()
	for node: Node in get_tree().get_nodes_in_group("enemy"):
		if node != boss and node.has_method("take_damage"):
			node.take_damage(999, (node as Node2D).global_position)
	if stage_index >= 3:
		_win_run()
	else:
		state = State.STAGE_CLEAR
		_phase_timer = 3.0
		var bonus: int = 1000 * (stage_index + 1)
		score += bonus
		score_changed.emit(score)
		bank.play_sting("clear")
		banner_asked.emit("FASE LIMPA!", "Bônus +%d" % bonus)


func _advancestage() -> void:
	start_stage(stage_index + 1)


func _on_player_died() -> void:
	var pos: Vector2 = player.global_position
	Explosion.spawn(_world, pos, Color("ff6b5c"), 28, 340.0)
	player.despawn()
	player = null
	lives -= 1
	hp_changed.emit(0, lives)
	if lives > 0:
		var gen: int = _run_gen
		await get_tree().create_timer(1.5).timeout
		if gen != _run_gen or player != null:
			return
		if state == State.GAME_OVER or state == State.WIN:
			return
		player = Player.new()
		_world.add_child(player)
		player.setup(self, Vector2(220, 360))
		player.power = 1
		player.invuln = float(feel.profile["player"]["respawn_invuln_s"])
		player.died.connect(_on_player_died)
		player.damaged.connect(func(hp_value: int) -> void: hp_changed.emit(hp_value, lives))
		hp_changed.emit(player.hp, lives)
		power_changed.emit(player.power)
		bank.play_sfx("powerup")
		if stage_index == 0 and not _death_tip:
			_death_tip = true
		_tip_or_queue("Dica: fique no meio da tela, há mais espaço para fugir", 5.0)
	else:
		_game_over()


func _show_ephemeral_tip(text: String, duration: float) -> void:
	hint_asked.emit(text)
	await get_tree().create_timer(duration, false).timeout
	hud.hide_hint_matching(text)


func _tip_or_queue(text: String, duration: float) -> void:
	if guide_beat == 99:
		_show_ephemeral_tip(text, duration)
	else:
		_pending_tip = text
		_pending_tip_dur = duration


func _flush_pending_tip() -> void:
	if _pending_tip != "":
		_show_ephemeral_tip(_pending_tip, _pending_tip_dur)
		_pending_tip = ""


func _freeze_field() -> void:
	if is_instance_valid(stage):
		stage.active = false
	_clear_shots()
	feel.reset()
	hud.hide_banner()
	get_tree().paused = true


func _game_over() -> void:
	state = State.GAME_OVER
	bank.stop_music()
	boss_hide.emit()
	hint_hidden.emit()
	_freeze_field()
	_last_record = score > best
	_save_best()
	bank.play_sting("lose")
	run_ended.emit(false, score, best)


func _win_run() -> void:
	state = State.WIN
	_freeze_field()
	bank.play_sting("win")
	boss_hide.emit()
	hint_hidden.emit()
	_last_record = score > best
	_save_best()
	run_ended.emit(true, score, best)


# ---------- API dos atores ----------

func spawn_player_shot(pos: Vector2, vel: Vector2) -> void:
	if get_tree().get_nodes_in_group("player_shot").size() >= MAX_PLAYER_SHOTS:
		return
	var shot: Area2D = Shot.new()
	shot.add_to_group("player_shot")
	_actors.add_child(shot)
	shot.setup(pos, vel, false)


func spawn_enemy_shot(from: Vector2, vel: Vector2, kind: String, shot_gravity: float = 0.0, homing: float = 0.0) -> void:
	if get_tree().get_nodes_in_group("enemy_shot").size() >= MAX_ENEMY_SHOTS:
		return
	var shot: Area2D = Shot.new()
	shot.add_to_group("enemy_shot")
	_actors.add_child(shot)
	shot.setup(from, vel, true, kind)
	shot.shot_gravity = shot_gravity
	shot.homing = homing
	shot._target = player
	bank.play_sfx("enemy_shoot")


func spawn_enemy(type: String, pos: Vector2) -> Area2D:
	var enemy: Area2D = Enemy.new()
	_actors.add_child(enemy)
	enemy.setup(type, pos, self, String(StageDefs.STAGES[stage_index]["shot_color"]))
	return enemy


func count_enemies() -> int:
	return get_tree().get_nodes_in_group("enemy").size()


func player_position() -> Vector2:
	if is_instance_valid(player):
		return player.global_position
	return Vector2(220, 360)


func on_enemy_damaged(_at_pos: Vector2) -> void:
	pass


func on_enemy_killed(enemy: Area2D) -> void:
	var def: Dictionary = EnemyDefs.ENEMIES[enemy.type]
	var tier: Dictionary = feel.tier(String(def["tier"]))
	score += int(def["score"])
	score_changed.emit(score)
	Explosion.spawn(_world, enemy.global_position, Color("ffb35c"), int(tier["particles"]))
	feel.trauma(float(tier["shake"]))
	feel.hit_stop(float(tier["stop"]))
	bank.play_sfx("enemy_die")
	_kills += 1
	if _kills % KILLS_PER_DROP == 0 and player:
		spawn_pickup(enemy.global_position)
	enemy.despawn()


func on_player_hit(pos: Vector2, power_dropped: bool = false) -> void:
	var tier: Dictionary = feel.tier("player_hit")
	Explosion.spawn(_world, pos, Color("ff6b5c"), int(tier["particles"]))
	feel.trauma(float(tier["shake"]))
	feel.hit_stop(float(tier["stop"]))
	bank.play_sfx("player_hit")
	if player:
		power_changed.emit(player.power)
	if power_dropped and stage_index == 0 and not _power_tip:
		_power_tip = true
		_tip_or_queue("Levou dano! Poder caiu — pegue P de novo", 4.0)


func spawn_pickup(pos: Vector2) -> void:
	_p_spawned = true
	_spawn_pickup.call_deferred(pos)


func _spawn_pickup(pos: Vector2) -> void:
	var pickup: Area2D = Pickup.new()
	_actors.add_child(pickup)
	pickup.setup(pos, player)
	pickup.collected.connect(_on_pickup)


func _on_pickup(_pickup: Area2D) -> void:
	if not player:
		return
	_p_collected = true
	var leveled: bool = player.power < 3
	player.power = mini(3, player.power + 1)
	score += 50
	score_changed.emit(score)
	power_changed.emit(player.power)
	bank.play_sfx("powerup" if leveled else "pickup")
	var tier: Dictionary = feel.tier("pickup")
	Explosion.spawn(_world, player.global_position, Color("f5b301"), int(tier["particles"]), 160.0)


func _clear_field() -> void:
	for node: Node in _actors.get_children():
		node.queue_free()
	if is_instance_valid(_boss):
		_boss.queue_free()
	_boss = null
	_clear_shots()


func _clear_shots() -> void:
	for node: Node in get_tree().get_nodes_in_group("enemy_shot"):
		node.despawn()


func _load_best() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best = int(cfg.get_value("game", "best", 0))


func _apply_audio_pref() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK and bool(cfg.get_value("audio", "muted", false)):
		bank.set_muted(true)
		hud.set_mute_visible(true)


func _save_best() -> void:
	if score > best:
		best = score
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("game", "best", best)
	cfg.save(SAVE_PATH)
