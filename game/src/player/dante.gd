class_name Dante
extends CharacterBody2D
## 주인공 단테 (고정). 필드에는 단테 혼자 다닌다.
## 기본 공격: 마지막으로 부른 수감자가 잠깐 나타나 베는 연출 (설계서 4.2 '단테 단독 전투').
## 기본 공격은 수감자 7명을 차례로 소환한다(임시 에셋). E.G.O·되감기는 추가 예정.
## 애니메이션: idle / walk / command(지휘) / dodge(+잔상) / hurt, 소환 수감자는 strike 4프레임.

signal hp_changed(hp: int, max_hp: int)
signal sp_changed(sp: int)
signal died
signal challenge_event(flag: String)  ## 도전 보상 기록: "bleed"(출혈 피해) / "freeze"(빙결) / "hit_by_<적 key>"
signal item_picked(id: String, count: int)
signal shake_requested(amount: float)

const SPEED := 90.0
const DODGE_SPEED := 250.0
const DODGE_TIME := 0.18
const DODGE_COOLDOWN := 0.6
const DODGE_INVULN := 0.26
const HURT_INVULN := 0.45
const ATTACK_COOLDOWN := 0.32
const ATTACK_RANGE := 26.0
const ATTACK_ARC_DEG := 75.0
const ATTACK_DAMAGE_MIN := 10
const ATTACK_DAMAGE_MAX := 14
const SP_MIN := -45
const SP_MAX := 45

## 기본 공격 때 번갈아 소환되는 수감자 (사용자 제공 일러스트 기반 임시 픽셀 아트).
## E.G.O 시스템이 들어오기 전까지 기본 공격은 이 목록을 차례로 돈다.
const SUMMONS := ["yi_sang", "faust", "don_quixote", "ryoshu", "meursault", "hong_lu", "heathcliff", "ishmael", "rodya", "sinclair", "outis", "gregor"]
const SUMMON_TINT := Color("#9fb4d8")  ## 소환 잔상 색 (단테의 빨간 코트와 구분되도록 푸른빛)

## 휘두르는 소리가 무거운 수감자 (벌레 팔·방망이·메이스·도끼·할버드·건틀릿·랜스)
const HEAVY_SWING := ["gregor", "heathcliff", "ishmael", "rodya", "sinclair", "meursault", "don_quixote"]

const BASE_HP := 100
const STAGE_CLEAR_HP := 50  ## 큰 스테이지(스테이지 1, 2, …)를 깰 때마다 최대 체력 + (사용자 지정)
var max_hp := 100
var hp := 100
var sp := 0
var facing := Vector2.RIGHT
var external_move := Vector2.ZERO  ## 가상 조이스틱 입력
var inventory := Inventory.new(40)
var alive := true

var _attack_cd := 0.0
var _dodge_cd := 0.0
var ego_cd := {}  ## E.G.O id → 남은 대기 시간
var cards := CardHand.new()  ## 도상구축 손패 (덱은 inventory.deck)
var guard_t := 0.0           ## 이스마엘 방패 막기 남은 시간
var guard_amount := 0.0
var hammer_guard_t := 0.0     ## 이단 말살(N사 큰 망치 뫼르소): 받는 피해 감소 남은 시간
var hammer_guard := 0.0
var law_t := 0.0  ## 치안 수호(츠바이 4과 파우스트): 받는 피해 감소·이동·공격 속도·빛 충전 증가 남은 시간
var law_guard := 0.0
var law_speed := 0.0
var _guard_drawn := false
var last_lifesteal := 0
## 마지막으로 쓴 공격 기술 (나아가려 하는 이단 심문관이 모방한다): kind basic/card/ego, id, sinner, name, range, mult, t(ms)
var last_skill := {}
var attack_serial := 0  ## 공격·카드를 쓸 때마다 +1 (적 행동 AI 가 보고 피한다)
var _basic_hitting := false  ## 기본 공격 중 (카드·E.G.O 가 아님)
## 시계 되감기 (게임 오리지널 규칙): 5초 전의 체력·정신력·상태로 되돌리고 E.G.O 대기 시간을 초기화.
## 스테이지마다 1번, 거울 던전은 던전 한 번에 2번.
const REWIND_SECONDS := 5.0
const SNAP_EVERY := 0.25
const REWIND_INVULN := 1.0
var rewind_charges := 1
var rewind_max := 1
var _snaps: Array = []   ## [{hp, sp, status, damage_down, freeze_hits}] 0.25초마다, 최근 5초
var _snap_t := 0.0  ## 라 샹그레 데 산초로 마지막에 회복한 양 (테스트·표시용)
var _dodge_t := 0.0
var _dodge_dir := Vector2.RIGHT
var _invuln_t := 0.0
var _hurt_flash := 0.0
var _hurt_anim_t := 0.0
var _command_t := 0.0
var _ghost_t := 0.0
var _rng := RandomNumberGenerator.new()
var _sprite: AnimatedSprite2D
var _summon: AnimatedSprite2D
var _shadow: Sprite2D
var _summon_index := 0
var _summon_tween: Tween
const SUMMON_FADE := 0.14
var summon_stay := 0.0
var last_stagger_extra := 0  ## 테스트용: 마지막 흐트러짐 추가 피해  ## 마지막 소환 잔상이 머문 시간 (테스트용)

# ───────── 상태 효과 (사용자 지정: 파열·화상·출혈) ─────────
## 이름과 어느 적이 부여하는지는 사용자 지정. 원작은 턴제이므로 실시간 동작 방식은 게임 오리지널로 옮겼다.
##   화상: BURN_TICK 초마다 위력만큼 피해, 횟수 -1
##   출혈: 단테가 공격(수감자 소환)할 때마다 위력만큼 피해, 횟수 -1
##   파열: 적의 공격에 맞을 때마다 위력만큼 추가 피해, 횟수 -1
## 부여할 때마다 위력·횟수가 더해진다(각각 STATUS_CAP 까지, 출혈은 BLEED_CAP 99 까지 — 사용자 지정). 횟수가 0이 되면 사라진다.
const STATUS_KINDS := ["burn", "bleed", "rupture", "tremor", "sinking", "larva", "paralysis"]
const STATUS_NAMES := {"burn": "화상", "bleed": "출혈", "rupture": "파열", "tremor": "진동", "sinking": "침잠", "larva": "녹색 유충", "paralysis": "마비"}
const STATUS_COLORS := {"burn": Color("#ff8a3a"), "bleed": Color("#e0404a"), "rupture": Color("#4ad8c0"), "tremor": Color("#e8c84a"), "sinking": Color("#5a7ae8"), "larva": Color("#7ae04a"), "paralysis": Color("#e8e04a")}
## 위력만 쓰는 상태 (HUD 에 횟수를 표시하지 않음): 녹색 유충·마비
const POTENCY_ONLY := ["larva", "paralysis"]
## 녹색 유충 (사용자 지정): 수치가 10 이상이 되는 순간 수치만큼 정신력 피해 1번, 그리고 사라진다 (사용자 확인)
const LARVA_BURST := 10
## 마비 (적과 같은 규칙): 1당 이동 속도·공격 속도 -5% (최대 10), 공격할 때마다 -1, 자기 걸음 16픽셀마다 -1
const PARALYSIS_STEP := 0.05
const PARALYSIS_MAX := 10
const PARALYSIS_MOVE := 16.0
## 진동(단테가 받을 때, 게임 오리지널 효과): 맞을 때마다 횟수 -1, 위력 × 이만큼 흐트러짐이 더 쌓인다
const TREMOR_STAGGER := 3.0
const STATUS_CAP := 20
const BLEED_CAP := 99  ## 사용자 지정: 출혈 최댓값 99
const BURN_TICK := 2.0
var status := {}  ## kind → {"potency": int, "count": int}
## 스테이지 2 적 능력 (사용자 지정, 수치 상한은 게임 오리지널)
const DAMAGE_DOWN_CAP := 0.5    ## 마리아치 피해량 감소 누적 상한 (-50%)
const SP_DAMAGE_STEP := 0.004   ## 정신력 1당 주는 피해 ±0.4% (게임 오리지널 해석)
const FREEZE_HITS := 7          ## 얼어버린 노예·깨어난 이웃: 7회 적중 시
const FREEZE_TIME := 5.0        ## 5초 동안 얼어붙음
var damage_down := 0.0
var gifts: Array = []  ## 거울 던전 E.G.O 기프트 (던전 안에서만)
var karma := 0  ## 업보 (나는 비워내느니 전투, 사용자 지정)
var skill_ctx := ""  ## 지금 쓰는 중인 스킬: "card" / "ego" / "" (화상 기프트가 카드·E.G.O만 보려고)
var skill_burns := false  ## 지금 스킬이 화상·화상 횟수·특수 화상을 거는지 (작열우모·편광·불빛꽃)
var _plume_done: Array = []  ## 작열우모: 이번 공격에서 이미 발동한 대상
var last_plume := ""  ## 테스트용: "add" / "double"
var karma_mult := 1.0  ## 업화 조각: 화상을 거는 E.G.O를 쓰는 동안의 피해 배율
var _butterfly_busy := false
var _ash_t := Gifts.ASH_TICK
var last_flame_shard := {}  ## 테스트용 {used, dmg}
var last_butterfly: Array = []  ## 테스트용: 대상마다 나눠 준 위력
var last_ash := 0  ## 테스트용: 재에서 재로로 화상을 건 적 수
var freeze_hits := 0
var frozen_t := 0.0
var slow_amt := 0.0  ## 이동 속도 감소 비율 (K사 드론 스캔)
var ampoule := 0  ## 붕괴 앰플 수치 (해킹당한 K사 재생 드론)
## K사 앰플 (대상 적출 K사 3등급 적출직 홍루, 사용자 지정): 수치가 4 미만이면 30초마다 (수치×2)만큼 체력 회복, 4 이상이면 사망
var k_amp := 0
var k_amp_t := 0.0  ## 다음 회복까지 쌓인 시간
const K_AMP_DEATH := 4
const K_AMP_TICK := 30.0
const K_AMP_HEAL := 2
const K_AMP_COLOR := Color("#7aff4a")
var bloom := 0  ## 개화 수치 (개화 E.G.O::동백). 5 이상이면 사망
var marks := {}  ## 동랑이 거는 표식 수치: empty_mark 텅 빈 징표(수치당 받는 피해 +1%), seed 씨앗(5 이상이면 사망)
var bloom_dead := false  ## 마지막 사망이 개화·씨앗이었는가 (도서관에서 빛 조각 연출과 겹치지 않게)
var curse_tag := 0  ## 붙여진 저주 부적 수치 (홍적 - 마리르)
var interlock := 0  ## 맞물리는 피해 수치 (T사 징수직)
var interlock_store := 0.0  ## 맞물리는 피해로 깎아 저장해 둔 피해량
const INTERLOCK_CUT := 0.3  ## 사용자 지정: 최종 피해의 30% 감소·저장
const INTERLOCK_AT := 3  ## 사용자 지정: 수치 3 이 되면
const INTERLOCK_MULT := 8.0  ## 사용자 지정: 쌓인 피해량의 8배
const CURSE_TAG_TAKEN := 0.1  ## 사용자 지정: 수치당 받는 피해량 +10%
const CURSE_TAG_CAP := 10  ## 게임 오리지널 상한
var slow_t := 0.0
var _burn_t := BURN_TICK
## 단테 흐트러짐 (게임 오리지널, 사용자 선택): 받은 피해가 최대 체력의 60% 만큼 쌓이면 2초 동안 행동 불가,
## 그동안 받는 피해 +50%. 초당 1씩 자연 회복, 싱클레어 '피냐타 파티'로 회복.
const STAGGER_RATIO := 0.6
const STAGGER_TIME := 2.0
const STAGGER_TAKEN := 1.5
const STAGGER_REGEN := 1.0
var stagger := 0.0      ## 쌓인 흐트러짐
var stagger_t := 0.0    ## 흐트러진 남은 시간
var last_match_neg := 0  ## 4번째 성냥불(로쟈) 마지막 부정 효과 수 (테스트용)
var last_tremor_burst := 0  ## 얼음다리 마지막 진동 폭발 횟수 (테스트용)
var last_charge_used := 0   ## 테스트용: 마무리 가속이 소모한 충전
var charge_paid := false  ## 이번 카드가 충전 소모 효과를 냈는지 (공간 절단: 충전 10 소모 시 피해 +40%)
var last_overcharge_hp := 0  ## 테스트용: 과충전으로 대신 소모한 체력
var tremor_skill_uses := 0  ## 이번 전투에서 쓴 진동 스킬 수 (알싸한 꽃향기 패시브)
var last_deluge := -1       ## 테스트용: 마지막 침잠쇄도 공격 피해 (-1 = 없음)
var last_spicy := false     ## 테스트용: 마지막 카드에 알싸한 꽃향기 +30% 가 붙었나
var last_match_fixed := 0  ## 4번째 성냥불 (료슈) 마지막 고정 피해 (테스트용)
var unhurt := true      ## 이번 전투(스테이지·던전 방)에서 아직 피해를 받지 않았다
var chain_t := 0.0      ## 타인의 사슬: 단테가 주는 피해 감소 남은 시간
var chain_down := 0.0
var fish_t := 0.0       ## 단수어 공격: 단테가 주는 피해 감소 남은 시간 (사용자 지정: 4초간 -60%)
var fish_down := 0.0
var rio_t := 0.0  ## 이문정주: 대상이 죽거나 흐트러지면 10초간 주는 피해 증가 남은 시간
var rio_up := 0.0
var sack_t := 0.0       ## 시체자루: 단테가 주는 피해 증가 남은 시간
var sack_up := 0.0
var match_card_t := 0.0  ## 4번째 성냥불(로쟈): 화상을 거는 카드의 피해량 증가 남은 시간
var match_card_up := 0.0
var last_match_split: Array = []  ## 마지막 시너지 위력 분배 (테스트용)
var poise_p := 0  ## 호흡 위력 (위력×5% 확률로 치명타, 원작 규칙)
var low_breath := false  ## 숨고르기: 이번 사용 때 체력이 25% 미만이었나
var last_breath_heal := 0  ## 테스트용
var whip_self := false  ## 정신 채찍: 이번 사용이 자신을 공격했나
var last_whip_self_dmg := 0  ## 테스트용
var charge_c := 0  ## 충전 횟수 (장미스패너 공방 대표 로쟈: 사용 시 +6). 원작처럼 그 자체엔 효과 없고 소모하는 기술이 쓴다
const CHARGE_MAX := 20
var charge_p := 0  ## 충전 (위력). 사용자 지정: 문구에 '횟수'가 없는 충전 (정신 채찍 소모, 차원의 틈 적중 시 획득, 과충전 소모)
var overheat_t := 0.0  ## 과충전(W사 파우스트) 사용 후 행동 불가 남은 시간: 움직이지도, 공격·회피·카드·E.G.O도 못 한다
var last_overcharge_used := [0, 0]  ## 테스트용: 과충전이 소모한 [충전 위력, 충전 횟수]
var _oc_count := 0  ## 이번 과충전 카드가 소모한 충전 횟수 (피해 +2%씩)
var _oc_pot := 0
var last_soda_sp := false  ## 테스트용: 소다가 정신력을 회복했는지 (아니면 체력)
var last_soda_crit := false  ## 테스트용: 소다가 치명타였는지
var soda_test_roll := -1.0  ## 테스트용: 소다 치명타 판정 값 (음수면 무작위)
var last_knowledge := 0  ## 이번 카드 사용 때의 탐구한 지식 (순환하는 지식)
var last_dieci_sp := 0  ## 테스트용: 순환하는 지식으로 얻은 정신력
var last_field_deploy := 0  ## 테스트용: 충전 역장 전개로 얻은 충전 역장
var last_blaze_stagger := 0.0  ## 테스트용: 홍염권 흐트러짐 피해
var last_tea_poise := 0  ## 테스트용: 차가 식기 전에...로 얻은 호흡 위력 (카드마다 0부터)  ## 이번 과충전 카드가 소모한 충전 위력 (흐트러짐 피해 x2)
var charge_bonus := 0.0  ## 차원의 틈: 이번 사용에서 충전 소모로 얻은 피해 증가 (15 → +50%, 10 → +25%)
var field_c := 0  ## 충전 역장 수치 (차원의 틈 처치 시 +5)
var field_shield := 0  ## 충전 역장으로 얻은 보호막 (수치 x 계수)
var field_t := 0.0  ## 충전 역장 남은 시간 (끝나면 수치만큼 충전 얻고 사라짐)
const FIELD_TIME := 30.0
const FIELD_MAX := 99
var _field_dome: Node2D = null
var poise_c := 0  ## 호흡 횟수 (치명타마다 -1)
var sun_tremor_t := 0.0  ## 여우비: 진동을 거는 카드의 피해량 증가 남은 시간
var sun_tremor_up := 0.0
var sun_guard_t := 0.0   ## 여우비: 받는 피해 감소 남은 시간
var sun_guard := 0.0
var screw_t := 0.0      ## 나사빠진 일격: 남은 시간 (피해량·이동·공격 속도 증가, 받는 피해 증가)
var screw_def: Dictionary = {}
var last_sudden_debuff := ""  ## 어느날 갑자기: 마지막에 건 무작위 디버프 (테스트·표시용)
var last_branch_bonus := 0.0  ## 지식나무의 가지: 마지막 사용 때 붙은 추가 피해량 (테스트·표시용)


func _ready() -> void:
	add_to_group("player")
	cards.setup(inventory.deck)
	var lamp := Gfx.make_light(Color("#ffd8b0"), 0.55, 0.6)  # 단테 주변 은은한 빛 (6단계 조명)
	lamp.position = Vector2(0, -10)
	add_child(lamp)
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	shape.position = Vector2(0, -3)
	add_child(shape)

	_shadow = Sprite2D.new()
	_shadow.texture = _shadow_tex()
	_shadow.position = Vector2(0, -1)
	add_child(_shadow)

	_summon = AnimatedSprite2D.new()
	_set_summon_frames(SUMMONS[0])
	_summon.modulate = Color(1, 1, 1, 0)
	add_child(_summon)

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = CharFrames.dante()
	_sprite.offset = Vector2(0, -16)
	_sprite.play("idle")
	add_child(_sprite)


func _shadow_tex() -> ImageTexture:
	var img := Image.create(12, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(2, 0, 8, 4), Color(0, 0, 0, 0.35))
	img.fill_rect(Rect2i(0, 1, 12, 2), Color(0, 0, 0, 0.35))
	return ImageTexture.create_from_image(img)


func get_move_input() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if external_move.length() > v.length():
		v = external_move
	return v.limit_length(1.0)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	if gifts.has("ash_to_ash"):
		_ash_t -= delta
		if _ash_t <= 0.0:
			_ash_t = Gifts.ASH_TICK
			ash_to_ash()
	_attack_cd = maxf(0.0, _attack_cd - delta * (1.0 - paralysis_cut()))  # 마비: 공격 속도 감소
	_dodge_cd = maxf(0.0, _dodge_cd - delta)
	for k: String in ego_cd:
		ego_cd[k] = maxf(0.0, float(ego_cd[k]) - delta)
	cards.tick(delta)
	if k_amp > 0 and alive:  # K사 앰플: 30초마다 (수치×2) 회복
		k_amp_t += delta
		if k_amp_t >= K_AMP_TICK:
			k_amp_t -= K_AMP_TICK
			heal(k_amp * K_AMP_HEAL)
			Gfx.burst(get_parent(), global_position + Vector2(0, -14), K_AMP_COLOR, 8, 30.0, 0.5, 1.5)
	if law_t > 0.0:  # 치안 수호: 빛 충전 +30%
		law_t = maxf(0.0, law_t - delta)
		cards.light = minf(Cards.LIGHT_MAX, cards.light + Cards.LIGHT_REGEN * delta * law_speed)
	chain_t = maxf(0.0, chain_t - delta)
	fish_t = maxf(0.0, fish_t - delta)
	if all_seeing > 0:  # 전부를 보는 시선: 30초마다 고정 피해
		all_seeing_t += delta
		if all_seeing_t >= ALL_SEEING_TICK:
			all_seeing_t -= ALL_SEEING_TICK
			_all_seeing_tick()
			if not alive:
				return
	sack_t = maxf(0.0, sack_t - delta)
	rio_t = maxf(0.0, rio_t - delta)
	if field_c > 0:
		field_t -= delta
		if field_t <= 0.0:
			_field_expire()
	screw_t = maxf(0.0, screw_t - delta)
	sun_tremor_t = maxf(0.0, sun_tremor_t - delta)
	match_card_t = maxf(0.0, match_card_t - delta)
	sun_guard_t = maxf(0.0, sun_guard_t - delta)
	_snap_t -= delta
	if _snap_t <= 0.0:
		_snap_t = SNAP_EVERY
		_snaps.append({"hp": hp, "sp": sp, "status": status.duplicate(true), "damage_down": damage_down, "freeze_hits": freeze_hits, "stagger": stagger})
		while _snaps.size() > int(REWIND_SECONDS / SNAP_EVERY) + 1:
			_snaps.pop_front()
	if guard_t > 0.0 or _guard_drawn:
		queue_redraw()
	guard_t = maxf(0.0, guard_t - delta)
	hammer_guard_t = maxf(0.0, hammer_guard_t - delta)
	_invuln_t = maxf(0.0, _invuln_t - delta)
	veil_t = maxf(0.0, veil_t - delta)
	veil_cd = maxf(0.0, veil_cd - delta)
	_hurt_flash = maxf(0.0, _hurt_flash - delta)
	if slow_t > 0.0:
		slow_t = maxf(0.0, slow_t - delta)
		if slow_t <= 0.0:
			slow_amt = 0.0
	if frozen_t > 0.0:  # 얼어붙음: 움직이지도, 공격·회피도 못 한다
		frozen_t = maxf(0.0, frozen_t - delta)
		velocity = Vector2.ZERO
		_dodge_t = 0.0
		_update_visual(delta, Vector2.ZERO)
		return
	if overheat_t > 0.0:  # 과충전 후 행동 불가
		overheat_t = maxf(0.0, overheat_t - delta)
		velocity = Vector2.ZERO
		_dodge_t = 0.0
		_update_visual(delta, Vector2.ZERO)
		return
	if stagger_t > 0.0:  # 흐트러짐: 움직이지도, 공격·회피도 못 한다
		stagger_t = maxf(0.0, stagger_t - delta)
		velocity = Vector2.ZERO
		_dodge_t = 0.0
		_update_visual(delta, Vector2.ZERO)
		return
	stagger = maxf(0.0, stagger - STAGGER_REGEN * delta)
	if status.has("burn"):
		_burn_t -= delta
		if _burn_t <= 0.0:
			_burn_t = BURN_TICK
			_trigger_status("burn")
		if not alive:
			return

	var input := get_move_input()
	if _dodge_t > 0.0:
		_dodge_t -= delta
		velocity = _dodge_dir * DODGE_SPEED
	else:
		velocity = input * move_speed()
		if input.length() > 0.15:
			facing = input.normalized()
	var pre_pos := global_position
	move_and_slide()
	if status.has("paralysis") and _dodge_t <= 0.0:  # 마비: 자기 걸음 16픽셀마다 -1
		paralysis_walk(global_position.distance_to(pre_pos))

	if Input.is_action_just_pressed("attack"):
		try_attack()
	if Input.is_action_just_pressed("dodge"):
		try_dodge()
	if InputMap.has_action("ego_1") and Input.is_action_just_pressed("ego_1"):
		try_ego(0)
	if InputMap.has_action("ego_2") and Input.is_action_just_pressed("ego_2"):
		try_ego(1)
	if InputMap.has_action("ego_3") and Input.is_action_just_pressed("ego_3"):
		try_ego(2)
	if InputMap.has_action("rewind") and Input.is_action_just_pressed("rewind"):
		try_rewind()
	if InputMap.has_action("veil") and Input.is_action_just_pressed("veil"):
		try_veil()
	for ci in Cards.HAND:
		var act := "card_%d" % (ci + 1)
		if InputMap.has_action(act) and Input.is_action_just_pressed(act):
			try_card(ci)
	_update_visual(delta, input)


## 지금 상태에 맞는 애니메이션 이름.
func current_anim() -> String:
	return _sprite.animation


## 지금 보이는 동작 그림 한 장 (거울 반사용)
func frame_texture() -> Texture2D:
	if _sprite == null or _sprite.sprite_frames == null:
		return null
	return _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)


func is_flipped() -> bool:
	return _sprite != null and _sprite.flip_h


func _pick_anim(input: Vector2) -> String:
	if _dodge_t > 0.0:
		return "dodge"
	if _hurt_anim_t > 0.0:
		return "hurt"
	if _command_t > 0.0:
		return "command"
	if input.length() > 0.15:
		return "walk"
	return "idle"


func _update_visual(delta: float, input: Vector2) -> void:
	_hurt_anim_t = maxf(0.0, _hurt_anim_t - delta)
	_command_t = maxf(0.0, _command_t - delta)
	if absf(facing.x) > 0.1:
		_sprite.flip_h = facing.x < 0.0
	var anim := _pick_anim(input)
	if _sprite.animation != anim:
		_sprite.play(anim)
	if anim == "walk":
		# 조이스틱을 덜 기울이면 천천히 걷는다
		_sprite.speed_scale = clampf(input.length(), 0.5, 1.0)
	else:
		_sprite.speed_scale = 1.0
	if frozen_t > 0.0 or stagger_t > 0.0 or overheat_t > 0.0:
		_sprite.speed_scale = 0.0
	# 회피 잔상
	if _dodge_t > 0.0:
		_ghost_t -= delta
		if _ghost_t <= 0.0:
			_ghost_t = 0.035
			_spawn_ghost()
	var m := Color(1, 1, 1, 1)
	if frozen_t > 0.0:
		m = Color(0.6, 0.85, 1.4, 1)
	elif overheat_t > 0.0:
		m = Color(0.7, 0.9, 1.5, 1) if fmod(overheat_t, 0.3) < 0.15 else Color(0.85, 0.95, 1.2, 1)
	elif stagger_t > 0.0:
		m = Color(1.25, 1.1, 0.55, 1)
	elif _dodge_t > 0.0:
		m = Color(0.85, 0.92, 1.0, 0.85)
	elif _hurt_flash > 0.0:
		m = Color(1.0, 0.35, 0.35, 1)
	elif _invuln_t > 0.0 and int(_invuln_t * 20.0) % 2 == 0:
		m = Color(1, 1, 1, 0.6)
	if veil_t > 0.0:  # J사 장막: 은신 중엔 몸이 희미하게 일렁인다
		m.a *= 0.28 + 0.1 * sin(Time.get_ticks_msec() * 0.012)
	_sprite.modulate = m


func _spawn_ghost() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var g := Sprite2D.new()
	g.texture = _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	g.offset = _sprite.offset
	g.flip_h = _sprite.flip_h
	g.global_position = global_position
	g.material = _ghost_material()
	parent.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.2)
	tw.tween_callback(g.queue_free)


static var _ghost_mat: ShaderMaterial


## 잔상: 단테 모양 그대로의 푸른 실루엣을 더하기 합성으로 그린다.
static func _ghost_material() -> ShaderMaterial:
	if _ghost_mat == null:
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
render_mode blend_add;
uniform vec4 tint : source_color = vec4(0.3, 0.5, 1.0, 0.45);
void fragment() {
	COLOR = vec4(tint.rgb, COLOR.a * tint.a);
}"""
		_ghost_mat = ShaderMaterial.new()
		_ghost_mat.shader = sh
	return _ghost_mat


func is_dodging() -> bool:
	return _dodge_t > 0.0


func attack_cooldown_ratio() -> float:
	return _attack_cd / ATTACK_COOLDOWN


func dodge_cooldown_ratio() -> float:
	return _dodge_cd / DODGE_COOLDOWN


## 기본 공격. 맞힌 적 수를 돌려준다. 쿨다운 중이면 -1.
## 말을 걸 수 있는 가장 가까운 NPC (없으면 null)
func nearby_npc() -> Npc:
	var best: Npc = null
	var best_d := INF
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		var npc := n as Npc
		if npc and npc.in_range(global_position):
			var d := npc.global_position.distance_to(global_position)
			if d < best_d:
				best = npc
				best_d = d
	return best


func try_attack() -> int:
	if not alive or _attack_cd > 0.0 or _dodge_t > 0.0 or is_frozen():
		return -1
	var npc := nearby_npc()
	if npc:  # NPC 앞에서는 공격 대신 말을 건다
		_attack_cd = ATTACK_COOLDOWN
		npc.interact()
		return 0
	_brig_attack()
	attack_serial += 1
	call_deferred("reduce_paralysis", 1)  # 마비: 공격할 때마다 -1 (이번 공격까지는 적용)
	_attack_cd = ATTACK_COOLDOWN * (1.0 + Gifts.total(gifts, "attack_cd_mult")) / screw_mult("attack_speed_up") / (1.0 + law_speed if law_t > 0.0 else 1.0)
	if status.has("bleed"):  # 출혈: 움직여 공격하면 상처가 벌어진다
		_trigger_status("bleed")
		if not alive:
			return 0
	var striker := current_summon()
	last_skill = {"kind": "basic", "id": "", "sinner": striker, "name": "기본 공격", "range": ATTACK_RANGE, "mult": 1.0, "t": Time.get_ticks_msec()}
	GameAudio.play("summon")
	GameAudio.play("swing_heavy" if striker in HEAVY_SWING else "swing")
	_play_summon_strike()
	var fx_parent := get_parent()
	if striker == "don_quixote":  # 랜스 찌르기: 곧게 뻗는 관통 궤적
		SlashVfx.spawn_thrust(fx_parent, global_position + Vector2(0, -17) + facing * 10.0, facing, SUMMON_TINT.lightened(0.5))
	elif striker == "meursault":  # 건틀릿 주먹: 맞은 자리에 퍼지는 충격파
		SlashVfx.spawn_impact(fx_parent, global_position + Vector2(0, -22) + facing * 33.0, facing, SUMMON_TINT.lightened(0.5))
	elif striker == "hong_lu":  # 키보다 긴 언월도: 가장 넓게 휩쓰는 참격 궤적
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -14) + facing * 12.0, facing, SUMMON_TINT.lightened(0.5), 36.0)
	elif striker == "heathcliff":  # 큰 야구방망이를 크게 휘두른다: 넓은 궤적 + 맞은 자리 충격
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -12) + facing * 10.0, facing, SUMMON_TINT.lightened(0.5), 30.0)
		SlashVfx.spawn_impact(fx_parent, global_position + Vector2(0, -14) + facing * 28.0, facing, SUMMON_TINT.lightened(0.5))
	elif striker == "ishmael":  # 메이스를 머리 위에서 내리찍는다: 짧은 궤적 + 앞쪽 바닥 충격
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -14) + facing * 12.0, facing, SUMMON_TINT.lightened(0.5), 26.0)
		SlashVfx.spawn_impact(fx_parent, global_position + Vector2(0, -6) + facing * 30.0, facing, SUMMON_TINT.lightened(0.5))
	elif striker == "rodya":  # 큰 도끼를 어깨 너머에서 내리찍는다: 넓은 궤적 + 날이 박힌 자리 충격
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -13) + facing * 11.0, facing, SUMMON_TINT.lightened(0.5), 32.0)
		SlashVfx.spawn_impact(fx_parent, global_position + Vector2(0, -8) + facing * 27.0, facing, SUMMON_TINT.lightened(0.5))
	elif striker == "sinclair":  # 거대한 할버드를 길게 휩쓴다: 가장 넓은 궤적 + 끝자락 충격
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -13) + facing * 13.0, facing, SUMMON_TINT.lightened(0.5), 36.0)
		SlashVfx.spawn_impact(fx_parent, global_position + Vector2(0, -12) + facing * 32.0, facing, SUMMON_TINT.lightened(0.5))
	elif striker == "outis":  # 팔카타로 빠르게 베어 넘긴다: 중간 크기 참격 궤적
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -12) + facing * 10.0, facing, SUMMON_TINT.lightened(0.5), 28.0)
	elif striker == "gregor":  # 벌레 팔을 크게 휘둘러 할퀸다: 넓은 궤적 두 겹
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -13) + facing * 11.0, facing, SUMMON_TINT.lightened(0.5), 32.0)
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -9) + facing * 9.0, facing, Color("#c89070"), 24.0)
	elif striker == "ryoshu":  # 긴 대태도를 칼집째 크게 휘두른다: 넓은 참격 궤적
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -12) + facing * 10.0, facing, SUMMON_TINT.lightened(0.5), 30.0)
	else:
		SlashVfx.spawn(fx_parent, global_position + Vector2(0, -8) + facing * 8.0, facing, SUMMON_TINT.lightened(0.5))
	var hits := 0
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if not e.has_method("take_hit") or not e.is_alive():
			continue
		var to: Vector2 = (e as Node2D).global_position - global_position
		var dist := to.length()
		if dist > ATTACK_RANGE + e.radius:
			continue
		if dist > 6.0 and rad_to_deg(absf(facing.angle_to(to))) > ATTACK_ARC_DEG:
			continue
		var dmg := maxi(1, int(round(_rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX) * attack_mult() * poise_roll((e as Node2D).global_position))))
		_basic_hitting = true
		e.take_hit(dmg, to.normalized() if dist > 0.01 else facing)
		_basic_hitting = false
		hits += 1
	if hits > 0:
		cards.add_light(Cards.LIGHT_ON_HIT)
		shake_requested.emit(1.5)
	return hits


func _set_summon_frames(key: String) -> void:
	_summon.sprite_frames = SinnerArt.strike_frames(key)
	_summon.animation = "strike"
	# 캔버스 맨 아래가 발: 발이 단테 발 높이에 오도록
	_summon.offset = Vector2(0, -SinnerArt.canvas_size(key).y / 2.0)


## 이번 기본 공격을 맡을 수감자 키.
func current_summon() -> String:
	return SUMMONS[_summon_index]


## 지금 화면에 나온(또는 마지막으로 나온) 소환 수감자의 애니메이션 프레임 수.
func summon_frame_count() -> int:
	return _summon.sprite_frames.get_frame_count("strike")


func _play_summon_strike() -> void:
	# 단테가 팔을 뻗어 지휘하면, 수감자가 옆에 나타나 준비 → 공격 → 마무리 동작을 하고 사라진다
	var key := current_summon()
	_summon_index = (_summon_index + 1) % SUMMONS.size()
	_show_strike(key)


## 수감자 key 가 단테 앞에 나타나 한 번 치고 사라지는 연출 (기본 공격·카드 공용).
## hold: 공격 연출이 끝날 때까지 남아 있을 시간 (사용자 지정: 공격이 끝나야 수감자·인격 잔상이 사라진다).
func _show_strike(key: String, identity := "", skill := false, hold := -1.0) -> void:
	_command_t = 0.22
	_sprite.play("command")
	_set_summon_frames(key)
	if identity != "":  # 인격 카드: 인격 옷차림으로 나온다
		_summon.sprite_frames = IdentityArt.skill_frames(identity)
		_summon.offset = Vector2(0, -IdentityArt.canvas_size(identity).y / 2.0)
	elif skill:  # 카드 스킬: 기본 공격보다 크게 움직이는 스킬 동작 (8프레임)
		_summon.sprite_frames = SinnerArt.skill_frames(key)
	# 돈키호테는 랜스를 내지르며 앞으로 크게 돌진한다
	var start := 8.0 if key == "don_quixote" else 13.0
	var reach := 26.0 if key == "don_quixote" else 20.0
	_summon.position = facing * start
	_summon.flip_h = facing.x < 0.0
	_summon.modulate = Color(0.85, 0.92, 1.15, 0.95)  # 소환 잔상: 살짝 푸른빛
	_summon.frame = 0
	_summon.play("strike")
	# 연타 시 이전 소환의 사라지는 연출이 새 수감자까지 지우지 않도록 멈춘다
	if _summon_tween and _summon_tween.is_valid():
		_summon_tween.kill()
	var tw := create_tween()
	_summon_tween = tw
	tw.tween_property(_summon, "position", facing * reach, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	var stay := 0.3 if skill or identity != "" else 0.16  # 스킬 동작은 8프레임이라 더 오래 보인다
	if hold > 0.0:
		stay = maxf(stay, hold - 0.1 - SUMMON_FADE)
	summon_stay = stay
	tw.tween_interval(stay)
	tw.tween_property(_summon, "modulate:a", 0.0, SUMMON_FADE)


## fx 의 before 번째 자식부터 새로 생긴 연출(FxNode) 중 가장 늦게 끝나는 것까지 남은 시간
static func vfx_span(fx: Node, before: int) -> float:
	var m := 0.0
	for i in range(before, fx.get_child_count()):
		var c := fx.get_child(i)
		if c is FxNode:
			m = maxf(m, (c as FxNode).life - (c as FxNode).t)
	return m


## 도상구축 덱으로 손패를 새로 뽑는다 (스테이지·던전 방 시작, 덱 편집 후).
func reset_cards(seed_value: int = -1) -> void:
	cards.setup(inventory.deck, seed_value)
	guard_t = 0.0


## 손패 i 번째 카드를 쓴다. 맞힌 적 수 (방어 카드는 0), 못 쓰면 -1.
## 지금 적을 때리는 공격의 수감자 (카드·E.G.O). 기본 공격이면 "".
func hit_sinner() -> String:
	if _basic_hitting:
		return ""
	return str(last_skill.get("sinner", ""))


func try_card(i: int) -> int:
	skill_ctx = "card"
	skill_burns = i >= 0 and i < cards.hand.size() and Cards.inflicts_burn(Cards.get_def(str(cards.hand[i])))
	_plume_done.clear()
	var r := _try_card(i)
	skill_ctx = ""
	skill_burns = false
	return r


func _try_card(i: int) -> int:
	if not alive or is_frozen() or _dodge_t > 0.0 or not cards.can_play(i):
		return -1
	var pre := Cards.get_def(str(cards.hand[i]))
	if pre.has("poise_req") and poise_p < int(pre["poise_req"]):  # 숨고르기: 자신의 호흡이 40 이상이 아니면 사용 불가
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "호흡 %d 필요 (지금 %d)" % [int(pre["poise_req"]), poise_p], Color("#8ab0e8"))
		return -1
	var id := cards.play(i)
	attack_serial += 1
	_brig_attack()
	call_deferred("reduce_paralysis", 1)  # 마비: 공격할 때마다 -1 (이번 공격까지는 적용)
	var d := Cards.effective_def(id, inventory.deck)
	var key: String = d["sinner"]
	last_skill = {"kind": "card", "id": id, "sinner": key, "name": Cards.name_of(id), "range": float(d.get("range", ATTACK_RANGE)),
		"mult": float(d.get("mult", 1.0)) * int(d.get("hits", 1)), "t": Time.get_ticks_msec()}
	GameAudio.play("card")
	var fx := get_parent()
	var tint := Cards.color_of(id).lightened(0.45)
	DamageNumber.spawn(fx, global_position + Vector2(0, -40), Cards.name_of(id), tint)
	if d.has("sp_cost"):  # 쥐어들 자 싱클레어: 사용하자마자 자신의 정신력 감소 (처단 장착 시 증가)
		var spc := int(d["sp_cost"])
		set_sp(sp - spc)
		DamageNumber.spawn(fx, global_position + Vector2(14, -50), ("정신력 -%d" % spc) if spc > 0 else ("정신력 +%d" % -spc), Color("#8ab0e8"))
	if d.has("tremor_burst"):
		last_tremor_burst = 0
	if d.has("self_charge"):  # 한탕 해볼까: 사용하자마자 자신의 충전 횟수 +6
		add_charge(int(d["self_charge"]))
	if d.has("self_slow"):  # 부식성 점액 타격: 사용 시 3초간 자신의 이동 속도 -20%
		apply_slow(float(d["self_slow"][0]), float(d["self_slow"][1]))
	if d.has("self_poise"):  # 과호흡: 사용하자마자 호흡 위력 +8 (횟수가 없으면 1)
		add_poise(int(d["self_poise"]), 0 if poise_c > 0 else 1)
	var burst_mult := 1.0
	if d.has("charge_burst"):  # 마무리 가속: 충전을 전부 소모, 1당 진동 폭발 흐트러짐 +5% (최대 +50%)
		var cb: Array = d["charge_burst"]
		last_charge_used = charge_c
		burst_mult += minf(float(cb[1]), charge_c * float(cb[0]))
		if charge_c > 0:
			DamageNumber.spawn(fx, global_position + Vector2(-14, -50), "충전 -%d" % charge_c, Color("#e8c84a"))
		charge_c = 0
	charge_paid = false
	last_overcharge_hp = 0
	whip_self = false
	low_breath = d.has("low_hp_breath") and float(hp) < float(max_hp) * float(d["low_hp_breath"][0])  # 숨고르기: 체력 25% 미만
	last_breath_heal = 0
	if d.has("mind_whip"):  # 정신 채찍: 충전이 10 미만이면 자신을 공격, 그리고 충전 8 소모 (모자라면 과충전 규칙)
		var mw: Array = d["mind_whip"]
		whip_self = charge_p < int(mw[1])
		spend_charge(int(mw[0]), true)
	_oc_count = 0
	_oc_pot = 0
	last_tea_poise = 0
	last_blaze_stagger = 0.0
	last_field_deploy = 0
	last_knowledge = knowledge()
	last_dieci_sp = 0
	if d.has("field_deploy") and charge_c >= int(d["field_deploy"]):  # 충전 역장 전개 (W사 홍루): 충전 횟수 10 이상이면 전부 소모해 (소모/2) 충전 역장
		var spent := charge_c
		charge_c = 0
		last_field_deploy = int(floorf(float(spent) / 2.0))
		DamageNumber.spawn(fx, global_position + Vector2(-14, -50), "충전 횟수 -%d" % spent, Color("#7ad8ff"))
		if last_field_deploy > 0:
			add_field(last_field_deploy)
	if d.has("k_amp_gain"):  # 대상 적출 (K사 3등급 적출직 홍루): 사용 시 K사 앰플 +2
		add_k_amp(int(d["k_amp_gain"]))
		if not alive:
			return 0
	if d.has("law_buff"):  # 치안 수호: 사용 시 10초간 받는 피해 -10%, 이동·공격 속도(기본 공격·빛 충전) +30% (다시 쓰면 10초 새로)
		var lb: Array = d["law_buff"]
		law_guard = float(lb[0])
		law_speed = float(lb[1])
		law_t = float(lb[2])
		DamageNumber.spawn(fx, global_position + Vector2(0, -60), "받는 피해 -%d%% · 속도 +%d%%" % [int(round(law_guard * 100.0)), int(round(law_speed * 100.0))], Color("#f0d060"))
	if d.has("overcharge_all"):  # 과충전(W사 파우스트): 충전·충전 횟수를 모두 소모
		_oc_count = charge_c
		_oc_pot = charge_p
		last_overcharge_used = [charge_p, charge_c]
		if charge_c > 0 or charge_p > 0:
			DamageNumber.spawn(fx, global_position + Vector2(-14, -50), "충전 -%d · 횟수 -%d" % [charge_p, charge_c], Color("#7ad8ff"))
		charge_c = 0
		charge_p = 0
	charge_bonus = 0.0
	if d.has("charge_tiers"):  # 차원의 틈: 충전 15 소모 → +50%, 15 미만이면 충전 10 소모 → +25% (10은 과충전으로 대신 낼 수 있음)
		for tier: Array in d["charge_tiers"]:
			if charge_c >= int(tier[0]) or tier == (d["charge_tiers"] as Array).back():
				if spend_charge(int(tier[0])):
					charge_bonus = float(tier[1])
				break
	if d.has("charge_cost"):  # 공간 절단: 충전 횟수 10 소모 (모자라면 패시브 과충전으로 체력 대신)
		charge_paid = spend_charge(int(d["charge_cost"][0]))
	if d.has("self_status"):  # 퍼져라!: 사용하자마자 자신에게 침잠 6, 침잠 횟수 +3
		var ss: Array = d["self_status"]
		apply_status(str(ss[0]), int(ss[1]), int(ss[2]))
	if d.has("self_count"):  # 피를 머금은 향기: 사용하자마자 자신의 진동 횟수 +6
		var sc: Array = d["self_count"]
		add_status_count(str(sc[0]), int(sc[1]))
	# 알싸한 꽃향기 (패시브): 진동 스킬을 4번 이상 썼으면, 2명 이상 공격할 때 피해 +30%
	if Cards.inflicts_tremor(d) or d.has("tremor_burst") or (d.has("self_count") and str(d["self_count"][0]) == "tremor"):
		tremor_skill_uses += 1
	var spicy_on := spicy_active()  # 이번이 4번째 진동 스킬이면 이번 공격부터
	last_deluge = -1
	if d["kind"] == "guard":
		_play_ego_sinner(key)
		SinnerSkillVfx.spawn(fx, key, global_position, facing, 24.0)
		guard_t = float(d["time"])
		guard_amount = float(d["guard"])
		GameAudio.play("guard")
		Gfx.flash(fx, global_position + Vector2(0, -10), Color("#e8c070"), 0.9, 0.8, 0.4)
		return 0
	GameAudio.play("swing_heavy" if key in HEAVY_SWING else "swing")
	var rng_: float = d["range"]
	var origin := global_position
	var fx_before := fx.get_child_count()
	if not Cards.is_identity(id):  # 기본 수감자 카드: 수감자 전용 스킬 연출 (영상 흐름 참고)
		if str(d["kind"]) == "line" and float(d.get("dash", 0.0)) > 0.0:
			move_and_collide(facing * float(d["dash"]))
		SinnerSkillVfx.spawn(fx, key, origin, facing, rng_)
	else:
		_identity_card_vfx(d, fx, origin, tint, rng_)
	if Cards.is_identity(id):
		_identity_flourish(id, origin, fx)
	# 공격 연출이 끝날 때까지 수감자·인격 잔상을 남긴다
	_show_strike(key, id if Cards.is_identity(id) else "", true, vfx_span(fx, fx_before))
	if whip_self:  # 정신 채찍이 자신을 때린다: 카드 피해만큼 피해 + 침잠 4 + 같은 양의 흐트러짐
		last_whip_self_dmg = 0
		for h in int(d.get("hits", 1)):
			var sb := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			var sd := maxi(1, int(round(sb * float(d["mult"]) * attack_mult())))
			var hp0 := hp
			take_damage(sd, -facing)
			last_whip_self_dmg += maxi(0, hp0 - hp)
			_add_stagger(float(sd) * float(d.get("stagger_ratio", 0.0)))
		for inf: Array in d.get("inflicts", []):
			apply_status(str(inf[0]), int(inf[1]), 1)
		DamageNumber.spawn(fx, global_position + Vector2(0, -58), "정신 채찍이 자신을 공격!", Color("#ff9a3a"))
		return 0
	var hits := 0
	var letter_left := 1 if has_letter() and Cards.inflicts_rupture(d) else 0  # 전해진 편지: 파열 카드 적중 시 파열 15·3 (카드마다 한 번)
	last_letter = null
	var spicy := 1.0
	last_spicy = false
	if spicy_on:
		var targets := 0
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).is_alive() and _card_hits(d, origin, e as Enemy):
				targets += 1
		if targets >= int(SPICY[1]):
			spicy += float(SPICY[2])
			last_spicy = true
			DamageNumber.spawn(fx, global_position + Vector2(0, -52), "알싸한 꽃향기", Color("#f2c21c"))
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if not (e is Enemy) or not (e as Enemy).is_alive():
			continue
		var en := e as Enemy
		if not _card_hits(d, origin, en):
			continue
		var to := en.global_position - origin
		var dir := to.normalized() if to.length() > 0.01 else facing
		var tgt_dealt := 0  ## 이 대상에게 준 피해 합 (홍염권 흐트러짐)
		var tgt_broke := false  ## 순환하는 지식: 이 대상이 흐트러지거나 죽어 정신력을 이미 얻었는지
		for h in int(d.get("hits", 1)):
			if not en.is_alive():
				break
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			var mult := float(d["mult"]) * identity_mult(d, en, fx) * sun_card_mult(d) * burn_card_mult(d, en) * impurity_mult(d, en) * completeness_mult(d, en) * glasses_mult(en) * spicy
			var dealt := maxi(1, int(round(base * mult * attack_mult() * poise_roll(en.global_position))))
			var hp_before := en.hp
			var was_staggered := en.is_staggered()
			en.take_hit(dealt, dir * float(d.get("knock", 1.0)))
			tgt_dealt += maxi(0, hp_before - en.hp) if en.hp <= hp_before else dealt
			_identity_after_hit(d, en, maxi(0, hp_before - en.hp) if en.hp <= hp_before else dealt, fx)
			if d.has("low_hp_breath") and low_breath:  # 숨고르기: 체력 25% 미만이면 준 피해의 100%만큼 회복
				var heal := int(round(float(maxi(0, hp_before - en.hp)) * float(d["low_hp_breath"][3])))
				if heal > 0 and alive:
					hp = mini(max_hp, hp + heal)
					last_breath_heal += heal
					hp_changed.emit(hp, max_hp)
					DamageNumber.spawn(fx, global_position + Vector2(0, -46), "+%d" % heal, Color("#6ae08a"))
			if d.has("kill_buff") and (not en.is_alive() or (not was_staggered and en.is_staggered())):  # 이문정주: 이 공격으로 죽거나 흐트러지면 10초간 피해 +10%
				var kb: Array = d["kill_buff"]
				if rio_t <= 0.0:
					DamageNumber.spawn(fx, global_position + Vector2(0, -60), "피해량 +%d%%" % int(round(float(kb[0]) * 100.0)), Color("#ff9a3a"))
				rio_up = float(kb[0])
				rio_t = float(kb[1])
			if d.has("break_sp") and not tgt_broke and (not en.is_alive() or (not was_staggered and en.is_staggered())):  # 순환하는 지식: 대상이 흐트러지거나 죽으면 정신력 +10 (대상마다 한 번)
				tgt_broke = true
				set_sp(sp + int(d["break_sp"]))
				last_dieci_sp += int(d["break_sp"])
				DamageNumber.spawn(fx, global_position + Vector2(0, -52), "정신력 +%d" % int(d["break_sp"]), Color("#f0d060"))
			if d.has("kill_field") and not en.is_alive() and hp_before > 0:  # 차원의 틈: 처치하면 충전 역장 +5
				add_field(int(d["kill_field"]))
			if d.has("timed_vuln") and en.is_alive():  # 뮬리네: 맞은 적은 5초간 받는 피해 +10%
				en.add_seven_vuln(float(d["timed_vuln"][0]), float(d["timed_vuln"][1]))
			if d.has("stagger_ratio") and en.is_alive():  # 정신 채찍: 피해의 100%만큼 흐트러짐 피해
				en.add_stagger(float(dealt) * float(d["stagger_ratio"]))
			if d.has("stagger_extra") and was_staggered and en.is_alive():  # 한탕 해볼까: 흐트러진 대상에게 피해의 25% 추가 피해
				var extra := maxi(1, int(round(dealt * float(d["stagger_extra"]))))
				last_stagger_extra = extra
				en.take_hit(extra, Vector2.ZERO)
		var rup_before := en.status_potency("rupture")
		if d.has("inflicts") and en.is_alive():  # 여러 상태를 대상마다 한 번씩 (자멸적 정화: 화상 3, 출혈 3)
			for inf: Array in d["inflicts"]:
				en.apply_status(str(inf[0]), int(inf[1]) * zealot_bleed_mult(d, str(inf[0])) * letter_status_mult(str(inf[0])), int(inf[2]) if inf.size() > 2 else 0)
		if d.has("inflict_counts") and en.is_alive():  # 순환하는 지식: 침잠 횟수 6 부여
			for ic: Array in d["inflict_counts"]:
				en.add_status_count(str(ic[0]), int(ic[1]))
		if d.has("blaze_fist") and en.is_alive():  # 홍염권: 화상을 건 뒤 대상의 화상 횟수가 6 이상이면 준 피해의 30%만큼 흐트러짐 피해
			var bf: Array = d["blaze_fist"]
			if en.status_count("burn") >= int(bf[0]) and tgt_dealt > 0:
				var stg := float(tgt_dealt) * float(bf[1])
				en.add_stagger(stg)
				last_blaze_stagger = stg
				DamageNumber.spawn(fx, en.global_position + Vector2(0, -44), "흐트러짐 +%d" % int(round(stg)), Color("#ff9a3a"))
		if d.has("tea_poise") and en.is_alive():  # 차가 식기 전에... (프로파일링 패시브): 이 카드로 건 파열만큼 호흡 위력, 횟수 +1
			var rup_gain := en.status_potency("rupture") - rup_before
			if rup_gain > 0:
				add_poise(rup_gain, 1)
				last_tea_poise += rup_gain
		if d.has("overcharge_all") and _oc_pot > 0 and en.is_alive():  # 과충전: 소모한 충전 x 2 만큼 흐트러짐 피해 (대상마다 한 번)
			en.add_stagger(float(_oc_pot) * float(d["overcharge_all"][1]))
		if d.has("rift") and en.is_alive():  # 차원의 틈: 차원 균열 2 (5 이상이면 수치만큼 파열로 변환)
			en.add_rift(int(d["rift"]))
		if d.has("deluge") and en.is_alive():  # 피를 머금은 향기: 침잠 6 이상·정신력 -45 이하(정신력 없는 환상체는 침잠만)면 침잠쇄도
			var dl: Array = d["deluge"]
			if en.status_potency("sinking") >= int(dl[0]) and (not en.has_sp() or en.sp <= int(dl[1])):
				last_deluge = en.sinking_deluge(int(dl[1]))
		if d.has("tremor_burst") and en.is_alive():  # 한탕 해볼까: 진동 6 뒤 진동 폭발
			for k in int(d["tremor_burst"]):
				if en.tremor_burst(burst_mult, int(d.get("burst_count_loss", 1))):
					last_tremor_burst += 1
		if d.has("timed_weaken") and en.is_alive():  # 퍼져라!: 맞은 적은 3초간 주는 피해 -10% (대상마다 한 번)
			var tw: Array = d["timed_weaken"]
			en.add_timed_weaken(float(tw[0]), float(tw[1]))
			DamageNumber.spawn(fx, en.global_position + Vector2(0, -30), "피해량 -%d%%" % int(round(float(tw[0]) * 100.0)), Color("#6ad8c0"))
		if letter_left > 0 and en.is_alive():  # 전해진 편지: 이 카드의 첫 적중 대상에게 파열 위력 15, 횟수 3
			letter_left -= 1
			last_letter = en
			en.apply_status("rupture", int(LETTER[0]), int(LETTER[1]))
		if d.has("nail") and en.is_alive():  # 못 (쥐는 자 파우스트·쥐어들 자 싱클레어 1, 광적인 심판 2): 대상마다 한 번
			en.add_nail(int(d["nail"]) + (1 if zealot_boost(d) else 0))  # 완전함: N사 광신도 공격의 못 +1
		Gfx.burst(fx, en.global_position + Vector2(0, -8), tint, 10, 60.0, 0.35, 1.6)
		hits += 1
	if hits > 0 and d.has("hit_sp"):  # 홍염권: 적중하면 정신력 +6 (카드마다 한 번, 조건 없음)
		set_sp(sp + int(d["hit_sp"]))
		DamageNumber.spawn(fx, global_position + Vector2(14, -50), "정신력 +%d" % int(d["hit_sp"]), Color("#8ab0e8"))
	if hits > 0 and d.has("hit_charge"):  # 차원의 틈: 적중하면 충전(위력) 3 (카드마다 한 번)
		add_charge_p(int(d["hit_charge"]))
	if d.has("overcharge_all"):  # 과충전(W사 파우스트): 사용 후 5초간 행동 불가
		overheat_t = float(d["overcharge_all"][2])
		OverheatSparksVfx.attach(self, overheat_t)
		DamageNumber.spawn(fx, global_position + Vector2(0, -62), "과열! 행동 불가", Color("#7ad8ff"))
	if hits > 0 and d.has("self_guard"):  # 이단 말살: 적중하면 받는 피해 감소 (다시 맞히면 시간 갱신)
		hammer_guard = float(d["self_guard"][0])
		hammer_guard_t = float(d["self_guard"][1])
		DamageNumber.spawn(fx, global_position + Vector2(0, -46), "받는 피해 -%d%%" % int(round(hammer_guard * 100.0)), Color("#d8c8b8"))
	if hits > 0:
		shake_requested.emit(2.5)
		Gfx.flash(fx, global_position + facing * 20.0 + Vector2(0, -10), tint, 1.0, 1.0, 0.2)
		Gfx.hit_stop(get_tree(), 0.05)
	return hits


## 인격 카드 피해 배율 (사용자 지정 효과). 맞히기 전 대상 상태로 계산한다.
func identity_mult(d: Dictionary, en: Enemy, fx: Node) -> float:
	var m := 1.0
	if d.has("charge_tiers"):  # 차원의 틈: 충전 소모 피해 증가
		m += charge_bonus
	if d.has("rupture_per"):  # 프로파일링: 대상의 파열 3당 피해 +10%
		var rb: Array = d["rupture_per"]
		m += floorf(float(en.status_potency("rupture")) / float(rb[0])) * float(rb[1])
	if d.has("overcharge_all"):  # 과충전: 소모한 충전 횟수 x 2% 피해 증가
		m += _oc_count * float(d["overcharge_all"][0])
	if d.has("charge_cost") and charge_paid:  # 공간 절단: 충전 10을 소모했으면 +40%
		m += float(d["charge_cost"][1])
	if d.has("poise_bonus"):  # 과호흡: 호흡 위력 10당 +100%
		m += float(d["poise_bonus"][1]) * float(poise_p / int(d["poise_bonus"][0]))
	if d.has("count_bonus") and status_count(str(d["count_bonus"][0])) >= int(d["count_bonus"][1]):  # 피를 머금은 향기: 진동 횟수 10 이상이면 +40%
		m += float(d["count_bonus"][2])
	if d.has("target_tremor_bonus"):  # 진압: 대상의 진동 5당 +1%
		var tb: Array = d["target_tremor_bonus"]
		m += float(tb[1]) * float(en.status_potency("tremor") / int(tb[0]))
	if d.has("low_hp_breath") and low_breath:  # 숨고르기: 체력 25% 미만이면 호흡 20당 +100%
		var lb2: Array = d["low_hp_breath"]
		m += float(lb2[2]) * float(poise_p / int(lb2[1]))
	if d.has("burn_bonus") and en.status_potency("burn") >= int(d["burn_bonus"][0]) and en.status.has("burn") and int(en.status["burn"]["count"]) >= int(d["burn_bonus"][1]):  # 이문정주: 화상·화상 횟수 6 이상이면 +50%
		m += float(d["burn_bonus"][2])
	if d.has("knowledge_bonus") and last_knowledge >= int(d["knowledge_bonus"][0]):  # 순환하는 지식: 탐구한 지식 3 이상이면 지식 1당 +10%
		m += float(last_knowledge) * float(d["knowledge_bonus"][1])
	if d.has("sinking_per"):  # 순환하는 지식: 대상의 침잠 1당 +3% (최대 +30%)
		var spd: Array = d["sinking_per"]
		m += minf(float(spd[1]), float(en.status_potency("sinking")) * float(spd[0]))
	if d.has("sp_bonus"):  # 홍루 콩콩이파 두목: 자신의 정신력 10당 +10%
		m += float(d["sp_bonus"]) * float(maxi(0, sp) / 10)
	if d.has("lucky_chance") and _rng.randf() < float(d["lucky_chance"]):  # 50% 확률로 +200%
		m += float(d["lucky_bonus"])
		DamageNumber.spawn(fx, en.global_position + Vector2(0, -34), "난도질!", Color("#ff7a6a"))
	if d.has("rupture_bonus") and en.status.has("rupture"):  # 그레고르: 대상에게 파열이 있으면 +30%
		m += float(d["rupture_bonus"])
	if d.has("unhurt_bonus") and unhurt:  # 파우스트: 피해를 한 번도 받지 않았다면 +100%
		m += float(d["unhurt_bonus"])
	if d.has("machine_bonus") and en.def.get("machine_fused", false):  # 자멸적 정화: 기계융합생명체에게 +100%
		m += float(d["machine_bonus"])
	if d.has("sp_negative_bonus") and sp < 0:  # 자멸적 정화: 자신의 정신력이 0 미만이면 +100%
		m += float(d["sp_negative_bonus"])
	if d.has("sp_positive_bonus") and sp >= 0:  # 자멸적 정화(처단 장착): 자신의 정신력이 0 이상이면 +110%
		m += float(d["sp_positive_bonus"])
	if d.has("bleed_bonus") and en.status.has("bleed") and int(en.status["bleed"]["potency"]) >= int(d["bleed_bonus"][0]):  # 처단: 대상 출혈 15 이상이면 +70%
		m += float(d["bleed_bonus"][1])
	if d.has("lost_hp_bonus"):  # 무엇이든 요리할 수 있지: 대상의 잃은 체력 5%당 +10%
		var lb: Array = d["lost_hp_bonus"]
		m += float(lb[1]) * float(lost_hp_steps(en, float(lb[0])))
	if d.has("bleed_count_bonus") and en.status.has("bleed") and int(en.status["bleed"]["count"]) >= int(d["bleed_count_bonus"][0]):  # 재료 해체: 출혈 횟수 3 이상이면 +50%
		m += float(d["bleed_count_bonus"][1])
	if d.has("zealot_bonus"):  # 처단: 덱의 N사 광신도 카드 5장당 +100%, 철의 단죄: 1장당 +5%
		m += float(d["zealot_bonus"][1]) * float(Cards.zealot_count(inventory.deck) / int(d["zealot_bonus"][0]))
	if d.get("crit_from_sp", false) and _rng.randf() < crit_chance(en):  # 싱클레어: 대상 정신력이 낮을수록
		m *= Cards.CRIT_MULT
		DamageNumber.spawn(fx, en.global_position + Vector2(0, -34), "크리티컬!", Color("#ffd04a"))
	return m


## 대상이 잃은 체력이 최대 체력의 step(예: 5%) 몇 칸인지 (맞히기 전 체력 기준)
static func lost_hp_steps(en: Enemy, step: float) -> int:
	if en.max_hp <= 0 or step <= 0.0:
		return 0
	return floori(float(en.max_hp - en.hp) / float(en.max_hp) / step + 0.0001)


## 피냐타 파티 크리티컬 확률: 대상 정신력이 0 미만이면 정신력에 비례 (-45 → 100%, 게임 오리지널 비율).
static func crit_chance(en: Enemy) -> float:
	return clampf(-float(en.sp) / float(Enemy.SP_MAX), 0.0, 1.0) if en.sp < 0 else 0.0


func _identity_after_hit(d: Dictionary, en: Enemy, dealt: int, fx: Node) -> void:
	if d.has("lifesteal") and dealt > 0:
		var amt := maxi(1, int(round(dealt * float(d["lifesteal"]))))
		if hp < max_hp:
			heal(mini(amt, max_hp - hp))
	if d.has("stagger_heal") and dealt > 0:
		recover_stagger(dealt * float(d["stagger_heal"]))
	if d.has("weaken") and en.is_alive():
		en.add_weaken(float(d["weaken"]))
		DamageNumber.spawn(fx, en.global_position + Vector2(0, -30), "피해량 -%d%%" % int(round(en.weaken * 100.0)), Color("#c0a0e0"))
	if d.has("inflict") and en.is_alive():
		var inf: Array = d["inflict"]
		en.apply_status(str(inf[0]), int(inf[1]) * zealot_bleed_mult(d, str(inf[0])) * letter_status_mult(str(inf[0])), int(inf[2]) if inf.size() > 2 else 0)
	if d.has("kill_heal") and not en.is_alive() and dealt > 0:  # 무엇이든 요리할 수 있지: 적 처치 시 체력 회복
		var kh := mini(int(d["kill_heal"]), max_hp - hp)
		if kh > 0:
			heal(kh)


## 방패 막기 중: 단테 둘레에 금빛 방패 고리 (6단계 VFX).
func _draw() -> void:
	_guard_drawn = guard_t > 0.0
	if not _guard_drawn:
		return
	var a := clampf(guard_t, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 90.0)
	draw_arc(Vector2(0, -12), 15.0, 0, TAU, 28, Color(0.95, 0.8, 0.4, (0.45 + 0.3 * pulse) * a), 1.5)
	draw_arc(Vector2(0, -12), 18.0, -PI * 0.25, PI * 0.25, 10, Color(1, 0.9, 0.6, 0.6 * a), 2.5)


## 인격 카드의 기본 궤적 (모양별 공용 베기·찌르기·충격).
func _identity_card_vfx(d: Dictionary, fx: Node, origin: Vector2, tint: Color, rng_: float) -> void:
	match str(d["kind"]):
		"arc":
			SlashVfx.spawn(fx, origin + Vector2(0, -12) + facing * 10.0, facing, tint, minf(40.0, rng_ * 0.8))
		"line":
			var dash: float = d.get("dash", 0.0)
			if dash > 0.0:
				move_and_collide(facing * dash)
			SlashVfx.spawn_thrust(fx, origin + Vector2(0, -17) + facing * 10.0, facing, tint)
		"ring":
			for a in 4:
				SlashVfx.spawn(fx, origin + Vector2(0, -12) + Vector2.RIGHT.rotated(a * PI / 2) * 10.0, Vector2.RIGHT.rotated(a * PI / 2), tint, 30.0)
		"spot":
			SlashVfx.spawn_impact(fx, origin + Vector2(0, -6) + facing * float(d["range"]), facing, tint)


## 인격 카드 전용 연출 (게임 오리지널): 무기에 맞춘 빛·파편
func _identity_flourish(id: String, origin: Vector2, fx: Node) -> void:
	var front := origin + Vector2(0, -12) + facing * 22.0
	match id:
		"id_hl_kkk":  # 난도질: 엇갈리는 잔칼질 여러 줄 + 마지막 큰 X 베기 + 카드 조각 (FrenzyVfx)
			FrenzyVfx.spawn(fx, front, facing, Color("#ff4a5a"))
		"id_si_mariachi":  # 피냐타: 푸른 잔상 → 주황 별 섬광 → 청록 순간이동 → 청록 이중 고리 (MariachiVfx)
			MariachiVfx.spawn(fx, front, facing)
		"id_gr_gcorp":  # 내장 피기: 붉은 속도선 → 먹색 초승달 → 수직 붉은 가시 내리꽂기 (GregorRipVfx)
			GregorRipVfx.spawn(fx, front, facing)
		"id_ou_gcorp":  # 기합: 금빛 기운 → 금빛 소용돌이 폭발 → 어두운 연기 소용돌이 (OutisRoarVfx)
			OutisRoarVfx.spawn(fx, origin + Vector2(0, -6), float(Cards.get_def(id)["range"]), facing)
		"id_si_grip":  # 자멸적 정화: 붉은 잔상 돌진 → 불꽃 베기 → 폭발 → 큰 불꽃 초승달 + 핏빛 폭발 → 올려 베기 (SinclairPurgeVfx)
			SinclairPurgeVfx.spawn(fx, front, facing)
		"id_fa_grip":  # 처단: 보라 잔상 돌진 → 주황 원형 베기 → 금빛 찌르기 광선 + 별 폭발 → 꿰뚫는 금빛 돌진 + 폭발 (FaustExecuteVfx)
			FaustExecuteVfx.spawn(fx, front, facing)
		"id_dq_mittel":  # 광적인 심판: 붉은 잔상 돌진 → 망치 내려찍기 주황 호 + 충격 고리 → 다시 돌진 금빛 불티 → 큰 붉은 폭발 구 + 흰 소용돌이 + 못 파편 (DqJudgeVfx)
			DqJudgeVfx.spawn(fx, front, facing)
		"id_me_gross":  # 이단 말살: 보랏빛 잔상 돌진 → 주황 충격 고리 → 거대한 못을 내지르며 다시 돌진, 금빛 꿰뚫는 빛줄기 + 세로로 선 흰 고리 + 흙먼지 + 회색 초승달 (MeursaultPurgeVfx)
			MeursaultPurgeVfx.spawn(fx, front, facing)
		"id_hc_klein":  # 미약한 단죄: 불꽃 잔상 돌진 → 주황 세로 초승달 + 조준 고리 → 망치 세 번: 금빛 낮은 초승달 + 비스듬한 회색 고리 + 금빛 가시 폭발·핏덩이 (HeathcliffCondemnVfx)
			HeathcliffCondemnVfx.spawn(fx, front, facing)
		"id_ro_mittel":  # 철의 단죄: 붉은 잔상 돌진 → 비스듬한 금빛 섬광 + 금빛 원 폭발 → 비스듬한 흰 빛 일격 + 핏방울 → 금빛 세로 기둥 바닥 찍기 → 금빛 초승달 + 회색 고리 + 폭발 (RodyaJudgeVfx)
			RodyaJudgeVfx.spawn(fx, front, facing)
		"id_hc_sunshower":  # 퍼져라!: 흙빛 잔상 돌진 → 우산에 부딪치는 주황 별 섬광 + 이중 고리 → 청록 물보라 + 빛줄기 → 청록 초승달 베기 셋 → 소용돌이 → 청록 빛기둥과 가로 고리 (HeathcliffSunshowerVfx)
			HeathcliffSunshowerVfx.spawn(fx, front, facing)
		"id_ry_chef":  # 무엇이든 요리할 수 있지: 붉은 잔상 돌진 → 엇갈리는 붉은 칼선 → 마무리 긴 일섬 + 피 튐 (RyoshuChefVfx)
			RyoshuChefVfx.spawn(fx, front, facing)
		"id_gr_souschef":  # 재료 해체: 보랏빛 잔상 돌진 → 클리버 내려찍기 핏빛 호 셋 → 피 분수 (GregorButcherVfx)
			GregorButcherVfx.spawn(fx, front, facing)
		"id_ro_rose":  # 한탕 해볼까: 분홍 찌르기 광선 + 주황 별 폭발 → 스패너 갈기 ×3 (자홍 톱니 고리·피) → 분홍 호 마무리 돌진 + 큰 톱니 고리 (RodyaRoseVfx)
			RodyaRoseVfx.spawn(fx, origin + Vector2(0, -2) + facing * 10.0, facing)
		"id_ys_camellia":  # 피를 머금은 향기: 먹빛 얼룩 → 금빛 초승달 → 금빛 고리 회오리·꽃잎·붉은 자국 → 노란 화면 큰 X 베기 → 황갈색 띠 (YiSangCamelliaVfx)
			YiSangCamelliaVfx.spawn(fx, origin + Vector2(0, -2) + facing * 6.0, facing)
		"id_dq_w":  # 공간 절단: 파란 잔상 돌진 → 주황·붉은 가로 베기 연타 → 붉은 큰 베기·파란 번개 → 파란 조준 고리 → 보라·분홍 공간 균열 초승달 (DqRipSpaceVfx)
			DqRipSpaceVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_dq_south":  # 과호흡: 검붉은 소용돌이 → 꿰뚫는 검은 초승달·주황 찌르기 선·불티 → 바닥 붉은 자국 (DqOverbreatheVfx)
			DqOverbreatheVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_is_lccb":  # 제압: 흙먼지 방패 돌진 → 분홍 충격·남색 휘두름·불티·돌 조각 → 권총 두 발 주황 별 폭발 → 큰 노란 폭발 (IshmaelSuppressVfx)
			IshmaelSuppressVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_ro_lccb":  # 제압(로쟈): 보랏빛 잔상 돌진 → 청록·노란 초승달 내려치기 + 주황 불꽃·붉은 고리 → 노란 고리 → 청록 빛줄기 찌르기 + 주황 별·가시 고리 (RodyaBatonVfx)
			RodyaBatonVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_is_slosh":  # 부식성 점액 타격: 어두운 잔상 돌진 → 거대한 초록 점액 초승달 내려치기·점액 방울 고리·주황 불똥 → 점액 물보라 → 솟구치는 점액 줄기·바닥 웅덩이·떨어지는 방울 (IshmaelSloshVfx)
			IshmaelSloshVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_is_reindeer":  # 정신 채찍: 주황 잔상 → 지팡이 끝 주황 빛 구슬이 맺혀 맥박치듯 세 번 터짐·사방으로 지직거리는 주황 번개·화면 주황 번쩍 → 검은 연기 (자신을 칠 때는 구슬이 자신에게) (ReindeerWhipVfx)
			ReindeerWhipVfx.spawn(fx, origin + Vector2(0, -2), facing, whip_self)
		"id_is_south":  # 숨고르기: 몸을 낮춘 잔상 → 칼을 뽑아 지나가는 검은 초승달·붉은 테두리·주황 찌르기 선·불똥·돌 조각 → 반대로 한 번 더 베고 지나감·핏방울 → 바닥 핏자국 (IshmaelBreathVfx)
			IshmaelBreathVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]), low_breath)
		"id_is_rio":  # 이문정주: 주먹에 모이는 세로 불꽃 → 흙먼지와 큰 노란 불꽃 폭발 → 팔꿈치 연타 주황 불꽃·불티 → 불타는 주먹 혜성 → 가로 불기둥 + 세로 불꽃 기둥 (IshmaelRioVfx)
			IshmaelRioVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_ys_seven":  # 뮬리네: 잔상 돌진 → 각진 흰·청록 베기선 → 청록 실루엣 돌진·주황 폭발 → 청록 X자 베기 연타·초승달 → 바닥에 빛나는 '7' 표식 → 뒤로 큰 각진 흰 호 (YiSangMoulinetVfx)
			YiSangMoulinetVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_ys_w":  # 차원의 틈: 잔상 돌진 → 보라·청록 픽셀 글리치 줄기 → 주황 가로 섬광·보라·청록 칼날 호·번개·돌 조각 → 세로 보라 호·주황 광선·바닥 피 자국 → 검보라 세로 차원 틈·화면 푸른 물듦 (YiSangRiftVfx)
			YiSangRiftVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]), charge_bonus)
		"id_fa_seven":  # 프로파일링: 녹색 잔상 → 주황 불티 찌르기 → 청록 엇갈림 베기·분석 고리 → 세로 청록 고리 → 각진 청록 수정 베기·주황 가로선·돌 조각 → 검은 번짐 속 청록 꿰뚫기 → 마지막 각진 베기 (FaustProfilingVfx)
			FaustProfilingVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_hl_kurokumo":  # 구름 파열: 먹빛 잔상 돌진 → 주황 가로 베기·먹물 초승달·돌 조각 → 먹물 소용돌이 두 번 → 구름 무늬 흰 사선 베기·흙먼지 → 발차기 (HongLuCloudburstVfx)
			HongLuCloudburstVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_hl_dieci":  # 순환하는 지식: 금빛 잔상 돌진 → 노란 속도선·주황 가시 폭발 → 몸을 감는 금빛 초승달 → 납작한 금빛 가로 쓸기·태양 폭발 → 머리 위 큰 원형 내려치기·화면 금빛 → 땅을 따라 번지는 금빛 선 (HongLuDieciVfx)
			HongLuDieciVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_hl_w":  # 충전 역장 전개: 푸른 잔상 돌진 → 흰·파랑 번개와 주황 빛줄기 꿰뚫기·돌 조각 → 보라 원반 가로 베기·보라 번개 → 흰 사선 빛 베기·보라 초승달 → 주황 가로 빛줄기·땅을 따라 퍼지는 흰·자홍 폭발·파란 번개 (HongLuWBarrierVfx)
			HongLuWBarrierVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_hl_liu":  # 홍염권: 돌진 흙먼지 → 주먹에서 주황·노랑 별꽃 폭발 → 앞으로 뻗는 불덩이 → 올려치기 세로 불꽃 혀·큰 햇살 폭발 → 주먹에 남은 불꽃 → 뛰어올라 내려찍기·흙먼지 (HongLuBlazeFistVfx)
			HongLuBlazeFistVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_hl_kcorp":  # 대상 적출: 언월도 끌며 돌진·흙먼지 → 머리 위 가로 회전 고리·회색 바람 → 큰 초록 초승달·주황 불티·초록 안개 → 초록 속도선·노랑 빛줄기 찌르기 → 두 번째 초승달·초록 방울 (HongLuExciseVfx)
			HongLuExciseVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_fa_zwei":  # 치안 수호: 붉은 잔상 → 몸을 휘감는 노랑·파랑 호·흙먼지 → 노란 겹줄기 돌진 → 주황 불티 → 큰 노란 초승달·주황 가로선 → 파랑·노랑 사선 베기·돌 조각 (FaustLawVfx)
			FaustLawVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]))
		"id_fa_w":  # 과충전: 검푸른 잔상 → 파란 줄기·주황 폭발 → 보라·파랑 베기 → 주황 폭발·돌 조각 → 파랑·빨강 X자 → 세로 분홍 광선·청록 고리 → 바닥에서 솟는 큰 파란 번개, 과열 동안 몸 전류 (FaustOverchargeVfx, OverheatSparksVfx)
			FaustOverchargeVfx.spawn(fx, origin + Vector2(0, -2), facing, float(Cards.get_def(id)["dash"]), _oc_count + _oc_pot)
		"id_me_rose":  # 마무리 가속: 흙먼지 돌진 → 분홍 초승달·흰 빛기둥 → 보라 가시 폭발 → 주황 별 폭발 → 분홍 가시 고리 (MeursaultRunupVfx)
			MeursaultRunupVfx.spawn(fx, origin + Vector2(0, -2) + facing * 6.0, facing)
		"id_fa_lobotomy":  # 기회 노리기: 보라 잔상 → 주황 타격 → 붉은 번짐 → 분홍빛 초승달 (FaustChanceVfx)
			Gfx.flash(fx, front, Color("#ff3a4a"), 1.0, 1.0, 0.3)
			FaustChanceVfx.spawn(fx, front, facing)


## 카드 범위 판정 (게임 오리지널 모양).
func _card_hits(d: Dictionary, origin: Vector2, en: Enemy) -> bool:
	var to := en.global_position - origin
	var dist := to.length()
	var r: float = float(d.get("range", 0.0)) + en.radius
	match str(d["kind"]):
		"arc":
			return dist <= r and (dist <= 6.0 or rad_to_deg(absf(facing.angle_to(to))) <= float(d["arc"]))
		"ring":
			return dist <= r
		"line":
			var along := to.dot(facing)
			var side := absf(to.cross(facing))
			return along >= -6.0 and along <= float(d["range"]) + en.radius and side <= float(d["width"]) + en.radius
		"spot":
			var c := origin + facing * float(d["range"])
			return en.global_position.distance_to(c) <= float(d["radius"]) + en.radius
	return false


## 시계 되감기: 5초 전 상태로 (체력·정신력은 더 좋은 쪽만). 되돌린 체력을 돌려준다, 못 쓰면 -1.
func try_rewind() -> int:
	if not alive or rewind_charges <= 0:
		return -1
	rewind_charges -= 1
	var snap: Dictionary = _snaps[0] if not _snaps.is_empty() else {"hp": hp, "sp": sp, "status": {}, "damage_down": 0.0, "freeze_hits": 0}
	var gain := maxi(0, int(snap["hp"]) - hp)
	hp = maxi(hp, int(snap["hp"]))
	hp_changed.emit(hp, max_hp)
	if int(snap["sp"]) > sp:
		set_sp(int(snap["sp"]))
	status = (snap["status"] as Dictionary).duplicate(true)
	damage_down = float(snap["damage_down"])
	freeze_hits = int(snap["freeze_hits"])
	frozen_t = 0.0
	overheat_t = 0.0
	stagger = minf(stagger, float(snap.get("stagger", stagger)))
	stagger_t = 0.0
	ego_cd.clear()
	_invuln_t = maxf(_invuln_t, REWIND_INVULN)
	_snaps.clear()
	RewindVfx.spawn(self)
	GameAudio.play("rewind")
	Gfx.flash(get_parent(), global_position + Vector2(0, -20), Color("#ffd070"), 1.3, 1.2, 0.8)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "시계 되감기" + (" +%d" % gain if gain > 0 else ""), Color("#f2c230"))
	shake_requested.emit(1.5)
	return gain


func reset_rewind(charges: int) -> void:
	rewind_max = charges
	rewind_charges = charges
	_snaps.clear()


## 장착 칸(0~2)의 E.G.O id. 빈 칸이면 "".
func ego_in_slot(slot: int) -> String:
	if slot < 0 or slot >= inventory.ego_equipped.size():
		return ""
	return str(inventory.ego_equipped[slot])


## 장착 칸의 E.G.O 사용. 맞힌(디버프를 건) 적 수를 돌려준다. 못 쓰거나 빈 칸이면 -1.
func try_ego(slot: int) -> int:
	return try_ego_id(ego_in_slot(slot))


func try_ego_id(id: String) -> int:
	if id == "" or Ego.get_def(id).is_empty() or not alive or is_frozen() or _dodge_t > 0.0 or float(ego_cd.get(id, 0.0)) > 0.0:
		return -1
	skill_ctx = "ego"
	skill_burns = Ego.get_def(id).has("burn")  # 어느날 갑자기는 화상이 뽑혔을 때 그 자리에서 켠다
	_plume_done.clear()
	karma_mult = karma_ego_mult(Ego.get_def(id))
	if karma_mult > 1.0:
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -50), "업화 조각 ×%.2f" % karma_mult, Color("#ff7a2a"))
		Gfx.flash(get_parent(), global_position + Vector2(0, -8), Color("#ff6a20"), 1.0, 1.4, 0.4)
	var r := _try_ego_id(id)
	skill_ctx = ""
	skill_burns = false
	karma_mult = 1.0
	return r


## 업화 조각: 화상 위력·횟수를 거는 E.G.O면 (1 + (위력+횟수+소모 정신력)%) × 1.5. 아니면 1.
## 어느날 갑자기는 화상이 뽑혔을 때만 (그 자리에서 karma_sudden 으로 켠다). E.G.O는 지금 정신력을 쓰지 않아 소모 정신력은 0.
func karma_ego_mult(d: Dictionary) -> float:
	if not gifts.has("karma_shard") or not d.has("burn"):
		return 1.0
	var bu: Array = d["burn"]
	return (1.0 + (int(bu[0]) + int(bu[1])) / 100.0) * (1.0 + Gifts.KARMA_UP)


func _try_ego_id(id: String) -> int:
	var d := Ego.get_def(id)
	ego_cd[id] = float(d["cooldown"])
	_brig_attack()
	call_deferred("reduce_paralysis", 1)  # 마비: 공격할 때마다 -1 (이번 공격까지는 적용)
	last_skill = {"kind": "ego", "id": id, "sinner": str(d.get("sinner", "")), "name": Ego.name_of(id),
		"range": float(d.get("range", d.get("radius", 48.0))), "mult": float(d.get("mult", 1.5)), "t": Time.get_ticks_msec()}
	var n := 0
	if id == "crow_eye_view":
		var r: float = d["radius"]
		CrowViewVfx.spawn(get_parent(), global_position + Vector2(0, -8), r)
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		Gfx.flash(get_parent(), global_position + Vector2(0, -8), Color("#a8acb8"), 0.8, r / 40.0, 0.7)
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).is_alive() and (e as Node2D).global_position.distance_to(global_position) <= r:
				(e as Enemy).apply_crow_view(d)
				n += 1
				if Ego.is_upgraded(id):  # 강화 (스테이지 4 클리어): 디버프를 건 뒤 피해
					var en := e as Enemy
					var to := en.global_position - global_position
					var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
					en.take_hit(maxi(1, int(round(base * float(d["upgrade_mult"]) * attack_mult()))), to.normalized() if to.length() > 0.01 else facing)
					Gfx.burst(get_parent(), en.global_position + Vector2(0, -8), Color("#c8ccd8"), 8, 60.0, 0.4, 1.4)
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "E.G.O 오감도" + (" (강화)" if Ego.is_upgraded(id) else ""), Color("#d8d8e0"))
		shake_requested.emit(2.0)
	elif id == "representation_emitter":
		# 표상 방출기: 둘레로 퍼지는 궤도 고리 + 반경 안의 적 전체에 피해 (가까울수록 강함)
		var r: float = d["radius"]
		var fx := get_parent()
		EmitterVfx.spawn(fx, global_position + Vector2(0, -8), r)
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		GameAudio.play("swing_heavy")
		Gfx.flash(fx, global_position + Vector2(0, -8), Color("#ffd890"), 1.6, r / 40.0, 0.6)
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if not (e is Enemy) or not (e as Enemy).is_alive():
				continue
			var en := e as Enemy
			var to := en.global_position - global_position
			if to.length() > r + en.radius:
				continue
			var near := 1.0 - clampf(to.length() / r, 0.0, 1.0)
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			var dmg := maxi(1, int(round(base * float(d["mult"]) * (1.0 + float(d["close_bonus"]) * near) * attack_mult())))
			en.take_hit(dmg, to.normalized() if to.length() > 0.01 else facing)
			Gfx.burst(fx, en.global_position + Vector2(0, -8), Color("#ffe0a0"), 10, 70.0, 0.4, 1.6)
			n += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 표상 방출기", Color("#ffe0a0"))
		shake_requested.emit(4.0)
		if n > 0:
			Gfx.hit_stop(get_tree(), 0.08)
	elif id == "la_sangre_de_sancho":
		# 라 샹그레 데 산초: 사거리 안 가장 가까운 적 하나에 돌진 찌르기, 실제로 준 피해의 50% 회복
		var fx := get_parent()
		var target: Enemy = null
		var best := float(d["range"])
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).is_alive():
				var dist := (e as Enemy).global_position.distance_to(global_position) - (e as Enemy).radius
				if dist <= best:
					best = dist
					target = e
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var to := target.global_position - global_position
		facing = to.normalized() if to.length() > 0.01 else facing
		SancreVfx.spawn(fx, global_position + Vector2(0, -12), target.global_position + Vector2(0, -10))
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		var hp0 := target.hp
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.0)
		var dealt := maxi(0, hp0 - target.hp) if target.hp <= hp0 else hp0  # 버티기로 회복하면 깎인 만큼
		Gfx.burst(fx, target.global_position + Vector2(0, -10), Color("#c01830"), 18, 90.0, 0.5, 2.0)
		Gfx.flash(fx, target.global_position + Vector2(0, -10), Color("#ff4060"), 1.4, 1.6, 0.4)
		var amount := int(round(dealt * float(d["lifesteal"])))
		if amount > 0:
			heal(amount)
		last_lifesteal = amount
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 라 샹그레 데 산초", Color("#ff8090"))
		shake_requested.emit(3.5)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "contempt_awe":
		# 경멸, 경외: 둘레를 크게 휩쓸어 반경 안 적 전체에 피해, 출혈 15를 맞은 적에게 고르게 나눔
		var fx := get_parent()
		var r: float = d["radius"]
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		var hits: Array = []
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).is_alive() and (e as Enemy).global_position.distance_to(global_position) - (e as Enemy).radius <= r:
				hits.append(e)
		if hits.is_empty():  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		hits.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(global_position) < b.global_position.distance_squared_to(global_position))
		ContemptAweVfx.spawn(fx, global_position + Vector2(0, -8), r, facing)
		GameAudio.play("swing_heavy")
		var shares := Ego.split_evenly(int(d["bleed_total"]), hits.size())
		for i in hits.size():
			var en: Enemy = hits[i]
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			var to := en.global_position - global_position
			en.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), to.normalized() * 1.2 if to.length() > 0.01 else facing)
			if en.is_alive() and int(shares[i]) > 0:
				en.apply_status("bleed", int(shares[i]), int(d["bleed_count"]))
			n += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 경멸, 경외", Color("#ffcf5a"))
		shake_requested.emit(4.5)
		Gfx.hit_stop(get_tree(), 0.09)
	elif id == "heohwangyeong":
		# 허환경: 단테 둘레를 크게 베어 반경 안의 적 전체에 피해 + 침잠
		var fx := get_parent()
		var r: float = d["radius"]
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		var hits: Array = []
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).is_alive() and (e as Enemy).global_position.distance_to(global_position) - (e as Enemy).radius <= r:
				hits.append(e)
		if hits.is_empty():  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		HeohwanVfx.spawn(fx, global_position + Vector2(0, -8), r)
		GameAudio.play("swing_heavy")
		var sk: Array = d["sinking"]
		for en: Enemy in hits:
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			var to := en.global_position - global_position
			en.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), to.normalized() * 1.2 if to.length() > 0.01 else facing)
			if en.is_alive():
				en.apply_status("sinking", int(sk[0]), int(sk[1]))
			n += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 허환경", Color("#e8c050"))
		shake_requested.emit(4.0)
		Gfx.hit_stop(get_tree(), 0.08)
	elif id == "chains_of_others":
		# 타인의 사슬: 가까운 적 여럿에게 사슬을 뻗어 피해, 맞은 적과 단테 모두 주는 피해 감소
		var fx := get_parent()
		var cands: Array = []
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).is_alive() and (e as Enemy).global_position.distance_to(global_position) - (e as Enemy).radius <= float(d["range"]):
				cands.append(e)
		cands.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(global_position) < b.global_position.distance_squared_to(global_position))
		cands = cands.slice(0, int(d["targets"]))
		if not cands.is_empty():
			var tv: Vector2 = (cands[0] as Enemy).global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if cands.is_empty():  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var ends: Array = []
		for en: Enemy in cands:
			ends.append(en.global_position + Vector2(0, -8))
		ChainVfx.spawn(fx, global_position + Vector2(0, -10), ends)
		GameAudio.play("swing_heavy")
		for en: Enemy in cands:
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			var to := en.global_position - global_position
			en.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), to.normalized() * 0.5 if to.length() > 0.01 else facing)
			if en.is_alive():
				en.apply_chain(float(d["target_down"]), float(d["duration"]))
			n += 1
		chain_t = float(d["duration"])  # 사슬은 단테에게도 걸린다: 자신의 피해량 감소
		chain_down = float(d["self_down"])
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 타인의 사슬", Color("#c8a080"))
		DamageNumber.spawn(fx, global_position + Vector2(0, -52), "피해량 -%d%%" % int(round(chain_down * 100.0)), Color("#a8a0a0"))
		shake_requested.emit(3.0)
		Gfx.hit_stop(get_tree(), 0.06)
	elif id == "bodysack":
		# 시체자루: 사거리 안 가장 가까운 적 하나를 자루로 내리친다. 맞은 적은 느려지고, 단테의 피해량이 오른다.
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		BodysackVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -8))
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.2)
		if target.is_alive():
			target.apply_sack(float(d["target_slow"]), float(d["duration"]))
		sack_t = float(d["duration"])  # 피해량 증가는 때린 뒤부터
		sack_up = float(d["self_up"])
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 시체자루", Color("#d86040"))
		DamageNumber.spawn(fx, global_position + Vector2(0, -52), "피해량 +%d%%" % int(round(sack_up * 100.0)), Color("#ffb080"))
		shake_requested.emit(4.5)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "snagharpoon":
		# 작살박이: 사거리 안 가장 가까운 적 하나에 작살을 던져 꿰뚫는다. 맞은 적은 크게 느려진다.
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		HarpoonVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -8))
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), -facing * 0.8)  # 줄을 당겨 단테 쪽으로 끌린다
		if target.is_alive():
			target.apply_harpoon(float(d["target_slow"]), float(d["duration"]))
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 작살박이", Color("#60e0d0"))
		shake_requested.emit(3.5)
		Gfx.hit_stop(get_tree(), 0.09)
		n = 1
	elif id == "what_is_cast" or id == "to_pathos_mathos":
		# 던져지는 것 (도끼 투척, 출혈) / 토 파토스 마토스 (불꽃 일격, 파열):
		# 가장 가까운 적 쪽 직선(사거리 끝까지) 위의 적 전부에 피해 + 상태.
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var reach := float(d["range"])
		var start := global_position + Vector2(0, -10)
		var st_kind := "bleed" if id == "what_is_cast" else "rupture"
		var st: Array = d[st_kind]
		if id == "what_is_cast":
			CastVfx.spawn(fx, start, start + facing * reach)
		else:
			PathosVfx.spawn(fx, start, start + facing * reach)
		GameAudio.play("swing_heavy")
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if not (e is Enemy) or not (e as Enemy).is_alive():
				continue
			var en := e as Enemy
			var rel := en.global_position - global_position
			var along := rel.dot(facing)
			if along < -en.radius or along > reach + en.radius:
				continue
			if absf(rel.dot(facing.orthogonal())) > float(d["width"]) + en.radius:
				continue
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			en.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 1.5)
			if en.is_alive():
				en.apply_status(st_kind, int(st[0]), int(st[1]))
			n += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O " + str(d["name"]), Color("#90d8ff") if id == "what_is_cast" else Color("#ffb050"))
		shake_requested.emit(3.5 if id == "what_is_cast" else 4.5)
		Gfx.hit_stop(get_tree(), 0.08)
	elif id == "branch_of_knowledge":
		# 지식나무의 가지: 가장 가까운 적 하나를 크게 벤다. 맞기 전 대상의 정신력이 0 미만이면 피해량 +100%.
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var bonus := Ego.branch_bonus(target.sp, d)
		BranchVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -8), bonus > 0.0)
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * (1.0 + bonus) * attack_mult()))), facing * 2.0)
		last_branch_bonus = bonus
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 지식나무의 가지", Color("#c8c070"))
		if bonus > 0.0:
			DamageNumber.spawn(fx, target.global_position + Vector2(0, -44), "정신력 0 미만: 피해량 +%d%%" % int(round(bonus * 100.0)), Color("#ff6050"))
		shake_requested.emit(4.0 if bonus > 0.0 else 3.0)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "fourth_match_flame_ryoshu":
		# 4번째 성냥불 (료슈): 가장 가까운 적에게 달려들어 베고 화상 7, 그 화상 수치로 고정 피해
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		MatchSlashVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -10))
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * (1.0 + float(d["dmg_up"])) * attack_mult() * match_ego_mult()))), facing * 2.0)
		if target.is_alive():
			var bu: Array = d["burn"]
			target.apply_status("burn", int(bu[0]), int(bu[1]))
			last_match_fixed = Ego.burn_fixed_damage(target.status_potency("burn"), d)
			target._trigger_status_dmg(last_match_fixed, Enemy.STATUS_COLORS["burn"])
		_match_synergy_after([target])
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 4번째 성냥불", Color("#ff6a30"))
		shake_requested.emit(6.0)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "legerdemain":
		# 눈속임: 가장 가까운 적 하나를 후려치고 진동 6, 곧바로 진동 폭발 1회
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		LegerVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -8))
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.0)
		last_tremor_burst = 0
		if target.is_alive():
			var tr: Array = d["tremor"]
			target.apply_status("tremor", int(tr[0]), int(tr[1]))
			for i in int(d["tremor_burst"]):
				if target.tremor_burst():
					last_tremor_burst += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 눈속임", Color("#e8d040"))
		shake_requested.emit(5.0)
		Gfx.hit_stop(get_tree(), 0.09)
		n = 1
	elif id == "ebony_stem":
		# 검은줄기: 가장 가까운 적 둘레 바닥에서 줄기가 솟아 범위 안의 적 전부에 피해 + 파열·출혈
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var center := target.global_position
		EbonyVfx.spawn(fx, center, float(d["area"]))
		GameAudio.play("swing_heavy")
		var ru: Array = d["rupture"]
		var bl: Array = d["bleed"]
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			var en := e as Enemy
			if en == null or not en.is_alive() or en.global_position.distance_to(center) - en.radius > float(d["area"]):
				continue
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			en.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), Vector2(0, -1))
			if en.is_alive():
				en.apply_status("rupture", int(ru[0]), int(ru[1]))
				en.apply_status("bleed", int(bl[0]), int(bl[1]))
			n += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 검은줄기", Color("#c8a0e8"))
		shake_requested.emit(5.0)
		Gfx.hit_stop(get_tree(), 0.08)
	elif id == "rime_shank":
		# 얼음다리: 뛰어올라 가장 가까운 적 하나를 내리찍고 침잠 5, 진동 폭발 1회
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		RimeVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -6))
		GameAudio.play("swing_heavy")
		GameAudio.play("freeze", 0.0)
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.0)
		last_tremor_burst = 0
		if target.is_alive():
			var sk: Array = d["sinking"]
			target.apply_status("sinking", int(sk[0]), int(sk[1]))
			for i in int(d["tremor_burst"]):
				if target.tremor_burst():
					last_tremor_burst += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 얼음다리", Color("#90e0ff"))
		shake_requested.emit(5.0)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "sunshower":
		# 여우비: 둘레에 비를 내려 반경 안 적 전체에 피해, 맞히면 정신력 +15 (한 번). 쓰자마자 진동 카드 피해량 증가·받는 피해 감소
		var fx := get_parent()
		var r: float = d["radius"]
		var sun_vfx := SunshowerEgoVfx.spawn(fx, global_position, r)
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		sun_tremor_t = float(d["tremor_card_t"])
		sun_tremor_up = float(d["tremor_card_up"])
		sun_guard_t = float(d["guard_t"])
		sun_guard = float(d["guard"])
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if not (e is Enemy) or not (e as Enemy).is_alive():
				continue
			var en := e as Enemy
			var to := en.global_position - global_position
			if to.length() - en.radius > r:
				continue
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			en.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), to.normalized() if to.length() > 0.01 else facing)
			Gfx.burst(fx, en.global_position + Vector2(0, -8), Color("#5ae0b8"), 8, 60.0, 0.4, 1.4)
			sun_vfx.add_hit(en.global_position)
			n += 1
		if n > 0:
			set_sp(sp + int(d["sp_gain"]))
			DamageNumber.spawn(fx, global_position + Vector2(14, -52), "정신력 +%d" % int(d["sp_gain"]), Color("#8ab0e8"))
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 여우비", Color("#7ae8c8"))
		DamageNumber.spawn(fx, global_position + Vector2(0, -64), "진동 카드 +60%  받는 피해 -30%", Color("#e8c84a"))
		shake_requested.emit(3.0)
	elif id == "fluid_sac":
		# 물주머니: 최대 체력의 10% 회복, 정신력 15 회복 (적이 없어도 쓴다)
		var fx := get_parent()
		FluidSacVfx.spawn(fx, global_position, facing)
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		var heal := maxi(1, int(round(float(max_hp) * float(d["heal_ratio"]))))
		var hp0 := hp
		hp = mini(max_hp, hp + heal)
		hp_changed.emit(hp, max_hp)
		set_sp(sp + int(d["sp_gain"]))
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 물주머니", Color("#ff6a6a"))
		DamageNumber.spawn(fx, global_position + Vector2(-10, -50), "+%d" % (hp - hp0), Color("#6ae08a"))
		DamageNumber.spawn(fx, global_position + Vector2(12, -50), "정신력 +%d" % int(d["sp_gain"]), Color("#8ad8ff"))
		shake_requested.emit(2.0)
	elif id == "fourth_match_flame_rodya":
		# 4번째 성냥불 (로쟈): 가장 가까운 적 하나를 불타는 도끼로 베어 피해(부정 효과 1종류당 +5%), 화상 6, 화상 카드로 받는 피해 +30%
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다 (증가 효과도 없음)
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		match_card_t = float(d["burn_card_t"])
		match_card_up = float(d["burn_card_up"])
		RodyaMatchVfx.spawn(fx, target.global_position, facing)
		GameAudio.play("swing_heavy")
		var neg := target.negative_count()
		last_match_neg = neg
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * (1.0 + float(d["neg_bonus"]) * neg) * attack_mult() * match_ego_mult()))), facing * 2.0)
		if target.is_alive():
			var bu: Array = d["burn"]
			target.apply_status("burn", int(bu[0]), int(bu[1]))
			target.add_match_vuln(float(d["vuln"]), float(d["vuln_t"]))
		_match_synergy_after([target])
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 4번째 성냥불", Color("#ff5a20"))
		DamageNumber.spawn(fx, global_position + Vector2(0, -64), "화상 카드 +20%", Color("#ffb060"))
		shake_requested.emit(6.0)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "pink_desire":
		# 분홍욕망: 가장 가까운 적 하나를 분홍 실로 옭아매 베고, 10초간 받는 피해 +50%, 침잠 2
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		PinkDesireVfx.spawn(fx, global_position, target.global_position, facing)
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.0)
		if target.is_alive():
			target.add_pink_vuln(float(d["vuln"]), float(d["vuln_t"]))
			var sk: Array = d["sinking"]
			target.apply_status("sinking", int(sk[0]), int(sk[1]))
			DamageNumber.spawn(fx, target.global_position + Vector2(0, -46), "받는 피해 +50%", Color("#ff5ac8"))
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 분홍욕망", Color("#ff5ac8"))
		shake_requested.emit(5.0)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "dimension_ripper":
		# 차원찢개: 충전(위력) +5, 가장 가까운 적 하나를 차원을 찢는 톱날로 베고 차원 균열 4
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다 (충전도 얻지 않음)
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		add_charge_p(int(d["charge"]))
		DimensionRipperVfx.spawn(fx, global_position, target.global_position, facing)
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.0)
		if target.is_alive():
			target.add_rift(int(d["rift"]))
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 차원찢개", Color("#b05aff"))
		shake_requested.emit(6.0)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "soda":
		# 소다: 정신력 0 미만이면 정신력 15, 0 이상이면 체력 15 (적이 없어도). 가장 가까운 적을 그물로 후려치고, 호흡 치명타면 피해량 +500%
		var fx := get_parent()
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		var amt := int(d["heal"])
		last_soda_sp = sp < 0
		if last_soda_sp:
			set_sp(sp + amt)
			DamageNumber.spawn(fx, global_position + Vector2(12, -50), "정신력 +%d" % amt, Color("#8ad8ff"))
		else:
			var hp0 := hp
			hp = mini(max_hp, hp + amt)
			hp_changed.emit(hp, max_hp)
			DamageNumber.spawn(fx, global_position + Vector2(-10, -50), "+%d" % (hp - hp0), Color("#6ae08a"))
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		var soda_vfx := SodaVfx.spawn(fx, global_position, target.global_position if target != null else global_position + facing * 40.0, facing, target != null)
		last_soda_crit = false
		if target != null:
			GameAudio.play("swing_heavy")
			var crit := poise_roll(target.global_position, soda_test_roll)
			last_soda_crit = crit > 1.0
			soda_vfx.crit = last_soda_crit
			var bonus := (1.0 + float(d["crit_bonus"])) if last_soda_crit else 1.0
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			target.take_hit(maxi(1, int(round(base * float(d["mult"]) * crit * bonus * attack_mult()))), facing * 2.0)
			if last_soda_crit:
				DamageNumber.spawn(fx, target.global_position + Vector2(0, -46), "크리티컬! 피해량 +500%", Color("#ffe04a"))
			n = 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 소다", Color("#ff9a3a"))
		shake_requested.emit(6.0 if last_soda_crit else 4.0)
		if target != null:
			Gfx.hit_stop(get_tree(), 0.14 if last_soda_crit else 0.08)
	elif id == "sunshower_outis":
		# 여우비 (오티스): 호흡을 얻고, 뛰어올라 가장 가까운 적 하나에 우산 창을 내리꽂아 침잠 + 진동 폭발 1회
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다 (호흡도 얻지 않음)
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var po: Array = d["poise"]
		add_poise(int(po[0]), int(po[1]))
		OutisSunshowerVfx.spawn(fx, target.global_position, facing)
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.0)
		last_tremor_burst = 0
		if target.is_alive():
			var sk: Array = d["sinking"]
			target.apply_status("sinking", int(sk[0]), int(sk[1]))
			for i in int(d["tremor_burst"]):
				if target.tremor_burst():
					last_tremor_burst += 1
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 여우비", Color("#7ae8c8"))
		shake_requested.emit(5.0)
		Gfx.hit_stop(get_tree(), 0.09)
		n = 1
	elif id == "screwloose_wallop":
		# 나사빠진 일격: 가장 가까운 적 하나를 후려치고, 맞히면 단테가 강해지는 대신 받는 피해가 크게 는다
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		ScrewVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -10))
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 3.0)
		screw_t = float(d["duration"])  # 강화는 때린 뒤부터
		screw_def = d
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 나사빠진 일격", Color("#e060e0"))
		DamageNumber.spawn(fx, global_position + Vector2(0, -52), "피해량·속도 +30%  받는 피해 +300%", Color("#60e8e0"))
		shake_requested.emit(6.0)
		Gfx.hit_stop(get_tree(), 0.1)
		n = 1
	elif id == "fourth_match_flame":
		# 4번째 성냥불: 단테 둘레를 불길로 휩쓸어 반경 안의 적 전체에 피해 + 화상
		var fx := get_parent()
		var r: float = d["radius"]
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		var hits: Array = []
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).is_alive() and (e as Enemy).global_position.distance_to(global_position) - (e as Enemy).radius <= r:
				hits.append(e)
		if hits.is_empty():  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		MatchFlameVfx.spawn(fx, global_position + Vector2(0, -8), r, facing)
		GameAudio.play("swing_heavy")
		var bu: Array = d["burn"]
		for en: Enemy in hits:
			var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
			var to := en.global_position - global_position
			en.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult() * match_ego_mult()))), to.normalized() * 1.2 if to.length() > 0.01 else facing)
			if en.is_alive():
				en.apply_status("burn", int(bu[0]), int(bu[1]))
			n += 1
		_match_synergy_after(hits)
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 4번째 성냥불", Color("#ff9a40"))
		shake_requested.emit(5.0)
		Gfx.hit_stop(get_tree(), 0.08)
	elif id == "suddenly_one_day":
		# 어느날 갑자기: 변한 팔을 뻗어 가장 가까운 적 하나를 후려치고 무작위 디버프 하나를 건다.
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var pool: Array = d["debuffs"]
		var kind := str(pool[_rng.randi_range(0, pool.size() - 1)])
		skill_burns = kind == "burn"
		if kind == "burn" and gifts.has("karma_shard"):  # 업화 조각: 화상이 뽑혔을 때
			karma_mult = (1.0 + (int(d["potency"]) + int(d["count"])) / 100.0) * (1.0 + Gifts.KARMA_UP)
			DamageNumber.spawn(fx, global_position + Vector2(0, -50), "업화 조각 ×%.2f" % karma_mult, Color("#ff7a2a"))
		SuddenlyVfx.spawn(fx, global_position + Vector2(0, -10), target.global_position + Vector2(0, -8), Enemy.STATUS_COLORS[kind])
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 2.0)
		if target.is_alive():
			target.apply_status(kind, int(d["potency"]), int(d["count"]))
		last_sudden_debuff = kind
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 어느날 갑자기", Color("#c8905a"))
		shake_requested.emit(4.0)
		Gfx.hit_stop(get_tree(), 0.09)
		n = 1
	elif id == "samra_yeomsang":
		# 삼라염상: 사거리 안 가장 가까운 적 하나를 불꽃으로 베고 화상을 남긴다
		var fx := get_parent()
		var target := _nearest_enemy(float(d["range"]))
		if target != null:  # 대상 쪽을 보고 료슈를 부른다
			var tv := target.global_position - global_position
			facing = tv.normalized() if tv.length() > 0.01 else facing
		_play_ego_sinner(str(d["sinner"]))
		GameAudio.play("ego")
		if target == null:  # 맞힐 적이 없으면 대기 시간을 쓰지 않는다
			ego_cd[id] = 0.0
			DamageNumber.spawn(fx, global_position + Vector2(0, -40), "대상 없음", Color("#c8c8d0"))
			return 0
		var to := target.global_position - global_position
		facing = to.normalized() if to.length() > 0.01 else facing
		SamraVfx.spawn(fx, target.global_position + Vector2(0, -8))
		GameAudio.play("swing_heavy")
		var base := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		target.take_hit(maxi(1, int(round(base * float(d["mult"]) * attack_mult()))), facing * 1.5)
		if target.is_alive():
			var bn: Array = d["burn"]
			target.apply_status("burn", int(bn[0]), int(bn[1]))
		Gfx.flash(fx, target.global_position + Vector2(0, -10), Color("#ff7a2a"), 1.5, 1.8, 0.5)
		Gfx.burst(fx, target.global_position + Vector2(0, -8), Color("#ffb040"), 16, 80.0, 0.6, 2.0)
		DamageNumber.spawn(fx, global_position + Vector2(0, -40), "E.G.O 삼라염상", Color("#ff9a4a"))
		shake_requested.emit(3.5)
		Gfx.hit_stop(get_tree(), 0.08)
		n = 1
	return n


func _nearest_enemy(max_range: float) -> Enemy:
	var target: Enemy = null
	var best := max_range
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Enemy and (e as Enemy).is_alive():
			var dist := (e as Enemy).global_position.distance_to(global_position) - (e as Enemy).radius
			if dist <= best:
				best = dist
				target = e
	return target


func ego_cooldown_ratio(slot: int) -> float:
	return ego_cd_ratio_id(ego_in_slot(slot))


func ego_cd_ratio_id(id: String) -> float:
	if id == "" or Ego.get_def(id).is_empty():
		return 0.0
	return float(ego_cd.get(id, 0.0)) / float(Ego.get_def(id)["cooldown"])


## E.G.O 를 쓴 수감자가 단테 곁에 잠깐 모습을 드러낸다.
func _play_ego_sinner(key: String) -> void:
	_command_t = 0.3
	_sprite.play("command")
	_set_summon_frames(key)
	_summon.position = Vector2(-facing.x * 14.0, -2)
	_summon.flip_h = facing.x < 0.0
	_summon.modulate = Color(0.9, 0.9, 0.95, 0.95)
	_summon.frame = 0
	_summon.play("strike")
	if _summon_tween and _summon_tween.is_valid():
		_summon_tween.kill()
	var tw := create_tween()
	_summon_tween = tw
	tw.tween_interval(0.5)
	tw.tween_property(_summon, "modulate:a", 0.0, 0.3)


func try_dodge() -> bool:
	if not alive or _dodge_cd > 0.0 or _dodge_t > 0.0 or is_frozen():
		return false
	var dir := get_move_input()
	_dodge_dir = dir.normalized() if dir.length() > 0.15 else facing
	_dodge_t = DODGE_TIME
	_ghost_t = 0.03  # 첫 잔상은 조금 움직인 뒤에 (단테와 겹치지 않게)
	_dodge_cd = DODGE_COOLDOWN * (1.0 + Gifts.total(gifts, "dodge_cd_mult"))
	_invuln_t = maxf(_invuln_t, DODGE_INVULN)
	GameAudio.play("dodge")
	return true


## 피해를 받으면 true. 회피 무적 중이면 false.
func take_damage(amount: int, _from_dir: Vector2 = Vector2.ZERO) -> bool:
	if not alive or _invuln_t > 0.0:
		return false
	# 장비·괴문자: 받는 피해량 감소 (더해서, 사용자 지정), 기프트 배율
	amount = maxi(1, int(round(amount * (1.0 + karma * Karma.DMG_PER) * maxf(0.0, 1.0 - Crafting.taken_down(inventory)) * (1.0 + Gifts.total(gifts, "taken_mult")) * relic_taken_mult() * (1.0 - guard_amount if guard_t > 0.0 else 1.0)) * screw_mult("taken_up")))
	if sun_guard_t > 0.0:  # 여우비: 받는 피해 -30%
		amount = maxi(1, int(round(amount * (1.0 - sun_guard))))
	if law_t > 0.0:  # 치안 수호: 받는 피해 -10%
		amount = maxi(1, int(round(amount * (1.0 - law_guard))))
	if hammer_guard_t > 0.0:  # 이단 말살: 받는 피해 -5%
		amount = maxi(1, int(round(amount * (1.0 - hammer_guard))))
	if stagger_t > 0.0:
		amount = int(round(amount * STAGGER_TAKEN))
	if int(marks.get("empty_mark", 0)) > 0:  # 텅 빈 징표: 수치당 받는 피해량 +1%
		amount = int(round(amount * (1.0 + int(marks["empty_mark"]) * EMPTY_MARK_TAKEN)))
	if curse_tag > 0:  # 붙여진 저주 부적: 수치당 받는 피해량 +10%
		amount = int(round(amount * (1.0 + curse_tag * CURSE_TAG_TAKEN)))
	if interlock > 0:  # 맞물리는 피해: 최종 피해의 30% 를 깎아 저장
		var cut := amount * INTERLOCK_CUT
		interlock_store += cut
		amount = maxi(1, int(round(amount - cut)))
	if field_shield > 0:  # 충전 역장 보호막이 먼저 막는다
		var absorbed := mini(amount, field_shield)
		field_shield -= absorbed
		amount -= absorbed
		field_c = mini(field_c, ceili(float(field_shield) / float(field_k())))  # 계수만큼 잃을 때마다 역장 -1
		if _field_dome and is_instance_valid(_field_dome):
			_field_dome.call("hit")
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -22), "보호막 -%d" % absorbed, Color("#7ad8ff"))
		if field_c <= 0:
			_field_clear()
		if amount <= 0:
			_invuln_t = HURT_INVULN
			GameAudio.play("player_hurt")
			return true
	unhurt = false
	hp = maxi(0, hp - amount)
	_invuln_t = HURT_INVULN
	if all_seeing > 0:  # 전부를 보는 시선: 피격 시 수치 +1
		all_seeing += 1
	_hurt_flash = 0.12
	_hurt_anim_t = 0.18
	take_sp_damage(2)
	GameAudio.play("player_hurt")
	hp_changed.emit(hp, max_hp)
	shake_requested.emit(3.0)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -22), str(amount), Color("#ff6b6b"))
	if hp == 0:
		if not _try_revive():
			_die()
		return true
	_add_stagger(amount)
	if status.has("rupture"):  # 파열: 맞을 때마다 추가 피해
		_trigger_status("rupture")
	if status.has("tremor") and alive:  # 진동: 맞을 때마다 흐트러짐 추가 (피해는 없음)
		_trigger_tremor()
	if status.has("sinking") and alive:  # 침잠 (게임 오리지널 효과, 적과 같은 방식): 맞을 때마다 정신력 -위력, 최저면 그만큼 피해
		_trigger_sinking()
	return true


## 진동 폭발 (적이 일으킴): 걸린 진동을 그 자리에서 한 번 터뜨린다 (맞은 것과 같은 효과). 진동이 없으면 false.
func tremor_burst() -> bool:
	if not status.has("tremor") or not alive:
		return false
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -46), "진동 폭발!", STATUS_COLORS["tremor"])
	if Gfx.high:
		Shockwave.spawn(get_parent(), global_position + Vector2(0, -10), 30.0, 0.014, 0.35)
	Gfx.burst(get_parent(), global_position + Vector2(0, -10), STATUS_COLORS["tremor"], 12, 80.0, 0.4, 1.8)
	_trigger_tremor()
	return true


func _trigger_sinking() -> void:
	var st: Dictionary = status["sinking"]
	var pot := int(st["potency"])
	st["count"] = int(st["count"]) - 1
	if int(st["count"]) <= 0:
		status.erase("sinking")
	if sp > -SP_MAX:
		var spd := take_sp_damage(pot * petal_mult())  # 꽃잎 (동백 2페이즈): 침잠으로 받는 정신력 피해 ×2
		DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -30), "정신력 -%d" % spd, STATUS_COLORS["sinking"])
		return
	_sinking_damage(pot)


## 꽃잎 (동백 2페이즈 패시브, 사용자 지정): 살아 있는 개화 E.G.O::동백이 있으면 침잠 정신력 피해 배율
func petal_mult() -> int:
	if not is_inside_tree():
		return 1
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Enemy and (e as Enemy).is_alive() and (e as Enemy).def.has("petal"):
			return int((e as Enemy).def["petal"])
	return 1


## 가시 (동백 1페이즈 패시브, 사용자 지정): 때린 피해의 일부가 돌아온다. 공격마다 돌아오도록 무적 시간과 상관없이 체력에서 바로 깎임 (게임 오리지널)
func thorn_damage(n: int, from: Vector2) -> void:
	if not alive or n <= 0:
		return
	hp = maxi(0, hp - n)
	unhurt = false
	_hurt_flash = 0.1
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -26), "가시 %d" % n, Color("#e8506a"))
	ThornVfx.spawn(get_parent(), from + Vector2(0, -10), global_position + Vector2(0, -10))
	if hp == 0 and not _try_revive():
		_die()


func _sinking_damage(pot: int) -> void:
	hp = maxi(0, hp - pot)
	unhurt = false
	_hurt_flash = 0.08
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -28), str(pot), STATUS_COLORS["sinking"])
	if hp == 0 and not _try_revive():
		_die()


func _trigger_tremor() -> void:
	var st: Dictionary = status["tremor"]
	st["count"] = int(st["count"]) - 1
	var pot := int(st["potency"])
	if int(st["count"]) <= 0:
		status.erase("tremor")
	_add_stagger(pot * TREMOR_STAGGER)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -30), "진동", STATUS_COLORS["tremor"])


func stagger_max() -> float:
	return max_hp * STAGGER_RATIO


func stagger_ratio() -> float:
	return clampf(stagger / maxf(1.0, stagger_max()), 0.0, 1.0)


func is_staggered() -> bool:
	return stagger_t > 0.0


func _add_stagger(v: float) -> void:
	if stagger_t > 0.0 or not alive:
		return
	stagger += v
	if stagger >= stagger_max():
		stagger = 0.0
		stagger_t = STAGGER_TIME
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -50), "흐트러짐!", Color("#f0d060"))
		GameAudio.play("warn", 0.0)


func recover_stagger(v: float) -> void:
	stagger = maxf(0.0, stagger - v)


## 전투(스테이지·던전 방)를 새로 시작할 때: 흐트러짐 초기화, '피해 안 받음' 다시 켬.
func begin_fight() -> void:
	karma = 0
	_ash_t = Gifts.ASH_TICK
	reset_stage_items()  # 두정갑 누적·환 섭취 수·골든타임 (전투마다)
	gaze = 0  # 시선·전부를 보는 시선은 그 전투에서만 (게임 오리지널)
	all_seeing = 0
	all_seeing_t = 0.0
	chain_t = 0.0
	fish_t = 0.0
	rio_t = 0.0
	law_t = 0.0
	sack_t = 0.0
	screw_t = 0.0
	sun_tremor_t = 0.0
	sun_guard_t = 0.0
	match_card_t = 0.0
	poise_p = 0
	poise_c = 0
	charge_c = 0
	charge_p = 0
	field_c = 0
	field_shield = 0
	field_t = 0.0
	tremor_skill_uses = 0
	stagger = 0.0
	stagger_t = 0.0
	unhurt = true


## 상태 효과 부여: 위력·횟수를 더한다.
func apply_status(kind: String, potency: int, count: int) -> void:
	if not alive or not kind in STATUS_KINDS or potency <= 0 or count <= 0:
		return
	var st: Dictionary = status.get(kind, {"potency": 0, "count": 0})
	if kind == "burn" and not status.has("burn"):
		_burn_t = BURN_TICK
	var cap := status_cap(kind)
	st["potency"] = mini(cap, int(st["potency"]) + potency)
	st["count"] = mini(cap, int(st["count"]) + count)
	status[kind] = st
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), STATUS_NAMES[kind] + (" %d" % int(st["potency"]) if kind in POTENCY_ONLY else ""), STATUS_COLORS[kind])
	if kind == "larva" and int(st["potency"]) >= LARVA_BURST:
		_larva_burst(int(st["potency"]))


# ───── 경멸의 나선 (사용자 지정): 시선 / 전부를 보는 시선 ─────
const GAZE_DMG := 0.1       ## 시선 1당 가하는 피해량 +10%
const GAZE_BURST := 7       ## 시선이 7 이 되면 출혈 위력 15 를 얻고 시선 소멸
const GAZE_BLEED := 15
const ALL_SEEING_TICK := 30.0  ## 30초마다 체력·정신력 (4 x 수치) 고정 피해
const ALL_SEEING_MULT := 4
const AWE_STEP := 0.01      ## 경외심: 적중마다 피해량 +1% (스테이지 동안 쌓임, 사용자 확인)
const GAZE_COLOR := Color("#e8b040")
var gaze := 0
var all_seeing := 0
var all_seeing_t := 0.0
var last_all_seeing_hit := 0  ## 테스트용: 마지막 전부를 보는 시선 고정 피해


## 시선 +n (전부를 보는 시선이 있으면 얻을 수 없음). 7 이 되면 출혈 위력 15 를 얻고 사라진다
func add_gaze(n: int = 1) -> void:
	if not alive or all_seeing > 0 or n <= 0:
		return
	gaze += n
	SpiralVfx.spawn(get_parent(), "gaze", global_position + Vector2(0, -34))
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "시선 %d" % gaze, GAZE_COLOR)
	if gaze >= GAZE_BURST:
		gaze = 0
		if status.has("bleed"):  # 출혈 위력만 +15 (횟수는 그대로, 사용자 확인: 위력)
			status["bleed"]["potency"] = mini(status_cap("bleed"), int(status["bleed"]["potency"]) + GAZE_BLEED)
		else:
			status["bleed"] = {"potency": GAZE_BLEED, "count": 1}
		SpiralVfx.spawn(get_parent(), "gaze_burst", global_position + Vector2(0, -12))
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -54), "시선 7 — 출혈 +%d" % GAZE_BLEED, STATUS_COLORS["bleed"])


## 전부를 보는 시선 부여 (시선은 사라진다)
func give_all_seeing() -> void:
	if not alive:
		return
	gaze = 0
	all_seeing = maxi(1, all_seeing)
	all_seeing_t = 0.0
	SpiralVfx.spawn(get_parent(), "all_seeing", global_position + Vector2(0, -12))
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -54), "전부를 보는 시선", GAZE_COLOR)


## 전부를 보는 시선: 30초마다 체력·정신력 (4 x 수치) 고정 피해 (감소 효과 무시)
func _all_seeing_tick() -> void:
	var d := ALL_SEEING_MULT * all_seeing
	last_all_seeing_hit = d
	SpiralVfx.spawn(get_parent(), "all_seeing", global_position + Vector2(0, -12))
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -30), "%d" % d, Color("#ff6b6b"))
	DamageNumber.spawn(get_parent(), global_position + Vector2(10, -42), "정신력 -%d" % d, Color("#8ab0e8"))
	set_sp(sp - d)
	hp = maxi(0, hp - d)
	hp_changed.emit(hp, max_hp)
	if hp == 0 and not _try_revive():
		_die()


var last_larva := 0  ## 테스트용: 마지막 녹색 유충 정신력 피해
var _para_dist := 0.0


## 녹색 유충이 10 이상: 수치만큼 정신력 피해 후 사라진다
func _larva_burst(n: int) -> void:
	status.erase("larva")
	last_larva = n
	take_sp_damage(n)
	var at := global_position + Vector2(0, -12)
	PearlVfx.spawn(get_parent(), "larva", at)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -52), "녹색 유충! 정신력 -%d" % n, STATUS_COLORS["larva"])


## 마비 수치당 감소율 (최대 10 → 50%)
func paralysis_cut() -> float:
	return PARALYSIS_STEP * mini(PARALYSIS_MAX, status_potency("paralysis"))


## 마비: 자기 걸음으로 움직인 거리를 쌓아 16픽셀마다 -1
func paralysis_walk(moved: float) -> void:
	_para_dist += moved
	while _para_dist >= PARALYSIS_MOVE and status.has("paralysis"):
		_para_dist -= PARALYSIS_MOVE
		reduce_paralysis(1)


## 마비 -n. 0 이 되면 풀린다.
func reduce_paralysis(n: int = 1) -> void:
	if not status.has("paralysis"):
		return
	var p := int(status["paralysis"]["potency"]) - n
	if p <= 0:
		status.erase("paralysis")
		_para_dist = 0.0
	else:
		status["paralysis"]["potency"] = p


## 상태 효과 위력·횟수 최댓값 (출혈 99, 나머지 20)
static func status_cap(kind: String) -> int:
	if kind == "paralysis":
		return PARALYSIS_MAX
	return BLEED_CAP if kind == "bleed" else STATUS_CAP


func status_potency(kind: String) -> int:
	return int(status[kind]["potency"]) if status.has(kind) else 0


## 상태 효과 횟수만 더한다 (없으면 위력 1 로 새로 건다). 피를 머금은 향기: 진동 횟수 +6
## 획득 장비 피해 배율 (가방에 있으면, 여러 개면 더한다). [받는 피해 감소, 주는 피해 증가]
## 귀신 들린 신발: -10%·+10%, 오더메이드: -10%·+20% (사용자 지정)
const RELIC_DMG := {"haunted_shoes": [0.1, 0.1], "order_made": [0.1, 0.2]}


func relic_taken_mult() -> float:
	var m := 1.0
	for id: String in RELIC_DMG:
		if inventory != null and inventory.has_relic(id):
			m -= float(RELIC_DMG[id][0])
	return maxf(0.1, m)


func relic_atk_mult() -> float:
	var m := 1.0
	for id: String in RELIC_DMG:
		if inventory != null and inventory.has_relic(id):
			m += float(RELIC_DMG[id][1])
	return m


func add_status_count(kind: String, n: int) -> void:
	if not alive or not kind in STATUS_KINDS or n <= 0:
		return
	var st: Dictionary = status.get(kind, {"potency": 1, "count": 0})
	st["count"] = mini(status_cap(kind), int(st["count"]) + n)
	status[kind] = st
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "%s 횟수 +%d" % [STATUS_NAMES[kind], n], STATUS_COLORS[kind])


## 알싸한 꽃향기 [필요한 진동 스킬 수, 최소 대상 수, 피해 보너스] (사용자 지정 4·2·+30%)
const SPICY := [4, 2, 0.3]


## 알싸한 꽃향기: 피를 머금은 향기가 덱에 있고, 이번 전투에서 진동 스킬을 4번 이상 썼다
func spicy_active() -> bool:
	return int(inventory.deck.get("id_ys_camellia", 0)) > 0 and tremor_skill_uses >= int(SPICY[0])


func status_count(kind: String) -> int:
	return int(status[kind]["count"]) if status.has(kind) else 0


func clear_status() -> void:
	status.clear()
	karma = 0
	gaze = 0
	all_seeing = 0
	all_seeing_t = 0.0
	poise_p = 0
	poise_c = 0
	hammer_guard_t = 0.0
	_burn_t = BURN_TICK
	damage_down = 0.0
	freeze_hits = 0
	frozen_t = 0.0
	overheat_t = 0.0
	slow_amt = 0.0
	slow_t = 0.0
	ampoule = 0
	k_amp = 0
	k_amp_t = 0.0
	bloom = 0
	marks.clear()
	curse_tag = 0
	interlock = 0
	interlock_store = 0.0
	stagger = 0.0
	stagger_t = 0.0


## 주는 피해 배율: 마리아치 피해량 감소 × 정신력.
func attack_mult() -> float:
	var chain := 1.0 - chain_down if chain_t > 0.0 else 1.0  # 타인의 사슬: 자신의 피해량 -20%
	chain *= 1.0 - fish_down if fish_t > 0.0 else 1.0  # 단수어 공격: 4초간 피해량 -60%
	var sack := 1.0 + sack_up if sack_t > 0.0 else 1.0  # 시체자루: 자신의 피해량 +20%
	sack *= 1.0 + rio_up if rio_t > 0.0 else 1.0  # 이문정주: 10초간 자신의 피해량 +10%
	var gz := 1.0 + gaze * GAZE_DMG  # 시선: 1당 가하는 피해량 +10%
	gz *= 1.0 + awe_stacks * AWE_STEP if inventory != null and inventory.has_relic("awe") else 1.0  # 경외심: 적중마다 +1%
	return karma_mult * gz * (1.0 - damage_down) * (1.0 + sp * SP_DAMAGE_STEP) * (1.0 + Gifts.total(gifts, "atk_mult")) * relic_atk_mult() * chain * sack * screw_mult("self_up") * (1.0 + equip_dealt_up())


const POISE_CRIT := 1.2  ## 호흡 치명타 피해 배율 (원작 규칙)
const POISE_CAP := 99  ## 사용자 지정 (숨고르기 '호흡 40 이상'을 위해 20 → 99)


## 호흡 얻기 (위력·횟수 최대 99)
## 충전 횟수 need 소모. 모자라면 패시브 '과충전'(W사 3등급 정리요원 돈키호테가 덱에 있을 때)으로
## 최대 체력의 (need x 2)%를 대신 소모해 효과를 낸다. 체력이 그보다 적으면 (쓰러지지 않게) 발동하지 않는다 (게임 오리지널 해석)
func spend_charge(need: int, potency: bool = false) -> bool:
	var have := charge_p if potency else charge_c
	if have >= need:
		if potency:
			charge_p -= need
		else:
			charge_c -= need
		DamageNumber.spawn(get_parent(), global_position + Vector2(-14, -50), ("충전 -%d" if potency else "충전 횟수 -%d") % need, Color("#7ad8ff"))
		return true
	if overcharge_active():
		var cost := ceili(float(max_hp) * float(need * 2) / 100.0)
		if hp > cost:
			hp -= cost
			last_overcharge_hp = cost
			hp_changed.emit(hp, max_hp)
			DamageNumber.spawn(get_parent(), global_position + Vector2(-14, -50), "과충전 체력 -%d" % cost, Color("#ff7a8a"))
			return true
	return false


func overcharge_active() -> bool:
	return int(inventory.deck.get("id_dq_w", 0)) > 0


## 충전 역장 보호막 계수: 덱에 W사 인격 카드가 있으면 W사 직원으로 보고 5, 아니면 3 (사용자 지정)
func field_k() -> int:
	for id: String in inventory.deck:
		if int(inventory.deck[id]) > 0 and Cards.is_identity(id) and str(Cards.get_def(id).get("identity", "")).begins_with("W사"):
			return 5
	return 3


## 충전 역장 얻기: 수치 x 계수만큼 보호막이 되고, 30초 뒤 수치만큼 충전을 얻으며 사라진다 (다시 얻으면 30초 새로, 게임 오리지널)
## 탐구한 지식 (사용자 지정): 자신의 정신력 10당 1 (정신력이 0 미만이면 음수, 0 쪽으로 버림)
func knowledge() -> int:
	return int(float(sp) / 10.0)


## 충전 역장 얻기 (아래)
func add_field(n: int) -> void:
	if n <= 0 or not alive:
		return
	field_c = mini(FIELD_MAX, field_c + n)
	field_shield = field_c * field_k()
	field_t = FIELD_TIME
	DamageNumber.spawn(get_parent(), global_position + Vector2(-14, -58), "충전 역장 %d" % field_c, Color("#7ad8ff"))
	if _field_dome == null or not is_instance_valid(_field_dome):
		_field_dome = WFieldDome.new()
		add_child(_field_dome)
	_field_dome.call("pulse")


func _field_expire() -> void:
	var c := field_c
	_field_clear()
	if c > 0:
		add_charge(c)


func _field_clear() -> void:
	field_c = 0
	field_shield = 0
	field_t = 0.0
	if _field_dome and is_instance_valid(_field_dome):
		_field_dome.call("vanish")
	_field_dome = null


## 충전 (위력) 얻기 (최대 20, 횟수와 같은 상한 — 게임 오리지널)
func add_charge_p(n: int) -> void:
	charge_p = mini(CHARGE_MAX, charge_p + maxi(0, n))
	DamageNumber.spawn(get_parent(), global_position + Vector2(-14, -58), "충전 %d" % charge_p, Color("#a8e8ff"))


func add_charge(n: int) -> void:
	charge_c = mini(CHARGE_MAX, charge_c + maxi(0, n))
	DamageNumber.spawn(get_parent(), global_position + Vector2(-14, -52), "충전 횟수 %d" % charge_c, Color("#7ad8ff"))


func add_poise(potency: int, count: int) -> void:
	poise_p = mini(POISE_CAP, poise_p + potency)
	poise_c = mini(POISE_CAP, poise_c + count)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -52), "호흡 %d/%d" % [poise_p, poise_c], Color("#a8f0e0"))


## 한 번 때릴 때의 호흡 배율: 위력×5% 확률로 치명타(×1.2), 치명타면 횟수 -1. roll 을 주면 그 값으로 판정 (테스트용)
func poise_roll(at: Vector2, roll: float = -1.0) -> float:
	if poise_p <= 0 or poise_c <= 0:
		return 1.0
	var r := roll if roll >= 0.0 else _rng.randf()
	if r >= minf(1.0, poise_p * 0.05):
		return 1.0
	poise_c -= 1
	if poise_c <= 0:
		poise_p = 0
		poise_c = 0
	DamageNumber.spawn(get_parent(), at + Vector2(0, -34), "호흡 치명타!", Color("#a8f0e0"))
	return POISE_CRIT


## 화상을 거는 카드: 4번째 성냥불(로쟈) 사용 뒤 +20%, 대상에게 걸린 '화상 카드로 받는 피해 +30%'
## 지금 이동 속도 / 공격 대기 시간 (깨진 안경 비교용)
func move_speed() -> float:
	return SPEED * (1.0 - paralysis_cut()) * (1.0 + Gifts.total(gifts, "speed_mult")) * screw_mult("speed_up") * (1.0 - slow_amt) * (1.0 + law_speed if law_t > 0.0 else 1.0)


func attack_cycle() -> float:
	return ATTACK_COOLDOWN * (1.0 + Gifts.total(gifts, "attack_cd_mult")) / screw_mult("attack_speed_up") / maxf(0.05, 1.0 - paralysis_cut())


## 깨진 안경 (가방에 있으면, 사용자 지정): 자신보다 공격 속도와 이동 속도가 모두 느린 적에게 피해 +10%
const GLASSES_BONUS := 0.1


func glasses_mult(en: Enemy) -> float:
	var bonus := float(LETTER[2]) if has_letter() else (GLASSES_BONUS if inventory != null and inventory.has_relic("broken_glasses") else 0.0)
	if bonus > 0.0 and en.move_speed() < move_speed() and en.attack_cycle() > attack_cycle():
		return 1.0 + bonus
	return 1.0


## 생강꽃, 안경 그리고 전해진 편지 (가방에 있으면, 사용자 지정):
## 파열을 거는 카드 적중 시 대상에게 파열 위력 15·횟수 3 (카드마다 한 번), 느린 적에게 피해 +35% (깨진 안경 대신),
## 카드로 거는 침잠·파열 위력 ×4. '합 승리'는 이 게임에 합이 없어 '적중'으로 처리 (사용자 지정)
const LETTER := [15, 3, 0.35, 4]
var last_letter: Enemy = null  ## 테스트용: 편지 파열을 받은 대상


func has_letter() -> bool:
	return inventory != null and inventory.has_relic("ginger_letter")


func letter_status_mult(kind: String) -> int:
	return int(LETTER[3]) if (kind == "sinking" or kind == "rupture") and has_letter() else 1


## 완전함 (가방에 있으면, 사용자 지정): N사 광신도 공격의 피해 +25% +100% (더해서 +125%, 게임 오리지널),
## <기계 융화 생명체>에게는 기본 공격 피해 +50% 더, 출혈 부여량 ×2, 못 부여량 +1
const COMPLETENESS := [0.25, 1.0, 0.5]


func zealot_boost(d: Dictionary) -> bool:
	return bool(d.get("zealot", false)) and inventory != null and inventory.has_relic("completeness")


func completeness_mult(d: Dictionary, en: Enemy) -> float:
	if not zealot_boost(d):
		return 1.0
	var m := 1.0 + float(COMPLETENESS[0]) + float(COMPLETENESS[1])
	if en.def.get("machine_fused", false):
		m += float(COMPLETENESS[2])
	return m


func zealot_bleed_mult(d: Dictionary, kind: String) -> int:
	return 2 if kind == "bleed" and zealot_boost(d) else 1


## 불결함 (가방에 있으면, 사용자 지정): 출혈·특수 출혈을 거는 공격으로 출혈 상태인 적을 치면 피해 +15%,
## 그 적의 체력이 최대 체력의 33% 이하면 강화되어 +25% (더하지 않고 바뀜: 게임 오리지널 해석). 맞히기 전 상태로 판정
const IMPURITY := [0.15, 0.25, 0.33]


func impurity_mult(d: Dictionary, en: Enemy) -> float:
	if inventory == null or not inventory.has_relic("impurity") or not Cards.inflicts_bleed(d) or not en.status.has("bleed"):
		return 1.0
	var low := en.max_hp > 0 and float(en.hp) <= float(en.max_hp) * float(IMPURITY[2])
	return 1.0 + float(IMPURITY[1] if low else IMPURITY[0])


func burn_card_mult(d: Dictionary, en: Enemy) -> float:
	if not Cards.inflicts_burn(d):
		return 1.0
	var m := 1.0 + match_card_up if match_card_t > 0.0 else 1.0
	if en != null and en.match_vuln_t > 0.0:
		m *= 1.0 + en.match_vuln
	return m


## 4번째 성냥불 시너지가 켜졌는지 (이상·료슈·로쟈 4번째 성냥불 모두 장착)
func match_synergy_on() -> bool:
	return Ego.match_synergy(inventory.ego_equipped)


## 4번째 성냥불 E.G.O 피해 배율 (시너지 + 덱의 화상 카드 장 수)
func match_ego_mult() -> float:
	return Ego.match_synergy_mult(Cards.burn_card_count(inventory.deck)) if match_synergy_on() else 1.0


## 4번째 성냥불 E.G.O 공격 끝: 시너지면 맞은 대상 모두 4번째 성냥불 횟수 +1, 위력 25를 무작위로 나눠 부여
func _match_synergy_after(hits: Array) -> void:
	last_match_split = []
	if not match_synergy_on():
		return
	var alive_hits: Array = hits.filter(func(en: Enemy) -> bool: return is_instance_valid(en) and en.is_alive())
	if alive_hits.is_empty():
		return
	last_match_split = Ego.split_random(Ego.MATCH_SYNERGY_POTENCY, alive_hits.size(), _rng)
	for i in alive_hits.size():
		(alive_hits[i] as Enemy).add_match(int(last_match_split[i]), 1)


## 여우비가 걸려 있고 진동을 거는 카드면 1 + 증가량, 아니면 1
func sun_card_mult(d: Dictionary) -> float:
	return 1.0 + sun_tremor_up if sun_tremor_t > 0.0 and Cards.inflicts_tremor(d) else 1.0


## 나사빠진 일격이 걸려 있으면 1 + 그 수치 (key: self_up / speed_up / attack_speed_up / taken_up), 아니면 1
func screw_mult(key: String) -> float:
	return 1.0 + float(screw_def.get(key, 0.0)) if screw_t > 0.0 else 1.0


func add_damage_down(v: float) -> void:
	if not alive:
		return
	damage_down = minf(DAMAGE_DOWN_CAP, damage_down + v)


## 행동 불가 (얼어붙음 또는 흐트러짐)
func is_frozen() -> bool:
	return frozen_t > 0.0 or stagger_t > 0.0 or overheat_t > 0.0


## 빙결 적중 누적: FREEZE_HITS 회째에 얼어붙는다. 얼어 있는 동안은 쌓이지 않는다.
func add_freeze_hit() -> void:
	if not alive or frozen_t > 0.0:
		return
	freeze_hits += 1
	if freeze_hits >= FREEZE_HITS:
		freeze_hits = 0
		frozen_t = FREEZE_TIME
		challenge_event.emit("freeze")
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "얼어붙음!", Color("#a8e0ff"))
		GameAudio.play("freeze", 0.0)


## 상태 효과 발동: 위력만큼 피해(회피 무적과 상관없음), 횟수 -1.
func _trigger_status(kind: String) -> void:
	if not status.has(kind) or not alive:
		return
	var st: Dictionary = status[kind]
	var dmg := int(st["potency"])
	st["count"] = int(st["count"]) - 1
	if int(st["count"]) <= 0:
		status.erase(kind)
	if kind == "bleed" and dmg > 0:
		challenge_event.emit("bleed")
	hp = maxi(0, hp - dmg)
	unhurt = false
	_hurt_flash = 0.08
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -28), str(dmg), STATUS_COLORS[kind])
	GameAudio.play("player_hurt", 0.15)
	if hp == 0 and not _try_revive():
		_die()


## 고정 피해: 방어구·회피 무적·배율과 상관없이 그대로 깎인다 (예: 귀도의 못 박기).
func take_fixed_damage(amount: int, col: Color = Color("#ff6b6b")) -> void:
	if not alive or amount <= 0:
		return
	hp = maxi(0, hp - amount)
	unhurt = false
	_hurt_flash = 0.12
	hp_changed.emit(hp, max_hp)
	shake_requested.emit(4.0)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -32), str(amount), col)
	GameAudio.play("player_hurt", 0.1)
	if hp == 0 and not _try_revive():
		_die()


## 즉사 (예: 온전한 인간을 꿈꾸는 크로머의 섭취). 회피 무적이면 피한다. 맞으면 true.
func instant_kill(label: String = "") -> bool:
	if not alive or _invuln_t > 0.0:
		return false
	if label != "":
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -34), label, Color("#ff2a2a"))
	hp = 0
	unhurt = false
	hp_changed.emit(hp, max_hp)
	shake_requested.emit(6.0)
	GameAudio.play("player_hurt")
	_die()
	return true


# ───────────────── 제작대 아이템 (사용자 지정) ─────────────────
var awe_stacks := 0      ## 경외심 (획득 장비): 이번 스테이지에 적중한 수 (적중마다 피해량 +1%, 사용자 지정)
var brig_stacks := 0     ## S사 두정갑: 이번 스테이지에 한 공격 수 (공격마다 피해량 +1%)
var pill_count := 0      ## H사 고급 환: 이번 전투에서 먹은 수
var golden_used := false ## T사 골든타임: 이번 전투에서 썼는지
var veil_t := 0.0        ## J사 장막: 남은 은신 시간
var veil_cd := 0.0       ## J사 장막: 남은 대기 시간
var last_revive := ""    ## 테스트용: 마지막으로 살려 준 아이템 id
var last_can := 0        ## 테스트용: 마지막 경험 통조림 정신력 변화


## 스테이지(전투)가 시작될 때: 두정갑 누적·환 섭취 수·골든타임을 되돌린다.
func reset_stage_items() -> void:
	awe_stacks = 0
	brig_stacks = 0
	pill_count = 0
	golden_used = false
	veil_t = 0.0


## 장비·괴문자로 가하는 피해량 증가 합 (사용자 지정: 서로 더한다). S사 두정갑 누적 포함.
func equip_dealt_up() -> float:
	var up := Crafting.dealt_up(inventory)
	if Crafting.has_equipped(inventory, "s_brigandine"):
		up += brig_stacks * float(ItemDB.get_item("s_brigandine")["per_attack_up"])
	return up


## S사 두정갑: 공격마다 피해량 +1% (한 스테이지 동안 쌓임)
func _brig_attack() -> void:
	if Crafting.has_equipped(inventory, "s_brigandine"):
		brig_stacks += 1


## 정신력 피해: 최고급 월광석이면 -50%. 월광석은 받은 정신력 피해만큼 내구도가 깎인다. 받은 양을 돌려준다.
func take_sp_damage(n: int) -> int:
	if n <= 0:
		return 0
	n *= sp_taken_mult  # 거울 던전 제약: 받는 정신력 피해량 ×2
	var got := maxi(0, int(round(n * maxf(0.0, 1.0 - Crafting.sp_taken_down(inventory)))))
	set_sp(sp - got)
	if got > 0 and inventory != null and Crafting.sp_wear(inventory, got):
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -52), "월광석이 탁해져 부서졌다", Color("#c8b060"))
	return got


## 체력이 1 미만이 되는 피해: T사 골든타임 (가방, 전투당 1회) → K사 앰플 (가방, 개수 -1) 순서로 막는다. 막았으면 true.
func _try_revive() -> bool:
	if inventory == null:
		return false
	var by := ""
	if inventory.has_relic("t_golden") and not golden_used:
		golden_used = true
		by = "t_golden"
		stagger = 0.0
		stagger_t = 0.0
	elif inventory.count_of("k_ampoule_item") > 0:
		inventory.remove("k_ampoule_item", 1)
		by = "k_ampoule_item"
	else:
		return false
	last_revive = by
	hp = max_hp
	_invuln_t = maxf(_invuln_t, 1.0)
	hp_changed.emit(hp, max_hp)
	var fx := get_parent()
	if fx:
		if by == "t_golden":
			ItemFxVfx.spawn(fx, global_position + Vector2(0, -12), "golden")
			DamageNumber.spawn(fx, global_position + Vector2(0, -50), "골든타임! 체력 100%%·흐트러짐 해제", Color("#ffd040"))
		else:
			KAmpouleVfx.spawn(fx, self, false)
			ItemFxVfx.spawn(fx, global_position + Vector2(0, -12), "ampoule")
			DamageNumber.spawn(fx, global_position + Vector2(0, -50), "K사 앰플! 체력 모두 회복", Color("#6aff3a"))
	GameAudio.play("heal", 0.0)
	return true


## J사 장막: 버튼을 누르면 5초 은신 (적이 인식 못 함, 공격해도 안 풀림), 대기 1분. 성공하면 0, 아니면 -1.
func try_veil() -> int:
	if not alive or not Crafting.has_equipped(inventory, "j_veil") or veil_cd > 0.0:
		return -1
	var v: Array = ItemDB.get_item("j_veil")["veil"]
	veil_t = float(v[0])
	veil_cd = float(v[1])
	if get_parent():
		ItemFxVfx.spawn(get_parent(), global_position + Vector2(0, -12), "veil")
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "장막 은신 %d초" % int(veil_t), Color("#b8c8e8"))
	return 0


func is_veiled() -> bool:
	return veil_t > 0.0


func heal(amount: int) -> void:
	if not alive:
		return
	hp = mini(max_hp, hp + amount)
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -22), "+%d" % amount, Color("#7bd88f"))


func set_sp(value: int) -> void:
	sp = clampi(value, SP_MIN, sp_max())
	sp_changed.emit(sp)


func on_enemy_killed() -> void:
	set_sp(sp + 3)
	var h := int(Gifts.total(gifts, "heal_on_kill"))
	if h > 0 and hp < max_hp:
		heal(h)


## 소모품 사용. 성공하면 true.
func use_item(id: String) -> bool:
	if not alive or inventory.count_of(id) <= 0:
		return false
	var item := ItemDB.get_item(id)
	if item.get("type", "") != "consumable" or item.get("revive", false):  # K사 앰플은 자동으로 쓰인다
		return false
	if item.has("heal"):
		if hp >= max_hp:
			return false
		heal(int(item["heal"]))
		GameAudio.play("heal", 0.0)
	inventory.remove(id, 1)
	if item.get("pill", false):  # H사 고급 환: 최대 체력 50% 회복, 5회 이상 정신력 -45, 6회 이상 사망
		pill_count += 1
		if pill_count >= 6:
			_pill_death()
			return true
		heal(int(round(max_hp * float(item["heal_pct"]))))
		ItemFxVfx.spawn(get_parent(), global_position + Vector2(0, -12), "pill")
		GameAudio.play("heal", 0.0)
		if pill_count >= 5:
			set_sp(sp - 45)
			DamageNumber.spawn(get_parent(), global_position + Vector2(0, -50), "정신력 -45", Color("#8ab0e8"))
	if item.has("can"):  # N사 경험 통조림: 70% 정신력 +15, 30% 정신력 -35
		var c: Array = item["can"]
		last_can = int(c[1]) if _rng.randf() < float(c[0]) else int(c[2])
		set_sp(sp + last_can)
		ItemFxVfx.spawn(get_parent(), global_position + Vector2(0, -12), "can_good" if last_can > 0 else "can_bad")
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "정신력 %+d" % last_can, Color("#8ab0e8") if last_can > 0 else Color("#c86a8a"))
	return true


## H사 고급 환을 6번 먹으면: 몸에서 두꺼운 식물 줄기들이 자라나며 사망 (피해가 아니라 앰플·골든타임으로 막지 못함)
func _pill_death() -> void:
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -52), "몸에서 식물 줄기가 자라난다", Color("#7ac85a"))
	ItemFxVfx.spawn(get_parent(), global_position + Vector2(0, -6), "plant")
	hp = 0
	unhurt = false
	hp_changed.emit(hp, max_hp)
	shake_requested.emit(5.0)
	_die()


func pick_up(id: String, count: int) -> int:
	var had_relic := inventory.has_relic(id)
	var left := inventory.add(id, count)
	if not had_relic and inventory.has_relic(id):  # 획득 장비: 얻는 순간 효과 발동
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -56), "%s 획득!" % ItemDB.display_name(id), Color("#d08aff"))
	if left < count:
		item_picked.emit(id, count - left)
		GameAudio.play("pickup", 0.03)
	return left


## 거울 던전에서 쓰러지면 게임 오버 대신 버스로 돌아온다: 다시 일으킨다.
## 깬 큰 스테이지 수에 맞춰 최대 체력을 정하고 가득 채운다 (게임 시작·체크포인트에서 이어 하기).
func set_cleared_stages(n: int) -> void:
	max_hp = BASE_HP + STAGE_CLEAR_HP * maxi(0, n)
	hp = max_hp
	hp_changed.emit(hp, max_hp)


## 거울 던전 익스트림 제약 (사용자 지정). 던전을 나오면 clear_dungeon_constraints 로 되돌린다.
var sp_taken_mult := 1  ## 받는 정신력 피해량 배율 (정신력 피해 ×2 하나마다 ×2)
var sp_cap_down := 0    ## 정신력 최댓값 감소량
var _hp_before_cut := 0  ## 체력 -10% 제약을 받기 전 최대 체력 (0 = 받지 않음)


func sp_max() -> int:
	return SP_MAX - sp_cap_down


## 제약 목록으로 단테 쪽 효과를 다시 계산한다: 체력 -10% (곱), 정신력 피해 ×2 (곱), 정신력 최댓값 -5 (합)
func apply_dungeon_constraints(list: Array) -> void:
	sp_taken_mult = 1 << list.count("sp_dmg_x2")
	sp_cap_down = 5 * list.count("sp_max_down")
	if sp > sp_max():
		set_sp(sp_max())
	var cuts := list.count("hp_down")
	if cuts > 0:
		if _hp_before_cut == 0:
			_hp_before_cut = max_hp
		max_hp = maxi(1, int(round(_hp_before_cut * pow(0.9, cuts))))
		hp = mini(hp, max_hp)
		hp_changed.emit(hp, max_hp)


func clear_dungeon_constraints() -> void:
	sp_taken_mult = 1
	sp_cap_down = 0
	if _hp_before_cut > 0:
		max_hp = _hp_before_cut
		hp = mini(hp, max_hp)
		_hp_before_cut = 0
		hp_changed.emit(hp, max_hp)


## 큰 스테이지 클리어 보상: 최대 체력 +50, 늘어난 만큼 회복.
func add_stage_clear_hp() -> void:
	max_hp += STAGE_CLEAR_HP
	hp = mini(max_hp, hp + STAGE_CLEAR_HP) if alive else hp
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -48), "최대 체력 +%d" % STAGE_CLEAR_HP, Color("#ff7a6a"))


## 붕괴 앰플 (사용자 지정: 수치가 5 이상이면 수치 × 최대 체력의 2% 고정 피해).
## 발동 시점은 게임 오리지널 해석: 쌓여서 5 이상이 되는 순간 터지고 수치는 0으로. 회피·가드와 상관없는 고정 피해.
## 개화 (사용자 지정): 수치가 5 이상이면 사망, 동백꽃들로 뒤덮인다.
## 수치가 줄어들거나 사라지는 규칙은 지정되지 않아 상태 초기화·부활 때만 0 이 된다 (게임 오리지널 처리).
const BLOOM_DEATH := 5
const MARK_NAMES := {"empty_mark": "텅 빈 징표", "seed": "씨앗"}
const MARK_COLORS := {"empty_mark": Color("#c8c0d8"), "seed": Color("#8ac84a")}


const EMPTY_MARK_TAKEN := 0.01  ## 텅 빈 징표: 수치당 받는 피해량 +1% (사용자 지정)
const SEED_DEATH := 5  ## 씨앗: 수치가 5 이상이면 사망 (사용자 지정)


## 텅 빈 징표 / 씨앗 (동랑, 사용자 지정). 줄어드는 규칙은 지정되지 않아 상태 초기화·부활 때만 0 (게임 오리지널 처리)
func add_mark(kind: String, n: int) -> void:
	if not alive or n <= 0 or not MARK_NAMES.has(kind):
		return
	marks[kind] = int(marks.get(kind, 0)) + n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "%s %d" % [MARK_NAMES[kind], marks[kind]], MARK_COLORS[kind])
	if kind == "seed" and int(marks["seed"]) >= SEED_DEATH:
		_special_death("tree")


## 개화·씨앗 사망: 서 있던 모습 위로 동백꽃이 덮이거나 나무가 자라난다
func _special_death(kind: String) -> void:
	var tex := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame) if _sprite.sprite_frames != null else null
	if kind == "tree":
		TreeDeathVfx.spawn(get_parent(), global_position, tex, _sprite.position + _sprite.offset, _sprite.flip_h)
	else:
		BloomDeathVfx.spawn(get_parent(), global_position, tex, _sprite.position + _sprite.offset, _sprite.flip_h)
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -52), "만개", BloomDeathVfx.PETAL)
	bloom_dead = true
	hp = 0
	unhurt = false
	hp_changed.emit(hp, max_hp)
	_die()
	_sprite.visible = false  # 쓰러지는 모습 대신, 연출이 서 있던 모습을 그대로 그린다


func add_bloom(n: int) -> void:
	if not alive or n <= 0:
		return
	bloom += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "개화 %d" % bloom, BloomDeathVfx.PETAL)
	if bloom < BLOOM_DEATH:
		return
	bloom = 0
	_special_death("bloom")


const AMPOULE_BURST := 5
const AMPOULE_PCT := 0.02
func add_ampoule(n: int) -> void:
	if not alive or n <= 0:
		return
	if has_excision_passive():  # 패시브 3등급 적출직 (K사 3등급 적출직 홍루): 붕괴 앰플 → K사 앰플
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -58), "붕괴 앰플 → K사 앰플", K_AMP_COLOR)
		add_k_amp(n)
		return
	ampoule += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "붕괴 앰플 %d" % ampoule, Color("#6aff3a"))
	if ampoule < AMPOULE_BURST:
		return
	var dmg := maxi(1, int(round(ampoule * max_hp * AMPOULE_PCT)))
	ampoule = 0
	hp = maxi(0, hp - dmg)
	unhurt = false
	_hurt_flash = 0.12
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -28), str(dmg), Color("#6aff3a"))
	Gfx.burst(get_parent(), global_position + Vector2(0, -12), Color("#6aff3a"), 14, 70.0, 0.5, 2.0)
	GameAudio.play("player_hurt", 0.1)
	if hp == 0 and not _try_revive():
		_die()


## 패시브 3등급 적출직: '대상 적출'(K사 3등급 적출직 홍루)이 덱에 있으면 켜진다
func has_excision_passive() -> bool:
	return int(inventory.deck.get("id_hl_kcorp", 0)) > 0


## K사 앰플: 수치 +n. 4 이상이 되면 사망 (사용자 지정). 처음 얻은 순간부터 30초 회복 시계가 돈다.
func add_k_amp(n: int) -> void:
	if not alive or n <= 0:
		return
	if k_amp <= 0:
		k_amp_t = 0.0
	k_amp += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -48), "K사 앰플 %d" % k_amp, K_AMP_COLOR)
	KAmpouleVfx.spawn(get_parent(), self, k_amp >= K_AMP_DEATH)
	if k_amp < K_AMP_DEATH:
		return
	hp = 0
	unhurt = false
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -30), "앰플 과다 투여", K_AMP_COLOR)
	_die()


## 맞물리는 피해: 수치 +n. 3 이 되면 저장해 둔 피해의 8배를 한 번에 받고(고정 피해) 수치·저장량은 0.
func add_interlock(n: int) -> void:
	if not alive or n <= 0:
		return
	interlock += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "맞물림 %d" % mini(interlock, INTERLOCK_AT), Color("#f0b040"))
	if interlock < INTERLOCK_AT:
		return
	var dmg := int(round(interlock_store * INTERLOCK_MULT))
	interlock = 0
	interlock_store = 0.0
	if dmg <= 0:
		return
	hp = maxi(0, hp - dmg)
	unhurt = false
	_hurt_flash = 0.15
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(randf_range(-6, 6), -28), str(dmg), Color("#f0b040"))
	if Gfx.high:
		Shockwave.spawn(get_parent(), global_position + Vector2(0, -10), 34.0, 0.016, 0.35)
	Gfx.burst(get_parent(), global_position + Vector2(0, -12), Color("#f0b040"), 16, 90.0, 0.5, 2.0)
	GameAudio.play("player_hurt", 0.0)
	if hp == 0 and not _try_revive():
		_die()


## 상태 효과 위력 감소 (0 이하가 되면 사라짐)
func reduce_status(kind: String, v: int) -> void:
	if not status.has(kind):
		return
	status[kind]["potency"] = int(status[kind]["potency"]) - v
	if int(status[kind]["potency"]) <= 0:
		status.erase(kind)


func add_curse_tag(n: int) -> void:
	if not alive or n <= 0:
		return
	curse_tag = mini(CURSE_TAG_CAP, curse_tag + n)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -40), "저주 부적 %d" % curse_tag, Color("#f0a03a"))


## 이동 속도 감소 (겹치지 않고 더 센 쪽·더 긴 시간으로 갱신). 게임 오리지널 규칙.
func apply_slow(v: float, duration: float) -> void:
	slow_amt = maxf(slow_amt, clampf(v, 0.0, 0.9))
	slow_t = maxf(slow_t, duration)


## 도서관에서 쓰러짐: 지금 모습이 노란 빛 조각으로 흩어진다 (되살아나면 다시 보인다)
func library_vanish() -> void:
	var tex := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame) if _sprite.sprite_frames != null else null
	LibraryDeathVfx.spawn(get_parent(), global_position, tex, _sprite.position + _sprite.offset, _sprite.flip_h)
	_sprite.visible = false
	GameAudio.play("book_open", 0.0)


func revive() -> void:
	alive = true
	_sprite.visible = true
	bloom = 0
	marks.clear()
	bloom_dead = false
	hp = max_hp
	status.clear()
	frozen_t = 0.0
	overheat_t = 0.0
	stagger = 0.0
	stagger_t = 0.0
	damage_down = 0.0
	fish_t = 0.0
	freeze_hits = 0
	_invuln_t = 1.0
	_sprite.rotation = 0.0
	_sprite.modulate = Color(1, 1, 1, 1)
	_sprite.play("idle")
	hp_changed.emit(hp, max_hp)


func _die() -> void:
	alive = false
	status.clear()
	frozen_t = 0.0
	overheat_t = 0.0
	velocity = Vector2.ZERO
	died.emit()
	_sprite.play("hurt")
	var tw := create_tween()
	tw.tween_property(_sprite, "rotation", deg_to_rad(90.0 if not _sprite.flip_h else -90.0), 0.25)
	tw.parallel().tween_property(_sprite, "modulate", Color(0.6, 0.6, 0.6, 0.8), 0.25)


# ───────────────── 화상 기프트 (사용자 지정) ─────────────────

## 불꽃의 편린: 카드·E.G.O가 화상인 적에게 적중하면 화상 횟수 절반(최대 5)을 소모해 위력×소모 횟수 추가 피해
func flame_shard_hit(en: Enemy) -> void:
	if not en.status.has("burn"):
		return
	var cnt := int(en.status["burn"]["count"])
	var used := mini(Gifts.FLAME_SHARD_MAX, cnt / 2)
	if used <= 0:
		return
	var pot := en.status_potency("burn")
	en.status["burn"]["count"] = cnt - used
	if int(en.status["burn"]["count"]) <= 0:
		en.status.erase("burn")
	en.queue_redraw()
	var dmg := pot * used
	last_flame_shard = {"used": used, "dmg": dmg}
	var fx := get_parent()
	var pos := en.global_position + Vector2(0, -10)
	Gfx.flash(fx, pos, Color("#ff9a3a"), 1.2, 1.2, 0.3)
	Gfx.burst(fx, pos, Color("#ffcf6a"), 12, 80.0, 0.45, 1.6)
	DamageNumber.spawn(fx, en.global_position + Vector2(0, -48), "불꽃의 편린 -%d" % used, Color("#ffb040"))
	var ctx := skill_ctx
	skill_ctx = ""  # 추가 피해가 다시 불꽃의 편린을 부르지 않게
	en.take_hit(dmg, Vector2.ZERO)
	skill_ctx = ctx


## 지옥나비의 꿈: 모든 적에게 화상 위력 3을 무작위로 나누어 부여 (1씩 3번 뽑기)
func butterfly_spread() -> void:
	if _butterfly_busy:
		return
	var pool: Array = []
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Enemy and (e as Enemy).is_alive():
			pool.append(e)
	if pool.is_empty():
		return
	_butterfly_busy = true
	var share := {}
	for i in Gifts.BUTTERFLY_POTENCY:
		var en: Enemy = pool[_rng.randi_range(0, pool.size() - 1)]
		share[en] = int(share.get(en, 0)) + 1
	last_butterfly = []
	var fx := get_parent()
	for en: Enemy in share:
		en.apply_status("burn", int(share[en]))
		last_butterfly.append(int(share[en]))
		ButterflyFx.spawn(fx, global_position + Vector2(0, -16), en.global_position + Vector2(0, -12))
	DamageNumber.spawn(fx, global_position + Vector2(0, -56), "지옥나비의 꿈", Color("#ff6a4a"))
	_butterfly_busy = false


## 재에서 재로: 살아 있는 적이 모두 화상이면 적 전체에 화상 위력 2
func ash_to_ash() -> void:
	last_ash = 0
	var all: Array = []
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Enemy and (e as Enemy).is_alive():
			if not (e as Enemy).status.has("burn"):
				return
			all.append(e)
	if all.is_empty():
		return
	var fx := get_parent()
	for en: Enemy in all:
		en.apply_status("burn", Gifts.ASH_POTENCY)
		Gfx.burst(fx, en.global_position + Vector2(0, -6), Color("#8a7a70"), 10, 40.0, 0.6, 1.4)
		Gfx.burst(fx, en.global_position + Vector2(0, -10), Color("#ff8a3a"), 6, 60.0, 0.4, 1.2)
	last_ash = all.size()
	DamageNumber.spawn(fx, global_position + Vector2(0, -56), "재에서 재로", Color("#c8b0a0"))


## 편광·불빛꽃: 화상을 거는 공격이 이 대상에게 주는 피해 배율
func burn_gift_mult(en: Enemy) -> float:
	var m := 1.0
	if gifts.has("polarized") and en.has_sp() and sp - en.sp >= Gifts.POLAR_GAP:  # 정신력이 없는 적은 발동 안 함 (사용자 확인)
		m *= 1.0 + Gifts.POLAR_UP
	if gifts.has("glow_flower") and en.status.has("burn") and en.max_hp > 0 and float(en.hp) <= float(en.max_hp) * en.status_potency("burn") / 100.0:
		m *= 1.0 + Gifts.GLOW_UP
		if not _plume_done.has(["glow", en]):
			_plume_done.append(["glow", en])
			Gfx.flash(get_parent(), en.global_position + Vector2(0, -10), Color("#ffe08a"), 1.2, 1.2, 0.3)
			DamageNumber.spawn(get_parent(), en.global_position + Vector2(0, -52), "불빛꽃", Color("#ffe08a"))
	return m


## 작열우모: 화상을 거는 공격이 적중하면 (대상마다 공격당 한 번) 화상 위력 3, 화상 20 이상이면 대상 화상 위력 2배
func plume_hit(en: Enemy) -> void:
	if _plume_done.has(en):
		return
	_plume_done.append(en)
	var ctx := skill_ctx
	skill_ctx = ""  # 기프트가 거는 화상은 스킬 효과가 아님 (지옥나비 등이 다시 부르지 않게)
	var fx := get_parent()
	if en.status_potency("burn") >= Gifts.PLUME_DOUBLE_AT:
		en.apply_status("burn", en.status_potency("burn"))
		last_plume = "double"
		Gfx.flash(fx, en.global_position + Vector2(0, -10), Color("#ff4a10"), 1.6, 1.6, 0.4)
		Gfx.burst(fx, en.global_position + Vector2(0, -10), Color("#ff7a2a"), 18, 90.0, 0.5, 2.0)
		DamageNumber.spawn(fx, en.global_position + Vector2(0, -56), "작열우모 화상 ×2", Color("#ff6a2a"))
	else:
		en.apply_status("burn", Gifts.PLUME_POTENCY)
		last_plume = "add"
		Gfx.burst(fx, en.global_position + Vector2(0, -12), Color("#ffb040"), 8, 50.0, 0.4, 1.4)
	skill_ctx = ctx


## 업보 (사용자 지정): 수치당 받는 피해 +1%, 108이 되는 즉시 사망
func add_karma(n: int) -> void:
	if n <= 0 or not alive:
		return
	karma += n
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -44), "업보 %d" % karma, Karma.COLOR)
	if karma >= Karma.DEATH:
		DamageNumber.spawn(get_parent(), global_position + Vector2(0, -56), "업보 108", Karma.COLOR)
		RedBuddhaVfx.spawn(get_parent(), "karma_death", global_position + Vector2(0, -12))
		hp = 0
		hp_changed.emit(hp, max_hp)
		_die()


## 단수어 공격 적중 (사용자 지정): 주는 피해량 v 만큼 감소, dur 초 (다시 맞으면 시간이 새로 시작, 겹치지 않음 — 게임 오리지널)
func add_fish_down(v: float, dur: float) -> void:
	if not alive:
		return
	fish_down = v
	fish_t = dur
	DamageNumber.spawn(get_parent(), global_position + Vector2(14, -52), "피해량 -%d%%" % int(round(v * 100.0)), Color("#ff5a5a"))


# ───── 잿빛 코트 (사용자 지정 기프트): 한 번에 적 2명 이상 맞힌 공격 → 준 피해 합계의 20% 회복 ─────
## 같은 프레임에 들어온 적중을 한 공격으로 묶는다 (프레임 끝에 한 번 정산)
var _coat_hits := {}  ## 적 인스턴스 id → 준 피해
var last_coat_heal := 0  ## 테스트용


func coat_record(en: Node, dealt: int) -> void:
	if not alive or dealt <= 0:
		return
	if _coat_hits.is_empty():
		call_deferred("_coat_flush")
	var k := en.get_instance_id()
	_coat_hits[k] = int(_coat_hits.get(k, 0)) + dealt


func _coat_flush() -> void:
	var n := _coat_hits.size()
	var total := 0
	for v: int in _coat_hits.values():
		total += v
	_coat_hits.clear()
	if n < Gifts.ASH_COAT_MIN or not alive:
		return
	var amt := maxi(1, int(round(total * Gifts.ASH_COAT_HEAL)))
	last_coat_heal = amt
	heal(amt)
	var fx := get_parent()
	Gfx.flash(fx, global_position + Vector2(0, -12), Color(0.8, 0.82, 0.86), 0.9, 1.2, 0.3)
	if Gfx.high:
		Sparks.burst(fx, global_position + Vector2(0, -8), Color(0.78, 0.8, 0.84, 0.8), 14, 20.0, 60.0, 0.6, Vector2.UP, 1.0, 1.6, Vector2(0, -40))
		Sparks.burst(fx, global_position + Vector2(0, -8), Color(0.5, 1.0, 0.6, 0.8), 8, 20.0, 50.0, 0.5, Vector2.UP, 0.8, 1.2, Vector2(0, -30))
	DamageNumber.spawn(fx, global_position + Vector2(0, -34), "잿빛 코트", Color("#c8ccd4"))
