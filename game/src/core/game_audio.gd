class_name GameAudio
extends Node
## 배경음악·효과음. 음원은 모두 게임 오리지널 합성음(tools/gen_audio.py 로 생성)이다.
## 어디서든 GameAudio.play("hit") / GameAudio.music("bus") 처럼 부른다.
## main 이 장면에 하나 붙여 두며, 없으면(단독 테스트 등) 아무 일도 하지 않는다.

const BGM_DIR := "res://assets/audio/bgm/"
const SFX_DIR := "res://assets/audio/sfx/"
const SETTINGS_PATH := "user://settings.json"
const MUSIC_DB := -9.0
const FADE := 0.8
const POOL := 10
const MIN_GAP := 0.045  ## 같은 효과음 연타 간격 하한 (여러 적을 한꺼번에 때릴 때)

## 스테이지 배경 → 배경음악
const THEME_TRACK := {
	"bus": "bus", "backstreet": "backstreet", "facility": "facility",
	"split": "abnormality", "forest": "abnormality", "ruins": "abnormality", "golden": "boss",
	# 스테이지 2: 신나는 곡 (사용자 요청), 2-12 얼어붙은 곳만 긴박한 곡
	"alley10": "stage2", "casino": "stage2", "casino2": "stage2", "casino3": "stage2", "casino_top": "stage2",
	"tunnel": "stage2", "tunnel_lab": "stage2", "toyroom": "stage2", "frozen": "frozen",
	# 스테이지 3 (게임 오리지널 배정): 검문소·마을은 뒷골목 곡, 지하는 환상체 곡, 3-15 최후의 전투는 성스러운 곡 (사용자 요청).
	# 크로머가 변신하면 enemy_db 의 phase_music("holy_corrupt": 약간 타락한 성스러운 곡)으로 바뀐다
	"kcorp_gate": "backstreet", "kalf_road": "backstreet", "kalf_village": "backstreet", "kalf_manor": "backstreet",
	"underground": "abnormality", "last_battle": "holy",
	# 스테이지 4 (게임 오리지널 배정): 연구소는 시설 곡, 로보토미 지부·환상체 방은 환상체 곡, 과거는 도시 곡.
	# 4-18 동백은 '알싸한 꽃향기가 느껴지는' 곡, 4-21 동랑은 '새가 날아가려고 애쓰다 자유를 찾는 것 같은' 곡 (사용자 요청 전용 곡)
	"kcorp_lab": "facility", "kcorp_lab_dark": "facility", "kcorp_lab_ruined": "facility",
	"lobotomy_branch": "abnormality", "brazen_altar": "abnormality", "fairy_grotto": "abnormality", "talisman_hall": "abnormality", "pearl_swamp": "abnormality", "spiral_blood": "abnormality", "karma_gate": "abnormality", "deep_water": "abnormality", "paint_factory": "facility", "umbrella_rain": "abnormality", "heart_forest": "abnormality",
	"the_past": "city", "duel_plaza": "camellia", "spicy_flowers": "camellia", "ego_depth_dusk": "dongrang", "ego_depth_sunset": "dongrang",
	# 도서관 스테이지 1 (다리 위 네온 도시): 도시적인 곡 (사용자 요청)
	"library_bridge": "city",
}
const TRACKS := ["bus", "backstreet", "facility", "abnormality", "boss", "stage2", "frozen", "holy", "holy_corrupt", "city", "camellia", "dongrang"]
## 효과음별 음량(dB)
const SFX := {
	"summon": -8.0, "swing": -6.0, "swing_heavy": -5.0, "hit": -5.0, "enemy_die": -6.0,
	"boss_die": -3.0, "player_hurt": -4.0, "dodge": -8.0, "pickup": -9.0, "heal": -6.0,
	"click": -10.0, "dialog": -14.0, "warn": -12.0, "bus_engine": -3.0, "stage_clear": -4.0,
	"game_over": -4.0, "transform": -4.0, "maracas": -6.0, "freeze": -4.0,
	"card": -7.0, "ego": -4.0, "guard": -5.0, "rewind": -4.0, "book_open": -4.0,
}

static var music_on := true
static var sfx_on := true
static var _inst: GameAudio = null
static var _settings_loaded := false

var current_track := ""
var played: Array[String] = []  ## 최근 재생한 효과음 (테스트 확인용, 최대 64개)
var _a: AudioStreamPlayer
var _b: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _cache := {}
var _last := {}
var _fade_tw: Tween


func _init() -> void:
	name = "GameAudio"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_inst = self
	load_settings()
	_ensure_buses()
	_a = _make_player("Music")
	_b = _make_player("Music")
	for i in POOL:
		_pool.append(_make_player("SFX"))
	_apply_mute()


func _exit_tree() -> void:
	if _inst == self:
		_inst = null
	# 종료할 때 재생 중인 소리를 멈추고 캐시를 비워 리소스가 남지 않게 한다 (7단계 오류 수정)
	for p: AudioStreamPlayer in _pool + [_a, _b]:
		if p:
			p.stop()
			p.stream = null
	_cache.clear()


func _make_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


static func _ensure_buses() -> void:
	for bus_name: String in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus_name)
			AudioServer.set_bus_send(i, "Master")


static func instance() -> GameAudio:
	return _inst if _inst and is_instance_valid(_inst) else null


# ---------------------------------------------------------------- 효과음
## pitch_jitter: 같은 소리가 반복돼도 덜 단조롭게 음 높이를 조금씩 흔든다.
static func play(sfx_name: String, pitch_jitter := 0.06) -> void:
	var a := instance()
	if a:
		a._play(sfx_name, pitch_jitter)


func _play(sfx_name: String, pitch_jitter: float) -> void:
	if not sfx_on or not SFX.has(sfx_name):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last.get(sfx_name, -1.0)) < MIN_GAP:
		return
	_last[sfx_name] = now
	var stream := _load(SFX_DIR + sfx_name + ".wav")
	if stream == null:
		return
	var p := _free_player()
	p.stream = stream
	p.volume_db = SFX[sfx_name]
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()
	played.append(sfx_name)
	if played.size() > 64:
		played.pop_front()


func _free_player() -> AudioStreamPlayer:
	for p: AudioStreamPlayer in _pool:
		if not p.playing:
			return p
	# 모두 재생 중이면 가장 먼저 시작한 것을 끊는다
	var oldest := _pool[0]
	for p: AudioStreamPlayer in _pool:
		if p.get_playback_position() > oldest.get_playback_position():
			oldest = p
	return oldest


func _load(path: String) -> AudioStream:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]


# ---------------------------------------------------------------- 배경음악
static func music(track: String) -> void:
	var a := instance()
	if a:
		a._music(track)


static func music_for_theme(theme_name: String) -> void:
	music(THEME_TRACK.get(theme_name, "backstreet"))


static func stop_music(fade := FADE) -> void:
	var a := instance()
	if a:
		a._stop(fade)


func _music(track: String) -> void:
	if track == current_track and _a.playing:
		return
	var stream := _load(BGM_DIR + track + ".ogg")
	if stream == null:
		return
	if "loop" in stream:
		stream.set("loop", true)
	current_track = track
	# 지금 곡(_a)은 줄이고 새 곡(_b)을 올린다
	var old := _a
	_a = _b
	_b = old
	_a.stream = stream
	_a.volume_db = -40.0
	_a.play()
	_kill_fade()
	_fade_tw = create_tween().set_parallel(true)
	_fade_tw.tween_property(_a, "volume_db", MUSIC_DB, FADE)
	if _b.playing:
		_fade_tw.tween_property(_b, "volume_db", -40.0, FADE)
		_fade_tw.chain().tween_callback(_b.stop)


func _stop(fade: float) -> void:
	current_track = ""
	_kill_fade()
	_fade_tw = create_tween().set_parallel(true)
	for p: AudioStreamPlayer in [_a, _b]:
		if p.playing:
			_fade_tw.tween_property(p, "volume_db", -40.0, maxf(fade, 0.01))
	_fade_tw.chain().tween_callback(func() -> void:
		_a.stop()
		_b.stop())


func _kill_fade() -> void:
	if _fade_tw and _fade_tw.is_valid():
		_fade_tw.kill()


func is_music_playing() -> bool:
	return _a.playing and current_track != ""


# ---------------------------------------------------------------- 설정 (켬/끔, 저장)
static func set_music_on(on: bool) -> void:
	music_on = on
	_apply_mute()
	save_settings()


static func set_sfx_on(on: bool) -> void:
	sfx_on = on
	_apply_mute()
	save_settings()


static func _apply_mute() -> void:
	_ensure_buses()
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), not music_on)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), not sfx_on)


static func load_settings() -> void:
	if _settings_loaded:
		return
	_settings_loaded = true
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	var d: Variant = UpdateChecker.parse_json(f.get_as_text()) if f else null
	if d is Dictionary:
		music_on = bool(d.get("music_on", true))
		sfx_on = bool(d.get("sfx_on", true))
		Gfx.high = bool(d.get("graphics_high", true))


static func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"music_on": music_on, "sfx_on": sfx_on, "graphics_high": Gfx.high}))
