class_name Cards
extends RefCounted
## 도상구축: 카드·덱 빌딩. 카드 1장 = 수감자 1명을 잠깐 불러내 쓰는 기술.
## 수감자·무기는 원작(사용자 제공 자료), 카드 이름·효과·수치·덱 규칙은 모두 게임 오리지널.
##
## kind: arc(앞쪽 부채꼴) / line(앞으로 곧게) / ring(주변 원) / spot(앞쪽 한 점 원) / guard(받는 피해 감소)

const DECK_MIN := 20
const DECK_MAX := 30
const COPY_MAX := 3          ## 한 카드는 덱에 3장까지
const HAND := 3
const LIGHT_MAX := 5.0
const LIGHT_START := 3.0
const LIGHT_REGEN := 0.4     ## 초당 빛
const LIGHT_ON_HIT := 0.25   ## 기본 공격 명중 시 추가 빛
const REFILL_TIME := 0.8     ## 쓴 칸이 다음 카드로 채워지기까지

const DEFS := {
	"ys_stab": {"name": "사인검 연격", "sinner": "yi_sang", "cost": 1, "kind": "arc", "range": 34.0, "arc": 50.0, "mult": 0.7, "hits": 3,
		"desc": "사인검으로 세 번 빠르게 찌른다 (피해 70% x3)"},
	"fa_cleave": {"name": "츠바이헨더 내려베기", "sinner": "faust", "cost": 2, "kind": "arc", "range": 40.0, "arc": 70.0, "mult": 2.4, "hits": 1,
		"desc": "몸만 한 대검을 내려벤다 (피해 240%)"},
	"dq_charge": {"name": "랜스 돌격", "sinner": "don_quixote", "cost": 2, "kind": "line", "range": 76.0, "width": 14.0, "mult": 1.8, "hits": 1, "dash": 40.0,
		"desc": "앞으로 돌진하며 꿰뚫는다 (일직선 피해 180%)"},
	"ry_slash": {"name": "대태도 일섬", "sinner": "ryoshu", "cost": 3, "kind": "arc", "range": 46.0, "arc": 100.0, "mult": 2.8, "hits": 1,
		"desc": "칼집째 크게 베어 넘긴다 (넓은 피해 280%)"},
	"me_smash": {"name": "건틀릿 강타", "sinner": "meursault", "cost": 2, "kind": "arc", "range": 30.0, "arc": 50.0, "mult": 2.0, "hits": 1, "knock": 2.5,
		"desc": "건틀릿으로 내리친다 (피해 200%, 크게 밀쳐냄)"},
	"hl_spin": {"name": "언월도 회전베기", "sinner": "hong_lu", "cost": 2, "kind": "ring", "range": 44.0, "mult": 1.4, "hits": 1,
		"desc": "긴 언월도로 한 바퀴 휩쓴다 (주변 전체 피해 140%)"},
	"hc_swing": {"name": "방망이 풀스윙", "sinner": "heathcliff", "cost": 2, "kind": "arc", "range": 36.0, "arc": 90.0, "mult": 1.8, "hits": 1, "knock": 2.0,
		"desc": "금속 방망이를 크게 휘두른다 (피해 180%, 밀쳐냄)"},
	"is_guard": {"name": "방패 막기", "sinner": "ishmael", "cost": 1, "kind": "guard", "guard": 0.5, "time": 3.0,
		"desc": "방패를 세운다 (3초 동안 받는 피해 -50%)"},
	"ro_chop": {"name": "도끼 내려찍기", "sinner": "rodya", "cost": 2, "kind": "spot", "range": 28.0, "radius": 26.0, "mult": 2.0, "hits": 1,
		"desc": "앞쪽 바닥을 도끼로 내려찍는다 (원형 피해 200%)"},
	"si_sweep": {"name": "할버드 휩쓸기", "sinner": "sinclair", "cost": 2, "kind": "arc", "range": 48.0, "arc": 140.0, "mult": 1.5, "hits": 1,
		"desc": "할버드를 길게 휩쓴다 (아주 넓은 피해 150%)"},
	"ou_flurry": {"name": "팔카타 연속 베기", "sinner": "outis", "cost": 1, "kind": "arc", "range": 32.0, "arc": 70.0, "mult": 0.9, "hits": 2,
		"desc": "팔카타로 두 번 벤다 (피해 90% x2)"},
	"gr_claw": {"name": "벌레 팔 할퀴기", "sinner": "gregor", "cost": 1, "kind": "arc", "range": 34.0, "arc": 100.0, "mult": 0.7, "hits": 2,
		"desc": "벌레 팔로 두 번 할퀸다 (넓은 피해 70% x2)"},
}
## 인격 카드: 수감자의 다른 인격(사용자 제공 이름·효과·획득 조건). 사거리·빛 비용·기본 배율은 게임 오리지널.
## identity = 인격 이름, chapter = 이 큰 스테이지를 클리어하면 얻는다.
const IDENTITY := {
	"id_hl_kkk": {"name": "난도질", "sinner": "hong_lu", "identity": "콩콩이파 두목", "chapter": "2", "cost": 2, "kind": "arc", "range": 36.0, "arc": 90.0, "mult": 0.9, "hits": 2,
		"sp_bonus": 0.1, "lucky_chance": 0.5, "lucky_bonus": 2.0, "inflict": ["bleed", 1],
		"desc": "피해 90% x2, 정신력 10당 +10%, 50% 확률로 +200%, 출혈 1"},
	"id_si_mariachi": {"name": "피냐타 파티", "sinner": "sinclair", "identity": "마리아치 보스", "chapter": "2", "cost": 2, "kind": "spot", "range": 30.0, "radius": 28.0, "mult": 1.6, "hits": 1,
		"crit_from_sp": true, "stagger_heal": 0.5,
		"desc": "피해 160%, 대상 정신력이 0 미만이면 비례해 크리티컬 확률 증가, 피해의 50% 흐트러짐 회복"},
	"id_gr_gcorp": {"name": "내장 파기", "sinner": "gregor", "identity": "G사 일등대리", "chapter": "1", "cost": 2, "kind": "arc", "range": 36.0, "arc": 80.0, "mult": 1.5, "hits": 1,
		"lifesteal": 0.1, "inflict": ["rupture", 1], "rupture_bonus": 0.3,
		"desc": "피해 150%, 피해의 10% 회복, 파열 1, 대상에 파열이 있으면 +30%"},
	"id_ou_gcorp": {"name": "기합", "sinner": "outis", "identity": "G사 부장", "chapter": "1", "cost": 1, "kind": "ring", "range": 46.0, "mult": 0.8, "hits": 1,
		"weaken": 0.1,
		"desc": "주변 피해 80%, 맞은 적이 주는 피해 -10% (최대 -50%)"},
	"id_fa_lobotomy": {"name": "기회 노리기", "sinner": "faust", "identity": "살아남은 로보토미 직원", "chapter": "1", "cost": 2, "kind": "line", "range": 70.0, "width": 14.0, "mult": 1.6, "hits": 1,
		"inflict": ["rupture", 5], "unhurt_bonus": 1.0,
		"desc": "일직선 피해 160%, 파열 5, 이번 전투에서 피해를 받지 않았다면 +100%"},
	# 사용자 지정: 사용 시 정신력 15 감소, 적중 시 화상 3·출혈 3, 기계융합생명체에게 피해량 +100%, 자신의 정신력이 0 미만이면 피해량 +100%.
	# 돌진 일직선 3타(영상 흐름 참고)·배율·빛 비용, 정신력은 사용하자마자 깎고 그 뒤에 0 미만인지 본다, 상태는 대상마다 한 번 — 게임 오리지널.
	"id_si_grip": {"name": "자멸적 정화", "sinner": "sinclair", "identity": "쥐어들 자", "chapter": "3", "cost": 2, "kind": "line", "range": 64.0, "width": 16.0, "mult": 0.8, "hits": 3, "dash": 30.0,
		"sp_cost": 15, "inflicts": [["burn", 3], ["bleed", 3]], "machine_bonus": 1.0, "sp_negative_bonus": 1.0, "zealot": true, "nail": 1,
		"desc": "정신력 -15, 돌진 일직선 피해 80% x3, 화상 3·출혈 3·못 1, 기계융합생명체에게 +100%, 자신의 정신력이 0 미만이면 +100%",
		# 사용자 지정: 쥐는 자 파우스트 '처단'을 장착(덱에 넣음)하면 효과가 바뀐다 — 정신력 5 증가, 자신의 정신력이 0 이상이면 +110%
		"alt_with": "id_fa_grip", "alt": {"sp_cost": -5, "sp_positive_bonus": 1.1}, "alt_remove": ["sp_negative_bonus"],
		"alt_desc": "[처단 장착] 정신력 +5, 돌진 일직선 피해 80% x3, 화상 3·출혈 3·못 1, 기계융합생명체에게 +100%, 자신의 정신력이 0 이상이면 +110%"},
	# 사용자 지정: 적중 시 출혈 4, 대상 출혈 15 이상이면 70% 추가 피해, 장착한 N사 광신도 카드 5장당 피해량 +100%, 장착 시 자멸적 정화 효과 변경.
	# 원거리 찌르기 일직선 2타(영상 흐름 참고)·배율·빛 비용, '70% 추가 피해'를 피해량 +70%로 본 것, 광신도 카드는 덱에 넣은 장 수로 센다 — 게임 오리지널.
	"id_fa_grip": {"name": "처단", "sinner": "faust", "identity": "쥐는 자", "chapter": "3", "cost": 2, "kind": "line", "range": 84.0, "width": 12.0, "mult": 1.0, "hits": 2, "dash": 16.0,
		"inflict": ["bleed", 4], "bleed_bonus": [15, 0.7], "zealot_bonus": [5, 1.0], "zealot": true, "nail": 1,
		"desc": "멀리 찌르는 일직선 피해 100% x2, 출혈 4·못 1, 대상 출혈 15 이상이면 +70%, 덱의 N사 광신도 카드 5장당 +100%. 덱에 있으면 자멸적 정화가 바뀜"},
	# 사용자 지정: 스테이지 3 클리어 시 획득, 적중 시 출혈 3·진동 3·못 부여.
	# 쥐는 자 파우스트·쥐어들 자 싱클레어도 적중 시 못 1 자동 부여 (대상마다 한 번, 게임 오리지널 해석).
	# 돌진 → 망치 내려찍기 → 다시 돌진해 휘두르기 3타(영상 흐름 참고)·배율·빛 비용·못 수치 2·상태는 대상마다 한 번 — 게임 오리지널.
	"id_dq_mittel": {"name": "광적인 심판", "sinner": "don_quixote", "identity": "N사 중간망치", "chapter": "3", "cost": 2, "kind": "line", "range": 60.0, "width": 18.0, "mult": 0.9, "hits": 3, "dash": 28.0,
		"inflicts": [["bleed", 3], ["tremor", 3]], "nail": 2, "zealot": true,
		"desc": "돌진해 망치로 세 번 내리친다 (일직선 피해 90% x3), 출혈 3·진동 3·못 2 (못: 얻고 5초마다 출혈 1과 출혈 횟수 +못 수치, 그 뒤 못 절반)"},
	# 사용자 지정: 스테이지 3 클리어 시 획득, 적중 시 못 3 부여, 4초간 받는 피해량 -5% (단테에게, 다시 맞히면 4초로 갱신 — 게임 오리지널 해석).
	# 돌진 → 거대한 못 앞으로 내지르기 → 다시 돌진해 꿰뚫기 2타(영상 흐름 참고)·사거리·배율·빛 비용·못은 대상마다 한 번 — 게임 오리지널.
	"id_me_gross": {"name": "이단 말살", "sinner": "meursault", "identity": "N사 큰 망치", "chapter": "3", "cost": 2, "kind": "line", "range": 70.0, "width": 16.0, "mult": 1.3, "hits": 2, "dash": 30.0,
		"nail": 3, "self_guard": [0.05, 4.0], "zealot": true,
		"desc": "돌진해 거대한 못을 두 번 내지른다 (일직선 피해 130% x2), 못 3, 적중하면 4초 동안 받는 피해 -5%"},
	# 사용자 지정: 스테이지 3 클리어 시 획득, 적중 시 출혈 2·못 1 부여.
	# 불꽃 잔상 돌진 → 작은 망치로 세 번 내리치기(영상 흐름 참고)·사거리·배율·빛 비용 1·상태는 대상마다 한 번 — 게임 오리지널.
	"id_hc_klein": {"name": "미약한 단죄", "sinner": "heathcliff", "identity": "N사 작은 망치", "chapter": "3", "cost": 1, "kind": "arc", "range": 38.0, "arc": 80.0, "mult": 0.7, "hits": 3,
		"inflicts": [["bleed", 2]], "nail": 1, "zealot": true,
		"desc": "작은 망치로 세 번 내리친다 (넓은 피해 70% x3), 출혈 2·못 1"},
	# 사용자 지정: 스테이지 3 클리어 시 획득, 장착한 N사 광신도 소속 카드 1장당 피해량 +5%, 적중 시 출혈 3·못 2.
	# 붉은 잔상 돌진 → 내려치기 → 비스듬한 일격 → 바닥 찍기 → 마무리 내려찍기(영상 흐름 참고) 3타·사거리·배율·빛 비용·상태는 대상마다 한 번 — 게임 오리지널.
	"id_ro_mittel": {"name": "철의 단죄", "sinner": "rodya", "identity": "N사 중간 망치", "chapter": "3", "cost": 2, "kind": "line", "range": 58.0, "width": 18.0, "mult": 0.9, "hits": 3, "dash": 30.0,
		"inflicts": [["bleed", 3]], "nail": 2, "zealot": true, "zealot_bonus": [1, 0.05],
		"desc": "돌진해 망치로 세 번 내리친다 (일직선 피해 90% x3), 덱의 N사 광신도 카드 1장당 +5%, 출혈 3·못 2"},
	# ── 스테이지 4 클리어 보상 (사용자 지정). 아직 넣지 마 (사용자 지정): chapter "4_hold" 는 어느 클리어에도 주지 않는다. 연결할 때 "4" 로. ──
	# 사용자 지정: 사용 시 자신(단테) 침잠 6, 자신의 침잠 횟수 3 증가, 적중 시 대상이 3초간 주는 피해량 -10%.
	# 우산 창 돌진 찌르기 → 우산 방패 → 청록 물보라 돌진 → 위로 찔러 올리기(영상 흐름 참고) 3타·사거리·배율·빛 비용,
	# 피해량 감소는 겹치지 않고 다시 맞히면 3초로 갱신 — 게임 오리지널.
	"id_hc_sunshower": {"name": "퍼져라!", "sinner": "heathcliff", "identity": "로보토미 E.G.O::여우비", "chapter": "4_hold", "cost": 2, "kind": "line", "range": 72.0, "width": 16.0, "mult": 0.8, "hits": 3, "dash": 34.0,
		"self_status": ["sinking", 6, 3], "timed_weaken": [0.1, 3.0],
		"desc": "우산 창으로 돌진해 세 번 찌른다 (일직선 피해 80% x3), 사용 시 자신 침잠 6·침잠 횟수 +3, 맞은 적은 3초간 주는 피해 -10%"},
	# ── 도서관 스테이지 1 (기술과학의 층) 클리어 보상 (사용자 지정, 도서관은 스테이지와 따로) ──
	# 사용자 지정: 대상의 잃은 체력 5%당 피해량 +10%, 적중 시 출혈, 적 처치 시 체력 15 회복.
	# 돌진 일직선 2타(영상 흐름 참고)·배율·빛 비용·출혈 위력 3(횟수 +1) — 게임 오리지널.
	"id_ry_chef": {"name": "무엇이든 요리할 수 있지", "sinner": "ryoshu", "identity": "료.고.파. 주방장", "chapter": "library1", "cost": 2, "kind": "line", "range": 72.0, "width": 14.0, "mult": 0.9, "hits": 2, "dash": 34.0,
		"inflict": ["bleed", 3, 1], "lost_hp_bonus": [0.05, 0.1], "kill_heal": 15,
		"desc": "돌진 일직선 피해 90% x2, 대상의 잃은 체력 5%당 +10%, 출혈 3, 적을 처치하면 체력 15 회복"},
	# 사용자 지정: 대상의 출혈 횟수가 3 이상이면 피해량 +50%, 출혈 부여.
	# 클리버 3연타(영상 흐름 참고)·배율·빛 비용·출혈 위력 2(타마다 횟수 +1) — 게임 오리지널.
	"id_gr_souschef": {"name": "재료 해체", "sinner": "gregor", "identity": "료.고.파. 조수", "chapter": "library1", "cost": 2, "kind": "arc", "range": 38.0, "arc": 90.0, "mult": 0.8, "hits": 3,
		"inflict": ["bleed", 2, 1], "bleed_count_bonus": [3, 0.5],
		"desc": "클리버로 세 번 내리친다 (피해 80% x3), 출혈 2 (타마다 횟수 +1), 대상의 출혈 횟수가 3 이상이면 +50%"},
	# ── 거울 상점 판매 (사용자 지정: 스테이지 4 클리어 후 거울 상점에서 구매). 아직 넣지 마 — 거울 상점 자체가 미연결.
	# chapter "mirror_4" 는 어느 클리어 보상에도 없고, shop_after "4" 를 깬 뒤에만 거울 상점에 나온다.
	# 사용자 지정: 사용 시 자신의 충전 횟수 6 증가, 적중 시 진동 6 부여, 진동 폭발, 대상이 흐트러짐 상태라면 피해량의 25%만큼 추가 피해.
	# 돌진 일직선 3타(영상 흐름: 돌진 찌르기 → 스패너로 물어 갈기 → 마무리 돌진)·사거리·배율·빛 비용 — 게임 오리지널.
	"id_ro_rose": {"name": "한탕 해볼까", "sinner": "rodya", "identity": "장미스패너 공방 대표", "chapter": "mirror_4", "shop_after": "4", "cost": 2, "kind": "line", "range": 74.0, "width": 16.0, "mult": 0.8, "hits": 3, "dash": 36.0,
		"self_charge": 6, "inflicts": [["tremor", 6]], "tremor_burst": 1, "stagger_extra": 0.25,
		"desc": "스패너를 들고 돌진해 세 번 물어뜯는다 (일직선 피해 80% x3), 사용 시 충전 +6, 진동 6·진동 폭발, 흐트러진 대상에게 피해의 25% 추가 피해"},
	"id_me_rose": {"name": "마무리 가속", "sinner": "meursault", "identity": "장미스패너 공방 해결사", "chapter": "mirror_4", "shop_after": "4", "cost": 2, "kind": "line", "range": 76.0, "width": 18.0, "mult": 0.9, "hits": 2, "dash": 40.0,
		"tremor_burst": 1, "burst_count_loss": 3, "charge_burst": [0.05, 0.5],
		"desc": "망치를 끌며 달려가 두 번 내려친다 (일직선 피해 90% x2), 적중 시 진동 폭발(진동 횟수 -3). 충전을 전부 소모해 소모한 충전 1당 진동 폭발의 흐트러짐 피해 +5% (최대 +50%)"},
	"id_dq_south": {"name": "과호흡", "sinner": "don_quixote", "identity": "남부 시 협회 5과 부장", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 84.0, "width": 14.0, "mult": 0.7, "hits": 3, "dash": 56.0,
		"self_poise": 8, "poise_bonus": [10, 1.0],
		"desc": "숨을 몰아쉬고 대상을 꿰뚫고 지나간다 (일직선 피해 70% x3), 사용 시 호흡 8. 자신의 호흡 10당 피해 +100%"},
	"id_dq_w": {"name": "공간 절단", "sinner": "don_quixote", "identity": "W사 3등급 정리요원", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 104.0, "width": 18.0, "mult": 0.55, "hits": 4, "dash": 64.0,
		"charge_cost": [10, 0.4], "inflicts": [["rupture", 3]],
		"desc": "공간을 가르며 대상을 꿰뚫는다 (일직선 피해 55% x4). 충전 횟수 10을 소모하면 피해 +40%, 적중 시 파열 3. 패시브 과충전: 충전이 모자라면 최대 체력의 (필요 충전 x 2)%를 대신 소모"},
	"id_is_lccb": {"name": "제압", "sinner": "ishmael", "identity": "LCCB 대리", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 88.0, "width": 18.0, "mult": 0.6, "hits": 3, "dash": 40.0,
		"inflicts": [["rupture", 3], ["tremor", 3]], "target_tremor_bonus": [5, 0.01],
		"desc": "방패를 앞세워 돌진하고 권총을 쏜다 (일직선 피해 60% x3), 적중 시 파열 3·진동 3. 대상의 진동 5당 피해 +1%"},
	"id_ro_lccb": {"name": "제압", "sinner": "rodya", "identity": "LCCB 대리", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 76.0, "width": 18.0, "mult": 0.75, "hits": 2, "dash": 36.0,
		"timed_weaken": [0.1, 3.0],
		"desc": "달려들어 전기 진압봉으로 내려치고 찌른다 (일직선 피해 75% x2), 맞은 적은 3초간 주는 피해 -10%"},
	"id_is_slosh": {"name": "부식성 점액 타격", "sinner": "ishmael", "identity": "로보토미 E.G.O::출렁임", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 72.0, "width": 22.0, "mult": 0.85, "hits": 2, "dash": 34.0,
		"inflicts": [["rupture", 5]], "tremor_burst": 1, "self_slow": [0.2, 3.0],
		"desc": "점액 몽둥이로 크게 내려친다 (일직선 피해 85% x2), 적중 시 파열 5·진동 폭발. 사용 시 3초간 자신의 이동 속도 -20%"},
	"id_is_reindeer": {"name": "정신 채찍", "sinner": "ishmael", "identity": "R사 제4무리 순록팀", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 96.0, "width": 20.0, "mult": 1.0, "hits": 3,
		"mind_whip": [8, 10], "inflicts": [["sinking", 4]], "stagger_ratio": 1.0,
		"desc": "지팡이 끝 빛 구슬로 정신을 후려친다 (일직선 피해 100% x3), 사용 시 충전 8 소모. 충전이 10 미만이면 자신을 공격한다. 적중 시 침잠 4, 피해의 100%만큼 흐트러짐 피해"},
	"id_is_south": {"name": "숨고르기", "sinner": "ishmael", "identity": "남부 시 협회 5과", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 96.0, "width": 16.0, "mult": 0.9, "hits": 2, "dash": 72.0,
		"poise_req": 40, "low_hp_breath": [0.25, 20, 1.0, 1.0],
		"desc": "숨을 고르고 칼을 뽑아 두 번 베며 지나간다 (일직선 피해 90% x2). 자신의 호흡이 40 이상이어야 쓸 수 있다. 체력이 25% 미만이면 호흡 20당 피해 +100%, 준 피해의 100%만큼 체력 회복"},
	"id_is_rio": {"name": "이문정주", "sinner": "ishmael", "identity": "남부 리우 협회 4과", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 70.0, "width": 20.0, "mult": 0.6, "hits": 4, "dash": 40.0,
		"inflicts": [["burn", 3]], "burn_bonus": [6, 6, 0.5], "kill_buff": [0.1, 10.0],
		"desc": "불붙은 주먹과 팔꿈치로 몰아친다 (일직선 피해 60% x4), 적중 시 화상 3. 대상의 화상·화상 횟수가 6 이상이면 피해 +50%. 이 공격으로 대상이 죽거나 흐트러지면 10초간 자신의 피해 +10%"},
	"id_ys_seven": {"name": "뮬리네", "sinner": "yi_sang", "identity": "남부 세븐 협회 6과", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 80.0, "width": 18.0, "mult": 0.5, "hits": 4, "dash": 44.0,
		"inflicts": [["rupture", 1]], "timed_vuln": [0.1, 5.0],
		"desc": "검을 휘돌리며 연달아 벤다 (일직선 피해 50% x4), 적중 시 파열 1. 맞은 적은 5초간 받는 피해 +10%"},
	"id_ys_w": {"name": "차원의 틈", "sinner": "yi_sang", "identity": "W사 3등급 정리 요원", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 110.0, "width": 18.0, "mult": 0.55, "hits": 3, "dash": 70.0,
		"charge_tiers": [[15, 0.5], [10, 0.25]], "inflicts": [["rupture", 2]], "rift": 2, "hit_charge": 3, "kill_field": 5,
		"desc": "차원을 가르며 꿰뚫고 벤다 (일직선 피해 55% x3). 사용 시 충전 15를 소모해 피해 +50%, 충전이 15 미만이면 충전 10을 소모해 피해 +25%. 적중 시 차원 균열 2·파열 2, 충전 3. 처치하면 충전 역장 5"},
	"id_fa_w": {"name": "과충전", "sinner": "faust", "identity": "W사 2등급 정리 요원", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 104.0, "width": 20.0, "mult": 0.7, "hits": 3, "dash": 64.0,
		"overcharge_all": [0.02, 2.0, 5.0],
		"desc": "모든 충전을 쏟아 꿰뚫고 벤다 (일직선 피해 70% x3). 사용 시 충전·충전 횟수를 모두 소모해 (소모한 충전 횟수 x 2)% 피해 증가, (소모한 충전 x 2)만큼 흐트러짐 피해. 사용 후 5초간 행동 불가"},
	"id_fa_seven": {"name": "프로파일링", "sinner": "faust", "identity": "남부 세븐 협회 4과", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 100.0, "width": 18.0, "mult": 0.6, "hits": 3, "dash": 64.0,
		"rupture_per": [3, 0.1], "inflicts": [["rupture", 3]], "tea_poise": true,
		"desc": "대상을 분석해 꿰뚫고 벤다 (일직선 피해 60% x3). 대상의 파열 3당 피해 +10%, 적중 시 파열 3. 패시브 차가 식기 전에...: 이 카드로 건 파열만큼 호흡 위력, 파열을 걸 때마다 호흡 횟수 +1"},
	"id_fa_zwei": {"name": "치안 수호", "sinner": "faust", "identity": "남부 츠바이 협회 4과", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 96.0, "width": 20.0, "mult": 0.7, "hits": 3, "dash": 60.0,
		"law_buff": [0.1, 0.3, 10.0],
		"desc": "몸을 다잡고 달려들어 크게 벤다 (일직선 피해 70% x3). 사용 시 10초간 받는 피해 -10%, 이동·공격 속도 +30% (기본 공격 간격·빛 충전)"},
	"id_hl_kcorp": {"name": "대상 적출", "sinner": "hong_lu", "identity": "K사 3등급 적출직", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 100.0, "width": 22.0, "mult": 0.65, "hits": 3, "dash": 62.0,
		"k_amp_gain": 2, "inflicts": [["rupture", 3]], "excision_passive": true,
		"desc": "언월도를 휘두르며 달려들어 대상을 적출한다 (일직선 피해 65% x3). 사용 시 K사 앰플 2 얻음, 적중 시 파열 3. K사 앰플: 4 미만이면 30초마다 (수치×2) 체력 회복, 4 이상이면 사망. 패시브 3등급 적출직: 자신에게 부여되는 붕괴 앰플을 K사 앰플로 변환 (덱에 있으면)"},
	"id_hl_kurokumo": {"name": "구름 파열", "sinner": "hong_lu", "identity": "흑운회 와카슈", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 96.0, "width": 20.0, "mult": 0.6, "hits": 3, "dash": 60.0,
		"inflicts": [["bleed", 3], ["paralysis", 5]],
		"desc": "먹구름처럼 휘감아 베고 걷어찬다 (일직선 피해 60% x3). 적중 시 출혈 3, 마비 5. 마비: 수치당 이동·공격 속도·피해량 -5% (최대 10), 공격·이동마다 -1"},
	"id_hl_liu": {"name": "홍염권", "sinner": "hong_lu", "identity": "남부 리우 협회 5과", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 88.0, "width": 20.0, "mult": 0.65, "hits": 3, "dash": 56.0,
		"inflicts": [["burn", 4, 4]], "blaze_fist": [6, 0.3], "hit_sp": 6,
		"desc": "불붙은 주먹으로 몰아친다 (일직선 피해 65% x3). 적중 시 화상 4 (위력·횟수), 화상을 건 뒤 대상의 화상 횟수가 6 이상이면 준 피해의 30%만큼 흐트러짐 피해. 적중하면 정신력 +6"},
	"id_hl_w": {"name": "충전 역장 전개", "sinner": "hong_lu", "identity": "W사 2등급 정리 요원", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 104.0, "width": 20.0, "mult": 0.65, "hits": 3, "dash": 64.0,
		"field_deploy": 10, "inflicts": [["rupture", 5]],
		"desc": "창을 내지르며 꿰뚫고 벤다 (일직선 피해 65% x3). 사용 시 충전 횟수가 10 이상이면 전부 소모해 (소모한 횟수/2)만큼 충전 역장, 적중 시 파열 5"},
	"id_hl_dieci": {"name": "순환하는 지식", "sinner": "hong_lu", "identity": "남부 디에치 협회 4과", "chapter": "mirror_4", "cost": 2, "kind": "line", "range": 92.0, "width": 22.0, "mult": 0.6, "hits": 3, "dash": 58.0,
		"knowledge_bonus": [3, 0.1], "sinking_per": [0.03, 0.3], "inflict_counts": [["sinking", 6]], "break_sp": 10,
		"desc": "열쇠 지팡이로 크게 휘둘러 벤다 (일직선 피해 60% x3). 사용 시 탐구한 지식(정신력 10당 1)이 3 이상이면 지식 1당 피해 +10%, 대상의 침잠 1당 피해 +3% (최대 30%), 적중 시 침잠 횟수 +6, 대상이 흐트러지거나 죽으면 정신력 +10"},
	"id_ys_camellia": {"name": "피를 머금은 향기", "sinner": "yi_sang", "identity": "개화 E.G.O::동백", "chapter": "mirror_4", "shop_after": "4", "cost": 2, "kind": "arc", "range": 62.0, "arc": 140.0, "mult": 0.75, "hits": 2,
		"self_count": ["tremor", 6], "inflicts": [["sinking", 3]], "deluge": [6, -45], "count_bonus": ["tremor", 10, 0.4],
		"desc": "검은 가지를 휘둘러 꽃을 피운다 (앞쪽 부채꼴 피해 75% x2), 사용 시 자신의 진동 횟수 +6, 침잠 3. 대상의 침잠 6 이상·정신력 -45 이하면 침잠쇄도. 자신의 진동 횟수 10 이상이면 피해 +40%. 패시브 알싸한 꽃향기: 진동 스킬 4번 이상 쓰면 2명 이상 공격 시 피해 +30%"},
}
const IDENTITY_ORDER := ["id_gr_gcorp", "id_ou_gcorp", "id_fa_lobotomy", "id_hl_kkk", "id_si_mariachi", "id_si_grip", "id_fa_grip", "id_dq_mittel", "id_me_gross", "id_hc_klein", "id_ro_mittel", "id_hc_sunshower", "id_ry_chef", "id_gr_souschef", "id_ro_rose", "id_ys_camellia", "id_me_rose", "id_dq_south", "id_dq_w", "id_is_lccb", "id_ro_lccb", "id_is_slosh", "id_is_reindeer", "id_is_south", "id_is_rio", "id_ys_seven", "id_ys_w", "id_fa_w", "id_fa_seven", "id_fa_zwei", "id_hl_kcorp", "id_hl_kurokumo", "id_hl_liu", "id_hl_w", "id_hl_dieci"]
## 인격 카드 손패 칸 색 (참고 이미지의 옷 색)
const IDENTITY_COLORS := {"id_hl_kkk": "#3f86bd", "id_si_mariachi": "#b8902a", "id_gr_gcorp": "#4a5262", "id_ou_gcorp": "#5c4d6b", "id_fa_lobotomy": "#a02848", "id_si_grip": "#9a3a28", "id_fa_grip": "#4a3a5a", "id_dq_mittel": "#7a2a24", "id_me_gross": "#8a1c20", "id_hc_klein": "#6a6058", "id_ro_mittel": "#7a4a3a", "id_hc_sunshower": "#6a5236",
	"id_ry_chef": "#b83a3a", "id_gr_souschef": "#6a5040", "id_ro_rose": "#a02850", "id_ys_camellia": "#d8a818", "id_me_rose": "#5a2034", "id_dq_south": "#2a2228", "id_dq_w": "#2a6ab8", "id_is_lccb": "#232a34", "id_ro_lccb": "#2a3440", "id_is_slosh": "#2a9a6a", "id_is_reindeer": "#c8641a", "id_is_south": "#2a1e20", "id_is_rio": "#7a1c22", "id_ys_seven": "#1e4a3c", "id_ys_w": "#1a2a4a", "id_fa_w": "#1e2c48", "id_fa_seven": "#1e4a40", "id_fa_zwei": "#22304a", "id_hl_kcorp": "#1e3a2a", "id_hl_kurokumo": "#1a1a22", "id_hl_liu": "#7a1c22", "id_hl_w": "#1a2a48", "id_hl_dieci": "#c8a030"}
const CRIT_MULT := 1.5          ## 크리티컬 피해 배율 (게임 오리지널)

const ORDER := ["ys_stab", "fa_cleave", "dq_charge", "ry_slash", "me_smash", "hl_spin", "hc_swing", "is_guard", "ro_chop", "si_sweep", "ou_flurry", "gr_claw"]
const SINNER_NAMES := {"yi_sang": "이상", "faust": "파우스트", "don_quixote": "돈키호테", "ryoshu": "료슈", "meursault": "뫼르소", "hong_lu": "홍루",
	"heathcliff": "히스클리프", "ishmael": "이스마엘", "rodya": "로쟈", "sinclair": "싱클레어", "outis": "오티스", "gregor": "그레고르"}

## 손패 칸에 쓰는 짧은 이름과 색 (게임 UI용)
const SHORT := {"yi_sang": "이상", "faust": "파우", "don_quixote": "돈키", "ryoshu": "료슈", "meursault": "뫼르", "hong_lu": "홍루",
	"heathcliff": "히스", "ishmael": "이스", "rodya": "로쟈", "sinclair": "싱클", "outis": "오티", "gregor": "그레"}
const COLORS := {"yi_sang": "#4a5a78", "faust": "#7a6a8a", "don_quixote": "#8a7a3a", "ryoshu": "#8a2a2a", "meursault": "#4a6a5a", "hong_lu": "#3a6a6a",
	"heathcliff": "#3a3a5a", "ishmael": "#8a6a2a", "rodya": "#8a4a3a", "sinclair": "#5a7a3a", "outis": "#3a4a3a", "gregor": "#6a4a2a"}


static func short_of(id: String) -> String:
	return str(SHORT.get(str(get_def(id).get("sinner", "")), "?"))


static func color_of(id: String) -> Color:
	if IDENTITY_COLORS.has(id):
		return Color(str(IDENTITY_COLORS[id]))
	return Color(str(COLORS.get(str(get_def(id).get("sinner", "")), "#555566")))


static func get_def(id: String) -> Dictionary:
	if IDENTITY.has(id):
		return IDENTITY[id]
	return DEFS.get(id, {})


## 덱 구성에 따라 바뀐 카드 정의 (예: 처단을 장착하면 자멸적 정화가 바뀐다).
static func effective_def(id: String, deck: Dictionary) -> Dictionary:
	var d := get_def(id)
	if not d.has("alt_with") or int(deck.get(str(d["alt_with"]), 0)) <= 0:
		return d
	var e := d.duplicate()
	for k: String in d["alt"]:
		e[k] = d["alt"][k]
	for k: String in d.get("alt_remove", []):
		e.erase(k)
	e["desc"] = d["alt_desc"]
	return e


## 덱에 넣은 N사 광신도 소속 카드 장 수 (사용자 지정 소속: 못을 부여하는 카드 — 쥐는 자 파우스트, 쥐어들 자 싱클레어, N사 망치 인격들)
static func zealot_count(deck: Dictionary) -> int:
	var n := 0
	for id: String in deck:
		if get_def(id).get("zealot", false):
			n += int(deck[id])
	return n


## 진동을 거는 카드인지 (여우비 E.G.O: 진동을 부여하는 카드의 피해량 증가)
static func inflicts_tremor(d: Dictionary) -> bool:
	if d.has("inflict") and str((d["inflict"] as Array)[0]) == "tremor":
		return true
	for inf: Array in d.get("inflicts", []):
		if str(inf[0]) == "tremor":
			return true
	return false


## 화상을 거는 카드인지 (4번째 성냥불(로쟈): 화상을 부여하는 카드)
## 출혈 위력·출혈 횟수·특수 출혈(못)을 거는 카드인가 (불결함·갇힌 구더기 판정용)
static func inflicts_bleed(d: Dictionary) -> bool:
	if d.has("inflict") and str((d["inflict"] as Array)[0]) == "bleed":
		return true
	for inf: Array in d.get("inflicts", []):
		if str(inf[0]) == "bleed":
			return true
	return d.has("nail") or d.has("bleed_count")


## 파열 위력·횟수를 거는 카드인가 (생강꽃, 안경 그리고 전해진 편지 판정용)
static func inflicts_rupture(d: Dictionary) -> bool:
	if d.has("inflict") and str((d["inflict"] as Array)[0]) == "rupture":
		return true
	for inf: Array in d.get("inflicts", []):
		if str(inf[0]) == "rupture":
			return true
	return false


static func inflicts_burn(d: Dictionary) -> bool:
	if d.has("inflict") and str((d["inflict"] as Array)[0]) == "burn":
		return true
	for inf: Array in d.get("inflicts", []):
		if str(inf[0]) == "burn":
			return true
	return false


## 덱에 넣은 화상 카드 장 수 (같은 카드 여러 장은 장마다 센다)
static func burn_card_count(deck: Dictionary) -> int:
	var c := 0
	for id: String in deck:
		if inflicts_burn(effective_def(id, deck)):
			c += int(deck[id])
	return c


static func is_identity(id: String) -> bool:
	return IDENTITY.has(id)


static func name_of(id: String) -> String:
	return str(get_def(id).get("name", id))


## "G사 일등대리 그레고르" 처럼 인격 이름까지 붙인 수감자 이름.
static func sinner_of(id: String) -> String:
	var n := str(SINNER_NAMES.get(str(get_def(id).get("sinner", "")), ""))
	return (str(IDENTITY[id]["identity"]) + " " + n) if IDENTITY.has(id) else n


## 이 큰 스테이지(예: "1")를 클리어하면 얻는 인격 카드들.
static func identities_for_chapter(ch: String) -> Array:
	return IDENTITY_ORDER.filter(func(id: String) -> bool: return str(IDENTITY[id]["chapter"]) == ch)


## 처음 갖는 카드 (모든 카드 3장)와 시작 덱 (모든 카드 2장 = 24장).
static func starter_owned() -> Dictionary:
	var d := {}
	for id: String in ORDER:
		d[id] = 3
	return d


static func starter_deck() -> Dictionary:
	var d := {}
	for id: String in ORDER:
		d[id] = 2
	return d


static func deck_size(deck: Dictionary) -> int:
	var n := 0
	for id: String in deck:
		n += int(deck[id])
	return n


## 덱 규칙 검사. 문제가 없으면 "".
static func validate(deck: Dictionary, owned: Dictionary) -> String:
	var n := deck_size(deck)
	if n < DECK_MIN:
		return "덱은 %d장 이상이어야 합니다. (지금 %d장)" % [DECK_MIN, n]
	if n > DECK_MAX:
		return "덱은 %d장까지입니다. (지금 %d장)" % [DECK_MAX, n]
	for id: String in deck:
		if int(deck[id]) > mini(COPY_MAX, int(owned.get(id, 0))):
			return "%s 은(는) %d장까지 넣을 수 있습니다." % [name_of(id), mini(COPY_MAX, int(owned.get(id, 0)))]
	return ""


## 덱에 한 장 더 넣을 수 있나.
static func can_add(deck: Dictionary, owned: Dictionary, id: String) -> bool:
	return deck_size(deck) < DECK_MAX and int(deck.get(id, 0)) < mini(COPY_MAX, int(owned.get(id, 0)))


## 보상용: 무작위 카드 n종.
static func pick(n: int, rng: RandomNumberGenerator) -> Array:
	var pool: Array = ORDER.duplicate()
	var out: Array = []
	while out.size() < n and not pool.is_empty():
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return out
