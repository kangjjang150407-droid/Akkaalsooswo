class_name Enemy
extends CharacterBody2D
## 스테이지 1 공용 적. EnemyDB 정의(key)에 따라 외형·수치·공격 방식이 달라진다.
## 상태: 대기 → 추적 → 공격 예고(빨갛게 깜빡임) → 공격(돌진형은 ATTACK 동안 돌진) → 회복.
## 애니메이션: idle / walk / windup / attack / hurt.

signal died(enemy: Enemy)
signal summoned(minion: Enemy)
## 페이즈 변경(transform_into) 끝: main 이 스테이지의 phase_theme 배경으로 바꾼다
signal phase_changed(enemy: Enemy)

const DETECT_RANGE := 150.0
const LOSE_RANGE := 260.0
const LUNGE_SPEED := 250.0
const LUNGE_TIME := 0.3
const DEVOUR_EXTRA_WINDUP := 0.5  ## 섭취(즉사) 예고를 이만큼 더 길게
const MIMIC_DELAY := 0.35  ## 이단 심문관: 맞은 뒤 모방 반격까지 (게임 오리지널 수치)
const MIMIC_CD := 1.6  ## 이단 심문관: 모방 반격 재발동 대기 (게임 오리지널 수치)
const MIMIC_FRESH_MS := 400  ## 이 시간 안에 쓴 단테 기술만 "자신을 피격한 기술"로 본다
const EXTRA_DAMAGE_MULT := 1.5  ## G사 패잔병 추가 피해 배율 (임시값)
const G_BUFF_STEP := 0.05       ## 노쇠한 G사 부장: 적중마다 G사 아군 받는 피해 -5%
const G_BUFF_MAX_STACK := 5     ## 최대 중첩 (임시 상한: -25%)
const SP_DAMAGE_STEP := 0.004   ## 정신력 1당 주는 피해 ±0.4% (게임 오리지널: 실시간 전투용 해석, ±45 → ±18%)
const SP_MAX := 45
const ENDURE_TAKEN_MULT := 2.0  ## 버티기를 모두 쓴 뒤 받는 피해 +100% (사용자 지정)

enum State { IDLE, CHASE, WINDUP, ATTACK, RECOVER, TRANSFORM, DEAD, STAGGER }
const STAGGER_RATIO := 0.35   ## 보스: 최대 체력의 35% 만큼 피해가 쌓이면 흐트러짐 (게임 오리지널 수치)
const STAGGER_TIME := 3.0     ## 흐트러진 동안 행동 불가
const STAGGER_TAKEN := 1.5    ## 흐트러진 동안 받는 피해 +50%

var _pattern_i := 0  ## pattern: 다음에 쓸 공격 차례
var _move := ""  ## 지금 예고 중인 공격 (pattern 이 없으면 def["attack"])
var _hurt_inflict_cd := 0.0  ## hurt_inflict 재발동 대기
var _mimic_cd := 0.0  ## mimic 재발동 대기
var last_mimic := {}  ## 마지막으로 모방한 단테 기술 (테스트·표시용)
var weapon_turn := 0  ## inflict_cycle: 다음 공격에 쓸 무기 차례
var key := "backstreet_rat"
var def: Dictionary = {}
var display_name := ""
var risk := ""
var radius := 6.0
var max_hp := 34
var karma := 0  ## 업보 (나는 비워내느니 전투)
static var karma_src: Node = null  ## 지금 take_hit 을 부르는 공격자가 적이면 그 적 (없으면 단테)
var _karma_tgt: Node2D = null  ## 나는 비워내느니: 이번에 노리는 대상
var last_karma_target: Node = null  ## 테스트용
var last_bonfire := false  ## 테스트용: 만년 화롯불로 화상이 한 번 더 발동
var hard_dmg := 0.0    ## 고난: 가하는 피해량 +
var hard_taken := 0.0  ## 고난: 받는 피해량 -
var hard_hp := 0.0     ## 고난: 최대 체력 + (변신해도 유지)
var hp := 34
var state := State.IDLE
var rng := RandomNumberGenerator.new()
var g_buff_stacks := 0
var master: Enemy = null       ## 종말 토우 → 자신을 만든 종말 달력
var minions: Array[Enemy] = []
var transformed := false
var always_aggro := false
var dmg_bonus := 0.0   ## 피해량 증가 비율 (콩콩이파 적중 누적, 아이드 지원)
var sp := 0            ## 적 정신력 (철공회 보스 연기 지원)
var _drip_t := 0.0  ## 놋쇠 황소: 파란 액체 방울 간격
var charge := 0  ## 충전 (니코: 진동을 바꿔 쌓음, 1당 피해량 +1%)
const CHARGE_CAP := 20  ## 게임 오리지널 상한
var library_death := false  ## 도서관에서 쓰러지면 노란 빛 조각으로 변해 사라진다 (사용자 지정)
var endure_used := 0   ## 버티기 발동 횟수
var _smoke_t := 2.0
var crow_t := 0.0  ## 오감도 남은 시간
var crow_slow := 0.0
var crow_weaken := 0.0
var crow_expose := 0.0
var stagger := 0.0     ## 쌓인 흐트러짐 피해 (보스만)
var status := {}       ## 인격 카드가 남긴 출혈·파열 {kind: {potency, count}}
var sun_weaken := 0.0  ## 퍼져라!(여우비 히스클리프): 잠깐 주는 피해 감소 (겹치지 않음)
var sun_weaken_t := 0.0
var weaken := 0.0      ## 오티스 '기합': 주는 피해 감소 (누적, 최대 50%)
var chain_t := 0.0     ## 타인의 사슬: 주는 피해 감소 남은 시간
var chain_down := 0.0
var sack_t := 0.0      ## 시체자루: 이동 속도·공격 속도 감소 남은 시간
var sack_slow := 0.0
var harpoon_t := 0.0   ## 작살박이: 이동 속도·공격 속도 감소 남은 시간
var harpoon_slow := 0.0
const SP_HIT_LOSS := 2  ## 맞을 때마다 정신력 -2 (단테와 같은 규칙, 게임 오리지널 — 사용자 선택)
const WEAKEN_CAP := 0.5
const STATUS_COLORS := {"bleed": Color("#e0404a"), "rupture": Color("#4ad8c0"), "burn": Color("#ff8a3a"), "sinking": Color("#5a7ae8"), "tremor": Color("#e8c84a"), "paralysis": Color("#e8e04a")}
const STATUS_NAMES := {"bleed": "출혈", "rupture": "파열", "burn": "화상", "sinking": "침잠", "tremor": "진동", "paralysis": "마비"}
## 마비 (구름 파열 흑운회 와카슈 홍루, 사용자 지정): 수치당 이동·공격 속도·피해량 -5%, 최대 10, 공격·이동마다 -1
const PARALYSIS_STEP := 0.05
const POISE_COLOR := Color("#a8f0e0")
var poise_p := 0  ## 호흡 위력 (걷는 진주: 공격 사용 시 쌓임). 치명타 확률 = 위력 × 5% (단테와 같은 규칙)
var poise_c := 0  ## 호흡 횟수: 치명타가 날 때마다 1 줄고, 0 이 되면 호흡이 사라진다
const PARALYSIS_MAX := 10
const PARALYSIS_MOVE := 16.0  ## 이동 한 번 = 타일 한 칸(16픽셀)을 자기 걸음으로 움직임 (게임 오리지널 해석)
var _para_dist := 0.0
const BURN_TICK := 1.0  ## 적 화상: 1초마다 위력만큼 피해, 횟수 -1 (게임 오리지널)
var _burn_t := BURN_TICK
## 못 (사용자 지정: 특수 출혈. 턴 시작 시 출혈 1을 주고 출혈 횟수가 수치만큼 증가, 턴 종료 시 수치가 절반(소수점 버림)).
## 실시간 해석 (사용자 지정: "턴 시작 = 못을 얻고 5초 뒤"): 못이 박히고 NAIL_TURN 초 뒤 턴 시작 효과,
## 곧이어 턴 종료로 수치 절반 (게임 오리지널: 시작과 종료를 같은 순간에 처리). 못이 남아 있으면 다시 5초 뒤 반복.
const NAIL_TURN := 5.0
const NAIL_CAP := 99
const BURNING_FATE_CAP := 30
const NAIL_COLOR := Color("#b8b4bc")
var nail := 0
## 구더기 (갇힌 구더기, 사용자 지정): 출혈을 거는 공격에 맞으면 +3, 수치가 5 이상이면 그 수치만큼 출혈 횟수로 바뀌고 사라진다
## 서릿발 자국 (사용자 지정): [침잠 상태인 적의 피해 감소, 피격 시 침잠 위력, 피해를 입히면 침잠 위력]
const FROST_TRACE := [0.2, 2, 3]
var _frost_frame := -1
const FROZEN_CRY_SINKING := 3  ## 얼어붙은 아우성 (사용자 지정): 단테가 맞으면 때린 적에게 침잠 위력 3
const MAGGOT_ADD := 3
const MAGGOT_CONVERT := 5
const MAGGOT_COLOR := Color("#e8d070")
var maggot := 0
var _maggot_frame := -1
var _nail_ticking := false  ## 못의 턴 시작 출혈은 공격이 아니므로 구더기를 부르지 않는다
var last_maggot_convert := 0  ## 테스트용
var last_book_nail := 0  ## 테스트용: 못과 망치의 책이 박은 못
## 4번째 성냥불 (특수 화상, 사용자 지정): 위력/횟수 최대 100/4. 화상을 거는 공격에 맞으면 그 공격 끝에 위력 +5 (공격당 1회),
## 횟수가 4가 되면 (위력×횟수+44) 고정 피해를 받고 사라진다.
const MATCH_P_CAP := 100
const MATCH_C_CAP := 4
const MATCH_COLOR := Color("#ff5a1a")
var match_p := 0
var match_c := 0
var _match_frame := -1
var match_vuln := 0.0    ## 분홍욕망 (홍루 E.G.O): 받는 피해 증가 (다시 맞으면 갱신)
func add_pink_vuln(v: float, t: float) -> void:
	pink_vuln = maxf(pink_vuln if pink_vuln_t > 0.0 else 0.0, v)
	pink_vuln_t = t
	queue_redraw()


## 4번째 성냥불(로쟈): 화상을 거는 카드로 받는 피해 증가
var match_vuln_t := 0.0
var seven_vuln := 0.0     ## 뮬리네(세븐 협회 이상): 잠깐 받는 피해 증가 (겹치지 않음)
var seven_vuln_t := 0.0
var last_thorns := 0  ## 테스트용: 가시로 돌려준 피해
var last_self_destruct := 0  ## 테스트용: 자기 파괴로 잃은 체력
var last_self_salvation := 0  ## 테스트용: 자기 구제로 회복한 체력
var pink_vuln := 0.0  ## 분홍욕망 (홍루 E.G.O): 받는 피해 증가
var pink_vuln_t := 0.0
var smirk_t := 0.0  ## 비릿한 웃음 (동랑 2페이즈): 남은 시간 동안 받는 피해 감소
var last_smirk := 0  ## 테스트용: 비릿한 웃음 발동 횟수
var _strong_hit := false  ## 리카르도: 지금 주는 피해가 강력한 공격인가
var last_ricardo := {}  ## 테스트용: 리카르도 마지막 공격 {"extra": 추가 피해, "strong": 강력한 공격이었나}
var _pose_anim := ""  ## 잠깐 덮어쓰는 모션 (리카르도 강력한 공격: charge → slam)
var _pose_t := 0.0
var _strong_center := Vector2.ZERO
var rift := 0  ## 차원 균열 (차원의 틈 W사 이상): 5 이상이 되면 수치만큼 파열로 바뀐다
const RIFT_TO_RUPTURE := 5
const RIFT_COLOR := Color("#a060ff")
var last_match_burst := 0  ## 마지막 4번째 성냥불 폭발 피해 (테스트용)
var _nail_t := 0.0

var _t := 0.0
var _knock := Vector2.ZERO
var _last_floor := Vector2.INF  ## 마지막으로 바닥 위에 있던 위치
var _flash := 0.0
var _wander := Vector2.ZERO
var _wander_t := 0.0
var _hurt_t := 0.0
var _attack_anim_t := 0.0
var _spawn_cd := 0.0
var _lunge_dir := Vector2.RIGHT
var _lunge_hit := false
var _ebony_next := "pierce"
var _sprite: AnimatedSprite2D
var _shadow: Sprite2D
var _shape: CollisionShape2D
var _alert: Label


## 보호막 (여우비: 1600 으로 시작, 사용자 지정). 체력보다 먼저 깎이고 다시 차오르지 않는다 (게임 오리지널 처리).
var shield := 0
var shield_max := 0
var last_brooch_shield := 0  ## 테스트용: 흑단 브로치로 파열이 보호막에 준 피해


## 보호막이 먼저 받아내고 남은 피해를 돌려준다
func _absorb(dmg: int) -> int:
	if shield <= 0 or dmg <= 0:
		return dmg
	var a := mini(shield, dmg)
	shield -= a
	queue_redraw()
	if shield == 0:
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -38), "보호막 파괴!", Color("#8ad8ff"))
		Gfx.burst(get_parent(), global_position + Vector2(0, -10), Color("#8ad8ff"), 16, 80.0, 0.45, 2.0)
	return dmg - a


static func create(enemy_key: String, seed_value: int = 0) -> Enemy:
	var e := Enemy.new()
	e.key = enemy_key
	e.rng.seed = seed_value if seed_value != 0 else randi()
	e._apply_def()
	return e


func _apply_def() -> void:
	def = EnemyDB.get_def(key)
	display_name = def["name"]
	risk = def.get("risk", "")
	radius = def["radius"]
	max_hp = int(round(int(def["hp"]) * (1.0 + hard_hp)))
	hp = max_hp
	shield = int(def.get("shield", 0))
	shield_max = shield
	always_aggro = def.get("boss", false)


func faction() -> String:
	return def.get("faction", "")


## 정신력이 있는가 (사용자 지정: 환상체는 정신력이 없다)
func has_sp() -> bool:
	return faction() != "abnormality"


func is_boss() -> bool:
	return def.get("boss", false)


func _ready() -> void:
	if def.is_empty():
		_apply_def()
	add_to_group("enemies")
	if is_boss():
		add_to_group("bosses")
	collision_layer = 4
	collision_mask = 1 | 4
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_shape = CollisionShape2D.new()
	var circle := CircleShape2D.new()
	_shape.shape = circle
	add_child(_shape)

	_shadow = Sprite2D.new()
	add_child(_shadow)

	_sprite = AnimatedSprite2D.new()
	add_child(_sprite)

	_alert = Label.new()
	_alert.text = "!"
	_alert.label_settings = UiTheme.label_settings(11, Color("#ff5a4a"))
	_alert.visible = false
	add_child(_alert)
	_apply_visual()
	_sprite.play("idle")
	_sprite.frame = rng.randi_range(0, 1)  # 여럿이 같은 박자로 숨쉬지 않게


func _apply_visual() -> void:
	var sf := EnemyArt.frames(def["art"])
	var size := EnemyArt.size_of(def["art"])
	_sprite.sprite_frames = sf
	_sprite.offset = Vector2(0, -size.y / 2.0)
	(_shape.shape as CircleShape2D).radius = maxf(4.0, radius - 1.0)
	_shape.position = Vector2(0, -3)
	var sw := int(radius * 2.0 + 2.0)
	var img := Image.create(sw, 5, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in sw:
		var k := absf((x + 0.5) / sw * 2.0 - 1.0)
		var hgt := 2 if k < 0.7 else 1
		img.fill_rect(Rect2i(x, 2 - hgt / 2, 1, hgt + 1), Color(0, 0, 0, 0.35))
	_shadow.texture = ImageTexture.create_from_image(img)
	_shadow.position = Vector2(0, -1)
	_alert.position = Vector2(-3, -size.y - 10)


func is_alive() -> bool:
	return state != State.DEAD


func _target() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


## 단테 가방에 이 획득 장비가 있는지 (흑단 브로치: 가방에 있으면 효과)
## 거울 던전 E.G.O 기프트를 가졌는지
func _player_gift(id: String) -> bool:
	var p := _target() as Dante
	return p != null and p.gifts.has(id)


func _player_holds(id: String) -> bool:
	var p := _target() as Dante
	return p != null and p.inventory != null and p.inventory.has_relic(id)


func _hazard_parent() -> Node:
	var layer := get_tree().get_first_node_in_group("hazard_layer")
	return layer if layer else get_parent()


func _physics_process(delta: float) -> void:
	if def.get("blue_drip", false) and is_alive():  # 놋쇠 황소: 몸 곳곳에서 정체 불명의 파란 액체가 떨어진다
		_drip_t -= delta
		if _drip_t <= 0.0:
			_drip_t = 0.12 if Gfx.high else 0.3
			var spot := Vector2(rng.randf_range(-radius * 1.6, radius * 1.6), rng.randf_range(-radius * 2.0, -4.0))
			Sparks.burst(get_parent(), global_position + spot, Color("#40c8ff"), 1, 6.0, 18.0, 0.7, Vector2.DOWN, 0.3, 1.2, Vector2(0, 160))
	if state == State.DEAD:
		return
	_flash = maxf(0.0, _flash - delta)
	crow_t = maxf(0.0, crow_t - delta)
	sun_weaken_t = maxf(0.0, sun_weaken_t - delta)
	match_vuln_t = maxf(0.0, match_vuln_t - delta)
	seven_vuln_t = maxf(0.0, seven_vuln_t - delta)
	pink_vuln_t = maxf(0.0, pink_vuln_t - delta)
	smirk_t = maxf(0.0, smirk_t - delta)
	_check_smirk()
	_hurt_inflict_cd = maxf(0.0, _hurt_inflict_cd - delta)
	if sp_regen > 0 and has_sp() and is_alive():  # 제약: 30초마다 정신력 회복
		_sp_regen_t += delta
		if _sp_regen_t >= SP_REGEN_T:
			_sp_regen_t -= SP_REGEN_T
			sp = mini(SP_MAX, sp + sp_regen)
			DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "정신력 +%d" % sp_regen, Color("#8ab0e8"))
	_mimic_cd = maxf(0.0, _mimic_cd - delta)
	if sack_t > 0.0:
		sack_t = maxf(0.0, sack_t - delta)
		if sack_t == 0.0:
			queue_redraw()
	if harpoon_t > 0.0:
		harpoon_t = maxf(0.0, harpoon_t - delta)
		if harpoon_t == 0.0:
			queue_redraw()
	if chain_t > 0.0:
		chain_t = maxf(0.0, chain_t - delta)
		if chain_t == 0.0:
			queue_redraw()
	if nail > 0:  # 못: 얻고 NAIL_TURN 초 뒤 턴 시작(출혈 1, 출혈 횟수 +수치) → 턴 종료(수치 절반)
		_nail_t -= delta
		if _nail_t <= 0.0:
			_nail_turn()
			if not is_alive():
				return
	if status.has("burn"):  # 화상: 일정 시간마다 위력만큼 피해
		_burn_t -= delta
		if _burn_t <= 0.0:
			_burn_t = BURN_TICK
			var twice := int(status["burn"]["count"]) >= 3 and _player_gift("eternal_bonfire")  # 만년 화롯불: 횟수 3 이상이면 1회 더
			_trigger_status("burn")
			if twice and status.has("burn") and is_alive():
				last_bonfire = true
				Gfx.burst(get_parent(), global_position + Vector2(0, -10), Color("#ffb040"), 10, 50.0, 0.4, 1.4)
				_trigger_status("burn")
			if not is_alive():
				return
	_spawn_cd = maxf(0.0, _spawn_cd - delta)
	if def.has("smoke_support"):
		_smoke_t -= delta
		if _smoke_t <= 0.0:
			_smoke_t = float(def.get("smoke_cd", 4.0))
			smoke_support()
	_knock = _knock.move_toward(Vector2.ZERO, 700.0 * delta)
	var target := _target()
	var target_alive: bool = target != null and target.get("alive") == true and not (target.has_method("is_veiled") and target.call("is_veiled"))  # J사 장막: 은신한 단테는 인식하지 못한다
	var to := (target.global_position - global_position) if target else Vector2.ZERO
	var dist := to.length()
	var speed: float = move_speed()
	var act := delta * action_rate()  # 시체자루·작살박이: 공격 속도 감소 (예비 동작·회복이 느려진다)
	var attack: String = def["attack"]

	match state:
		State.IDLE:
			_wander_t -= delta
			if _wander_t <= 0.0:
				_wander_t = rng.randf_range(0.8, 2.0)
				_wander = Vector2.RIGHT.rotated(rng.randf() * TAU) * (0.0 if rng.randf() < 0.4 else 0.4)
			velocity = _wander * speed + _knock
			if target_alive and attack != "none" and (always_aggro or dist < DETECT_RANGE):
				state = State.CHASE
		State.CHASE:
			if not target_alive or (not always_aggro and dist > LOSE_RANGE):
				state = State.IDLE
			elif dist <= _next_range():
				_begin_windup(target, to)
			velocity = (_ai_velocity(target, to, dist, speed) if target_alive else (to.normalized() * speed if dist > 1.0 else Vector2.ZERO)) + _knock
		State.WINDUP:
			velocity = _knock
			_t -= act
			if _t <= 0.0:
				_alert.visible = false
				_release_attack(target, target_alive, to, dist)
		State.ATTACK:  # 거짓 사과 돌진
			_t -= delta
			velocity = _lunge_dir * LUNGE_SPEED
			if not _lunge_hit and target_alive and dist <= float(def["hit_range"]):
				_lunge_hit = true
				EnemyAttackVfx.swing(get_parent(), key, global_position, _lunge_dir, float(def["hit_range"]) + 6.0, is_boss())
				deal_damage(target, def["damage"])
			if _t <= 0.0:
				state = State.RECOVER
				_t = def["recover"]
		State.RECOVER:
			velocity = _knock
			_t -= act
			if _t <= 0.0:
				state = State.CHASE
		State.STAGGER:
			velocity = _knock
			_t -= delta
			if _t <= 0.0:
				state = State.CHASE
				stagger = 0.0
		State.TRANSFORM:
			velocity = Vector2.ZERO
			_t -= delta
			if _t <= 0.0:
				_finish_transform()
	move_and_slide()
	if status.has("paralysis") and (state == State.IDLE or state == State.CHASE):  # 마비: 자기 걸음으로 한 칸 움직일 때마다 -1
		paralysis_walk((velocity - _knock).length() * delta)
	_keep_on_floor()
	_update_visual(to, delta)


## 안전장치: 적이 서로 밀치거나 넉백·돌진으로 벽 속이나 맵 밖으로 빠지면
## 마지막으로 서 있던 바닥(없으면 가장 가까운 바닥)으로 되돌린다.
func _keep_on_floor() -> void:
	var m := get_tree().get_first_node_in_group("level_map") as BackstreetMap
	if m == null or m.floor_count() == 0:
		return
	if m.is_floor(m.cell_at(global_position)):
		_last_floor = global_position
		return
	global_position = _last_floor if _last_floor != Vector2.INF else m.nearest_floor_position(global_position)
	velocity = Vector2.ZERO
	_knock = Vector2.ZERO


## pattern: [[공격 이름, 사거리], ...] 을 차례로 쓴다 (크로머). 없으면 def["attack"] / def["range"].
func _next_move() -> Array:
	if def.has("fish") and fish_cannon_ready():  # 단수어 '혈사포 준비': 대상 출혈 40 이상이면 강력한 공격
		return ["cannon", float(def["fish"]["cannon_range"])]
	if def.has("pattern"):
		var pt: Array = def["pattern"]
		return pt[_pattern_i % pt.size()]
	return [def["attack"], def["range"]]


# ───────────────── 행동 AI (게임 오리지널, 사용자 요청: 적 움직임을 더 지능적으로) ─────────────────
# 쫓는 동안만 쓴다 (예비 동작·공격·회복·흐트러짐은 그대로). 모든 적(보스·환상체 포함)에 적용.
#  1) 예측 추격: 단테의 이동 속도를 보고 앞질러 간다
#  2) 포위·측면: 적마다 정해진 각도로 단테 둘레의 자리를 노리고, 서로 밀어내 한 줄로 몰리지 않는다
#  3) 공격 피하기: 단테가 공격·카드를 쓰는 순간 앞쪽 가까운 적이 일정 확률로 옆·뒤로 비켜선다
#  4) 후퇴·거리 유지: 체력이 25% 아래로 떨어지면 한 번 잠시 물러나고, 사거리가 긴 적은 너무 붙으면 뒤로 뺀다
#  5) 길찾기: 단테나 노리는 자리까지 벽에 막히면 맵 흐름장(BackstreetMap.path_step)을 따라 돌아간다
const AI_LEAD := 0.7          ## 예측 추격: 앞지르는 시간 비율
const AI_LEAD_MAX := 0.6      ## 예측 시간 최대 (초)
const AI_LUNGE_LEAD := 0.6    ## 돌진 조준 예측 비율
const AI_FLANK_FAR := 2.4     ## 사거리 × 이 값보다 멀면 곧장, 가까우면 둘레 자리로
const AI_FLANK_R := 0.7       ## 둘레 자리 반지름 (사거리 비율)
const AI_SEP_R := 26.0        ## 이 거리 안의 다른 적을 밀어낸다
const AI_SEP_W := 0.9
const AI_DODGE_CHANCE := 0.35
const AI_DODGE_CHANCE_BOSS := 0.2
const AI_DODGE_T := 0.22
const AI_DODGE_CD := 2.5
const AI_DODGE_SPEED := 1.7
const AI_RETREAT_HP := 0.25
const AI_RETREAT_T := 1.4
const AI_KITE_RANGE := 70.0   ## 사거리가 이 이상이면 거리 유지형
const AI_KITE_MIN := 0.45     ## 사거리 × 이 값보다 붙으면 뒤로
var _ai_slot := -1.0          ## 둘레 자리 각도 (적마다 다르게)
var _ai_seen_attack := -1
var _ai_dodge_t := 0.0
var _ai_dodge_cd := 0.0
var _ai_dodge_dir := Vector2.ZERO
var _ai_retreat_t := 0.0
var _ai_retreated := false
var _ai_sep := Vector2.ZERO
var _ai_sep_t := 0.0
var last_ai := ""             ## 테스트용: 마지막으로 고른 행동


func _target_velocity(target: Node2D) -> Vector2:
	var v: Variant = target.get("velocity") if target != null else null
	return v if v is Vector2 else Vector2.ZERO


func _ai_velocity(target: Node2D, to: Vector2, dist: float, speed: float) -> Vector2:
	var dt := get_physics_process_delta_time()
	_ai_dodge_t = maxf(0.0, _ai_dodge_t - dt)
	_ai_dodge_cd = maxf(0.0, _ai_dodge_cd - dt)
	_ai_retreat_t = maxf(0.0, _ai_retreat_t - dt)
	if _ai_slot < 0.0:
		_ai_slot = fposmod(float(get_instance_id() % 997) * 2.39996, TAU)  # 황금각으로 퍼뜨린다
	var reach := maxf(20.0, _next_range())
	# 3) 공격 피하기
	var serial: int = int(target.get("attack_serial")) if target.get("attack_serial") != null else 0
	if _ai_seen_attack < 0:
		_ai_seen_attack = serial
	if serial != _ai_seen_attack:
		_ai_seen_attack = serial
		var face: Variant = target.get("facing")
		var in_front: bool = not (face is Vector2) or (face as Vector2).dot(-to.normalized()) > 0.3
		var chance := AI_DODGE_CHANCE_BOSS if is_boss() else AI_DODGE_CHANCE
		if _ai_dodge_cd <= 0.0 and in_front and dist < 70.0 and rng.randf() < chance:
			var side := to.normalized().orthogonal() * (1.0 if rng.randf() < 0.5 else -1.0)
			_ai_dodge_dir = (side - to.normalized() * 0.6).normalized()
			_ai_dodge_t = AI_DODGE_T
			_ai_dodge_cd = AI_DODGE_CD
	if _ai_dodge_t > 0.0:
		last_ai = "dodge"
		return _ai_dodge_dir * speed * AI_DODGE_SPEED
	# 4) 체력이 낮으면 한 번 물러난다
	if not _ai_retreated and hp > 0 and hp < max_hp * AI_RETREAT_HP:
		_ai_retreated = true
		_ai_retreat_t = AI_RETREAT_T
	var sep := _ai_separation(dt)
	if _ai_retreat_t > 0.0:
		last_ai = "retreat"
		return ((-to.normalized()) + sep * AI_SEP_W).normalized() * speed * 0.9
	# 사거리가 긴 적: 너무 붙으면 뒤로 뺀다
	if reach >= AI_KITE_RANGE and dist < reach * AI_KITE_MIN:
		last_ai = "kite"
		return ((-to.normalized()) + sep * AI_SEP_W).normalized() * speed * 0.8
	# 1) 예측 추격 + 2) 포위
	var lead := clampf(dist / maxf(speed, 1.0), 0.0, AI_LEAD_MAX) * AI_LEAD
	var pred := target.global_position + _target_velocity(target) * lead
	var aim := pred
	if dist < reach * AI_FLANK_FAR:
		aim = pred + Vector2.RIGHT.rotated(_ai_slot) * reach * AI_FLANK_R
		last_ai = "flank"
	else:
		last_ai = "chase"
	var dir := aim - global_position
	if dir.length() < 2.0:
		dir = to
	# 5) 길찾기: 노리는 곳까지 벽에 막혀 있으면 흐름장을 따라 벽을 돌아간다
	var step := _ai_path_step(target, aim)
	if step != Vector2.INF:
		dir = step - global_position
		last_ai = "path"
	return (dir.normalized() + sep * AI_SEP_W * (0.4 if last_ai == "path" else 1.0)).normalized() * speed


## 벽에 막혔으면 돌아가는 다음 지점, 아니면 Vector2.INF (0.2초마다 시야를 다시 본다)
var _ai_blocked := false
var _ai_los_t := 0.0


func _ai_path_step(target: Node2D, aim: Vector2) -> Vector2:
	var m := BackstreetMap.current
	if m == null or not is_instance_valid(m) or not m.is_inside_tree():
		return Vector2.INF
	_ai_los_t -= get_physics_process_delta_time()
	if _ai_los_t <= 0.0:
		_ai_los_t = 0.2
		var r := float(radius) * 0.7
		_ai_blocked = not m.clear_line(global_position, aim, r) or not m.clear_line(global_position, target.global_position, r)
	if not _ai_blocked:
		return Vector2.INF
	return m.path_step(global_position, target.global_position)


## 가까운 다른 적에게서 멀어지는 방향 (0.15초마다 다시 계산)
func _ai_separation(dt: float) -> Vector2:
	_ai_sep_t -= dt
	if _ai_sep_t > 0.0:
		return _ai_sep
	_ai_sep_t = 0.15
	var push := Vector2.ZERO
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e == self or not (e is Enemy):
			continue
		var d := global_position - (e as Enemy).global_position
		var l := d.length()
		if l < AI_SEP_R and l > 0.01:
			push += d / l * (1.0 - l / AI_SEP_R)
	_ai_sep = push.limit_length(1.0)
	return _ai_sep


func _next_range() -> float:
	return float(_next_move()[1])


func _begin_windup(target: Node2D, to: Vector2) -> void:
	_move = str(_next_move()[0])
	if def.has("pattern"):
		_pattern_i += 1
	state = State.WINDUP
	_t = def["windup"]
	_alert.visible = true
	if def["attack"] in ["shockwave", "ebony"]:
		GameAudio.play("warn", 0.0)
	if def.get("maraca", false):  # 마리아치: 찰칵찰칵
		GameAudio.play("maracas", 0.08)
	if def["attack"] != "none":  # 예고: 무기 끝에 빛이 모인다
		var cd := to.normalized() if to.length() > 1.0 else Vector2.RIGHT
		var cpos := cd * radius * 1.6
		if key == "g_manager_old":  # 노쇠한 G사 부장: 머리(뿔 사이)에 주황 빛이 모인다
			cpos = Vector2(0, -22)
		EnemyAttackVfx.charge(self, key, cpos, _t, is_boss() or def["attack"] in ["shockwave", "ebony", "smash"])
		if key == "long_legs_fairy":  # 키다리 요정: 클로버를 쥔 손 앞에 초록 빛 구슬이 모인다
			var lv := LongLegsVfx.spawn(self, "charge", global_position, cd, 0.0, _t)
			lv.position = Vector2(-20.0 if cd.x >= 0.0 else 20.0, -62)
	match _move:
		"cannon":  # 단수어 혈사포: 양팔을 벌리고 몸 앞에 붉은 빛이 모인다 (예고를 조금 더 길게, 게임 오리지널)
			_t += float(def["fish"]["cannon_windup"])
			var fd := to.normalized() if to.length() > 1.0 else Vector2.RIGHT
			var cv := DansuVfx.spawn(self, "charge", global_position, fd, 0.0, _t)
			cv.position = Vector2(signf(fd.x if absf(fd.x) > 0.01 else 1.0) * 26.0, -26)
			DamageNumber.spawn(get_parent(), global_position + Vector2(0, -48), "혈사포 준비", Color("#ff3a3a"))
			GameAudio.play("warn", 0.0)
		"karma":  # 나는 비워내느니: 피아식별불가, 업보가 가장 높은 대상을 노린다 (예고: 대상 위 붉은 조준 원)
			_karma_tgt = karma_pick()
			last_karma_target = _karma_tgt
			if _karma_tgt != null:
				RedBuddhaVfx.spawn(_hazard_parent(), "scope", global_position + Vector2(0, -30), _karma_tgt, _t)
				GameAudio.play("warn", 0.0)
		"nail_throw":  # 크로머: 못을 던진다 (예고: 바닥에 일직선 표시)
			var h := EnemyHazard.spawn(_hazard_parent(), self, "line", global_position + Vector2(0, -6), def["damage"], _t)
			h.dir = to.normalized() if to.length() > 1.0 else Vector2.RIGHT
			h.length = 130.0
			h.width = 8.0
			h.color = Color("#f0d060")
			h.fx_kind = "nail"
		"devour":  # 온전한 인간을 꿈꾸는 크로머: 배의 손을 뻗어 끌어당겨 섭취한다
			var h := EnemyHazard.spawn(_hazard_parent(), self, "line", global_position + Vector2(0, -6), def["damage"], _t)
			h.dir = to.normalized() if to.length() > 1.0 else Vector2.RIGHT
			h.length = 90.0
			h.width = 16.0
			h.color = Color("#ff3a3a")
			h.fx_kind = "devour"
			h.hit_method = "_devour"
			_t += DEVOUR_EXTRA_WINDUP  # 즉사기라 예고를 더 길게 (게임 오리지널)
			h.telegraph = _t
			DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "섭취 — 피하세요!", Color("#ff4a4a"))
			GameAudio.play("warn", 0.0)
		"syringe":  # 해킹당한 K사 재생 드론: 대상이 선 자리로 주사를 던진다 (예고: 바닥에 초록 원)
			var at := target.global_position if target else global_position + Vector2.RIGHT * 40.0
			var h := EnemyHazard.spawn(_hazard_parent(), self, "circle", at, def["damage"], _t)
			h.radius = 14.0
			h.color = Color("#6aff3a")
			h.fx_kind = "syringe"
			h.dir = (global_position + Vector2(0, -26) - at).normalized()
			h.length = (global_position + Vector2(0, -26) - at).length()
		"scan":  # K사 드론: 렌즈 빛을 앞으로 길게 비춰 훑는다 (예고: 초록 띠)
			var eye := global_position + Vector2(0, -14)
			var h := EnemyHazard.spawn(_hazard_parent(), self, "line", eye, def["damage"], _t)
			var aim := (target.global_position - eye) if target else to  # 렌즈 높이에서 대상 발치를 향해
			h.dir = aim.normalized() if aim.length() > 1.0 else Vector2.RIGHT
			h.length = float(def["hit_range"])
			h.width = 14.0
			h.color = Color("#5aff3a")
			h.fx_kind = "scan"
		"shockwave":  # 소리를 지르며 퍼지는 충격파: 예고 동안 바닥에 범위 표시
			var h := EnemyHazard.spawn(_hazard_parent(), self, "ring", global_position, def["damage"], _t)
			h.radius = def["hit_range"]
			h.color = Color("#d8d0ff")
			if key == "g_manager_old":  # 노쇠한 G사 부장: 금빛 예고 + 검은 소용돌이 연출
				h.color = Color("#f0a830")
				h.fx_kind = "g_vortex"
		"ebony":
			if _ebony_next == "pierce":  # 덩굴 줄기로 한 명을 집요하게 꿰뚫는다
				var h := EnemyHazard.spawn(_hazard_parent(), self, "line", global_position + Vector2(0, -6), def["damage"], _t)
				h.dir = to.normalized() if to.length() > 1.0 else Vector2.RIGHT
				h.length = 150.0
				h.width = 10.0
				h.color = Color("#7ad86a")
				_ebony_next = "erupt"
			else:  # 바닥에서 덩굴 줄기가 솟아오른다
				var base := target.global_position if target else global_position
				var offs: Array[Vector2] = [Vector2.ZERO, Vector2(30, -14), Vector2(-28, 16), Vector2(6, 30)]
				for o: Vector2 in offs:
					var h := EnemyHazard.spawn(_hazard_parent(), self, "circle", base + o.rotated(rng.randf() * TAU) * (0.0 if o == Vector2.ZERO else 1.0), int(def["damage"]) - 3, _t + 0.15)
					h.radius = 15.0
					h.color = Color("#7ad86a")
				_ebony_next = "pierce"
		"lunge":  # 행동 AI: 예비 동작이 끝날 때 단테가 있을 곳을 읽고 조준
			var aim := to + _target_velocity(target) * minf(float(def["windup"]), 0.8) * AI_LUNGE_LEAD
			_lunge_dir = aim.normalized() if aim.length() > 1.0 else Vector2.RIGHT
		"smash":  # 노예: 곡괭이를 머리 위로 들었다가 앞쪽 바닥을 내려찍는다
			var d := to.normalized() if to.length() > 1.0 else Vector2.RIGHT
			var h := EnemyHazard.spawn(_hazard_parent(), self, "circle", global_position + d * 18.0, def["damage"], _t)
			h.radius = def["hit_range"]
			h.color = Color("#e0a060")
			h.fx_kind = "wither" if key == "withering_dongrang" else "smash"  # 마름: 전용 연출 (DongrangVfx)


var all_seeing_done := false  ## 경멸의 나선: '전부를 보는 시선' 패시브를 이미 썼는가
var last_poise_crit := false  ## 테스트용: 호흡 치명타가 한 번이라도 났는지


## 호흡 얻기 (위력·횟수 최대 99, 단테와 같은 상한)
func gain_poise(p: int, c: int) -> void:
	poise_p = mini(Dante.POISE_CAP, poise_p + p)
	poise_c = mini(Dante.POISE_CAP, poise_c + c)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -38), "호흡 %d/%d" % [poise_p, poise_c], POISE_COLOR)
	queue_redraw()


func _release_attack(target: Node2D, target_alive: bool, to: Vector2, dist: float) -> void:
	_attack_anim_t = 0.25
	if status.has("paralysis"):  # 마비: 공격할 때마다 -1 (이번 공격까지는 마비가 적용된 뒤 줄어든다)
		call_deferred("reduce_paralysis", 1)
	if status.has("bleed"):  # 출혈: 공격할 때마다 위력만큼 피해
		_trigger_status("bleed")
		if not is_alive():
			return
	if def.has("self_poise"):  # 걷는 진주: 공격 사용 시 호흡 위력·횟수 +3 (사용자 지정)
		gain_poise(int(def["self_poise"][0]), int(def["self_poise"][1]))
	if def.has("self_destruct") and not _salvation_on():  # 자기 파괴 (동랑): 공격마다 최대 체력의 2% 를 잃음 (자기 구제 중에는 발동하지 않음)
		var loss := maxi(1, int(round(max_hp * float(def["self_destruct"]))))
		hp = maxi(1, hp - loss)
		last_self_destruct = loss
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -30), "자기 파괴 -%d" % loss, Color("#c84a4a"))
		SelfDestructVfx.spawn(get_parent(), global_position + Vector2(0, -12), false)
		if _phase_due():
			_begin_transform()
			return
	match _move:
		"melee", "nail", "strike":
			if def.has("strong"):  # 리카르도: 사슬 감은 주먹 → 폭발·모피 후려치기 (RicardoPunchVfx), 체력 50% 미만이면 강력한 공격도
				var pd := to.normalized() if to.length() > 1.0 else (Vector2.LEFT if _sprite.flip_h else Vector2.RIGHT)
				RicardoPunchVfx.spawn(get_parent(), global_position, pd, float(def["hit_range"]))
				if target_alive and dist <= float(def["hit_range"]):
					deal_damage(target, def["damage"])
				if float(hp) < float(max_hp) * float(def["strong_below"]):
					ricardo_strong()
			else:
				var sty := {"nail": "nail", "strike": "heavy"}.get(_move, "") as String
				EnemyAttackVfx.swing(get_parent(), key, global_position, to.normalized() if to.length() > 1.0 else (Vector2.LEFT if _sprite.flip_h else Vector2.RIGHT), float(def["hit_range"]), is_boss(), sty)
				if target_alive and dist <= float(def["hit_range"]):
					deal_damage(target, def["damage"])
		"karma":
			karma_strike()
		"cannon":
			fish_cannon(target, to)
		"lunge":
			state = State.ATTACK
			_t = LUNGE_TIME
			_lunge_hit = false
			_attack_anim_t = LUNGE_TIME
			if key == "stray_fox":  # 떠돌이 여우: 청록빛이 하얗게 번지는 돌진 자국이 몸을 따라감 (FoxVfx)
				var fxd := FoxVfx.spawn(self, "dash", global_position, _lunge_dir)
				fxd.position = Vector2(0, -8)
			if key == "dongrang_twist":  # 동랑 (뒤틀림): 돌진 속도선·흙먼지가 몸을 따라감
				var dv := DongrangVfx.spawn(self, "dash", global_position, _lunge_dir, 30.0)
				dv.position = Vector2(0, -4)
			if _move != def["attack"]:  # pattern 의 돌진: 지금 향한 쪽으로
				_lunge_dir = to.normalized() if to.length() > 1.0 else _lunge_dir
				GameAudio.play("warn", 0.0)
			if Gfx.high:  # 돌진 잔상
				Fx.ghosts(get_parent(), _sprite.sprite_frames.get_frame_texture("attack", 0), global_position + _lunge_dir * 16.0, _lunge_dir, Color(EnemyAttackVfx.style_of(key)[1]), 3, 10.0)
			return
		_:
			pass  # 범위 공격은 EnemyHazard 가 판정한다
	state = State.RECOVER
	_t = def["recover"]


## 단수어 '혈사포 준비' (사용자 지정): 대상(단테)의 출혈이 40 이상인가
func fish_cannon_ready() -> bool:
	var pl := _target()
	return pl != null and pl.has_method("status_potency") and int(pl.status_potency("bleed")) >= int(def["fish"]["cannon_at"])


var last_drain := {}  ## 테스트용: 키다리 요정 마지막 적중 {pre_bleed, heal, dmg, mult}
var last_fish := {}  ## 테스트용: 마지막 단수어 적중 {move, mult, bleed_given}


## 단수어 강력한 공격: 붉은 가시 구체를 쏜다. 날아가는 동안 대상이 겨눈 자리에서 벗어나면 빗나간다
func fish_cannon(target: Node2D, to: Vector2) -> void:
	var fd := to.normalized() if to.length() > 1.0 else (Vector2.LEFT if _sprite.flip_h else Vector2.RIGHT)
	var mouth := global_position + Vector2(signf(fd.x if absf(fd.x) > 0.01 else 1.0) * 28.0, -24)
	var aim := target.global_position + Vector2(0, -10) if target != null else mouth + fd * 80.0
	DansuVfx.spawn(get_parent(), "cannon", mouth, aim - mouth, (aim - mouth).length())
	GameAudio.play("swing_heavy", 0.0)
	if target == null:
		return
	var aim_feet := target.global_position
	get_tree().create_timer(DansuVfx.CANNON_FLY, false).timeout.connect(func() -> void:
		if is_alive() and is_instance_valid(target) and target.get("alive") == true and target.global_position.distance_to(aim_feet) <= 22.0:
			_move = "cannon"
			deal_damage(target, def["damage"])
	)


## 업보 (사용자 지정): 수치당 받는 피해 +1%, 108이 되는 즉시 사망
func add_karma(n: int) -> void:
	if n <= 0 or not is_alive():
		return
	karma += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "업보 %d" % karma, Karma.COLOR)
	queue_redraw()
	if karma >= Karma.DEATH:
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -52), "업보 108", Karma.COLOR)
		RedBuddhaVfx.spawn(get_parent(), "karma_death", global_position + Vector2(0, -12))
		hp = 0
		_die()


## 나는 비워내느니: 단테와 다른 적 가운데 업보가 가장 높은 대상 (같으면 무작위)
func karma_pick() -> Node2D:
	var pool: Array = []
	var best := -1
	var cands: Array = []
	var pl := _target()
	if pl != null and pl.get("alive") == true:
		cands.append(pl)
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Enemy and e != self and (e as Enemy).is_alive():
			cands.append(e)
	for c: Node2D in cands:
		var k := int(c.get("karma"))
		if k > best:
			best = k
			pool = [c]
		elif k == best:
			pool.append(c)
	if pool.is_empty():
		return null
	return pool[rng.randi_range(0, pool.size() - 1)]


## 나는 비워내느니 공격: 노린 대상에게 피해, 적중 시 업보 10 (순환하는 업보로 자기 업보도 옮긴다)
func karma_strike() -> void:
	var t := _karma_tgt
	_karma_tgt = null
	if t == null or not is_instance_valid(t) or t.get("alive") == false or (t is Enemy and not (t as Enemy).is_alive()):
		return
	var at := t.global_position + Vector2(0, -10)
	RedBuddhaVfx.spawn(get_parent(), "strike", at)
	var hit := false
	if t is Enemy:
		var en := t as Enemy
		karma_src = self
		var hp0 := en.hp
		en.take_hit(maxi(1, int(round(float(def["damage"]) * damage_mult()))), (en.global_position - global_position).normalized())
		karma_src = null
		hit = en.hp < hp0 or not en.is_alive()
	else:
		hit = deal_damage(t, def["damage"])
	if hit:
		t.call("add_karma", int(def.get("karma_hit", Karma.STEP)))


## 끌어당겨 섭취 (온전한 인간을 꿈꾸는 크로머, 사용자 지정: 즉사 — 피해야 한다).
## 회피 무적이면 빗나간다. 맞으면 단테를 바로 앞까지 끌어당긴 뒤 즉사.
func _devour(target: Node2D) -> void:
	if not is_alive() or target.get("alive") != true or float(target.get("_invuln_t")) > 0.0:
		return
	var to := global_position - target.global_position
	var dest := global_position - to.normalized() * (radius + 10.0)
	target.set("_invuln_t", 0.0)
	var tw := target.create_tween()
	tw.tween_property(target, "global_position", dest, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if is_instance_valid(target) and target.has_method("instant_kill"):
			target.set("_invuln_t", 0.0)  # 붙잡힌 뒤에는 피할 수 없다
			target.instant_kill("섭취!")
	)
	EnemyAttackVfx.hit_player(get_parent(), key, dest + Vector2(0, -10), to.normalized(), true, Color("#ff2a2a"))
	GameAudio.play("hit", 0.0)


## 단테에게 피해를 준다. 회피 무적이면 아무 효과도 없다.
func deal_damage(target: Node, base: int) -> bool:
	if not is_alive() or target == null:
		return false
	var mult := damage_mult()
	var pre_bleed: int = int(target.status_potency("bleed")) if target.has_method("status_potency") else 0  # 이번 공격의 출혈을 걸기 전
	if def.has("bleed_scale") and target.has_method("status_potency"):  # 크로머: 대상 출혈 N 당 피해량 증가
		var bs: Array = def["bleed_scale"]
		mult *= 1.0 + floori(int(target.status_potency("bleed")) / int(bs[0])) * float(bs[1])
	if def.has("curse_tag_dmg") and target.get("curse_tag") != null:  # 마리르: 대상 저주 부적 1당 피해량 +10%
		mult *= 1.0 + int(target.get("curse_tag")) * float(def["curse_tag_dmg"])
	var frost := status.has("sinking") and _player_holds("frost_trace")
	if frost:  # 서릿발 자국: 침잠 상태인 적의 피해 -20%
		mult *= 1.0 - FROST_TRACE[0]
	if def.has("gaze_dmg") and target is Dante:  # 경멸의 나선: 대상에게 전부를 보는 시선이면 +100%, 시선이면 +50%
		var gd: Array = def["gaze_dmg"]
		if (target as Dante).all_seeing > 0:
			mult *= 1.0 + float(gd[0])
		elif (target as Dante).gaze > 0:
			mult *= 1.0 + float(gd[1])
	var fish_cannon_hit := def.has("fish") and _move == "cannon"
	if fish_cannon_hit and target.has_method("status_potency"):  # 단수어 강력한 공격: 대상 출혈 1당 피해량 +10%
		mult *= 1.0 + int(target.status_potency("bleed")) * float(def["fish"]["cannon_per"])
	var crit := poise_c > 0 and poise_p > 0 and rng.randf() < minf(1.0, poise_p * 0.05)
	if crit:  # 호흡 치명타 (단테와 같은 규칙: 확률 위력×5%, 피해 ×1.2, 횟수 -1)
		mult *= Dante.POISE_CRIT
	var dmg := int(round(base * mult))
	var cyc_inf: Array = []
	if def.has("inflict_cycle"):  # K사 적출직: 방패·진압봉을 번갈아 휘두른다 (맞든 안 맞든 다음 무기로)
		var cyc: Array = def["inflict_cycle"]
		cyc_inf = cyc[weapon_turn % cyc.size()]
		weapon_turn += 1
	var extra := rng.randf() < float(def.get("extra_chance", 0.0))
	if extra:  # G사 패잔병: 일정 확률로 추가 피해
		dmg = int(round(dmg * EXTRA_DAMAGE_MULT))
	var add_dmg := 0
	if def.has("extra_ratio"):  # 리카르도: 피해량의 30% (강력한 공격은 100%) 만큼 추가 피해
		var xr := float(def["strong"]["extra_ratio"]) if _strong_hit and def.has("strong") else float(def["extra_ratio"])
		add_dmg = int(round(dmg * xr))
		dmg += add_dmg
	var hit: bool = target.take_damage(dmg, ((target as Node2D).global_position - global_position).normalized())
	if not hit:
		return false
	Karma.transfer(get_tree(), self, target)  # 순환하는 업보
	if crit:
		poise_c -= 1
		if poise_c <= 0:
			poise_p = 0
			poise_c = 0
		last_poise_crit = true
		queue_redraw()
		DamageNumber.spawn(get_parent(), (target as Node2D).global_position + Vector2(0, -46), "호흡 치명타!", POISE_COLOR)
	if _salvation_on():  # 자기 구제 (동랑): 체력 50% 미만이면 공격 적중 시 최대 체력의 10% 회복
		var amt := int(round(max_hp * float(def["self_salvation"][1])))
		last_self_salvation = mini(amt, max_hp - hp)
		heal_self(amt)
		SelfDestructVfx.spawn(get_parent(), global_position + Vector2(0, -12), true)
	if add_dmg > 0:
		last_ricardo = {"extra": add_dmg, "strong": _strong_hit, "dmg": dmg}
		DamageNumber.spawn(get_parent(), (target as Node2D).global_position + Vector2(10, -40), "추가 피해 +%d" % add_dmg, Color("#ff8a5a") if not _strong_hit else Color("#d86aff"))
	if _player_holds("frozen_cry") and target == _target():  # 얼어붙은 아우성: 단테를 때린 적에게 침잠 3
		apply_status("sinking", FROZEN_CRY_SINKING)
	if frost and target == _target():  # 서릿발 자국: 침잠 상태인 적이 피해를 입히면 그 적에게 침잠 위력 3
		apply_status("sinking", int(FROST_TRACE[2]))
	if target.has_signal("challenge_event"):  # 도전 보상 기록 (예: 흑단여왕의 사과에게 맞음)
		target.emit_signal("challenge_event", "hit_by_" + key)
	if extra:
		DamageNumber.spawn(get_parent(), (target as Node2D).global_position + Vector2(0, -34), "추가 피해", Color("#ff8a5a"))
	var st_col := Color(0, 0, 0, 0)
	var st_kind: String = def["inflict"][0] if def.has("inflict") else (cyc_inf[1] if not cyc_inf.is_empty() else "")
	if st_kind != "":
		st_col = STATUS_COLORS.get(st_kind, st_col)
	var tp := (target as Node2D).global_position
	EnemyAttackVfx.hit_player(get_parent(), key, tp + Vector2(0, -10), (tp - global_position).normalized(), is_boss(), st_col)
	if def.has("fish"):  # 단수어 적중 효과 (사용자 지정)
		var fs: Dictionary = def["fish"]
		var given := 0
		if not fish_cannon_hit and target.has_method("add_fish_down"):  # 공격: 대상 피해량 4초간 -60%
			target.add_fish_down(float(fs["down"]), float(fs["down_t"]))
		if rng.randf() < float(fs["chance"]) and target.has_method("apply_status"):  # 50% 확률로 출혈 25 / 강력한 공격은 50
			given = int(fs["cannon_bleed"]) if fish_cannon_hit else int(fs["bleed"])
			_inflict(target, "bleed", given, 1)
		last_fish = {"move": _move, "mult": mult, "bleed_given": given, "dmg": dmg}
	if def.has("interlock_on_hit") and target.has_method("add_interlock"):  # T사 징수직: 맞물리는 피해
		var extra_lock := 0
		if def.has("interlock_tremor") and int(target.status_potency("tremor")) >= int(def["interlock_tremor"][0]):
			target.reduce_status("tremor", int(def["interlock_tremor"][1]))  # 진동 10 이상: 진동 -10, 맞물리는 피해 1 더
			extra_lock = int(def["interlock_tremor"][2])
		target.add_interlock(int(def["interlock_on_hit"]) + extra_lock)
	if def.has("charge_on_hit"):
		charge = mini(CHARGE_CAP, charge + int(def["charge_on_hit"]))
	if _strong_hit and def.has("strong") and target.has_method("apply_status"):  # 리카르도 강력한 공격: 화상·출혈
		for sx: Array in def["strong"]["inflict"]:
			_inflict(target, str(sx[0]), int(sx[1]), int(sx[2]))
	elif def.has("inflict") and target.has_method("apply_status"):  # 적중 시 상태 효과 부여 (사용자 지정)
		var inf: Array = def["inflict"]
		_inflict(target, str(inf[0]), int(inf[1]), int(inf[2]))
	if not _strong_hit and def.has("inflict_extra") and target.has_method("apply_status"):  # 둘 이상의 상태를 함께 부여
		for ex: Array in def["inflict_extra"]:
			_inflict(target, str(ex[0]), int(ex[1]), int(ex[2]))
	if def.has("self_tremor"):  # 니코: 자신에게도 진동, 5 이상이면 모두 충전으로
		var stv: Array = def["self_tremor"]
		apply_status("tremor", int(stv[0]), int(stv[1]))
		var own := int(status["tremor"]["potency"]) if status.has("tremor") else 0
		if own >= int(def.get("tremor_to_charge", 5)):
			charge = mini(CHARGE_CAP, charge + own)
			status.erase("tremor")
			queue_redraw()
			DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "충전 %d" % charge, Color("#7ad8ff"))
	if def.has("move_inflict") and (def["move_inflict"] as Dictionary).has(_move) and target.has_method("apply_status"):  # 신사 요정: 타격 → 진동
		var mi: Array = def["move_inflict"][_move]
		_inflict(target, str(mi[0]), int(mi[1]), int(mi[2]))
	if _move in def.get("move_burst", []) and target.has_method("tremor_burst"):  # 신사 요정: 깔아뭉개기 → 진동 폭발
		target.tremor_burst()
	if def.get("tremor_burst_on_hit", false) and target.has_method("tremor_burst"):  # 출렁임: 진동 폭발
		target.tremor_burst()
	if def.has("tremor_burst_at") and target.has_method("tremor_burst") and int(target.status_potency("tremor")) >= int(def["tremor_burst_at"]):
		target.tremor_burst()  # 장미스패너 해결사: 진동이 일정 이상이면 진동 폭발
	if not cyc_inf.is_empty() and target.has_method("apply_status"):
		_inflict(target, str(cyc_inf[1]), int(cyc_inf[2]), int(cyc_inf[3]))
	if def.get("lifesteal", false):  # 황금빛의 사과/거짓 사과: 적중마다 체력 회복
		heal_self(dmg)
	if def.has("bleed_drain"):  # 키다리 요정: 대상에게 (이번 공격 전부터) 출혈이 있으면 피해량의 40% 회복
		var dr := int(round(dmg * float(def["bleed_drain"]))) if pre_bleed > 0 else 0
		last_drain = {"pre_bleed": pre_bleed, "heal": dr, "dmg": dmg, "mult": mult}
		if dr > 0:
			heal_self(dr)
			LongLegsVfx.spawn(get_parent(), "drain", (target as Node2D).global_position + Vector2(0, -12), (global_position - (target as Node2D).global_position).normalized())
	if def.has("curse_tag_on_hit") and target.has_method("add_curse_tag"):  # 마리르: 붙여진 저주 부적
		target.add_curse_tag(int(def["curse_tag_on_hit"]))
	if def.has("mark_on_hit") and target.has_method("add_mark"):  # 동랑: 텅 빈 징표 / 씨앗 (효과 미정, 수치만)
		var mk: Array = def["mark_on_hit"]
		target.add_mark(str(mk[0]), int(mk[1]))
	if def.has("bloom_on_hit") and target.has_method("add_bloom"):  # 개화 E.G.O::동백: 개화 (5 이상이면 사망)
		target.add_bloom(int(def["bloom_on_hit"]))
	if def.has("ampoule_on_hit") and target.has_method("add_ampoule"):  # 재생 드론: 붕괴 앰플
		target.add_ampoule(int(def["ampoule_on_hit"]))
	if def.has("slow_on_hit") and target.has_method("apply_slow"):  # K사 드론: 이동 속도 감소
		var sl: Array = def["slow_on_hit"]
		target.apply_slow(float(sl[0]), float(sl[1]))
	if def.has("heal_max_pct"):  # 피에르: 적중 시 최대 체력의 일정 비율 회복
		heal_self(maxi(1, int(round(max_hp * float(def["heal_max_pct"])))))
	_on_hit_effects(target)
	if def.get("buff_allies", false):  # 노쇠한 G사 부장: G사 아군 받는 피해 감소
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).faction() == "g_corp" and (e as Enemy).is_alive():
				(e as Enemy).add_g_buff()
	return true


## 주는 피해 배율: 피해량 증가 누적 × 정신력.
## 거울 던전 고난 (사용자 지정): 최대 체력 +, 가하는 피해 +, 받는 피해 -
func apply_hardship(t: Dictionary) -> void:
	hard_dmg = float(t.get("dmg", 0.0))
	hard_taken = float(t.get("taken", 0.0))
	hard_hp = float(t.get("hp", 0.0))
	if hard_hp > 0.0:
		max_hp = int(round(max_hp * (1.0 + hard_hp)))
		hp = max_hp
	# 거울 던전 익스트림 제약 (사용자 지정)
	if int(t.get("shield", 0)) > 0:  # 모든 적에게 보호막 3000
		shield += int(t["shield"])
	skip_stagger = int(t.get("skip_stagger", 0))  # 첫 번째 흐트러짐 구간 삭제
	status_mult = maxi(1, int(t.get("status_mult", 1)))  # 공격으로 거는 상태 부여량 2배
	sp_regen = int(t.get("sp_regen", 0))  # 30초마다 정신력 10 회복


var skip_stagger := 0  ## 제약: 건너뛸 흐트러짐 횟수 (첫 흐트러짐 삭제)
var status_mult := 1   ## 제약: 공격으로 거는 화상·출혈·진동·파열·침잠 부여량 배율
var sp_regen := 0      ## 제약: SP_REGEN_T 초마다 회복하는 정신력
var _sp_regen_t := 0.0
const SP_REGEN_T := 30.0
const STATUS_X2_KINDS := ["burn", "bleed", "tremor", "rupture", "sinking"]


## 공격으로 대상에게 상태를 건다 (제약 '상태 부여 2배'면 다섯 상태의 위력 ×status_mult)
func _inflict(target: Node, kind: String, potency: int, count: int) -> void:
	if status_mult > 1 and kind in STATUS_X2_KINDS:
		potency *= status_mult
	target.apply_status(kind, potency, count)


func damage_mult() -> float:
	var m := (1.0 + dmg_bonus) * (1.0 + hard_dmg) * (1.0 + sp * SP_DAMAGE_STEP) * (1.0 + charge * float(def.get("charge_dmg", 0.0)))
	if crow_t > 0.0:
		m *= 1.0 - crow_weaken
	m *= 1.0 - weaken
	if sun_weaken_t > 0.0:
		m *= 1.0 - sun_weaken
	if chain_t > 0.0:
		m *= 1.0 - chain_down
	m *= 1.0 - paralysis_cut()
	return maxf(0.1, m)


## E.G.O 오감도 디버프 (게임 오리지널 수치): 이동 속도·주는 피해 감소, 받는 피해 증가.
func apply_crow_view(d: Dictionary) -> void:
	if not is_alive():
		return
	crow_t = float(d["duration"])
	crow_slow = float(d["slow"])
	crow_weaken = float(d["weaken"])
	crow_expose = float(d["expose"])


func has_crow_view() -> bool:
	return crow_t > 0.0


## 스테이지 2 적중 효과 (사용자 지정).
## 이단 심문관의 모방 반격: 단테가 쓴 기술의 연출을 그대로 따라 하고, 그 사거리 안이면 피해를 준다.
## 피해 = 자기 공격력 × 기술 배율(1~2.5배로 제한) — 배율 제한은 게임 오리지널.
func mimic_counter(ls: Dictionary) -> bool:
	if not is_alive() or state == State.TRANSFORM or state == State.STAGGER:
		return false
	var pl := _target()
	if pl == null:
		return false
	var p := get_parent()
	var to := pl.global_position - global_position
	var d := to.normalized() if to.length() > 0.01 else Vector2.RIGHT
	var rng_ := clampf(float(ls.get("range", 26.0)), 24.0, 90.0)
	var tint := Color("#ff5a7a")
	match str(ls.get("kind", "basic")):
		"card":
			SinnerSkillVfx.spawn(p, str(ls["sinner"]), global_position, d, rng_)
		"ego":
			Gfx.flash(p, global_position + Vector2(0, -10), tint, 1.4, rng_ / 40.0, 0.5)
			SlashVfx.spawn(p, global_position + Vector2(0, -12) + d * 12.0, d, tint, 36.0)
		_:
			SlashVfx.spawn(p, global_position + Vector2(0, -12) + d * 10.0, d, tint, 28.0)
	EnemyAttackVfx.swing(p, key, global_position + Vector2(0, -10), d, rng_, is_boss())
	GameAudio.play("swing_heavy")
	if to.length() > rng_ + 10.0:
		return false
	var mult := clampf(float(ls.get("mult", 1.0)), 1.0, 2.5)
	return deal_damage(pl, int(round(float(def["damage"]) * mult)))


func _on_hit_effects(target: Node) -> void:
	var p := get_parent()
	var tpos := (target as Node2D).global_position
	if def.has("rend") and target.has_method("apply_status"):  # 네 발 짐승: 갈기갈기 찢음 — 첫 적중 뒤 연달아 할퀴며 출혈을 더 쌓는다
		var rd: Array = def["rend"]
		var dd := (tpos - global_position).normalized()
		for k in int(rd[0]):
			get_tree().create_timer(float(rd[3]) * (k + 1)).timeout.connect(_rend_slash.bind(target, dd, k, rd))
	if def.has("self_dmg_up"):  # 콩콩이파: 적중마다 자기 피해량 증가
		dmg_bonus += float(def["self_dmg_up"])
	if def.has("ally_dmg_up"):  # 아이드: 적중 시 아군 피해량 증가
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and e != self and (e as Enemy).is_alive():
				(e as Enemy).dmg_bonus += float(def["ally_dmg_up"])
		DamageNumber.spawn(p, global_position + Vector2(0, -34), "아군 피해량 +%d%%" % int(round(float(def["ally_dmg_up"]) * 100)), Color("#f0c060"))
	if def.has("target_dmg_down") and target.has_method("add_damage_down"):  # 마리아치: 대상 피해량 감소
		target.add_damage_down(float(def["target_dmg_down"]))
	if def.has("target_sp_down") and target.has_method("set_sp"):  # 철공회 조직원: 대상 정신력 감소
		if target.has_method("take_sp_damage"):
			target.take_sp_damage(int(def["target_sp_down"]))
		else:
			target.set_sp(int(target.get("sp")) - int(def["target_sp_down"]))
		DamageNumber.spawn(p, tpos + Vector2(10, -40), "정신력 -%d" % int(def["target_sp_down"]), Color("#8ab0e8"))
	if def.has("bleed_execute") and target.has_method("take_fixed_damage"):  # 귀도: 출혈이 쌓이면 못을 박아 고정 피해
		var be: Array = def["bleed_execute"]
		var pot := int(target.status_potency("bleed"))
		if pot >= int(be[0]):
			var fd := int(round(pot * float(be[1])))
			target.take_fixed_damage(fd, Enemy.STATUS_COLORS["bleed"])
			DamageNumber.spawn(p, tpos + Vector2(0, -46), "못 박기!", Color("#ff4a4a"))
			EnemyAttackVfx.hazard(p, "line", tpos + Vector2(0, -34), Color("#ff3a3a"), 8.0, Vector2.DOWN, 30.0)
	if def.get("freeze_hit", false) and target.has_method("add_freeze_hit"):  # 얼어버린 노예·깨어난 이웃
		target.add_freeze_hit()


## 철공회 보스: 연기를 뿜어 주변 철공회 아군의 정신력을 올린다.
func smoke_support() -> int:
	if not is_alive():
		return 0
	var amount := int(def["smoke_support"])
	var reach := float(def.get("smoke_range", 170.0))
	var n := 0
	var p := get_parent()
	for k in 4:
		HitSpark.spawn(p, global_position + Vector2(rng.randf_range(-12, 12), -radius * 3.0 - rng.randf_range(0, 10)))
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		var en := e as Enemy
		if en == null or en == self or not en.is_alive() or en.faction() != faction():
			continue
		if en.global_position.distance_to(global_position) > reach:
			continue
		if not en.has_sp():
			continue
		en.sp = mini(SP_MAX, en.sp + amount)
		DamageNumber.spawn(p, en.global_position + Vector2(0, -30), "정신력 +%d" % amount, Color("#8ab0e8"))
		n += 1
	return n


## 보스 흐트러짐: 쌓인 피해가 기준을 넘으면 잠시 무방비 (설계서 4.2 '흐트러짐', 실시간 해석).
func _begin_stagger() -> void:
	if skip_stagger > 0:  # 제약: 첫 흐트러짐 구간 삭제 — 이번 구간은 흐트러지지 않고 게이지만 비운다
		skip_stagger -= 1
		stagger = 0.0
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -38), "흐트러짐 무효", Color("#a0a0b0"))
		return
	state = State.STAGGER
	_t = STAGGER_TIME
	_alert.visible = false
	stagger = max_hp * STAGGER_RATIO
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -38), "흐트러짐!", Color("#f0d060"))
	GameAudio.play("warn", 0.0)


func is_staggered() -> bool:
	return state == State.STAGGER


func stagger_ratio() -> float:
	return clampf(stagger / maxf(1.0, max_hp * STAGGER_RATIO), 0.0, 1.0)


func add_g_buff() -> void:
	if g_buff_stacks < G_BUFF_MAX_STACK:
		g_buff_stacks += 1


## 잭: 피에르가 쓰러지면 정신력이 떨어진다 (def "grieve": [대상 적 키, 감소량])
func _notify_grieve() -> void:
	if not is_inside_tree():
		return
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		var en := e as Enemy
		if en == null or en == self or not en.is_alive() or not en.def.has("grieve"):
			continue
		var g: Array = en.def["grieve"]
		if str(g[0]) != key:
			continue
		if not en.has_sp():
			continue
		en.sp = maxi(-SP_MAX, en.sp - int(g[1]))
		DamageNumber.spawn(get_parent(), en.global_position + Vector2(0, -30), "정신력 -%d" % int(g[1]), Color("#8ab0e8"))


func heal_self(amount: int) -> void:
	if amount <= 0 or not is_alive():
		return
	hp = mini(max_hp, hp + amount)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -26), "+%d" % amount, Color("#7bd88f"))


## 자기 구제 (동랑, 사용자 지정): 체력이 50% 미만인 동안
## 맞을 때 잃는 정신력. 구인회 (동랑 2페이즈): 이상의 E.G.O·카드에 맞으면 -2 대신 -5.
func _hit_sp_loss() -> int:
	if def.has("guinhoe"):
		var pl := _target()
		if pl and pl.has_method("hit_sinner") and str(pl.call("hit_sinner")) == str(def["guinhoe"][0]):
			return int(def["guinhoe"][1])
	return SP_HIT_LOSS


## 비릿한 웃음 (동랑 2페이즈): 정신력이 최솟값이 되면 0으로 돌아오고 3초간 받는 피해 -20%.
func _check_smirk() -> void:
	if not def.has("smirk") or sp > -SP_MAX or not is_alive():
		return
	sp = 0
	smirk_t = float(def["smirk"][0])
	last_smirk += 1
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "비릿한 웃음", Color("#c8a0a0"))
	SmirkVfx.spawn(self, Vector2(0, -14), smirk_t)


func _salvation_on() -> bool:
	return def.has("self_salvation") and float(hp) < float(max_hp) * float(def["self_salvation"][0])


## 받는 피해 배율: 단단한 껍질(흑단여왕의 사과), G사 부장의 피해 감소 중첩.
func damage_taken_mult() -> float:
	var m := float(def.get("defense", 1.0)) * (1.0 - G_BUFF_STEP * g_buff_stacks) * maxf(0.1, 1.0 - hard_taken) * (1.0 + karma * Karma.DMG_PER)
	if def.has("endure") and endure_used >= int(def["endure"]):  # 버티기를 다 쓰면 받는 피해 +100%
		m *= ENDURE_TAKEN_MULT
	if state == State.STAGGER:
		m *= STAGGER_TAKEN
	if crow_t > 0.0:
		m *= 1.0 + crow_expose
	if seven_vuln_t > 0.0:  # 뮬리네: 5초간 받는 피해 +10%
		m *= 1.0 + seven_vuln
	if pink_vuln_t > 0.0:  # 분홍욕망: 10초간 받는 피해 +50%
		m *= 1.0 + pink_vuln
	if smirk_t > 0.0:  # 비릿한 웃음: 3초간 받는 피해 -20%
		m *= 1.0 - float(def["smirk"][1])
	return m


func current_anim() -> String:
	return _sprite.animation


func _pick_anim() -> String:
	if _pose_t > 0.0 and state != State.STAGGER and state != State.TRANSFORM and _sprite.sprite_frames.has_animation(_pose_anim):
		return _pose_anim
	if _hurt_t > 0.0 or state == State.TRANSFORM or state == State.STAGGER:
		return "hurt"
	match state:
		State.WINDUP:
			return "windup"
		State.ATTACK:
			return "attack"
		State.RECOVER:
			return "attack" if _attack_anim_t > 0.0 else "idle"
	return "walk" if velocity.length() > 8.0 else "idle"


func _update_visual(to: Vector2, delta: float) -> void:
	_hurt_t = maxf(0.0, _hurt_t - delta)
	_attack_anim_t = maxf(0.0, _attack_anim_t - delta)
	_pose_t = maxf(0.0, _pose_t - delta)
	var anim := _pick_anim()
	if _sprite.animation != anim:
		_sprite.play(anim)
	if state == State.ATTACK:
		_sprite.flip_h = _lunge_dir.x < 0.0
	elif absf(to.x) > 1.0 and state != State.RECOVER and def["attack"] != "none":
		_sprite.flip_h = to.x < 0.0
	if _flash > 0.0:
		_sprite.modulate = Color(3, 3, 3, 1)
	elif state == State.TRANSFORM:
		var blink := int(_t * 20.0) % 2 == 0
		_sprite.modulate = Color(2.2, 1.9, 0.6, 1) if blink else Color(0.7, 0.9, 0.5, 1)
	elif state == State.STAGGER:
		_sprite.modulate = Color(0.75, 0.75, 1.15, 1)
	elif crow_t > 0.0:  # 오감도: 잿빛으로 바랜다
		_sprite.modulate = Color(0.62, 0.62, 0.7, 1)
	elif state == State.WINDUP:
		var blink := int(_t * 16.0) % 2 == 0
		_sprite.modulate = Color(1.6, 0.6, 0.6, 1) if blink else Color(1, 1, 1, 1)
	else:
		_sprite.modulate = Color(1, 1, 1, 1)


func take_hit(amount: int, dir: Vector2) -> void:
	if state == State.DEAD or state == State.TRANSFORM:
		return
	var pl0 := _target() as Dante
	if pl0 != null and pl0.skill_ctx != "" and pl0.skill_burns:  # 편광·불빛꽃: 화상을 거는 공격의 피해량
		amount = maxi(1, int(round(amount * pl0.burn_gift_mult(self))))
	var before := hp + shield
	_take_hit_inner(amount, dir)
	if karma_src == null and pl0 != null and pl0.gifts.has("ash_coat"):  # 잿빛 코트: 이번 공격에 맞은 적·피해를 단테가 모은다
		pl0.coat_record(self, maxi(0, before - (hp + shield)))
	Karma.transfer(get_tree(), karma_src if karma_src != null else pl0, self)  # 순환하는 업보
	if pl0 != null and pl0.skill_ctx != "" and pl0.skill_burns and is_alive() and pl0.gifts.has("scorch_plume"):  # 작열우모
		pl0.plume_hit(self)
	if pl0 != null and pl0.skill_ctx != "" and is_alive() and pl0.gifts.has("flame_shard"):  # 불꽃의 편린 (카드·E.G.O 적중)
		pl0.flame_shard_hit(self)


func _take_hit_inner(amount: int, dir: Vector2) -> void:
	if status.has("sinking") and _frost_frame != Engine.get_process_frames() and _player_holds("frost_trace"):  # 서릿발 자국: 침잠 상태인 적이 맞으면 침잠 위력 2 (공격당 한 번)
		_frost_frame = Engine.get_process_frames()
		apply_status("sinking", int(FROST_TRACE[1]))
	var dmg := maxi(1, int(round(amount * damage_taken_mult())))
	var pl := _target() as Dante
	var pinv: Inventory = pl.inventory if pl != null else null
	if Crafting.has_equipped(pinv, "s_brigandine") and float(hp) < float(max_hp) * float(ItemDB.get_item("s_brigandine")["low_hp_bonus"][0]):
		# S사 두정갑: 대상의 체력이 1% 미만이면 가하는 피해량 +100% (다른 장비 피해 증가와 더한다)
		var base := 1.0 + pl.equip_dealt_up()
		dmg = maxi(1, int(round(dmg * (base + float(ItemDB.get_item("s_brigandine")["low_hp_bonus"][1])) / base)))
	var shielded := shield > 0
	hp = maxi(0, hp - _absorb(dmg))
	if pl != null and pl.inventory != null and pl.inventory.has_relic("awe"):  # 경외심: 공격 적중 시 피해량 +1% 누적, 정신력 피해 1
		pl.awe_stacks += 1
		if has_sp():
			sp = maxi(-SP_MAX, sp - 1)
	if def.has("gaze_on_hit") and pl != null:  # 경멸의 나선 '경멸과 시선': 피격 시 때린 적에게 시선 1
		pl.add_gaze(int(def["gaze_on_hit"]))
	if def.has("all_seeing_at") and not all_seeing_done and hp > 0 and float(hp) <= max_hp * float(def["all_seeing_at"]) and pl != null:
		all_seeing_done = true  # '전부를 보는 시선': 체력 30% 이하 → 시선 제거, 모든 적(단테)에게 전부를 보는 시선
		pl.give_all_seeing()
		SpiralVfx.spawn(get_parent(), "awaken", global_position + Vector2(0, -24))
	if Crafting.has_equipped(pinv, "x_club"):  # X사 합금 몽둥이: 피해량의 99% 만큼 흐트러짐 피해
		add_stagger(dmg * float(ItemDB.get_item("x_club")["stagger_ratio"]))
	if def.has("thorns"):  # 가시 (동백 1페이즈 50%, 떠돌이 여우 60%): 받은 피해(보호막에 막힌 것 포함)를 비율만큼 때린 단테에게 돌려줌
		var th := _target()
		var back := int(round(dmg * float(def["thorns"])))
		last_thorns = back
		if th and th.has_method("thorn_damage") and back > 0:
			th.call("thorn_damage", back, global_position)
	_knock = dir * 150.0 * (1.0 - float(def.get("knock_resist", 0.0)))
	_flash = 0.08
	_hurt_t = 0.15 * (1.0 - float(def.get("knock_resist", 0.0)) * 0.7)
	var fx := get_parent()
	DamageNumber.spawn(fx, global_position + Vector2(0, -16), str(dmg), Color("#8ad8ff") if shielded else (Color("#ffe08a") if dmg >= amount else Color("#b8c0c8")))
	HitSpark.spawn(fx, global_position + Vector2(0, -10), Color(1, 0.85, 0.5), dir, clampf(0.9 + dmg / 40.0, 0.9, 1.8))
	if Gfx.high:  # 6단계 애니메이션: 맞으면 찌그러졌다가 돌아온다
		_sprite.scale = Vector2(1.18, 0.84)
		create_tween().tween_property(_sprite, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	GameAudio.play("hit")
	if has_sp():
		sp = maxi(-SP_MAX, sp - _hit_sp_loss())
		_check_smirk()
	if state == State.IDLE and def["attack"] != "none":
		state = State.CHASE
	if def.has("hurt_inflict") and hp > 0 and _hurt_inflict_cd <= 0.0:  # 온전한 인간을 꿈꾸는 크로머: 맞으면 때린 쪽에 출혈
		var hi: Array = def["hurt_inflict"]
		var hp_pl := _target()
		if hp_pl and hp_pl.has_method("apply_status"):
			hp_pl.apply_status(hi[0], int(hi[1]), int(hi[2]))
			_hurt_inflict_cd = float(hi[3])
	if def.get("mimic", false) and hp > 0 and _mimic_cd <= 0.0:  # 나아가려 하는 이단 심문관: 자신을 피격한 기술을 모방해 반격
		var mp := _target()
		if mp and "last_skill" in mp:
			var ls: Dictionary = mp.get("last_skill")
			if not ls.is_empty() and Time.get_ticks_msec() - int(ls.get("t", 0)) <= MIMIC_FRESH_MS:
				_mimic_cd = MIMIC_CD
				last_mimic = ls.duplicate()
				DamageNumber.spawn(fx, global_position + Vector2(0, -44), "모방: " + str(ls["name"]), Color("#ff5a7a"))
				get_tree().create_timer(MIMIC_DELAY).timeout.connect(mimic_counter.bind(last_mimic))
	if is_boss() and state != State.STAGGER and hp > 0:
		stagger += dmg
		if stagger >= max_hp * STAGGER_RATIO:
			_begin_stagger()
	if hp == 0 and def.has("endure") and endure_used < int(def["endure"]):
		# 체력이 1 미만으로 내려갈 피해를 버티고 체력을 모두 회복한다 (최대 횟수, 사용자 지정)
		endure_used += 1
		hp = max_hp
		var left := int(def["endure"]) - endure_used
		DamageNumber.spawn(fx, global_position + Vector2(0, -30), "버팀! 완전 회복 (%d/%d)" % [endure_used, int(def["endure"])], Color("#f088b8"))
		if left == 0:
			DamageNumber.spawn(fx, global_position + Vector2(0, -42), "받는 피해 +100%", Color("#ff6a5a"))
		GameAudio.play("heal", 0.0)
		return
	if hp == 0 or _phase_due():
		if def.has("transform_into") and not transformed:
			_begin_transform()
		else:
			_die()
		return
	if def.has("spawns"):
		_try_spawn_minion()
	if status.has("rupture"):  # 파열: 맞을 때마다 위력만큼 추가 피해
		_trigger_status("rupture")
	if status.has("sinking") and is_alive():
		_trigger_sinking()
	if status.has("tremor") and is_alive():
		_trigger_tremor()


# ───────────────── 인격 카드 상태 효과 (출혈·파열) ─────────────────

## 위력 +potency. count 를 주면 횟수 +count, 안 주면 횟수가 없을 때만 1회로 시작 (원작식 해석).
func apply_status(kind: String, potency: int, count: int = 0) -> void:
	if not is_alive() or potency <= 0 or not STATUS_NAMES.has(kind):
		return
	if kind == "burn":
		_butterfly_check()
	if kind == "burn" and not status.has("burn"):
		_burn_t = BURN_TICK
	if kind == "burn":
		match_on_burn_attack()
	if (kind == "sinking" or kind == "rupture") and _player_holds("ginger_branch"):  # 생강꽃 가지: 침잠·파열 부여량 ×2
		potency *= 2
	if kind == "rupture" and _player_holds("ebony_brooch"):  # 흑단 브로치: 파열 부여량 +1 (생강꽃 가지 ×2 다음에 더함)
		potency += 1
	var st: Dictionary = status.get(kind, {"potency": 0, "count": 0})
	var cap := 99 + (BURNING_FATE_CAP if kind == "burn" and _player_holds("burning_fate") else 0)  # 불타는 운명: 화상 최댓값 +30
	if kind == "paralysis":
		cap = PARALYSIS_MAX
	st["potency"] = mini(cap, int(st["potency"]) + potency)
	st["count"] = mini(99, int(st["count"]) + count) if count > 0 else maxi(1, int(st["count"]))
	status[kind] = st
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -30), "%s %d" % [STATUS_NAMES[kind], int(st["potency"])], STATUS_COLORS[kind])
	queue_redraw()
	if kind == "bleed" and not _nail_ticking:  # 갇힌 구더기: 출혈을 거는 공격 적중
		_maggot_on_bleed_attack()


## 상태 횟수만 더하기 (순환하는 지식: 침잠 횟수 6). 그 상태가 없으면 위력 1로 새로 건다 (게임 오리지널)
func add_status_count(kind: String, n: int) -> void:
	if not is_alive() or n <= 0 or not STATUS_NAMES.has(kind):
		return
	var st: Dictionary = status.get(kind, {"potency": 1, "count": 0})
	st["count"] = mini(99, int(st["count"]) + n)
	status[kind] = st
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -38), "%s 횟수 +%d" % [STATUS_NAMES[kind], n], STATUS_COLORS[kind])
	queue_redraw()


## 지옥나비의 꿈: 이미 화상·특수 화상인 적에게 카드·E.G.O로 화상·특수 화상을 걸면 단테가 전체에 위력 3 분배
func _butterfly_check() -> void:
	if not (status.has("burn") or match_c > 0):
		return
	var p := _target() as Dante
	if p != null and p.gifts.has("hell_butterfly") and p.skill_ctx != "":
		p.butterfly_spread()


## 화상·특수 화상을 거는 공격에 맞음: 4번째 성냥불이 있으면 위력 +5 (같은 공격(같은 프레임)에는 한 번만)
func match_on_burn_attack() -> void:
	if match_c <= 0 or not is_alive():
		return
	var f := Engine.get_process_frames()
	if f == _match_frame:
		return
	_match_frame = f
	match_p = mini(MATCH_P_CAP, match_p + 5)
	queue_redraw()


## 4번째 성냥불 위력·횟수 더하기. 횟수가 4가 되면 (위력×횟수+44) 고정 피해를 받고 사라진다.
func add_match(potency: int, count: int) -> void:
	if not is_alive() or (potency <= 0 and count <= 0):
		return
	_butterfly_check()
	if match_c > 0:
		match_on_burn_attack()  # 특수 화상을 거는 공격도 위력 +5 (공격당 1회)
	match_p = mini(MATCH_P_CAP, match_p + maxi(0, potency))
	match_c = mini(MATCH_C_CAP, match_c + maxi(0, count))
	if match_c <= 0:
		match_p = 0
		return
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "4번째 성냥불 %d/%d" % [match_p, match_c], MATCH_COLOR)
	if match_c >= MATCH_C_CAP:
		var dmg := match_p * match_c + 44
		last_match_burst = dmg
		match_p = 0
		match_c = 0
		Gfx.burst(get_parent(), global_position + Vector2(0, -10), MATCH_COLOR, 20, 110.0, 0.5, 2.2)
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -56), "성냥불 폭발!", Color("#ffb040"))
		_trigger_status_dmg(dmg, MATCH_COLOR)
	queue_redraw()


## 리카르도 강력한 공격 (사용자 지정: 광역, 피해량의 100% 추가 피해, 화상·출혈).
## 보라 기운을 모았다가 delay 초 뒤 둘레 반경 안을 친다. now=true 면 기다리지 않는다 (테스트용).
func ricardo_strong(now: bool = false) -> void:
	if not def.has("strong") or not is_alive():
		return
	var sd: Dictionary = def["strong"]
	# 스킬 영상 흐름: 넓게 웅크려 주먹을 끌어올리고 기운을 모은 뒤 → 상대 쪽 땅을 내리친다 (폭발은 앞쪽에서)
	var pl := _target()
	var dir := Vector2.LEFT if _sprite.flip_h else Vector2.RIGHT
	if pl != null and absf(pl.global_position.x - global_position.x) > 1.0:
		dir = Vector2(signf(pl.global_position.x - global_position.x), 0.0)
	_sprite.flip_h = dir.x < 0.0
	_strong_center = global_position + dir * float(sd.get("forward", 30.0))
	var delay := 0.0 if now else float(sd["delay"])
	RicardoBurstVfx.spawn(get_parent(), _strong_center, float(sd["radius"]), delay, global_position - _strong_center)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -52), "강력한 공격!", Color("#d86aff"))
	_pose_anim = "charge"
	_pose_t = delay
	if now:
		_ricardo_strong_hit()
	else:
		get_tree().create_timer(delay).timeout.connect(_ricardo_strong_hit)


func _ricardo_strong_hit() -> void:
	if not is_alive() or not is_inside_tree():
		return
	_pose_anim = "slam"
	_pose_t = 0.7
	var pl := _target()
	if pl == null or pl.get("alive") != true:
		return
	if (pl.global_position - _strong_center).length() > float(def["strong"]["radius"]):
		return
	if pl.get("_dodge_t") != null and float(pl.get("_dodge_t")) > 0.0:
		return  # 회피 중이면 피함
	pl.set("_invuln_t", 0.0)  # 일반 공격 직후라도 맞는다 (함께 사용)
	_strong_hit = true
	deal_damage(pl, int(def["damage"]))
	_strong_hit = false


## 차원 균열 쌓기 (사용자 지정: 수치가 5 이상이면 수치만큼 파열로 변환). 파열 위력으로 바꾸고 균열은 0이 된다.
## 반환: 이번에 파열로 바뀐 양 (안 바뀌면 0)
func add_rift(n: int) -> int:
	if not is_alive() or n <= 0:
		return 0
	rift += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -38), "차원 균열 %d" % rift, RIFT_COLOR)
	if rift < RIFT_TO_RUPTURE:
		queue_redraw()
		return 0
	var conv := rift
	rift = 0
	if Gfx.high:
		Shockwave.spawn(get_parent(), global_position + Vector2(0, -10), 26.0, 0.012, 0.3)
	Gfx.burst(get_parent(), global_position + Vector2(0, -10), RIFT_COLOR, 14, 70.0, 0.4, 1.8)
	apply_status("rupture", conv)
	queue_redraw()
	return conv


## 뮬리네(세븐 협회 이상): 받는 피해 증가 (다시 맞으면 갱신)
func add_seven_vuln(v: float, t: float) -> void:
	seven_vuln = maxf(seven_vuln if seven_vuln_t > 0.0 else 0.0, v)
	seven_vuln_t = t


## 4번째 성냥불(로쟈): 화상을 거는 카드로 받는 피해 증가 (다시 맞으면 갱신)
func add_match_vuln(v: float, t: float) -> void:
	match_vuln = maxf(match_vuln if match_vuln_t > 0.0 else 0.0, v)
	match_vuln_t = t


## 걸려 있는 부정적인 효과 수 (화상·출혈·파열·침잠·진동·4번째 성냥불·못·오감도·피해량 감소·시체자루·작살·사슬, 종류마다 1)
func negative_count() -> int:
	var c := status.size()
	for on: bool in [match_c > 0, nail > 0, crow_t > 0.0, sun_weaken_t > 0.0, sack_t > 0.0, harpoon_t > 0.0, chain_t > 0.0, match_vuln_t > 0.0, seven_vuln_t > 0.0, rift > 0, pink_vuln_t > 0.0]:
		if on:
			c += 1
	return c


## 못 박기 (사용자 지정: 쥐는 자 파우스트·쥐어들 자 싱클레어 적중 시 1, 광적인 심판 적중 시).
## 못이 없던 적은 이때부터 5초를 센다 (더 박아도 시계는 그대로).
func add_nail(n: int) -> void:
	if not is_alive() or n <= 0:
		return
	var fresh := nail <= 0
	nail = mini(NAIL_CAP, nail + n)
	_maggot_on_bleed_attack()  # 갇힌 구더기: 특수 출혈(못)을 거는 공격 적중
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -38), "못 %d" % nail, NAIL_COLOR)
	if fresh:
		_nail_t = NAIL_TURN
	queue_redraw()


## 갇힌 구더기 (가방에 있으면): 출혈·특수 출혈을 거는 공격에 맞으면 구더기 3 (같은 공격(같은 프레임)에는 한 번).
## 구더기가 5 이상이면 그 수치만큼 출혈 횟수로 바뀐다 (출혈이 없으면 위력 1로 새로 붙임: 게임 오리지널)
## 못과 망치의 책 (가방에 있으면, 사용자 지정): 같은 때 못 1~2 (책이 박은 못이 다시 부르는 것은 같은 프레임이라 막힌다)
func _maggot_on_bleed_attack() -> void:
	if not is_alive():
		return
	var f := Engine.get_process_frames()
	if f == _maggot_frame:
		return
	_maggot_frame = f
	if _player_holds("trapped_maggots"):
		add_maggot(MAGGOT_ADD)
	if _player_holds("nail_book"):
		last_book_nail = rng.randi_range(1, 2)
		add_nail(last_book_nail)
	if _player_holds("completeness"):  # 완전함: 아군의 출혈·특수 출혈 공격 적중 시 못 2~3
		last_book_nail = rng.randi_range(2, 3)
		add_nail(last_book_nail)


func add_maggot(n: int) -> void:
	if not is_alive() or n <= 0:
		return
	maggot += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(8, -34), "구더기 %d" % maggot, MAGGOT_COLOR)
	if maggot >= MAGGOT_CONVERT:
		var m := maggot
		maggot = 0
		last_maggot_convert = m
		var st: Dictionary = status.get("bleed", {"potency": 1, "count": 0})
		st["count"] = mini(99, int(st["count"]) + m)
		status["bleed"] = st
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "출혈 횟수 +%d" % m, STATUS_COLORS["bleed"])
	queue_redraw()


## 한 턴: 시작(출혈 1, 출혈 횟수 +못 수치) → 종료(못 절반, 소수점 버림). 남으면 다음 턴을 센다.
func _nail_turn() -> void:
	_nail_ticking = true
	apply_status("bleed", 1, nail)
	_nail_ticking = false
	nail = nail / 2
	_nail_t = NAIL_TURN
	queue_redraw()


func status_count(kind: String) -> int:
	return int(status[kind]["count"]) if status.has(kind) else 0


func status_potency(kind: String) -> int:
	return int(status[kind]["potency"]) if status.has(kind) else 0


## 시체자루: 이동 속도·공격 속도 감소 (다시 맞으면 갱신)
func apply_sack(v: float, duration: float) -> void:
	sack_slow = v
	sack_t = duration
	queue_redraw()


func has_sack() -> bool:
	return sack_t > 0.0


## 작살박이: 이동 속도·공격 속도 감소 (다시 맞으면 갱신)
func apply_harpoon(v: float, duration: float) -> void:
	harpoon_slow = v
	harpoon_t = duration
	queue_redraw()


func has_harpoon() -> bool:
	return harpoon_t > 0.0


## 시체자루·작살박이 감속이 겹치면 곱해진다 (이동 속도·공격 속도 공통 배율)
## 지금 이동 속도 (까마귀 눈 둔화·공격 속도 감소 반영)
func move_speed() -> float:
	return float(def["speed"]) * (1.0 - crow_slow if crow_t > 0.0 else 1.0) * action_rate()


## 공격 한 번에 걸리는 시간 (예비 동작 + 회복, 공격 속도 감소 반영). 클수록 느리다
func attack_cycle() -> float:
	return (float(def.get("windup", 1.0)) + float(def.get("recover", 1.0))) / maxf(0.05, action_rate())


## 마비 수치당 감소율 (최대 10 → 50%)
func paralysis_cut() -> float:
	return PARALYSIS_STEP * mini(PARALYSIS_MAX, status_potency("paralysis"))


## 마비 -n (공격·이동). 0 이 되면 풀린다.
func reduce_paralysis(n: int = 1) -> void:
	if not status.has("paralysis"):
		return
	var p := int(status["paralysis"]["potency"]) - n
	if p <= 0:
		status.erase("paralysis")
		_para_dist = 0.0
	else:
		status["paralysis"]["potency"] = p
	queue_redraw()


## 마비: 자기 걸음으로 움직인 거리를 쌓아 16픽셀마다 -1
func paralysis_walk(moved: float) -> void:
	_para_dist += moved
	while _para_dist >= PARALYSIS_MOVE and status.has("paralysis"):
		_para_dist -= PARALYSIS_MOVE
		reduce_paralysis(1)


func action_rate() -> float:
	var r := 1.0 - paralysis_cut()
	if sack_t > 0.0:
		r *= 1.0 - sack_slow
	if harpoon_t > 0.0:
		r *= 1.0 - harpoon_slow
	return r


## 타인의 사슬: duration 초 동안 주는 피해 -v (다시 걸면 시간만 새로).
func apply_chain(v: float, duration: float) -> void:
	chain_down = v
	chain_t = duration
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -30), "사슬 피해량 -%d%%" % int(round(v * 100.0)), Color("#c8a080"))
	queue_redraw()


## 잠깐 주는 피해 감소 (퍼져라!): 겹치지 않고 더 센 쪽, 시간은 다시 맞히면 갱신 (게임 오리지널 처리)
func add_timed_weaken(v: float, t: float) -> void:
	sun_weaken = maxf(sun_weaken if sun_weaken_t > 0.0 else 0.0, v)
	sun_weaken_t = t


func add_weaken(v: float) -> void:
	weaken = minf(WEAKEN_CAP, weaken + v)


## 위력만큼 피해(받는 피해 배율 없음), 횟수 -1.
func _trigger_status(kind: String) -> void:
	var st: Dictionary = status[kind]
	var dmg := int(st["potency"])
	st["count"] = int(st["count"]) - 1
	if int(st["count"]) <= 0:
		status.erase(kind)
	queue_redraw()
	if kind == "rupture" and shield > 0 and _player_holds("ebony_brooch"):  # 흑단 브로치: 보호막에 파열로 주는 피해 +100%
		var used := mini(shield, dmg * 2)
		_absorb(used)
		last_brooch_shield = used
		DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-5, 5), -30), "보호막 -%d" % used, Color("#8ad8ff"))
		dmg = maxi(0, dmg - ceili(used / 2.0))
	_trigger_status_dmg(dmg, STATUS_COLORS[kind])


func _trigger_status_dmg(dmg: int, col: Color) -> void:
	if dmg <= 0 or not is_alive():
		return
	hp = maxi(0, hp - _absorb(dmg))
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-5, 5), -24), str(dmg), col)
	if _phase_due():
		_begin_transform()
	elif hp == 0:
		if def.has("endure") and endure_used < int(def["endure"]):
			hp = 1
		elif def.has("transform_into") and not transformed:
			_begin_transform()
		else:
			_die()


## 침잠: 맞을 때마다 위력만큼 정신력을 깎고 횟수 -1. 정신력이 이미 바닥이면 대신 위력만큼 피해
## (원작의 침잠 = 정신력 피해 개념을 실시간으로 옮긴 게임 오리지널 해석).
## 진동 (게임 오리지널 실시간 처리): 맞을 때마다 몸이 흔들려 다음 공격이 늦어진다
## (예비 동작·회복 남은 시간 +위력×TREMOR_DELAY초, 보스는 흐트러짐 피해 +위력×2), 횟수 -1.
const TREMOR_DELAY := 0.05


## 흐트러짐 피해만 더한다 (정신 채찍: 피해의 100%). 흐트러짐 게이지는 보스만 있다.
func add_stagger(v: float) -> void:
	if not is_boss() or state == State.STAGGER or hp <= 0 or v <= 0.0:
		return
	stagger += v
	last_added_stagger = v
	if stagger >= max_hp * STAGGER_RATIO:
		_begin_stagger()


var last_added_stagger := 0.0  ## 테스트용


## 진동 폭발: 걸린 진동을 그 자리에서 한 번 터뜨린다 (맞은 것과 같은 효과). 진동이 없으면 false.
## stagger_mult: 흐트러짐 피해 배율, count_loss: 줄어드는 진동 횟수 (마무리 가속: 3, 충전 소모 ×5%·최대 +50%)
func tremor_burst(stagger_mult: float = 1.0, count_loss: int = 1) -> bool:
	if not status.has("tremor") or not is_alive():
		return false
	_trigger_tremor(stagger_mult, count_loss)
	return true


var last_tremor_stagger := 0.0  ## 테스트용: 마지막 진동의 흐트러짐 피해


func _trigger_tremor(stagger_mult: float = 1.0, count_loss: int = 1) -> void:
	var st: Dictionary = status["tremor"]
	var pot := int(st["potency"])
	st["count"] = int(st["count"]) - count_loss
	if int(st["count"]) <= 0:
		status.erase("tremor")
	queue_redraw()
	if state == State.WINDUP or state == State.RECOVER:
		_t += pot * TREMOR_DELAY
	last_tremor_stagger = 0.0
	if is_boss() and state != State.STAGGER:
		last_tremor_stagger = pot * 2.0 * stagger_mult
		stagger += last_tremor_stagger
		if stagger >= max_hp * STAGGER_RATIO:
			_begin_stagger()
	if Gfx.high:
		_sprite.position.x += 2.0
		create_tween().tween_property(_sprite, "position:x", _sprite.position.x - 2.0, 0.12).set_trans(Tween.TRANS_ELASTIC)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-5, 5), -24), "진동", STATUS_COLORS["tremor"])


## 침잠쇄도 (사용자 지정, 피를 머금은 향기): (침잠 횟수 × 위력) 정신 피해, 침잠 제거.
## 정신력이 floor(-45) 아래로 넘친 만큼은 공격 피해로. 정신력이 없는 대상(환상체)에게는 전부 공격 피해. 공격 피해량을 돌려준다.
func sinking_deluge(floor_sp: int = -SP_MAX) -> int:
	if not status.has("sinking") or not is_alive():
		return -1
	var st: Dictionary = status["sinking"]
	var total := int(st["potency"]) * maxi(1, int(st["count"]))
	status.erase("sinking")
	queue_redraw()
	var excess := total
	if has_sp():
		var room := maxi(0, sp - floor_sp)
		var used := mini(room, total)
		sp -= used
		excess = total - used
		if used > 0:
			DamageNumber.spawn(get_parent(), global_position + Vector2(-8, -36), "정신력 -%d" % used, STATUS_COLORS["sinking"])
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "침잠쇄도!", STATUS_COLORS["sinking"])
	if excess > 0:
		_trigger_status_dmg(excess, STATUS_COLORS["sinking"])
	return excess


func _trigger_sinking() -> void:
	var st: Dictionary = status["sinking"]
	var pot := int(st["potency"])
	st["count"] = int(st["count"]) - 1
	if int(st["count"]) <= 0:
		status.erase("sinking")
	queue_redraw()
	if def.has("petal"):  # 꽃잎 (동백 2페이즈): 침잠으로 정신력이 아니라 체력 피해를 받음
		_trigger_status_dmg(pot, STATUS_COLORS["sinking"])
		return
	if has_sp() and sp > -SP_MAX:  # 정신력이 없는 환상체는 바로 피해를 받는다
		sp = maxi(-SP_MAX, sp - pot)
		DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-5, 5), -24), "정신력 -%d" % pot, STATUS_COLORS["sinking"])
		return
	_trigger_status_dmg(pot, STATUS_COLORS["sinking"])


## 머리 위 상태 표시: 출혈·파열 위력
func _draw() -> void:
	if not is_alive():
		return
	if chain_t > 0.0:  # 사슬에 묶임: 몸에 감긴 녹슨 사슬 두 줄
		for k in 2:
			var y := -radius - 4.0 + k * 5.0
			for i in 4:
				var x := -6.0 + i * 4.0
				draw_arc(Vector2(x, y + (i % 2)), 1.8, 0, TAU, 8, Color("#8a5a3a"), 1.0)
	if sack_t > 0.0:  # 시체자루에 짓눌림: 발밑에 검붉은 얼룩
		draw_arc(Vector2(0, 2), radius + 2.0, 0, TAU, 16, Color(0.55, 0.08, 0.08, 0.7), 1.2)
	if shield > 0:  # 보호막: 몸을 감싼 옅은 하늘빛 고리
		draw_arc(Vector2(0, -radius), radius + 6.0, 0, TAU, 24, Color(0.55, 0.85, 1.0, 0.55), 1.2)
	if harpoon_t > 0.0:  # 작살이 꽂힘: 몸에 비스듬한 작살대 + 청록 물빛
		draw_line(Vector2(-radius - 6.0, -radius - 2.0), Vector2(radius * 0.4, -radius * 0.2), Color(0.25, 0.2, 0.15), 1.5)
		draw_arc(Vector2(0, 2), radius + 3.0, 0, TAU, 16, Color(0.3, 0.85, 0.8, 0.6), 1.0)
	if status.is_empty() and nail <= 0 and match_c <= 0 and maggot <= 0 and rift <= 0 and poise_c <= 0 and karma <= 0:
		return
	var x := -float(status.size() + (1 if nail > 0 else 0) + (1 if match_c > 0 else 0) + (1 if maggot > 0 else 0) + (1 if rift > 0 else 0) + (1 if poise_c > 0 else 0) + (1 if karma > 0 else 0)) * 7.0 + 1.0
	var font := ThemeDB.fallback_font
	for k: String in ["bleed", "rupture", "burn", "sinking", "tremor", "paralysis"]:
		if not status.has(k):
			continue
		var pos := Vector2(x, -radius * 2.0 - 26.0)
		draw_rect(Rect2(pos, Vector2(12, 8)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(pos + Vector2(1, 1), Vector2(3, 6)), STATUS_COLORS[k])
		draw_string(font, pos + Vector2(5, 7), str(status_potency(k)), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 1, 1))
		x += 14.0
	if karma > 0:  # 업보: 붉은 칸에 작은 원 (108에 가까울수록 칸이 붉게 찬다)
		var kpos := Vector2(x, -radius * 2.0 - 26.0)
		draw_rect(Rect2(kpos, Vector2(14, 8)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(kpos, Vector2(14.0 * minf(1.0, karma / float(Karma.DEATH)), 8)), Color(0.6, 0.05, 0.08, 0.6))
		draw_arc(kpos + Vector2(2.5, 4), 2.0, 0, TAU, 8, Karma.COLOR, 1.0)
		draw_string(font, kpos + Vector2(5, 7), str(karma), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 0.8, 0.8))
		x += 16.0
	if poise_c > 0:  # 호흡: 청록 칸에 바람 줄기 두 개
		var ppos := Vector2(x, -radius * 2.0 - 26.0)
		draw_rect(Rect2(ppos, Vector2(12, 8)), Color(0, 0, 0, 0.6))
		draw_line(ppos + Vector2(1, 3), ppos + Vector2(4, 3), POISE_COLOR, 1.0)
		draw_line(ppos + Vector2(1, 5), ppos + Vector2(4, 5), POISE_COLOR, 1.0)
		draw_string(font, ppos + Vector2(5, 7), str(poise_p), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 1, 1))
		x += 14.0
	if maggot > 0:  # 구더기: 노란 칸에 둥글게 말린 벌레
		var gpos := Vector2(x, -radius * 2.0 - 26.0)
		draw_rect(Rect2(gpos, Vector2(12, 8)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(gpos + Vector2(1, 2), Vector2(3, 2)), MAGGOT_COLOR)
		draw_rect(Rect2(gpos + Vector2(1, 4), Vector2(1, 2)), MAGGOT_COLOR)
		draw_string(font, gpos + Vector2(5, 7), str(maggot), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 1, 1))
		x += 14.0
	if rift > 0:  # 차원 균열: 보라 칸에 세로로 갈라진 틈
		var rpos := Vector2(x, -radius * 2.0 - 26.0)
		draw_rect(Rect2(rpos, Vector2(12, 8)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(rpos + Vector2(2, 1), Vector2(1, 3)), RIFT_COLOR)
		draw_rect(Rect2(rpos + Vector2(1, 4), Vector2(1, 3)), RIFT_COLOR)
		draw_string(font, rpos + Vector2(5, 7), str(rift), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 1, 1))
		x += 14.0
	if nail > 0:  # 못: 회색 칸에 못 모양 (머리 + 몸대)
		var npos := Vector2(x, -radius * 2.0 - 26.0)
		draw_rect(Rect2(npos, Vector2(12, 8)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(npos + Vector2(1, 1), Vector2(3, 1)), NAIL_COLOR)
		draw_rect(Rect2(npos + Vector2(2, 2), Vector2(1, 5)), NAIL_COLOR)
		draw_string(font, npos + Vector2(5, 7), str(nail), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 1, 1))
		x += 14.0
	if match_c > 0:  # 4번째 성냥불: 주황 칸에 성냥개비 (위력, 횟수는 위쪽 점)
		var mpos := Vector2(x, -radius * 2.0 - 26.0)
		draw_rect(Rect2(mpos, Vector2(14, 8)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(mpos + Vector2(2, 3), Vector2(1, 4)), Color(0.9, 0.85, 0.7))
		draw_rect(Rect2(mpos + Vector2(1, 1), Vector2(3, 2)), MATCH_COLOR)
		draw_string(font, mpos + Vector2(5, 7), str(match_p), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 0.85, 0.6))
		for i in match_c:
			draw_rect(Rect2(mpos + Vector2(1 + i * 3, -2), Vector2(2, 1)), MATCH_COLOR)


# ───────────────── 종말 달력: 종말 토우 생성 ─────────────────

func alive_minions() -> int:
	var n := 0
	for m: Enemy in minions:
		if is_instance_valid(m) and m.is_alive():
			n += 1
	return n


func _try_spawn_minion() -> void:
	if _spawn_cd > 0.0 or alive_minions() >= int(def["spawn_max"]):
		return
	_spawn_cd = def["spawn_cd"]
	var m := Enemy.create(def["spawns"], rng.randi())
	m.master = self
	m.always_aggro = true
	m.position = position + Vector2.RIGHT.rotated(rng.randf() * TAU) * (radius + 12.0)
	minions.append(m)
	get_parent().add_child(m)
	m.state = State.CHASE
	HitSpark.spawn(get_parent(), m.global_position + Vector2(0, -8))
	summoned.emit(m)


# ───────────────── 황금빛의 사과 → 거짓 사과 ─────────────────

## 동랑 뒤틀림: 체력이 phase_at 이하가 되면 그 아래로 내려가지 않고 페이즈 변경 (사용자 지정)
func _phase_due() -> bool:
	return def.has("phase_at") and def.has("transform_into") and not transformed and hp <= int(def["phase_at"])


func _begin_transform() -> void:
	state = State.TRANSFORM
	_t = 0.6
	GameAudio.play("transform", 0.0)
	_alert.visible = false
	hp = int(def.get("phase_at", 1))  # 여우비 등: 1 / 동랑: 100 에서 멈춘다


func _finish_transform() -> void:
	transformed = true
	key = def["transform_into"]
	var keep_boss := is_boss()
	def = EnemyDB.get_def(key)
	display_name = def["name"]
	risk = def.get("risk", risk)
	radius = def["radius"]
	max_hp = int(round(int(def["hp"]) * (1.0 + hard_hp)))
	hp = max_hp
	shield = int(def.get("shield", 0))
	shield_max = shield
	if keep_boss and not is_in_group("bosses"):
		add_to_group("bosses")
	_apply_visual()
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -30), display_name + "!", Color("#e8d060"))
	if def.has("phase_music"):  # 2페이즈 배경음악으로 바꾼다 (크로머: 타락한 성스러운 곡)
		GameAudio.music(str(def["phase_music"]))
	phase_changed.emit(self)
	# 쓰러뜨렸다고 생각할 즈음 기습: 예고를 짧게 하고 바로 돌진
	var target := _target()
	var to := (target.global_position - global_position) if target else Vector2.RIGHT
	_begin_windup(target, to)
	_t = 0.25


## 생체 맹독 바이알 (사용자 지정): 진동 위력을 가진 적이 쓰러지면 (진동 위력 + 진동 횟수) × 0.5 만큼
## 무작위 적 하나에게 공격 피해 (소수점 버림, 최소 1 — 게임 오리지널 해석)
var last_venom := {}  ## 테스트용: {"target": 적, "dmg": 피해}


func _venom_vial_burst() -> void:
	if status_potency("tremor") <= 0:
		return
	var dmg := maxi(1, int((status_potency("tremor") + int(status["tremor"]["count"])) * 0.5))
	var pool: Array = []
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Enemy and e != self and (e as Enemy).is_alive():
			pool.append(e)
	if pool.is_empty():
		return
	var tgt: Enemy = pool[rng.randi_range(0, pool.size() - 1)]
	last_venom = {"target": tgt, "dmg": dmg}
	PearlVfx.spawn(get_parent(), "venom", global_position + Vector2(0, -10), Vector2.RIGHT, 0.0, tgt.global_position + Vector2(0, -10))
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -46), "생체 맹독 %d" % dmg, PearlVfx.SLIME)
	tgt.call_deferred("take_hit", dmg, (tgt.global_position - global_position).normalized())


func _die(silent: bool = false) -> void:
	state = State.DEAD
	remove_from_group("enemies")
	remove_from_group("bosses")
	collision_layer = 0
	collision_mask = 0
	_alert.visible = false
	var parent := get_parent()
	if not silent:  # 도서관에선 책 펼치는 소리 (사용자 지정)
		GameAudio.play("book_open" if library_death else ("boss_die" if is_boss() else "enemy_die"))
		# 6단계 VFX: 쓰러질 때 검붉은 파편, 보스는 더 크게 + 번쩍임 + 히트스톱
		Gfx.burst(parent, global_position + Vector2(0, -8), Color("#8a1a1a"), 30 if is_boss() else 14, 110.0 if is_boss() else 70.0, 0.6, 2.4 if is_boss() else 1.8)
		Gfx.burst(parent, global_position + Vector2(0, -6), Color(0.6, 0.6, 0.62, 0.7), 8, 30.0, 0.8, 3.0)
		EnemyAttackVfx.hazard(parent, "ring", global_position + Vector2(0, -4), Color(EnemyAttackVfx.style_of(key)[1]), 26.0 if is_boss() else 14.0)
		if is_boss():
			Gfx.flash(parent, global_position + Vector2(0, -10), Color("#ffd0a0"), 1.6, 2.0, 0.6)
			Gfx.hit_stop(get_tree(), 0.12)
	if not silent and not def.get("no_drop", false):
		var table: Array = EnemyDB.DROP_BOSS if is_boss() else EnemyDB.DROP_COMMON
		for row: Array in table:
			if rng.randf() <= float(row[3]):
				LootDrop.spawn(parent, global_position, row[0], rng.randi_range(int(row[1]), int(row[2])), rng)
		if def.has("unique_drop") and not _player_holds(str(def["unique_drop"])):  # 흑단 브로치: 아직 없으면 떨어뜨림
			LootDrop.spawn(parent, global_position, str(def["unique_drop"]), 1, rng)
	if not silent and _player_holds("bio_venom_vial"):
		_venom_vial_burst()
	# 종말 달력이 죽으면 종말 토우도 함께 죽는다
	for m: Enemy in minions:
		if is_instance_valid(m) and m.is_alive():
			m._die(true)
	_notify_grieve()
	died.emit(self)
	if library_death:  # 도서관: 지금 모습 그대로 노란 빛 조각이 되어 흩어진다
		var tex := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame) if _sprite.sprite_frames != null else null
		LibraryDeathVfx.spawn(parent, global_position, tex, _sprite.position + _sprite.offset, _sprite.flip_h)
		_sprite.visible = false
		create_tween().tween_interval(0.2).finished.connect(queue_free)
		return
	_sprite.play("hurt")
	var fall := -90.0 if not _sprite.flip_h else 90.0
	var tw := create_tween()
	tw.tween_property(_sprite, "rotation", deg_to_rad(fall), 0.22).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "position", Vector2(-6.0 if not _sprite.flip_h else 6.0, 4.0), 0.22)
	tw.tween_interval(0.15)
	if Gfx.high:  # 6단계 셰이더: 픽셀이 잿불처럼 흩어지며 사라진다
		var mat := Gfx.dissolve_material()
		_sprite.material = mat
		tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("dissolve", v), 0.0, 1.0, 0.45)
	else:
		tw.tween_property(_sprite, "modulate", Color(1, 1, 1, 0), 0.3)
	tw.tween_callback(queue_free)


func _rend_slash(target: Node, d: Vector2, k: int, rd: Array) -> void:
	if not is_alive() or not is_instance_valid(target):
		return
	var tp := (target as Node2D).global_position
	EnemyAttackVfx.swing(get_parent(), key, tp - d * 14.0 + Vector2(0, -2), d.rotated(0.5 if k % 2 == 0 else -0.5), 22.0, is_boss())
	if target.get("alive") == false:
		return
	_inflict(target, "bleed", int(rd[1]), int(rd[2]))
