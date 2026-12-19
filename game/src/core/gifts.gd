class_name Gifts
extends RefCounted
## 거울 던전 E.G.O 기프트: 던전 안에서만 유지되는 효과 (설계서 4.3). 나가면 사라진다.
## 기프트 이름·효과·수치는 모두 게임 오리지널이다 (원작 기프트를 옮긴 것이 아님).

const DEFS := {
	"sharp_spring": {"name": "날 선 태엽", "desc": "공격 피해 +15%", "atk_mult": 0.15},
	"thick_coat": {"name": "두꺼운 외투", "desc": "받는 피해 -15%", "taken_mult": -0.15},
	"bloodthirst": {"name": "피의 맛", "desc": "적을 처치할 때마다 체력 +4", "heal_on_kill": 4},
	"quick_steps": {"name": "가벼운 걸음", "desc": "이동 속도 +12%", "speed_mult": 0.12},
	"quick_hands": {"name": "재빠른 손", "desc": "공격 대기 시간 -15%", "attack_cd_mult": -0.15},
	"rewound": {"name": "되감긴 초침", "desc": "회피 대기 시간 -30%", "dodge_cd_mult": -0.30},
	"spare_change": {"name": "잔돈 주머니", "desc": "방을 정리할 때마다 안 +15", "ahn_on_clear": 15},
	# 사용자 지정 기프트(이름·효과·문신 모양 아이콘): 원작 확인 안 됨 → 게임 오리지널로 취급
	"wishing_power": {"name": "소망력", "desc": "공격 적중 시 피해량 +3%", "atk_mult": 0.03},
	# 사용자 지정 화상 기프트 5종 (이름·효과 사용자 제공, 실시간 처리 방식은 사용자 확인)
	"eternal_bonfire": {"name": "만년 화롯불", "desc": "화상 횟수 3 이상인 적은 화상이 1회 더 발동 (횟수 -1)"},
	"flame_shard": {"name": "불꽃의 편린", "desc": "카드·E.G.O 적중 시 화상 횟수 절반(최대 5) 소모, 위력×소모 횟수 추가 피해"},
	"ash_to_ash": {"name": "재에서 재로", "desc": "3초마다, 모든 적이 화상이면 적 전체에 화상 위력 2"},
	"hell_butterfly": {"name": "지옥나비의 꿈", "desc": "화상·특수 화상인 적에게 카드·E.G.O로 화상·특수 화상을 걸면 모든 적에게 화상 위력 3 무작위 분배"},
	"scorch_plume": {"name": "작열우모", "desc": "화상을 거는 공격 적중 시 화상 위력 3 (화상 20 이상인 적은 화상 2배)"},
	"polarized": {"name": "편광", "desc": "대상보다 정신력이 30 이상 높으면 화상을 거는 공격 피해 +7.5%"},
	"glow_flower": {"name": "불빛꽃", "desc": "대상 체력이 (대상 화상 위력)% 이하면 화상을 거는 공격 피해 +50%"},
	"karma_shard": {"name": "업화 조각", "desc": "화상을 거는 E.G.O: 최종 피해 +(화상 위력+횟수+소모 정신력)%, 피해량 +50%"},
	# 사용자 지정 기프트: 광역 공격 적중 시 피해량의 20% 만큼 체력 회복 (사용자 확인: 한 번에 적 2명 이상 맞힌 공격, 맞힌 적 전부 피해 합계)
	"ash_coat": {"name": "잿빛 코트", "desc": "한 번에 적 2명 이상 맞힌 공격: 준 피해 합계의 20% 만큼 체력 회복"},
}

const ASH_COAT_HEAL := 0.2  ## 잿빛 코트: 회복 비율 (사용자 지정 20%)
const ASH_COAT_MIN := 2     ## 잿빛 코트: '광역' = 한 번에 맞힌 적 수 (사용자 확인)

const FLAME_SHARD_MAX := 5  ## 불꽃의 편린: 한 번에 소모하는 화상 횟수 최대
const ASH_TICK := 3.0  ## 재에서 재로: 확인 주기 (사용자 지정 3초)
const ASH_POTENCY := 2
const BUTTERFLY_POTENCY := 3
const KARMA_UP := 0.5
const PLUME_POTENCY := 3
const PLUME_DOUBLE_AT := 20  ## 작열우모: 이 이상이면 대상 화상 위력 2배
const POLAR_GAP := 30
const POLAR_UP := 0.075
const GLOW_UP := 0.5  ## 업화 조각: 피해량 +50%


static func name_of(id: String) -> String:
	return str(DEFS.get(id, {}).get("name", id))


static func desc_of(id: String) -> String:
	return str(DEFS.get(id, {}).get("desc", ""))


## 가진 기프트들의 한 효과 합.
static func total(owned: Array, key: String) -> float:
	var t := 0.0
	for id: String in owned:
		t += float(DEFS.get(id, {}).get(key, 0.0))
	return t


## 아직 없는 기프트 중 n개를 무작위로.
static func pick(owned: Array, n: int, rng: RandomNumberGenerator) -> Array:
	var pool: Array = []
	for id: String in DEFS:
		if not owned.has(id):
			pool.append(id)
	var out: Array = []
	while out.size() < n and not pool.is_empty():
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return out
