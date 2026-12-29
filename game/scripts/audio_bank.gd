extends Node
## Banco de áudio: buses Music/SFX, músicas em loop, pool de SFX com cooldown.
## Tudo não-posicional (shmup 2D não precisa de listener). Uso:
## var bank := preload("res://scripts/audio_bank.gd").new()

const MUSIC_BUS: String = "Music"
const SFX_BUS: String = "SFX"
const POOL_SIZE: int = 12

const MUSIC_STREAMS: Dictionary = {
	"main": preload("res://assets/audio/music_main.wav"),
	"boss": preload("res://assets/audio/music_boss.wav"),
}
const STING_STREAMS: Dictionary = {
	"win": preload("res://assets/audio/sting_win.wav"),
	"lose": preload("res://assets/audio/sting_lose.wav"),
	"clear": preload("res://assets/audio/sting_clear.wav"),
}
const SFX_STREAMS: Dictionary = {
	"shoot": preload("res://assets/audio/sfx_shoot.wav"),
	"enemy_die": preload("res://assets/audio/sfx_enemy_die.wav"),
	"player_hit": preload("res://assets/audio/sfx_player_hit.wav"),
	"pickup": preload("res://assets/audio/sfx_pickup.wav"),
	"powerup": preload("res://assets/audio/sfx_powerup.wav"),
	"boss_die": preload("res://assets/audio/sfx_boss_die.wav"),
	"ui_confirm": preload("res://assets/audio/sfx_ui_confirm.wav"),
	"warning": preload("res://assets/audio/sfx_warning.wav"),
	"enemy_shoot": preload("res://assets/audio/sfx_enemy_shoot.wav"),
}
## Intervalo mínimo (s) entre dois toques do mesmo SFX: evita rajadas sincronizadas.
const SFX_COOLDOWN: Dictionary = {
	"shoot": 0.06, "enemy_die": 0.05, "player_hit": 0.2, "pickup": 0.08,
	"powerup": 0.2, "boss_die": 0.5, "ui_confirm": 0.05, "warning": 0.4,
	"enemy_shoot": 0.09,
}

var current_music: String = ""
var played_counts: Dictionary = {}

var _music_players: Array[AudioStreamPlayer] = []
var _sting_player: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _rr: int = 0
var _last_play: Dictionary = {}
var _fade_tween: Tween


func _ready() -> void:
	_ensure_buses()
	for id: String in MUSIC_STREAMS:
		_configure_loop(MUSIC_STREAMS[id])
	for i in 2:
		var mp := AudioStreamPlayer.new()
		mp.bus = MUSIC_BUS
		mp.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(mp)
		_music_players.append(mp)
	_sting_player = AudioStreamPlayer.new()
	_sting_player.bus = MUSIC_BUS
	_sting_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_sting_player)
	for i in POOL_SIZE:
		var sp := AudioStreamPlayer.new()
		sp.bus = SFX_BUS
		sp.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(sp)
		_pool.append(sp)


func play_music(id: String) -> void:
	if id == current_music:
		return
	if not MUSIC_STREAMS.has(id):
		push_error("Musica desconhecida: " + id)
		return
	current_music = id
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	for mp: AudioStreamPlayer in _music_players:
		mp.stop()
	var mp: AudioStreamPlayer = _music_players[0]
	mp.stream = MUSIC_STREAMS[id]
	mp.volume_db = -40.0
	mp.play()
	_fade_tween = create_tween()
	_fade_tween.tween_property(mp, "volume_db", 0.0, 0.6)


func stop_music() -> void:
	current_music = ""
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	for mp: AudioStreamPlayer in _music_players:
		mp.stop()


func play_sting(id: String = "win") -> void:
	if not STING_STREAMS.has(id):
		push_error("Sting desconhecido: " + id)
		return
	stop_music()
	_sting_player.stream = STING_STREAMS[id]
	_sting_player.play()


func set_muted(value: bool) -> void:
	AudioServer.set_bus_mute(0, value)


func toggle_mute() -> bool:
	var muted: bool = not AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, muted)
	return muted


func play_sfx(id: String, pitch: float = 1.0) -> void:
	if not SFX_STREAMS.has(id):
		push_error("SFX desconhecido: " + id)
		return
	var now: float = Time.get_ticks_msec() / 1000.0
	if _last_play.has(id) and now - float(_last_play[id]) < float(SFX_COOLDOWN[id]):
		return
	_last_play[id] = now
	played_counts[id] = int(played_counts.get(id, 0)) + 1
	var sp: AudioStreamPlayer = _pool[_rr]
	_rr = (_rr + 1) % POOL_SIZE
	sp.stream = SFX_STREAMS[id]
	sp.pitch_scale = pitch * randf_range(0.97, 1.03)
	sp.play()


## Auditoria pública (resultados, não internos): usada pelos testes.
func audit() -> Dictionary:
	var music_info: Dictionary = {}
	for id: String in MUSIC_STREAMS:
		var w: AudioStreamWAV = MUSIC_STREAMS[id]
		music_info[id] = {"length": w.get_length(), "loop": w.loop_mode == AudioStreamWAV.LOOP_FORWARD}
	var buses: Array[String] = []
	for i in AudioServer.bus_count:
		buses.append(AudioServer.get_bus_name(i))
	var pool_buses: Array[String] = []
	var always: bool = true
	for sp: AudioStreamPlayer in _pool:
		pool_buses.append(sp.bus)
		always = always and sp.process_mode == Node.PROCESS_MODE_ALWAYS
	for mp: AudioStreamPlayer in _music_players:
		always = always and mp.process_mode == Node.PROCESS_MODE_ALWAYS
	return {
		"buses": buses,
		"music": music_info,
		"sfx_ids": SFX_STREAMS.keys(),
		"pool": _pool.size(),
		"pool_buses": pool_buses,
		"master_limiter": _master_has_limiter(),
		"players_always": always and _sting_player.process_mode == Node.PROCESS_MODE_ALWAYS,
	}


func _ensure_buses() -> void:
	for spec: Array in [[MUSIC_BUS, -7.0], [SFX_BUS, -2.0]]:
		var idx: int = AudioServer.get_bus_index(spec[0])
		if idx < 0:
			AudioServer.add_bus()
			idx = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, spec[0])
			AudioServer.set_bus_send(idx, "Master")
		AudioServer.set_bus_volume_db(idx, spec[1])
	if not _master_has_limiter():
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, limiter, 0)


func _master_has_limiter() -> bool:
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, i) is AudioEffectHardLimiter:
			return true
	return false


func _configure_loop(stream: AudioStreamWAV) -> void:
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
