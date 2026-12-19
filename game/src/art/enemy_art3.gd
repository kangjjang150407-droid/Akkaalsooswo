class_name EnemyArt3
extends RefCounted
## 스테이지 3 적 픽셀 아트 (코드로 그림, 원작 이미지 추출 아님). 사용자 제공 일러스트를 참고만 했다.
## 아직 어느 스테이지에도 넣지 않은 미리보기 단계.
##  k_extract1: K사 1등급 적출직 — 검은 남색 방호복, 형광 연두 줄, 투명 안면 가리개를 올린 헬멧, KEEP OUT 진압봉
##  k_extract2: K사 2등급 적출직 — 같은 방호복 + 파란 눈 가리개 헬멧, 큰 투명 방패, 진압봉
##  n_small_hammer: N사 작은망치 — 흰 판금 갑옷, 틈이 난 통 투구, 붉은 밀랍 봉인과 끈, 가슴의 엇갈린 망치 표식,
##                  글씨가 빼곡한 천, 등에 꽂은 큰 못, 한 손엔 검붉은 망치, 다른 손엔 못
##  guido:          N사 큰 망치 귀도 — 금속 가면 머리, 무늬를 새긴 은빛 판금, 땅까지 끌리는 넓은 붉은 망토, 붉은 봉인,
##                  손잡이를 붉은 천으로 감은 길고 검은 못(칼처럼 든다)
##  kromer:         N사 쥐는 자 크로머 — 은발에 노란 앞머리, 크림색 제복·별 장식·노란 띠, 봉인 붙은 은빛 다리 판금,
##                  땅에 끌리는 회색 망토, 허리춤의 검은 못
##  kromer2:        온전한 인간을 꿈꾸는 크로머 — 곤두선 머리, 활짝 벌린 거대한 살빛 팔, 붉은 손들이 뻗어 나오고
##                  가시 박힌 검은 판이 둘러싼 몸, 뒤로 길게 이어진 여러 다리의 몸통 (그림은 덩어리 형태로 단순화)
##  four_beast:     네 발 짐승 — 낮게 웅크린 네 발 몸, 검붉은 갈기·털, 등의 회색 판금과 봉인, 뼈 가시,
##                  가면 같은 얼굴과 송곳니, 길쭉한 발톱, 털이 무성한 긴 꼬리
##  heretic_inquisitor: 나아가려 하는 이단 심문관 — 판금·사슬 갑옷과 봉인, 살갗이 벗겨진 붉은 머리와 흰 눈,
##                  한쪽 팔이 뿔과 초록 눈, 이빨 둘레의 입을 단 거대한 살덩이 촉수, 허리 뒤의 짧은 검
##  writhing_beast: 꿈틀거리는 짐승 — 녹슨 초록빛 네모 투구와 판금, 붉은 망토와 봉인, 어깨의 작은 뱀 둘,
##                  망토 밑에서 뻗어 나온 거대한 초록 뱀(벌린 턱과 송곳니, 붉은 혀)
##  pierre / jack: 도서관 스테이지 1 (기술과학의 층) 적 (요리사 둘) — 아래 그림 함수 설명 참고
##  n_mid_hammer:   N사 중간망치 — 같은 판금 + 붉은 망토, 세로 창살 투구, 봉인이 붙은 긴 자루의 큰 망치, 큰 못

const W := 48
const H := 50

const NAVY := Color("#1c2434")
const NAVY_LT := Color("#2a3650")
const NAVY_DK := Color("#10141e")
const LIME := Color("#b8f03a")
const LIME_DK := Color("#6a9a1e")
const VISOR_BLUE := Color("#5aa8f0")

const KEYS := ["k_extract1", "k_extract2", "n_small_hammer", "n_mid_hammer", "guido", "kromer", "kromer2", "four_beast", "heretic_inquisitor", "writhing_beast", "pierre", "jack", "k_drone", "k_regen_drone", "iron_machine", "saw_machine", "rose_spanner_vet", "rose_spanner_shaky", "nikolai", "ego_slosh", "ego_hongjeok", "ego_hongjeok_marir", "t_collector3", "brazen_bull", "ego_fox_rain", "bloom_camellia", "gentleman_fairy", "no_one_cries", "dongrang_twist", "withering_dongrang", "ricardo", "walking_pearl", "contempt_spiral", "red_buddha", "dansu_fish", "stray_fox", "long_legs_fairy"]
## 캔버스 크기 (보스는 더 크게)
const SIZES := {"guido": Vector2i(60, 62), "kromer2": Vector2i(88, 70), "four_beast": Vector2i(72, 46),
	"heretic_inquisitor": Vector2i(80, 64), "writhing_beast": Vector2i(80, 62),
	"pierre": Vector2i(48, 58), "jack": Vector2i(56, 64), "k_drone": Vector2i(64, 50), "k_regen_drone": Vector2i(52, 64), "iron_machine": Vector2i(100, 86), "saw_machine": Vector2i(104, 74), "rose_spanner_vet": Vector2i(92, 62), "rose_spanner_shaky": Vector2i(92, 62), "nikolai": Vector2i(96, 92), "ego_slosh": Vector2i(96, 66), "ego_hongjeok": Vector2i(84, 74), "ego_hongjeok_marir": Vector2i(92, 70), "t_collector3": Vector2i(108, 92), "brazen_bull": Vector2i(96, 62), "ego_fox_rain": Vector2i(100, 80), "bloom_camellia": Vector2i(110, 86), "gentleman_fairy": Vector2i(112, 92), "no_one_cries": Vector2i(80, 106), "dongrang_twist": Vector2i(116, 86), "withering_dongrang": Vector2i(120, 100), "ricardo": Vector2i(64, 48), "walking_pearl": Vector2i(116, 76), "contempt_spiral": Vector2i(88, 104), "red_buddha": Vector2i(76, 108), "dansu_fish": Vector2i(104, 72), "stray_fox": Vector2i(108, 64), "long_legs_fairy": Vector2i(104, 112)}


static func has(key: String) -> bool:
	return key in KEYS


static func frames_for(key: String) -> SpriteFrames:
	if not has(key):
		return null
	var anims := {"idle": ["rest0", "rest1"], "walk": ["rest0", "walk1"], "windup": ["raised"], "attack": ["swing", "swung"], "hurt": ["hurt"]}
	if key == "ricardo":  # 강력한 공격 모션 (스킬 영상 흐름: 돌진 → 웅크림 → 내리침)
		anims.merge({"dash": ["dash"], "charge": ["crouch"], "slam": ["slam"]})
	var sz := size_of(key)
	return EnemyArt._custom(sz.x, sz.y, painter(key), anims)


static func size_of(key: String) -> Vector2i:
	return SIZES.get(key, Vector2i(W, H))


static func painter(key: String) -> Callable:
	if key == "n_small_hammer":
		return _small_hammer.bind(false)
	if key == "guido":
		return _guido
	if key == "heretic_inquisitor":
		return _inquisitor
	if key == "writhing_beast":
		return _writhing
	if key == "four_beast":
		return _four_beast
	if key == "kromer":
		return _kromer
	if key == "pierre":
		return _pierre
	if key == "jack":
		return _jack
	if key == "k_drone":
		return _k_drone
	if key == "k_regen_drone":
		return _k_regen_drone
	if key == "iron_machine":
		return _iron_machine
	if key == "saw_machine":
		return _saw_machine
	if key == "rose_spanner_vet":
		return _rose_spanner.bind(false)
	if key == "rose_spanner_shaky":
		return _rose_spanner.bind(true)
	if key == "nikolai":
		return _nikolai
	if key == "ego_slosh":
		return _ego_slosh
	if key == "ego_hongjeok":
		return _ego_hongjeok
	if key == "ego_hongjeok_marir":
		return _ego_marir
	if key == "t_collector3":
		return _t_collector
	if key == "brazen_bull":
		return _brazen_bull
	if key == "ego_fox_rain":
		return _ego_fox_rain
	if key == "bloom_camellia":
		return _bloom_camellia
	if key == "gentleman_fairy":
		return _gentleman_fairy
	if key == "no_one_cries":
		return _no_one_cries
	if key == "dongrang_twist":
		return _dongrang_twist
	if key == "withering_dongrang":
		return _withering_dongrang
	if key == "kromer2":
		return _kromer2
	if key == "ricardo":
		return _ricardo
	if key == "walking_pearl":
		return _walking_pearl
	if key == "contempt_spiral":
		return _contempt_spiral
	if key == "red_buddha":
		return _red_buddha
	if key == "dansu_fish":
		return _dansu_fish
	if key == "stray_fox":
		return _stray_fox
	if key == "long_legs_fairy":
		return _long_legs_fairy
	if key == "n_mid_hammer":
		return _small_hammer.bind(true)
	return _soldier.bind(key == "k_extract2")


static func _r(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	EnemyArt._r(img, x, y, w, h, c)


static func _p(img: Image, x: int, y: int, c: Color) -> void:
	EnemyArt._p(img, x, y, c)


## 반투명 사각형 (아래 픽셀과 섞는다)
static func _blend(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(maxi(0, y), mini(img.get_height(), y + h)):
		for xx in range(maxi(0, x), mini(img.get_width(), x + w)):
			img.set_pixel(xx, yy, img.get_pixel(xx, yy).blend(c))


## 진압봉: 검은 막대 + 연두 띠 (KEEP OUT 글씨는 작은 연두 점선으로만)
static func _baton(img: Image, hand: Vector2, dir: Vector2, length: int) -> void:
	var perp := Vector2(-dir.y, dir.x)
	for t in range(-2, length):
		var q := hand + dir * t
		var band := t > 2 and (t % 7 == 0 or t % 7 == 1 or t == length - 2)
		for s in [-1, 0, 1]:
			var pp: Vector2 = q + perp * s
			var c := NAVY_DK if absi(s) == 1 else Color("#22262e")
			if band:
				c = LIME if s != 1 else LIME_DK
			elif t > 4 and t < length - 4 and s == 0 and t % 2 == 0:
				c = LIME_DK  # 글씨 자리
			_p(img, int(round(pp.x)), int(round(pp.y)), c)


static func _soldier(img: Image, pose: String, shielded: bool) -> void:
	var ox := 14
	var gy := H - 2  # 발바닥
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var lean := -1 if pose == "hurt" else 0
	# 진압봉을 든 손 위치 (2등급은 방패 뒤에서 위로 내려친다)
	var tab := {
		"raised": [Vector2(ox + 2, 10), Vector2(0.5, -1)],
		"swing": [Vector2(ox + 22, 22), Vector2(1, 0.15)],
		"swung": [Vector2(ox + 18, 34), Vector2(0.6, 1)],
	}
	var hp: Array = tab.get(pose, [Vector2(ox + 4, 34), Vector2(-0.45, 1)])
	var hand: Vector2 = hp[0]
	var dir: Vector2 = (hp[1] as Vector2).normalized()
	var top := 9 + bob
	# ── 다리 ──
	for lx in [ox + 4, ox + 11]:
		var l := lift if lx == ox + 4 else 0
		_r(img, lx, top + 25, 6, gy - top - 25 - l, NAVY)
		_r(img, lx, top + 25, 1, gy - top - 25 - l, NAVY_LT)
		_r(img, lx, top + 30, 6, 3, NAVY_LT)  # 무릎 보호대
		_r(img, lx + 2, top + 31, 2, 1, LIME)
		_r(img, lx + 1, gy - 6 - l, 4, 1, LIME_DK)  # 정강이 줄
		_r(img, lx - 1, gy - 2 - l, 8, 3, NAVY_DK)  # 군화
	# ── 뒤쪽 팔 (봉을 든 손, 1등급) ──
	if not shielded:
		var sh := Vector2(ox + 3, top + 13)
		EnemyArt._ln(img, sh, hand, NAVY_DK, 2)
		EnemyArt._ln(img, sh + Vector2(0, 2), hand + Vector2(0, 1), NAVY, 2)
	# ── 몸통 방호복 ──
	var tx := ox + 2 + lean
	_r(img, tx, top + 11, 17, 15, NAVY)
	_r(img, tx, top + 11, 17, 1, NAVY_LT)
	_r(img, tx + 3, top + 13, 11, 6, NAVY_LT)  # 가슴판
	_r(img, tx + 3, top + 13, 11, 1, LIME)
	_r(img, tx + 3, top + 13, 1, 6, LIME)
	_r(img, tx + 13, top + 13, 1, 6, LIME)
	for k in 4:  # 탄입대 줄
		_r(img, tx + 3 + k * 3, top + 19, 2, 2, NAVY_DK)
		_p(img, tx + 3 + k * 3, top + 19, LIME_DK)
	_r(img, tx + 5, top + 15, 1, 2, LIME)  # 가슴의 K 표식
	_p(img, tx + 6, top + 15, LIME)
	_p(img, tx + 7, top + 14, LIME)
	_p(img, tx + 6, top + 16, LIME)
	_p(img, tx + 7, top + 17, LIME)
	_r(img, tx + 11, top + 15, 2, 2, Color("#c080ff"))  # 보라 신분증
	_r(img, tx + 2, top + 22, 13, 1, LIME)  # 허리 연두 띠 (가운데가 내려간 모양)
	_p(img, tx + 8, top + 23, LIME)
	_r(img, tx + 1, top + 24, 15, 2, NAVY_DK)  # 허리띠
	# 어깨 보호대
	_r(img, tx - 2, top + 10, 5, 5, NAVY_LT)
	_r(img, tx + 14, top + 10, 5, 5, NAVY_LT)
	_r(img, tx + 15, top + 11, 1, 3, LIME)
	_r(img, tx + 17, top + 11, 1, 3, LIME)
	# ── 헬멧 ──
	var hx := tx + 3
	var hy := top
	EnemyArt._ellipse(img, hx + 6, hy + 5, 7.0, 6.0, NAVY_DK)
	EnemyArt._ellipse(img, hx + 6, hy + 4.5, 6.0, 5.0, Color("#202838"))
	_r(img, hx + 4, hy - 1, 1, 5, LIME)  # 정수리 연두 두 줄
	_r(img, hx + 7, hy - 1, 1, 5, LIME)
	_r(img, hx + 13, hy + 4, 2, 4, NAVY)  # 귀 덮개
	if shielded:  # 2등급: 얼굴을 가린 파란 눈 가리개
		_r(img, hx + 5, hy + 5, 9, 3, NAVY_DK)
		_r(img, hx + 6, hy + 6, 7, 1, VISOR_BLUE)
		_p(img, hx + 9, hy + 6, Color("#c8e8ff"))
		_r(img, hx + 5, hy + 8, 9, 1, LIME)
	else:  # 1등급: 투명 안면 가리개를 이마까지 올림, 아래 파란 눈 장치
		_blend(img, hx + 3, hy + 1, 12, 4, Color(0.85, 0.9, 0.95, 0.45))
		_r(img, hx + 3, hy + 4, 12, 1, LIME)
		_r(img, hx + 6, hy + 6, 7, 2, VISOR_BLUE)
		_r(img, hx + 6, hy + 8, 7, 1, LIME_DK)
		_r(img, hx + 8, hy + 9, 4, 2, NAVY_DK)  # 턱 보호대
	# ── 앞쪽 팔 ──
	if shielded:
		# 진압봉 (방패 뒤에서)
		_baton(img, hand, dir, 17)
		var sh2 := Vector2(tx + 13, top + 13)
		EnemyArt._ln(img, sh2, hand, NAVY_DK, 2)
		_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 3, NAVY_DK)
		# 큰 투명 방패: 흰 테두리, 반투명 유리, 아래 연두 띠
		var sx := ox + 15 + (2 if pose == "swing" or pose == "swung" else 0)
		var sy := top + 6
		var sw := 11
		var shh := gy - sy - 2
		_blend(img, sx, sy, sw, shh, Color(0.82, 0.86, 0.9, 0.42))
		_r(img, sx, sy, sw, 1, Color("#e8eef4"))
		_r(img, sx, sy, 1, shh, Color("#c8d0d8"))
		_r(img, sx + sw - 1, sy, 1, shh, Color("#8a929a"))
		_r(img, sx, sy + shh - 1, sw, 1, Color("#c8d0d8"))
		_r(img, sx + 1, sy + 3, sw - 2, 1, LIME)
		_r(img, sx + 1, sy + shh - 6, sw - 2, 2, LIME)
		_r(img, sx + 1, sy + shh - 3, sw - 2, 1, LIME_DK)
		_blend(img, sx + 3, sy + 10, 5, 7, Color(0.55, 0.58, 0.62, 0.6))  # K사 표지 판
		_r(img, sx + 4, sy + 11, 1, 5, NAVY_DK)
		_p(img, sx + 5, sy + 13, NAVY_DK)
		_p(img, sx + 6, sy + 12, LIME_DK)
		_p(img, sx + 6, sy + 14, LIME_DK)
		_p(img, sx + 2, sy + 1, Color(1, 1, 1, 0.9))  # 유리 반짝임
		_p(img, sx + 3, sy + 2, Color(1, 1, 1, 0.7))
	else:
		_baton(img, hand, dir, 18)
		var sh3 := Vector2(tx + 15, top + 13)
		var rest := Vector2(tx + 18, top + 24)
		EnemyArt._ln(img, sh3, rest, NAVY, 2)
		_r(img, int(rest.x) - 1, int(rest.y) - 1, 3, 3, NAVY_DK)
		_r(img, tx + 16, top + 19, 3, 1, LIME)  # 팔뚝 줄
		_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 3, NAVY_DK)


const PLATE := Color("#d8d4c6")
const PLATE_LT := Color("#f0ece2")
const PLATE_DK := Color("#9a968a")
const PLATE_LN := Color("#5a564e")
const CLOTH := Color("#c4c2bc")
const SEAL := Color("#b8222a")
const STEEL := Color("#3a3436")


## 글씨가 빼곡한 천: 밝은 회색 바탕에 짧은 가로 획
static func _script_cloth(img: Image, x: int, y: int, w: int, h: int) -> void:
	_r(img, x, y, w, h, CLOTH)
	for yy in range(y + 1, y + h, 2):
		for xx in range(x + (yy % 3), x + w - 1, 3):
			_p(img, xx, yy, Color("#7a7872"))


## 붉은 밀랍 봉인 + 늘어진 끈
static func _seal(img: Image, x: int, y: int, ribbon: int) -> void:
	_r(img, x, y + 2, 1, ribbon, Color("#d8c8b8"))
	_r(img, x + 1, y + 2, 1, ribbon, SEAL.darkened(0.2))
	_r(img, x - 1, y, 3, 3, SEAL)
	_p(img, x, y, SEAL.lightened(0.3))


## mid: 중간망치 (붉은 망토, 창살 투구, 긴 자루의 큰 망치)
static func _small_hammer(img: Image, pose: String, mid: bool) -> void:
	var ox := 14
	var gy := H - 2
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var top := 7 + bob
	var tx := ox + 1 + (-1 if pose == "hurt" else 0)
	# 망치 든 손 위치 (내리치기: 머리 위 → 앞 → 바닥)
	var tab := {
		"raised": [Vector2(ox + 4, top + 9), Vector2(-0.75, -1)],
		"swing": [Vector2(ox + 24, top + 12), Vector2(1, 0.2)],
		"swung": [Vector2(ox + 24, top + 26), Vector2(0.5, 1)],
	}
	if mid:  # 긴 자루: 평소엔 망치를 세워 들고, 머리 위로 들었다가 앞으로 내리찍는다
		tab = {
			"raised": [Vector2(ox + 2, top + 16), Vector2(-0.35, -1)],
			"swing": [Vector2(ox + 14, top + 12), Vector2(0.8, -0.6)],
			"swung": [Vector2(ox + 17, top + 17), Vector2(0.55, 1)],
		}
	var hp: Array = tab.get(pose, [Vector2(ox + 3, top + 28), Vector2(-0.2, 1)] if not mid else [Vector2(ox + 1, top + 21), Vector2(-0.12, -1)])
	var hand: Vector2 = hp[0]
	var dir: Vector2 = (hp[1] as Vector2).normalized()
	if mid:  # 붉은 망토 (몸 뒤로 땅 가까이 늘어짐)
		_r(img, tx - 2, top + 10, 24, gy - top - 13, Color("#8a141a"))
		for fx in range(tx - 1, tx + 22, 4):
			_r(img, fx, top + 14, 1, gy - top - 18, Color("#b8222a"))
			_r(img, fx + 2, top + 16, 1, gy - top - 20, Color("#5a0a10"))
	# 등에 꽂은 큰 못 (어깨 위로 솟음, 작은망치만)
	for nx in ([] if mid else [tx + 1, tx + 17]):
		_r(img, nx, top + 1, 1, 12, Color("#2a2628"))
		_r(img, nx - 1, top + 1, 3, 1, Color("#2a2628"))
	# 다리: 글씨 천 + 판금 무릎·정강이
	for lx in [tx + 3, tx + 11]:
		var l := lift if lx == tx + 3 else 0
		_script_cloth(img, lx, top + 26, 6, gy - top - 26 - l)
		_r(img, lx, top + 28, 6, 5, PLATE)  # 무릎 덮개
		_r(img, lx, top + 28, 6, 1, PLATE_LT)
		_r(img, lx, top + 32, 6, 1, PLATE_DK)
		_r(img, lx, gy - 7 - l, 6, 5, PLATE_DK)  # 정강이·발
		_r(img, lx - 1, gy - 2 - l, 8, 3, PLATE)
		_r(img, lx - 1, gy - l, 8, 1, PLATE_LN)
		_p(img, lx + 2, gy - 4 - l, Color("#7a2a26"))  # 핏자국
	# 몸통 판금
	_script_cloth(img, tx + 1, top + 12, 18, 15)
	_r(img, tx + 2, top + 11, 16, 11, PLATE)
	_r(img, tx + 2, top + 11, 16, 1, PLATE_LT)
	_r(img, tx + 2, top + 21, 16, 1, PLATE_DK)
	_r(img, tx + 9, top + 12, 1, 9, PLATE_DK)
	_r(img, tx + 3, top + 23, 14, 3, PLATE)  # 허리 판
	_r(img, tx + 3, top + 25, 14, 1, PLATE_LN)
	# 가슴의 엇갈린 망치 표식
	for k in 5:
		_p(img, tx + 7 + k, top + 13 + k, Color("#141214"))
		_p(img, tx + 11 - k, top + 13 + k, Color("#141214"))
	_r(img, tx + 6, top + 12, 3, 2, Color("#141214"))
	_r(img, tx + 10, top + 12, 3, 2, Color("#141214"))
	# 봉인들
	_seal(img, tx + 4, top + 12, 7)
	_seal(img, tx + 15, top + 12, 8)
	_seal(img, tx + 9, top + 22, 5)
	if mid:
		_seal(img, tx + 18, top + 10, 9)
		_seal(img, tx + 5, top + 27, 6)
	# 어깨 판금
	_r(img, tx - 1, top + 9, 6, 6, PLATE)
	_r(img, tx - 1, top + 9, 6, 1, PLATE_LT)
	_r(img, tx + 15, top + 9, 6, 6, PLATE)
	_r(img, tx + 15, top + 9, 6, 1, PLATE_LT)
	_r(img, tx - 1, top + 14, 6, 1, PLATE_LN)
	_r(img, tx + 15, top + 14, 6, 1, PLATE_LN)
	# 통 투구 + 가로 틈
	_r(img, tx + 5, top, 10, 10, PLATE)
	_r(img, tx + 5, top, 10, 1, PLATE_LT)
	_r(img, tx + 5, top, 1, 10, PLATE_LT)
	_r(img, tx + 14, top, 1, 10, PLATE_DK)
	if mid:  # 세로 창살 + 위쪽 십자 틈
		for gx in range(tx + 7, tx + 14, 2):
			_r(img, gx, top + 5, 1, 3, Color("#141214"))
		_r(img, tx + 9, top + 1, 1, 3, Color("#141214"))
		_r(img, tx + 8, top + 2, 3, 1, Color("#141214"))
	else:
		_r(img, tx + 7, top + 4, 7, 1, Color("#141214"))
		_r(img, tx + 7, top + 6, 7, 1, PLATE_LN)
	_r(img, tx + 4, top + 9, 12, 2, PLATE_DK)  # 목 받침
	# 뒤쪽 팔: 못을 쥔 손 (앞으로 내민다)
	var nail_hand := Vector2(tx + 20, top + 22) if pose != "swung" else Vector2(tx + 22, top + 24)
	EnemyArt._ln(img, Vector2(tx + 18, top + 13), nail_hand, CLOTH, 2)
	_r(img, int(nail_hand.x) - 1, int(nail_hand.y) - 1, 3, 3, PLATE)
	EnemyArt._ln(img, nail_hand + Vector2(-2, 0), nail_hand + Vector2(9 if mid else 6, -3 if mid else -2), Color("#2a2628"))
	# 앞쪽 팔 + 망치
	var sh := Vector2(tx + 2, top + 13)
	EnemyArt._ln(img, sh, hand, CLOTH, 2)
	EnemyArt._ln(img, sh + Vector2(0, 2), hand + Vector2(0, 1), PLATE_DK)
	var perp := Vector2(-dir.y, dir.x)
	var stick_lo := -14 if mid else -3
	var stick_hi := 15 if mid else 9
	for t in range(stick_lo, stick_hi):  # 자루
		var q: Vector2 = hand + dir * t
		_p(img, int(round(q.x)), int(round(q.y)), Color("#2a2426"))
		if mid:
			_p(img, int(round(q.x)) + 1, int(round(q.y)), Color("#1a1618"))
	var head: Vector2 = hand + dir * stick_hi
	var hw := 7 if mid else 5
	for t in range(-1, 7 if mid else 5):  # 망치 머리 (자루와 수직으로 긴 통)
		for s2 in range(-hw, hw + 1):
			var q: Vector2 = head + dir * t + perp * s2
			var c := STEEL
			if t == -1 or absi(s2) == hw or (mid and absi(s2) == 3):
				c = Color("#1a1618")
			elif (s2 * 3 + t * 5) % 7 == 0:
				c = Color("#6a2426")  # 검붉은 얼룩
			elif t == 0:
				c = Color("#5a5456")
			_p(img, int(round(q.x)), int(round(q.y)), c)
	if mid:  # 망치 머리에 붙은 봉인
		var sp: Vector2 = head + dir * 3 + perp * 2
		_seal(img, int(sp.x), int(sp.y), 6)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 3, PLATE)


## 새긴 무늬가 있는 은빛 판금 조각
static func _ornate(img: Image, x: int, y: int, w: int, h: int) -> void:
	_r(img, x, y, w, h, Color("#c8c4bc"))
	_r(img, x, y, w, 1, PLATE_LT)
	_r(img, x, y + h - 1, w, 1, PLATE_LN)
	_r(img, x + w - 1, y, 1, h, PLATE_DK)
	for yy in range(y + 2, y + h - 1, 2):
		for xx in range(x + 1 + (yy / 2) % 2, x + w - 1, 2):
			_p(img, xx, yy, Color("#a8a49a"))


static func _guido(img: Image, pose: String) -> void:
	var w := 60
	var gy := 60
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var top := 8 + bob
	var cx := 26 + (-1 if pose == "hurt" else 0)  # 몸 가운데
	var tab := {  # 못을 쥔 손 + 못 방향 (머리 위로 세웠다가 → 찌르고 → 박아 넣는다)
		"raised": [Vector2(cx + 8, top - 2), Vector2(0.25, 1)],
		"swing": [Vector2(cx + 14, top + 16), Vector2(1, 0.3)],
		"swung": [Vector2(cx + 13, top + 22), Vector2(0.45, 1)],
	}
	var hp: Array = tab.get(pose, [Vector2(cx + 12, top + 22), Vector2(0.55, 1)])
	var hand: Vector2 = hp[0]
	var dir: Vector2 = (hp[1] as Vector2).normalized()
	# 넓은 붉은 망토 (위는 어깨, 아래는 땅에 퍼져 끌린다)
	for y in range(top + 8, gy + 1):
		var f := float(y - top - 8) / float(gy - top - 8)
		var half := int(10 + f * 16)
		_r(img, cx - half, y, half * 2, 1, Color("#7a1016"))
	for k in 7:  # 주름
		var fx := cx - 22 + k * 7
		EnemyArt._ln(img, Vector2(cx - 6 + k * 2, top + 12), Vector2(fx, gy), Color("#a81c22"))
		EnemyArt._ln(img, Vector2(cx - 5 + k * 2, top + 14), Vector2(fx + 2, gy), Color("#4a080c"))
	# 다리 판금
	for lx in [cx - 8, cx + 1]:
		var l := lift if lx == cx - 8 else 0
		_ornate(img, lx, top + 32, 7, gy - top - 34 - l)
		_ornate(img, lx - 1, top + 34, 9, 5)  # 무릎
		_r(img, lx - 1, gy - 3 - l, 10, 3, Color("#b8b4aa"))  # 발
		_r(img, lx - 1, gy - 1 - l, 10, 1, PLATE_LN)
	_seal(img, cx - 6, top + 34, 6)
	_seal(img, cx + 4, top + 35, 5)
	# 몸통 판금 (가슴판 + 허리 판)
	_ornate(img, cx - 10, top + 11, 20, 12)
	_ornate(img, cx - 9, top + 23, 18, 5)
	_ornate(img, cx - 10, top + 28, 20, 5)  # 허리 치마 판
	_r(img, cx - 1, top + 12, 2, 16, PLATE_DK)
	_r(img, cx - 10, top + 23, 20, 1, PLATE_LN)
	# 어깨 판금
	_ornate(img, cx - 15, top + 9, 7, 7)
	_ornate(img, cx + 8, top + 9, 7, 7)
	# 봉인과 끈
	_seal(img, cx - 5, top + 12, 10)
	_seal(img, cx + 5, top + 12, 9)
	_seal(img, cx - 13, top + 10, 8)
	_seal(img, cx + 13, top + 10, 8)
	# 목 가리개 (붉은 사슬 천)
	_r(img, cx - 5, top + 7, 10, 4, Color("#8a1a20"))
	for k in range(cx - 5, cx + 5, 2):
		_p(img, k, top + 8, Color("#c83a40"))
	# 금속 가면 머리 (민머리 모양, 감은 듯한 눈)
	EnemyArt._ellipse(img, cx + 0.5, top + 3.5, 4.5, 5.0, Color("#b8b4ac"))
	_r(img, cx - 3, top + 1, 1, 6, PLATE_LT)
	_r(img, cx - 2, top + 3, 2, 1, PLATE_LN)
	_r(img, cx + 2, top + 3, 2, 1, PLATE_LN)
	_r(img, cx, top + 4, 1, 2, PLATE_DK)
	_r(img, cx - 1, top + 7, 3, 1, PLATE_LN)
	# 뒤쪽 팔 (망토 앞으로 살짝)
	_ornate(img, cx - 15, top + 16, 5, 10)
	_r(img, cx - 15, top + 26, 5, 3, Color("#b8b4aa"))
	# 긴 검은 못 + 붉은 천을 감은 손잡이
	var perp := Vector2(-dir.y, dir.x)
	for t in range(-6, 30):
		var q: Vector2 = hand + dir * t
		var wdt := 1 if t < 26 else 0
		for sv in range(-wdt, wdt + 1):
			var pp: Vector2 = q + perp * sv
			var c := Color("#141214") if sv == 0 else Color("#2a2628")
			if t < 4:
				c = Color("#b8222a") if (t + sv) % 2 == 0 else Color("#7a1016")  # 감은 천
			_p(img, int(round(pp.x)), int(round(pp.y)), c)
	var head: Vector2 = hand + dir * -6  # 못 머리
	for sv in range(-3, 4):
		var pp: Vector2 = head + perp * sv
		_p(img, int(round(pp.x)), int(round(pp.y)), Color("#2a2628"))
	for k in 3:  # 늘어진 붉은 천 끝
		_p(img, int(hand.x) - 2, int(hand.y) + 2 + k, Color("#b8222a"))
	# 앞쪽 팔 (어깨 → 손)
	var sh := Vector2(cx + 11, top + 14)
	EnemyArt._ln(img, sh, hand, Color("#c8c4bc"), 2)
	EnemyArt._ln(img, sh + Vector2(0, 2), hand + Vector2(0, 1), PLATE_DK)
	_r(img, int(hand.x) - 2, int(hand.y) - 2, 4, 4, Color("#b8b4aa"))
	_r(img, int(hand.x) - 2, int(hand.y) + 1, 4, 1, PLATE_LN)


const CREAM := Color("#ece4d2")
const CREAM_DK := Color("#c8bca4")
const GOLD := Color("#e8c050")
const FLESH := Color("#c86a5a")
const FLESH_LT := Color("#e8987a")
const FLESH_DK := Color("#7a2a26")
const BLOODRED := Color("#a8141c")


static func _kromer(img: Image, pose: String) -> void:
	var gy := H - 2
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var top := 6 + bob
	var cx := 22 + (-1 if pose == "hurt" else 0)
	var tab := {  # 검은 못을 쥔 손
		"raised": [Vector2(cx - 6, top + 6), Vector2(0.6, -1)],
		"swing": [Vector2(cx + 13, top + 15), Vector2(1, 0.1)],
		"swung": [Vector2(cx + 11, top + 22), Vector2(0.6, 1)],
	}
	var hp: Array = tab.get(pose, [Vector2(cx - 5, top + 19), Vector2(0.2, 1)])
	var hand: Vector2 = hp[0]
	var dir: Vector2 = (hp[1] as Vector2).normalized()
	# 회색 망토 (오른쪽 어깨에서 땅으로 넓게 끌림)
	for y in range(top + 9, gy + 1):
		var f := float(y - top - 9) / float(gy - top - 9)
		_r(img, cx + 2, y, int(6 + f * 14), 1, Color("#3e3a38"))
		_p(img, cx + 2 + int(6 + f * 14), y, Color("#e8e0d0"))  # 흰 안감 테두리
	_r(img, cx - 9, top + 12, 2, gy - top - 16, Color("#e8d8a0"))  # 왼쪽 늘어진 크림색 천
	# 다리 판금 + 봉인
	for lx in [cx - 6, cx + 1]:
		var l := lift if lx == cx - 6 else 0
		_ornate(img, lx, top + 24, 6, gy - top - 26 - l)
		_r(img, lx - 1, top + 30, 8, 4, Color("#b8b4aa"))  # 무릎
		_r(img, lx + 2, top + 31, 2, 2, Color("#2a2628"))
		_r(img, lx - 1, gy - 2 - l, 7, 3, Color("#5a3a2a"))  # 갈색 구두
	_seal(img, cx - 4, top + 25, 5)
	_seal(img, cx + 3, top + 27, 6)
	# 크림색 제복 + 허리의 노란 띠
	_r(img, cx - 7, top + 10, 14, 12, CREAM)
	_r(img, cx - 7, top + 10, 14, 1, Color("#fff8e8"))
	_r(img, cx + 6, top + 10, 1, 12, CREAM_DK)
	_r(img, cx - 7, top + 20, 14, 2, GOLD)
	_r(img, cx - 7, top + 20, 14, 1, Color("#2a2420"))
	_r(img, cx - 6, top + 22, 12, 3, CREAM)
	for q: Vector2i in [Vector2i(-4, 13), Vector2i(-2, 16), Vector2i(-5, 18)]:  # 별 장식
		_p(img, cx + q.x, top + q.y, GOLD)
		_p(img, cx + q.x + 1, top + q.y, GOLD.darkened(0.2))
	_r(img, cx - 1, top + 10, 2, 5, Color("#f8f0c8"))  # 목 리본
	_seal(img, cx, top + 13, 5)
	# 오른쪽 어깨 판금 + 망치 표식 띠
	_ornate(img, cx + 4, top + 9, 6, 9)
	_r(img, cx + 5, top + 11, 3, 6, Color("#f0e8d8"))
	_p(img, cx + 6, top + 13, Color("#141214"))
	_p(img, cx + 6, top + 14, Color("#141214"))
	_seal(img, cx + 9, top + 10, 6)
	# 머리: 은발 + 노란 앞머리, 웃는 얼굴
	_r(img, cx - 4, top + 1, 8, 8, Color("#e8c8b0"))
	_r(img, cx - 5, top - 1, 10, 4, Color("#b8b4b0"))
	_r(img, cx - 5, top + 2, 2, 6, Color("#a8a4a0"))
	_r(img, cx + 3, top + 2, 2, 5, Color("#a8a4a0"))
	_r(img, cx - 1, top - 1, 2, 5, Color("#f0d060"))  # 노란 줄
	_p(img, cx + 1, top + 4, Color("#2a1a14"))
	_r(img, cx - 1, top + 6, 3, 1, Color("#8a3a30"))  # 웃는 입
	# 허리에 얹은 왼팔 + 검은 못
	EnemyArt._ln(img, Vector2(cx - 6, top + 11), hand, CREAM, 2)
	for t in range(-3, 13):
		var q: Vector2 = hand + dir * t
		_p(img, int(round(q.x)), int(round(q.y)), Color("#141214") if t > 0 else Color("#3a3436"))
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 3, Color("#e8c8b0"))
	# 오른팔 판금 (몸 옆)
	_ornate(img, cx + 7, top + 14, 4, 8)


static func _kromer2(img: Image, pose: String) -> void:
	var w := 88
	var gy := 68
	var bob := 1 if pose == "rest1" else 0
	var top := 10 + bob
	var cx := 30 + (-1 if pose == "hurt" else 0)
	var step := 1 if pose == "walk1" else 0
	# 뒤로 길게 이어진 몸통 + 여러 다리
	for k in 4:
		var bx := cx + 14 + k * 11
		var by := top + 30 + k
		EnemyArt._ellipse(img, bx, by, 8.0, 7.0, FLESH if k % 2 == 0 else FLESH.darkened(0.1))
		_r(img, bx - 7, by - 6, 14, 2, Color("#d8b088"))  # 덮은 천
		for j in [-4, 3]:
			var lx: int = bx + j + (step if (k + j) % 2 == 0 else -step)
			_r(img, lx, by + 4, 3, gy - by - 4, FLESH_DK if j < 0 else FLESH)
			_r(img, lx - 1, gy - 1, 5, 2, FLESH_DK)
		_r(img, bx - 1, by - 4, 1, 5, GOLD)  # 늘어진 금술
	# 가시 박힌 검은 판 (몸 양옆)
	for sx in [cx - 14, cx + 8]:
		_r(img, sx, top + 18, 7, 34, Color("#2a2426"))
		for y in range(top + 20, top + 50, 4):
			_p(img, sx + (1 if sx < cx else 5), y, Color("#c8a888"))
			_p(img, sx - 1 if sx < cx else sx + 7, y + 1, Color("#2a2426"))
	# 다리 (사람 몸 아래)
	_r(img, cx - 6, top + 44, 5, gy - top - 44, Color("#2a1a18"))
	_r(img, cx + 1, top + 44, 5, gy - top - 44, Color("#2a1a18"))
	# 몸: 핏줄 선 살빛 제복
	_r(img, cx - 8, top + 12, 16, 22, FLESH_LT)
	BackstreetArt._speckle(img, Rect2i(cx - 8, top + 12, 16, 22), RandomNumberGenerator.new(), 30, [FLESH, Color("#5a6ac8"), FLESH_DK])
	_r(img, cx - 8, top + 28, 16, 2, GOLD)
	_r(img, cx + 3, top + 13, 4, 7, Color("#f0e8d8"))  # 망치 표식 띠
	_p(img, cx + 4, top + 15, Color("#141214"))
	_p(img, cx + 5, top + 16, Color("#141214"))
	# 몸 앞에서 뻗어 나오는 붉은 손들
	var reach := {"raised": 0, "swing": 6, "swung": 8}.get(pose, 2) as int
	for k in 3:
		var ay := top + 30 + k * 8
		var tip := Vector2(cx + 16 + reach + (k % 2) * 3, ay + 2 - k)
		EnemyArt._ln(img, Vector2(cx - 2, ay), tip, BLOODRED, 2)
		for f in 4:  # 손가락
			EnemyArt._ln(img, tip, tip + Vector2(3, -3 + f * 2), BLOODRED.lightened(0.15))
	for k in 2:  # 왼쪽으로 뻗는 손
		var ay := top + 34 + k * 10
		var tip := Vector2(cx - 18 - reach / 2, ay)
		EnemyArt._ln(img, Vector2(cx - 4, ay - 2), tip, BLOODRED, 2)
		for f in 4:
			EnemyArt._ln(img, tip, tip + Vector2(-3, -3 + f * 2), BLOODRED.lightened(0.15))
	# 거대한 두 팔 (평소엔 벌리고, 예고 땐 높이 들고, 공격 땐 앞으로 내리 덮친다)
	var arms := {
		"raised": [Vector2(-20, -4), Vector2(22, -4)],
		"swing": [Vector2(-8, 4), Vector2(34, 6)],
		"swung": [Vector2(4, 16), Vector2(36, 20)],
	}
	var ap: Array = arms.get(pose, [Vector2(-22, -4), Vector2(24, -6)])
	for side in 2:
		var sh := Vector2(cx + (-7 if side == 0 else 7), top + 13)
		var hnd: Vector2 = Vector2(cx, top) + (ap[side] as Vector2)
		for k in range(-3, 4):  # 굵은 팔
			EnemyArt._ln(img, sh + Vector2(0, k), hnd + Vector2(0, k), FLESH if absi(k) < 3 else FLESH_DK)
			EnemyArt._ln(img, sh + Vector2(1, k), hnd + Vector2(1, k), FLESH if absi(k) < 3 else FLESH_DK)
		EnemyArt._ln(img, sh + Vector2(0, -1), hnd + Vector2(0, -1), Color("#5a6ac8"))  # 핏줄
		EnemyArt._ellipse(img, hnd.x, hnd.y, 6.0, 5.5, FLESH)  # 큰 손
		var out := (hnd - sh).normalized()
		for f in 5:
			var fd := out.rotated(-0.8 + f * 0.4)
			EnemyArt._ln(img, hnd + fd * 4.0, hnd + fd * 11.0, FLESH_LT)
			EnemyArt._ln(img, hnd + fd * 4.0 + Vector2(1, 0), hnd + fd * 10.0 + Vector2(1, 0), FLESH)
	# 머리: 곤두선 은발 + 붉은 눈, 크게 벌린 입
	_r(img, cx - 4, top + 3, 8, 8, Color("#d8b8a8"))
	for k in 7:
		var hx := cx - 5 + k * 2
		EnemyArt._ln(img, Vector2(hx, top + 3), Vector2(hx + (k % 3) - 1, top - 5 - (k % 2) * 3), Color("#f0d060") if k == 4 else Color("#b8b4b0"))
	_p(img, cx - 2, top + 5, Color("#ff2a2a"))
	_p(img, cx + 2, top + 5, Color("#ff2a2a"))
	_r(img, cx - 2, top + 7, 5, 2, Color("#3a0a0c"))
	_r(img, cx - 2, top + 7, 5, 1, Color("#f0e8e0"))


const FUR := Color("#7a1a16")
const FUR_LT := Color("#a8302a")
const FUR_DK := Color("#3a0a0a")
const BONE := Color("#e8d8c0")


## 털 뭉치: 바깥으로 뻗은 뾰족한 털 몇 가닥
static func _fur_tuft(img: Image, c: Vector2, r: float, rng: RandomNumberGenerator) -> void:
	EnemyArt._ellipse(img, c.x, c.y, r, r * 0.8, FUR)
	for k in int(r * 2.0):
		var a := rng.randf() * TAU
		var d := Vector2.from_angle(a)
		EnemyArt._ln(img, c + d * r * 0.6, c + d * (r + rng.randf_range(1.5, 4.0)), [FUR, FUR_DK, FUR_LT][k % 3])


static func _four_beast(img: Image, pose: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var gy := 44
	var bob := 1 if pose == "rest1" else 0
	var hurt := pose == "hurt"
	var by := 26 + bob  # 몸통 가운데 높이
	var bx := 32 + (-2 if hurt else 0)
	var rear := {"raised": -6, "swing": -2, "swung": 3}.get(pose, 0) as int  # 앞몸을 드는 정도
	var lunge := {"swing": 8, "swung": 10}.get(pose, 0) as int  # 앞으로 뻗는 정도
	var step := 2 if pose == "walk1" else 0
	# 꼬리 (왼쪽 뒤로 길게, 털이 무성)
	for k in 6:
		_fur_tuft(img, Vector2(bx - 18 - k * 4, by - 2 + k * 1.2 + (bob if k % 2 else 0)), 4.0 - k * 0.3, rng)
	# 뒷다리
	for lx in [bx - 12, bx - 6]:
		var st := step if lx == bx - 12 else -step
		EnemyArt._ln(img, Vector2(lx, by + 2), Vector2(lx - 2 + st, gy - 3), FUR_DK, 2)
		_r(img, lx - 4 + st, gy - 3, 5, 2, Color("#5a5450"))
		for f in 3:
			_p(img, lx - 5 + st + f * 2, gy - 1, BONE)
	# 몸통 (털)
	for k in 7:
		_fur_tuft(img, Vector2(bx - 12 + k * 4, by - 1 + rear * (k / 7.0)), 5.5, rng)
	# 등 판금 + 봉인
	_r(img, bx - 10, by - 6 + rear / 2, 18, 6, Color("#8a8680"))
	_r(img, bx - 10, by - 6 + rear / 2, 18, 1, Color("#b8b4aa"))
	_r(img, bx - 10, by - 1 + rear / 2, 18, 1, Color("#4a4642"))
	_r(img, bx - 2, by - 5 + rear / 2, 1, 4, Color("#4a4642"))
	_seal(img, bx + 3, by - 4 + rear / 2, 5)
	# 등의 뼈 가시 (뒤로 휜 뿔)
	for k in 4:
		var sx := bx - 6 + k * 5
		var sy := by - 6 + rear / 2
		var h := 9 - absi(k - 1) * 2
		for t in h:
			_p(img, sx - t / 3, sy - t, BONE if t < h - 1 else Color("#fff4e0"))
			_p(img, sx - t / 3 + 1, sy - t, Color("#b8a890"))
	# 앞다리 + 긴 발톱 (공격 땐 앞으로 할퀸다)
	var fy := by + rear
	for lx in [bx + 10, bx + 15]:
		var st := -step if lx == bx + 10 else step
		var foot := Vector2(lx + lunge + st, gy - 3 + (rear if pose == "raised" else 0))
		if pose == "raised":
			foot = Vector2(lx + 4, fy - 2)
		EnemyArt._ln(img, Vector2(lx, fy + 2), foot, FUR_DK, 2)
		_r(img, int(foot.x) - 2, int(foot.y) - 1, 5, 3, Color("#5a5450"))
		for f in 4:  # 발톱
			var cd := Vector2(1, 0.6).rotated(-0.5 + f * 0.25) if pose != "raised" else Vector2(0.6, 1).rotated(-0.3 + f * 0.2)
			EnemyArt._ln(img, foot + Vector2(1, 0), foot + Vector2(1, 0) + cd * 5.0, BONE)
	# 머리: 갈기 + 가면 얼굴 + 송곳니
	var hx := bx + 17 + lunge / 2
	var hy := fy - 5
	for k in 6:  # 갈기
		_fur_tuft(img, Vector2(hx - 3 + (k % 3) * 2, hy - 5 + (k / 3) * 6), 4.5, rng)
	_r(img, hx, hy - 2, 7, 7, Color("#c8c0b0"))  # 가면
	_r(img, hx, hy - 2, 7, 1, Color("#e8e0d0"))
	_r(img, hx + 3, hy, 3, 1, Color("#141010"))  # 눈 틈
	_p(img, hx + 5, hy, Color("#ff3a2a"))
	_r(img, hx + 5, hy + 3, 4, 2, Color("#3a0a0c"))  # 벌린 입
	for t in 4:  # 송곳니
		_p(img, hx + 5, hy + 5 + t, BONE)
		_p(img, hx + 8, hy + 5 + t - 1, BONE)
	if hurt:
		_r(img, hx + 3, hy, 3, 1, Color("#ffffff"))


const IQ_FLESH := Color("#b8304a")
const IQ_FLESH_LT := Color("#e0607a")
const IQ_FLESH_DK := Color("#5a1020")
const SNAKE := Color("#4a6a22")
const SNAKE_LT := Color("#7a9a3a")
const SNAKE_DK := Color("#1e2e0e")


## 2차 베지어 위의 점
static func _bez(a: Vector2, c: Vector2, b: Vector2, t: float) -> Vector2:
	return a.lerp(c, t).lerp(c.lerp(b, t), t)


static func _inquisitor(img: Image, pose: String) -> void:
	var gy := 62
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 10 + bob
	var cx := 24 + (-1 if hurt else 0)
	# 허리 뒤 짧은 검 (뒤로 비스듬히)
	EnemyArt._ln(img, Vector2(cx - 6, top + 30), Vector2(cx - 18, top + 44), Color("#9a9890"), 1)
	_r(img, cx - 8, top + 28, 3, 3, Color("#3a3634"))
	# 다리: 판금 장화 + 사슬
	for lx in [cx - 8, cx + 2]:
		var l := lift if lx == cx - 8 else 0
		_r(img, lx, top + 32, 7, 10, Color("#6a6660"))
		for yy in range(top + 32, top + 42, 2):
			for xx in range(lx, lx + 7, 2):
				_p(img, xx + (yy / 2) % 2, yy, Color("#a8a49c"))
		_ornate(img, lx - 1, gy - 13 - l, 9, 10)
		_r(img, lx - 1, gy - 3 - l, 10, 3, Color("#4a4642"))
	# 몸통: 사슬 + 가슴 판금 + 봉인
	_r(img, cx - 11, top + 10, 22, 24, Color("#5a5650"))
	for yy in range(top + 22, top + 34, 2):
		for xx in range(cx - 11, cx + 11, 2):
			_p(img, xx + (yy / 2) % 2, yy, Color("#9a968e"))
	_ornate(img, cx - 9, top + 10, 18, 12)
	EnemyArt._ln(img, Vector2(cx - 5, top + 12), Vector2(cx + 3, top + 20), Color("#3a3634"))
	EnemyArt._ln(img, Vector2(cx + 3, top + 12), Vector2(cx - 5, top + 20), Color("#3a3634"))
	_seal(img, cx + 5, top + 12, 8)
	_seal(img, cx + 8, top + 18, 10)
	_seal(img, cx - 2, top + 22, 7)
	# 오른팔 (판금, 아래로)
	_ornate(img, cx + 9, top + 10, 6, 6)
	_r(img, cx + 10, top + 16, 5, 12, Color("#7a766e"))
	_r(img, cx + 10, top + 27, 5, 4, Color("#4a4642"))
	# 머리: 두건 + 벗겨진 붉은 얼굴, 한쪽의 큰 흰 눈
	_r(img, cx - 6, top - 6, 12, 14, Color("#6a5a50"))
	_r(img, cx - 3, top - 5, 9, 12, IQ_FLESH)
	_r(img, cx - 2, top - 4, 7, 1, IQ_FLESH_LT)
	for k in 4:
		_r(img, cx - 2 + k * 2, top - 3, 1, 6, IQ_FLESH_DK)
	_r(img, cx + 2, top - 1, 4, 4, Color("#f0ece0"))
	_p(img, cx + 3, top, Color("#141010") if not hurt else IQ_FLESH_DK)
	_r(img, cx - 1, top + 4, 6, 2, Color("#1a0808"))
	for t in 3:
		_p(img, cx + t * 2, top + 4, Color("#f0e8d8"))
	# 거대한 살덩이 팔 (왼쪽 어깨에서): 포즈마다 끝 위치가 다르다
	var sh := Vector2(cx - 8, top + 12)
	var tab := {
		"raised": [Vector2(cx - 26, top - 4), Vector2(cx - 2, top + 0)],
		"swing": [Vector2(cx + 10, top + 4), Vector2(cx + 46, top + 18)],
		"swung": [Vector2(cx + 16, top + 6), Vector2(cx + 44, gy - 10)],
	}
	var tp: Array = tab.get(pose, [Vector2(cx - 18, top + 30), Vector2(cx + 22, gy - 12)])
	var ctrl: Vector2 = tp[0]
	var tip: Vector2 = tp[1]
	var n := 16
	for k in n + 1:  # 굵어지는 살덩이 마디
		var t := float(k) / n
		var pt := _bez(sh, ctrl, tip, t)
		var r := 3.0 + t * 6.0
		EnemyArt._ellipse(img, pt.x, pt.y, r, r * 0.9, IQ_FLESH if k % 3 else IQ_FLESH_DK)
		EnemyArt._ellipse(img, pt.x - 1, pt.y - 1, r * 0.5, r * 0.4, IQ_FLESH_LT)
	# 뿔 (팔 위로 휜 뼈)
	for k in 3:
		var pt := _bez(sh, ctrl, tip, 0.35 + k * 0.22)
		var up := Vector2(-0.5, -1).normalized()
		for t in 8 + k * 2:
			_p(img, int(pt.x + up.x * t - t * t * 0.03), int(pt.y + up.y * t), BONE if t < 7 + k * 2 else Color("#fff4e0"))
	# 초록 눈 (팔 가운데)
	var ep := _bez(sh, ctrl, tip, 0.55)
	EnemyArt._ellipse(img, ep.x, ep.y, 3.5, 3.0, Color("#f0ece0"))
	EnemyArt._ellipse(img, ep.x + 0.5, ep.y, 1.6, 1.6, Color("#2aa84a"))
	_p(img, int(ep.x) + 1, int(ep.y), Color("#0a1a0a"))
	# 끝의 입: 이빨이 둘러싼 둥근 입 + 눈
	EnemyArt._ellipse(img, tip.x, tip.y, 6.0, 5.0, Color("#2a0610"))
	for k in 12:
		var a := TAU * k / 12.0
		_p(img, int(tip.x + cos(a) * 5.5), int(tip.y + sin(a) * 4.5), Color("#f4ecdc"))
	var e2 := tip + Vector2(-7, 4)
	EnemyArt._ellipse(img, e2.x, e2.y, 3.0, 2.5, Color("#f0ece0"))
	_p(img, int(e2.x), int(e2.y), Color("#2aa84a"))
	if hurt:
		EnemyArt._ellipse(img, tip.x, tip.y, 3.0, 2.5, Color("#ffffff"))


static func _snake(img: Image, a: Vector2, c: Vector2, b: Vector2, r0: float, r1: float, jaw: float, head_r: float) -> void:
	var n := int(a.distance_to(b) / 2.0) + 4
	for k in n + 1:
		var t := float(k) / n
		var pt := _bez(a, c, b, t)
		var r := lerpf(r0, r1, t)
		EnemyArt._ellipse(img, pt.x, pt.y, r, r, SNAKE_DK)
		EnemyArt._ellipse(img, pt.x, pt.y - r * 0.2, r * 0.75, r * 0.7, SNAKE if k % 2 else SNAKE_LT.darkened(0.15))
	var fwd := (b - _bez(a, c, b, 0.9)).normalized()
	var nrm := Vector2(-fwd.y, fwd.x)
	if nrm.y > 0:
		nrm = -nrm
	# 머리: 위턱 + 아래턱 (jaw 만큼 벌어짐)
	var up := b + nrm * jaw
	var lo := b - nrm * jaw
	EnemyArt._ln(img, b - fwd * 2.0, up + fwd * head_r * 1.6, SNAKE_DK, int(head_r))
	EnemyArt._ln(img, b - fwd * 2.0, up + fwd * head_r * 1.5, SNAKE, maxi(1, int(head_r) - 1))
	if jaw > 0.5:
		EnemyArt._ln(img, b - fwd * 2.0, lo + fwd * head_r * 1.3, SNAKE_DK, maxi(1, int(head_r) - 1))
		EnemyArt._ln(img, b, b + fwd * head_r * 1.2, Color("#8a1418"), maxi(1, int(jaw)))  # 입 속
		EnemyArt._ln(img, b + fwd * 2.0, b + fwd * (head_r * 2.4), Color("#e03030"))  # 혀
		for s in [-1, 1]:  # 송곳니
			var base := (up if s < 0 else lo) + fwd * head_r * 1.2
			EnemyArt._ln(img, base, base - nrm * (s * -1) * 0.0 + (-nrm if s < 0 else nrm) * minf(jaw, head_r * 1.2), BONE)
	_p(img, int(up.x + fwd.x * 1.0 - nrm.x), int(up.y + fwd.y * 1.0 - nrm.y), Color("#ff5a2a"))


static func _writhing(img: Image, pose: String) -> void:
	var gy := 60
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 6 + bob
	var cx := 24 + (-1 if hurt else 0)
	# 붉은 망토 (뒤)
	for y in range(top + 8, gy - 1):
		var f := float(y - top - 8) / float(gy - top - 8)
		var half := int(11 + f * 6)
		_r(img, cx - half, y, half * 2, 1, Color("#6a0c12"))
	for k in 5:
		EnemyArt._ln(img, Vector2(cx - 9 + k * 4, top + 12), Vector2(cx - 15 + k * 7, gy - 2), Color("#3a0408"))
	# 다리
	for lx in [cx - 7, cx + 1]:
		var l := lift if lx == cx - 7 else 0
		_ornate(img, lx, top + 34, 7, gy - top - 36 - l)
		_r(img, lx - 1, gy - 3 - l, 9, 3, Color("#5a5650"))
	# 몸통 판금 (녹슨 초록빛) + 봉인
	_ornate(img, cx - 10, top + 10, 20, 26)
	_blend(img, cx - 10, top + 10, 20, 26, Color(0.25, 0.4, 0.15, 0.35))
	_r(img, cx - 1, top + 22, 2, 14, Color("#3a3634"))
	EnemyArt._ln(img, Vector2(cx - 5, top + 13), Vector2(cx + 3, top + 21), Color("#3a3634"))
	EnemyArt._ln(img, Vector2(cx + 3, top + 13), Vector2(cx - 5, top + 21), Color("#3a3634"))
	for sp in [[cx - 8, top + 12, 9], [cx + 6, top + 11, 10], [cx - 3, top + 24, 8], [cx + 3, top + 27, 9], [cx - 9, top + 30, 6]]:
		_seal(img, sp[0], sp[1], sp[2])
	# 어깨 + 팔
	_ornate(img, cx - 15, top + 9, 7, 7)
	_ornate(img, cx + 8, top + 9, 7, 7)
	_r(img, cx + 10, top + 16, 5, 13, Color("#b89a88"))  # 맨살 손
	_r(img, cx + 10, top + 28, 5, 3, Color("#9a7a6a"))
	# 네모 투구 (녹)
	_ornate(img, cx - 6, top - 4, 12, 14)
	_blend(img, cx - 6, top - 4, 12, 14, Color(0.25, 0.45, 0.15, 0.45))
	_r(img, cx - 4, top + 1, 9, 1, Color("#141010"))
	_r(img, cx - 4, top + 4, 9, 1, Color("#141010"))
	for k in 3:
		_r(img, cx - 3 + k * 3, top + 6, 1, 3, Color("#2a2622"))
	# 어깨의 작은 뱀 둘
	var wig := 1.0 if pose == "walk1" or pose == "rest1" else 0.0
	_snake(img, Vector2(cx - 12, top + 10), Vector2(cx - 20, top - 2 + wig), Vector2(cx - 15, top - 8), 2.5, 1.8, 0.0, 2.0)
	_snake(img, Vector2(cx + 11, top + 9), Vector2(cx + 20, top - 6 - wig), Vector2(cx + 24, top - 1), 2.5, 1.8, 0.0, 2.0)
	# 망토 밑의 큰 뱀: 땅을 따라 앞으로 뻗는다
	var base := Vector2(cx - 12, top + 18)
	var tab := {
		"raised": [Vector2(cx - 30, gy + 4), Vector2(cx + 22, top + 6), 4.0],
		"swing": [Vector2(cx - 6, gy + 6), Vector2(cx + 50, top + 26), 6.0],
		"swung": [Vector2(cx + 6, gy + 2), Vector2(cx + 48, gy - 8), 1.0],
	}
	var sp: Array = tab.get(pose, [Vector2(cx - 26, gy + 6), Vector2(cx + 30, gy - 10 - bob), 3.0])
	_snake(img, base, sp[0], sp[1], 3.0, 5.0, float(sp[2]), 4.0)
	if hurt:
		_r(img, cx - 4, top + 1, 9, 1, Color("#ffffff"))


# ───────────── 도서관 스테이지 1 (기술과학의 층) ─────────────
const CHEF := Color("#ece8e2")
const CHEF_SH := Color("#bdb8b0")
const CHEF_LN := Color("#7a7670")
const BLOOD := Color("#a0141c")
const BLOOD_DK := Color("#5a0a10")
const TRIM := Color("#d8b050")


## 흰 요리사 옷 위에 핏자국을 흩뿌린다 (항상 같은 무늬)
static func _blood_spots(img: Image, x: int, y: int, w: int, h: int, n: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for i in n:
		var px := x + rng.randi_range(0, w - 1)
		var py := y + rng.randi_range(0, h - 1)
		var c := BLOOD if rng.randf() < 0.65 else BLOOD_DK
		_p(img, px, py, c)
		if rng.randf() < 0.5:
			_p(img, px, py + 1, c)
		if rng.randf() < 0.3:
			_p(img, px + 1, py, BLOOD)


## 칼날: hand 에서 dir 방향으로 len 길이, wdt 폭 (perp 쪽으로)
static func _blade(img: Image, hand: Vector2, dir: Vector2, handle: int, length: int, wdt: int, steel: Color, edge: Color) -> void:
	var perp := Vector2(-dir.y, dir.x)
	for t in range(-handle, 0):  # 손잡이
		var q := hand + dir * t
		_p(img, int(round(q.x)), int(round(q.y)), Color("#2a1e18"))
		var q2 := q + perp
		_p(img, int(round(q2.x)), int(round(q2.y)), Color("#3a2a20"))
	for t in range(0, length):
		for s in range(0, wdt):
			var q: Vector2 = hand + dir * t + perp * s
			var c := steel
			if s == wdt - 1:
				c = edge
			elif s == 0:
				c = steel.darkened(0.25)
			if t > length * 0.55 and (t + s) % 3 == 0:
				c = BLOOD
			_p(img, int(round(q.x)), int(round(q.y)), c)


## 피에르: 긴 흰 머리, 피 묻은 흰 이중 단추 요리사 옷(금빛 깃·소매), 흰 바지, 갈색 구두,
## 오른손에 셰프 나이프, 왼손은 허리에 (사용자 제공 일러스트 참고, 코드로 그림)
static func _pierre(img: Image, pose: String) -> void:
	var gy := 56
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 4 + bob
	var cx := 22 + (-1 if hurt else 0)
	var skin := Color("#f0d8c8")
	var hair := Color("#f4f2ee")
	var hair_dk := Color("#c8c4c0")
	# 뒤로 늘어진 긴 흰 머리
	_r(img, cx - 6, top + 3, 12, 16, hair_dk)
	_r(img, cx - 5, top + 3, 10, 15, hair)
	# 다리 (흰 바지) + 갈색 구두
	for lx in [cx - 6, cx + 1]:
		var l := lift if lx == cx - 6 else 0
		_r(img, lx, top + 31, 5, gy - top - 34 - l, CHEF)
		_r(img, lx + 4, top + 31, 1, gy - top - 34 - l, CHEF_SH)
		_r(img, lx - 1, gy - 3 - l, 7, 3, Color("#6a3a1e"))
		_r(img, lx - 1, gy - 1 - l, 7, 1, Color("#3a1e0e"))
	_blood_spots(img, cx - 6, top + 32, 12, 14, 6, 11)
	# 요리사 옷 (이중 단추, 허벅지까지)
	_r(img, cx - 8, top + 12, 16, 21, CHEF)
	_r(img, cx + 6, top + 12, 2, 21, CHEF_SH)
	_r(img, cx - 8, top + 32, 16, 1, CHEF_LN)
	for k in 4:  # 두 줄 단추
		_p(img, cx - 2, top + 15 + k * 4, CHEF_LN)
		_p(img, cx + 3, top + 15 + k * 4, CHEF_LN)
	EnemyArt._ln(img, Vector2(cx - 3, top + 12), Vector2(cx + 5, top + 21), CHEF_SH)
	_blood_spots(img, cx - 8, top + 14, 16, 18, 13, 7)
	# 금빛 테 깃
	_r(img, cx - 4, top + 10, 8, 3, CHEF)
	_r(img, cx - 4, top + 12, 8, 1, TRIM)
	# 머리 (얼굴 + 앞머리)
	EnemyArt._ellipse(img, cx + 0.5, top + 5.5, 4.0, 4.5, skin)
	_r(img, cx - 4, top + 1, 9, 3, hair)
	_r(img, cx - 4, top + 3, 1, 7, hair)
	_r(img, cx + 4, top + 3, 1, 6, hair)
	_p(img, cx - 1, top + 6, Color("#3a2a2a"))
	_p(img, cx + 2, top + 6, Color("#3a2a2a"))
	_r(img, cx, top + 8, 2, 1, Color("#c06060"))  # 웃는 입
	if hurt:
		_r(img, cx - 2, top + 5, 6, 1, Color("#ffffff"))
	# 왼팔: 허리에 손 (팔꿈치가 바깥으로)
	EnemyArt._ln(img, Vector2(cx - 8, top + 14), Vector2(cx - 12, top + 21), CHEF, 2)
	EnemyArt._ln(img, Vector2(cx - 12, top + 21), Vector2(cx - 7, top + 26), CHEF, 2)
	_r(img, cx - 12, top + 20, 3, 2, TRIM)  # 소매 금테
	_r(img, cx - 8, top + 25, 3, 3, skin)
	# 오른팔 + 셰프 나이프
	var tab := {
		"raised": [Vector2(cx + 11, top + 4), Vector2(0.2, -1)],
		"swing": [Vector2(cx + 14, top + 16), Vector2(1, 0.15)],
		"swung": [Vector2(cx + 12, top + 26), Vector2(0.5, 1)],
	}
	var hp: Array = tab.get(pose, [Vector2(cx + 11, top + 28), Vector2(0.15, 1)])
	var hand: Vector2 = hp[0]
	var dir: Vector2 = (hp[1] as Vector2).normalized()
	var sh := Vector2(cx + 8, top + 14)
	EnemyArt._ln(img, sh, hand, CHEF, 2)
	_r(img, int(hand.x) - 2, int(hand.y) - 3, 4, 2, TRIM)
	_blade(img, hand + dir * 3, dir, 4, 12, 2, Color("#d8dce4"), Color("#ffffff"))
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 3, skin)


## 잭: 검은 긴 머리를 뒤로 묶고 수염, 어두운 피부, 피 묻은 흰 요리사 옷, 멜빵 달린 갈색 가죽 앞치마
## (점선 바느질·큰 주머니), 짙은 바지와 갈색 장화, 거대한 클리버 (사용자 제공 일러스트 참고, 코드로 그림)
static func _jack(img: Image, pose: String) -> void:
	var gy := 62
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 4 + bob
	var cx := 24 + (-1 if hurt else 0)
	var skin := Color("#8a5e48")
	var skin_dk := Color("#5e3e2e")
	var hair := Color("#1e1a1c")
	var apron := Color("#5e4a3c")
	var apron_dk := Color("#3e3028")
	# 묶은 긴 머리 (등 뒤)
	_r(img, cx - 5, top + 3, 3, 14, hair)
	# 다리 (짙은 바지) + 갈색 장화
	for lx in [cx - 7, cx + 1]:
		var l := lift if lx == cx - 7 else 0
		_r(img, lx, top + 34, 6, gy - top - 42 - l, Color("#34322e"))
		_r(img, lx - 1, gy - 9 - l, 8, 9, Color("#5a3a26"))
		_r(img, lx + 5, gy - 9 - l, 2, 8, Color("#3e2618"))
		_r(img, lx - 1, gy - 9 - l, 8, 1, Color("#7a5236"))
		_r(img, lx - 1, gy - 1 - l, 8, 1, Color("#2a1a10"))
		_blood_spots(img, lx - 1, gy - 8 - l, 8, 7, 2, 31 + lx)
	# 흰 요리사 옷 (상체, 앞치마 옆으로 보이는 자락)
	_r(img, cx - 9, top + 12, 18, 26, CHEF)
	_r(img, cx + 7, top + 12, 2, 26, CHEF_SH)
	_blood_spots(img, cx - 9, top + 12, 18, 24, 12, 5)
	_r(img, cx - 3, top + 10, 7, 3, CHEF)  # 깃
	_r(img, cx - 3, top + 12, 7, 1, CHEF_LN)
	# 갈색 가죽 앞치마 (가슴 ~ 무릎) + 멜빵
	_r(img, cx - 7, top + 15, 14, 27, apron)
	_r(img, cx + 5, top + 15, 2, 27, apron_dk)
	_r(img, cx - 7, top + 41, 14, 1, apron_dk)
	EnemyArt._ln(img, Vector2(cx - 6, top + 15), Vector2(cx - 5, top + 11), apron_dk)
	EnemyArt._ln(img, Vector2(cx + 6, top + 15), Vector2(cx + 5, top + 11), apron_dk)
	_p(img, cx - 6, top + 15, Color("#b8b0a0"))
	_p(img, cx + 6, top + 15, Color("#b8b0a0"))
	for y in range(top + 17, top + 41, 2):  # 점선 바느질
		_p(img, cx - 6, y, Color("#c8bca8"))
		_p(img, cx + 5, y, Color("#c8bca8"))
	for x in range(cx - 4, cx + 4, 2):  # 주머니
		_p(img, x, top + 28, Color("#c8bca8"))
		_p(img, x, top + 37, Color("#c8bca8"))
	for y in range(top + 28, top + 38, 2):
		_p(img, cx - 4, y, Color("#c8bca8"))
		_p(img, cx + 3, y, Color("#c8bca8"))
	_blood_spots(img, cx - 7, top + 30, 14, 11, 8, 9)
	for k in 3:  # 흘러내린 핏줄기
		_r(img, cx - 5 + k * 4, top + 34 + k, 1, 6 - k, BLOOD_DK)
	# 머리 (어두운 피부, 수염, 뒤로 넘긴 검은 머리)
	EnemyArt._ellipse(img, cx + 0.5, top + 5.5, 4.0, 5.0, skin)
	_r(img, cx - 4, top, 9, 3, hair)
	_r(img, cx - 4, top + 2, 2, 4, hair)
	_p(img, cx - 1, top + 5, Color("#1a1210"))
	_p(img, cx + 2, top + 5, Color("#1a1210"))
	_r(img, cx - 2, top + 8, 6, 2, skin_dk)  # 수염
	_r(img, cx - 1, top + 8, 3, 1, Color("#e8e0d8"))  # 웃는 이
	if hurt:
		_r(img, cx - 2, top + 5, 6, 1, Color("#ffffff"))
	# 클리버를 든 오른손 (+ 왼손은 칼날을 받친다, 평소 자세)
	var tab := {
		"raised": [Vector2(cx + 10, top + 2), Vector2(0.1, -1)],
		"swing": [Vector2(cx + 15, top + 16), Vector2(1, 0.25)],
		"swung": [Vector2(cx + 12, top + 28), Vector2(0.55, 1)],
	}
	var idle := not tab.has(pose)
	var hp: Array = tab.get(pose, [Vector2(cx + 4, top + 24), Vector2(-1, -0.25)])
	var hand: Vector2 = hp[0]
	var dir: Vector2 = (hp[1] as Vector2).normalized()
	# 왼팔
	var lh := Vector2(cx - 9, top + 22) if idle else Vector2(cx - 11, top + 28)
	EnemyArt._ln(img, Vector2(cx - 9, top + 14), lh, CHEF, 2)
	_r(img, int(lh.x) - 1, int(lh.y) - 1, 4, 3, Color("#5a3424"))  # 피 묻은 가죽 장갑
	# 오른팔
	EnemyArt._ln(img, Vector2(cx + 9, top + 14), hand, CHEF, 2)
	_blade(img, hand + dir * 2, dir, 4, 13, 7, Color("#a8a8a8"), Color("#e0e0e0"))
	_r(img, int(hand.x) - 2, int(hand.y) - 1, 4, 3, Color("#5a3424"))


# ───────────────────────── K사 드론 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 짙은 청록 장갑 몸통, 앞쪽 초록 렌즈, 위쪽 초록 표시등,
# 네 개의 회전날개(돌아가는 흐린 원판), 아래로 휜 네 개의 갈고리 다리. 오른쪽을 본다.

const DR_DK := Color("#0e1a20")
const DR_BODY := Color("#1e3a44")
const DR_MID := Color("#2e5866")
const DR_HI := Color("#4f8494")
const DR_GREEN := Color("#5aff3a")
const DR_GREEN_DK := Color("#2a9a1a")


## 반투명 타원 (회전날개의 흐린 원판)
static func _blend_ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color, phase: float) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var d := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry)
			if d.length() > 1.0:
				continue
			# 돌아가는 날개의 결: 각도에 따라 진하고 옅은 띠
			var band := 0.55 + 0.45 * sin(d.angle() * 2.0 + phase)
			var cc := Color(c, c.a * band * (0.6 + 0.4 * d.length()))
			img.set_pixel(x, y, img.get_pixel(x, y).blend(cc))


static func _drone_claw(img: Image, root: Vector2, tip: Vector2, bend: float) -> void:
	var mid := (root + tip) * 0.5 + Vector2(bend, 0)
	for pass_i in 2:  # 먼저 어두운 외곽, 그 위에 몸 색
		for i in 24:
			var t := i / 23.0
			var q := _bez(root, mid, tip, t)
			var r := lerpf(2.0, 0.5, t) + (0.7 if pass_i == 0 else 0.0)
			EnemyArt._ellipse(img, q.x, q.y, r, r, DR_DK if pass_i == 0 else (DR_MID if t < 0.35 else DR_BODY))
	_p(img, int(tip.x), int(tip.y), DR_DK)


static func _k_drone(img: Image, pose: String) -> void:
	var bob := {"rest1": 1, "walk1": -1, "raised": -1, "hurt": 2}.get(pose, 0) as int
	var hurt := pose == "hurt"
	var top := 14 + bob
	var phase := {"rest0": 0.0, "rest1": 1.6, "walk1": 0.8, "raised": 2.4, "swing": 3.2, "swung": 4.0, "hurt": 4.8}.get(pose, 0.0) as float
	var tilt := 1 if hurt else 0  # 맞으면 앞이 살짝 들림
	# 뒤쪽 회전날개 둘 (기둥 + 흐린 원판)
	for rx: int in [16, 42]:
		_r(img, rx - 1, top - 5, 3, 6, DR_DK)
		_r(img, rx, top - 5, 1, 6, DR_MID)
	_blend_ellipse(img, 16, top - 6, 13, 3.2, Color("#2a3234", 0.85), phase)
	_blend_ellipse(img, 42, top - 7, 13, 3.2, Color("#b8b8b8", 0.7), phase + 1.0)
	# 갈고리 다리 넷 (뒤 둘은 어둡게)
	_drone_claw(img, Vector2(16, top + 11), Vector2(14, top + 27), -5)
	_drone_claw(img, Vector2(37, top + 11), Vector2(36, top + 28), -5)
	_drone_claw(img, Vector2(23, top + 12), Vector2(20, top + 31), -6)
	_drone_claw(img, Vector2(44, top + 12 - tilt), Vector2(42, top + 32 - tilt), -6)
	# 몸통: 각진 상자 (아래 어둡고 위 밝은 판)
	_r(img, 9, top + 1, 38, 12, DR_BODY)
	_r(img, 9, top + 1, 38, 1, DR_DK)
	_r(img, 9, top + 12, 38, 1, DR_DK)
	_r(img, 9, top + 1, 1, 12, DR_DK)
	_r(img, 11, top + 2, 34, 3, DR_MID)
	_r(img, 12, top + 2, 30, 1, DR_HI)
	_r(img, 12, top + 8, 32, 1, DR_DK)  # 장갑판 이음새
	for x in [18, 27, 36]:
		_r(img, x, top + 6, 1, 6, DR_DK)
	# 위 판의 초록 표시등
	_r(img, 22, top + 2, 8, 1, DR_GREEN)
	_r(img, 32, top + 2, 4, 1, DR_GREEN_DK)
	# 앞머리 (둥근 렌즈 덮개)
	EnemyArt._ellipse(img, 48.5, top + 7.0 - tilt, 6.0, 6.5, DR_BODY)
	EnemyArt._ellipse(img, 49.0, top + 6.0 - tilt, 4.5, 4.0, DR_MID)
	_r(img, 44, top + 1 - tilt, 2, 12, DR_DK)
	# 렌즈: 예고·공격 때 더 밝게
	var lit := pose in ["raised", "swing", "swung"]
	var lens := Color("#3a8a2a") if hurt else DR_GREEN
	EnemyArt._ellipse(img, 50.5, top + 7.0 - tilt, 3.0, 3.0, DR_DK)
	EnemyArt._ellipse(img, 50.5, top + 7.0 - tilt, 2.2, 2.2, lens)
	_p(img, 50, top + 6 - tilt, Color("#e8ffd8") if not hurt else lens)
	if lit:
		_blend(img, 47, top + 4 - tilt, 8, 7, Color(DR_GREEN, 0.35))
		_p(img, 54, top + 7 - tilt, Color("#d8ffc8"))
		if pose == "swing":
			_blend(img, 55, top + 5 - tilt, 8, 5, Color(DR_GREEN, 0.45))
	# 옆의 작은 초록 점등
	_p(img, 11, top + 4, DR_GREEN)
	_p(img, 42, top + 10, DR_GREEN)
	# 앞쪽 회전날개 둘 (몸통 위에 겹침)
	for rx: int in [24, 50]:
		_r(img, rx - 1, top - 3, 3, 4, DR_DK)
	_blend_ellipse(img, 24, top - 3, 14, 3.6, Color("#c8c8c8", 0.8), phase + 2.0)
	_blend_ellipse(img, 50, top - 4, 13, 3.4, Color("#232a2c", 0.85), phase + 3.0)
	if hurt:  # 맞음: 장갑에 흰 섬광
		_r(img, 20, top + 4, 6, 1, Color("#ffffff"))


# ───────────────────────── 해킹당한 K사 재생 드론 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 둥근 짙은 청록 몸통 + 뒤의 네모난 등짐, 앞의 초록 고리 렌즈, 'K' 표시,
# 몸 곳곳의 초록 세모 표시등, 아래로 늘어진 팔 끝의 집게, 등짐에서 팔로 이어진 검은 줄. 오른쪽을 본다.

## 초록 세모 표시등 (위를 가리킴)
static func _tri_up(img: Image, x: int, y: int) -> void:
	_p(img, x, y, DR_GREEN)
	_r(img, x - 1, y + 1, 3, 1, DR_GREEN)


static func _syringe(img: Image, base: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for i in 8:  # 통 (초록 액체)
		var q := base + d * i
		_p(img, int(q.x), int(q.y), Color("#d8e8e0") if i in [0, 7] else DR_GREEN)
		var q2 := q + n
		_p(img, int(q2.x), int(q2.y), Color("#a8c0b8") if i in [0, 7] else DR_GREEN_DK)
	for i in 3:  # 바늘
		var q := base + d * (8 + i)
		_p(img, int(q.x), int(q.y), Color("#e8f0f0"))


static func _k_regen_drone(img: Image, pose: String) -> void:
	var bob := {"rest1": 1, "walk1": -1, "raised": -1, "hurt": 1}.get(pose, 0) as int
	var hurt := pose == "hurt"
	var cx := 22
	var cy := 26 + bob
	# 뒤의 등짐 (네모 상자) + 세모 표시등
	_r(img, cx + 1, cy - 22, 15, 22, DR_DK)
	_r(img, cx + 2, cy - 21, 13, 20, DR_BODY)
	_r(img, cx + 2, cy - 21, 13, 2, DR_MID)
	_r(img, cx + 13, cy - 19, 2, 18, DR_DK)
	_tri_up(img, cx + 8, cy - 16)
	# 등짐에서 오른팔로 이어지는 검은 줄
	for i in 48:
		var t := i / 47.0
		var q := _bez(Vector2(cx + 15, cy - 4), Vector2(cx + 24, cy + 8), Vector2(cx + 18, cy + 20), t)
		_p(img, int(q.x), int(q.y), Color("#121618"))
		_p(img, int(q.x) + 1, int(q.y), Color("#121618"))
	# 둥근 몸통 (외곽 → 몸 → 위쪽 빛)
	EnemyArt._ellipse(img, cx + 0.5, cy + 0.5, 14.5, 14.0, DR_DK)
	EnemyArt._ellipse(img, cx + 0.5, cy + 0.5, 13.3, 12.8, DR_BODY)
	EnemyArt._ellipse(img, cx - 2.0, cy - 4.0, 8.0, 6.0, DR_MID)
	EnemyArt._ellipse(img, cx - 4.0, cy - 7.0, 3.0, 2.0, DR_HI)
	_r(img, cx - 12, cy + 3, 26, 1, DR_DK)  # 몸통 이음새
	# 오른쪽 어깨 둥근 덮개
	EnemyArt._ellipse(img, cx + 11.5, cy - 6.5, 5.0, 4.5, DR_DK)
	EnemyArt._ellipse(img, cx + 11.5, cy - 7.0, 4.0, 3.5, DR_MID)
	# 'K' 표시 (작은 연두 획) + 밑줄
	var kx := cx - 7
	var ky := cy - 10
	_r(img, kx, ky, 1, 5, LIME)
	_p(img, kx + 1, ky + 2, LIME)
	_p(img, kx + 2, ky + 1, LIME)
	_p(img, kx + 3, ky, LIME)
	_p(img, kx + 2, ky + 3, LIME)
	_p(img, kx + 3, ky + 4, LIME)
	_r(img, kx - 1, ky + 6, 6, 1, LIME_DK)
	# 초록 고리 렌즈
	var lc := Vector2(cx + 1, cy + 4)
	var lens := Color("#3a8a2a") if hurt else DR_GREEN
	EnemyArt._ellipse(img, lc.x + 0.5, lc.y + 0.5, 5.0, 5.0, DR_DK)
	EnemyArt._ellipse(img, lc.x + 0.5, lc.y + 0.5, 4.0, 4.0, lens)
	EnemyArt._ellipse(img, lc.x + 0.5, lc.y + 0.5, 2.6, 2.6, DR_DK)
	_r(img, int(lc.x) - 1, int(lc.y) - 1, 2, 2, lens)
	if pose in ["raised", "swing"]:
		_blend(img, int(lc.x) - 5, int(lc.y) - 5, 11, 11, Color(DR_GREEN, 0.25))
	_tri_up(img, cx + 1, cy - 4)
	_tri_up(img, cx + 9, cy + 1)
	_tri_up(img, cx + 1, cy + 11)
	# 왼팔: 아래로 늘어진 관절 팔 + 집게
	_r(img, cx - 9, cy + 12, 4, 10, DR_DK)
	_r(img, cx - 8, cy + 12, 2, 10, DR_BODY)
	_r(img, cx - 8, cy + 18, 2, 1, DR_GREEN)
	var gp := Vector2(cx - 9, cy + 26)
	EnemyArt._ellipse(img, gp.x, gp.y, 3.0, 3.0, DR_DK)
	EnemyArt._ellipse(img, gp.x, gp.y - 0.5, 2.0, 2.0, DR_MID)
	for k in 4:  # 집게 발가락
		var a := PI * (0.15 + 0.23 * k)
		var e := gp + Vector2(cos(a), sin(a)) * 6.0 + Vector2(0, 1)
		EnemyArt._ln(img, gp + Vector2(cos(a), sin(a)) * 2.5, e, Color("#121618"), 2)
	# 오른팔 (던지는 팔): 자세에 따라 각도가 바뀐다
	var sh := Vector2(cx + 14, cy + 6)
	var arm_d: Vector2 = ({"raised": Vector2(0.3, -1), "swing": Vector2(1, -0.1), "swung": Vector2(0.8, 0.7)}.get(pose, Vector2(0.15, 1)) as Vector2).normalized()
	var hand := sh + arm_d * 12.0
	EnemyArt._ln(img, sh, hand, DR_DK, 2)
	EnemyArt._ln(img, sh + Vector2(1, 0), hand + Vector2(1, 0), DR_BODY)
	EnemyArt._ln(img, sh + Vector2(2, 0), hand + Vector2(2, 0), DR_DK)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 4, 3, DR_DK)
	_r(img, int(hand.x), int(hand.y), 2, 1, DR_GREEN)
	if pose in ["rest0", "rest1", "walk1", "raised"]:  # 주사를 쥐고 있다 (던진 뒤엔 빈손)
		var sd := arm_d if pose == "raised" else Vector2(0.2, 1).normalized()
		_syringe(img, hand + sd * 2.0, sd)
	if hurt:
		_r(img, cx - 5, cy - 2, 6, 1, Color("#ffffff"))


# ───────────────────────── 완성된 철공 기계 로봇 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 녹슨 황동빛 기둥 몸통, 가운데 주황으로 빛나는 창, 맨 위의 검은 쇠공 머리,
# 아래의 드릴, 굵은 관절과 검은 줄이 달린 거미 다리 넷. 공격 때 기둥째 앞으로 숙여 머리로 내려찍는다.

const IM_DK := Color("#16130e")
const IM_METAL := Color("#5e5238")
const IM_MID := Color("#7e6e4a")
const IM_HI := Color("#a8966a")
const IM_RUST := Color("#4a3622")
const IM_ORANGE := Color("#ffa83a")
const IM_BALL := Color("#2a2620")


static func _im_box(img: Image, c: Vector2, d: Vector2, along: int, half: int, col: Color) -> void:
	# 기울어진 기둥 토막: 중심선 c 에서 d 방향으로 along 만큼, 폭 2*half
	var n := Vector2(-d.y, d.x)
	for i in along:
		for j in range(-half, half + 1):
			var q := c + d * i + n * j
			var cc := col
			if absi(j) == half:
				cc = IM_DK
			elif j == -half + 1:
				cc = col.lightened(0.18)
			_p(img, int(round(q.x)), int(round(q.y)), cc)


static func _im_leg(img: Image, hip: Vector2, knee: Vector2, foot: Vector2) -> void:
	_im_box(img, hip, (knee - hip).normalized(), int((knee - hip).length()), 1, IM_METAL)
	var d := (foot - knee).normalized()
	var n := int((foot - knee).length())
	for i in n:  # 정강이: 굵게 시작해 발끝으로 뾰족하게
		var q := knee + d * i
		var hw := 1 if i < n * 0.7 else 0
		for jj in range(-hw - 1, hw + 2):
			var c := IM_DK if absi(jj) == hw + 1 else (IM_MID if jj == -hw else IM_METAL)
			_p(img, int(round(q.x + jj)), int(round(q.y)), c)
	_r(img, int(knee.x) - 3, int(knee.y) - 3, 7, 6, IM_DK)  # 무릎 관절 상자
	_r(img, int(knee.x) - 2, int(knee.y) - 2, 5, 4, IM_MID)
	_r(img, int(knee.x) - 2, int(knee.y) - 2, 5, 1, IM_HI)
	for i in 12:  # 검은 줄 (엉덩이 → 무릎 아래로 늘어짐)
		var t := i / 11.0
		var q := _bez(hip + Vector2(0, 3), (hip + knee) * 0.5 + Vector2(0, 7), knee + Vector2(0, 3), t)
		_p(img, int(q.x), int(q.y), IM_DK)
	_p(img, int(foot.x), int(foot.y), IM_HI)


static func _iron_machine(img: Image, pose: String) -> void:
	var hurt := pose == "hurt"
	var bob := {"rest1": 1, "walk1": -1}.get(pose, 0) as int
	var base := Vector2(50, 60 + bob)  # 다리가 모이는 몸통 아래쪽 (드릴 위)
	var lift := 1 if pose == "walk1" else 0
	# 다리 넷 (뒤 둘 먼저, 앞 둘 나중)
	_im_leg(img, base + Vector2(-6, -4), base + Vector2(-14, -11), base + Vector2(-17, 21 - lift))
	_im_leg(img, base + Vector2(6, -4), base + Vector2(14, -11), base + Vector2(17, 21))
	_im_leg(img, base + Vector2(-8, -2), base + Vector2(-22, -5), base + Vector2(-30, 23))
	_im_leg(img, base + Vector2(8, -2), base + Vector2(22, -5), base + Vector2(30, 23 - lift))
	# 아래 몸통 상자 + 드릴
	_r(img, int(base.x) - 7, int(base.y) - 7, 14, 9, IM_DK)
	_r(img, int(base.x) - 6, int(base.y) - 6, 12, 7, IM_METAL)
	_r(img, int(base.x) - 6, int(base.y) - 6, 12, 1, IM_HI)
	_r(img, int(base.x) - 6, int(base.y) - 2, 12, 1, IM_RUST)
	for k in 6:  # 드릴 (점점 가늘게, 나선 무늬)
		var w := 6 - k
		_r(img, int(base.x) - w / 2 - 1, int(base.y) + 2 + k * 2, w + 2, 2, IM_DK if k % 2 else IM_MID)
	_p(img, int(base.x) - 1, int(base.y) + 14, IM_DK)
	# 기둥 각도: 평소 곧게, 예고 때 뒤로 젖히고, 공격 때 앞으로 숙여 내려찍는다
	var ang := {"raised": -0.45, "swing": 0.9, "swung": 1.35, "hurt": -0.15}.get(pose, 0.0) as float
	var up := Vector2(sin(ang), -cos(ang))
	var pivot := base + Vector2(0, -7)
	# 목 (가는 축) → 주황 창 칸 → 위 기둥 → 쇠공 머리
	_im_box(img, pivot, up, 4, 2, IM_METAL)
	var c1 := pivot + up * 4
	_im_box(img, c1, up, 9, 5, IM_METAL)
	# 주황으로 빛나는 창 두 줄
	var n := Vector2(-up.y, up.x)
	for row in [2, 5]:
		for j in range(-3, 4):
			var q: Vector2 = c1 + up * row + n * j
			_p(img, int(round(q.x)), int(round(q.y)), IM_ORANGE if not hurt else Color("#a86a2a"))
			var q2: Vector2 = c1 + up * (row + 1) + n * j
			_p(img, int(round(q2.x)), int(round(q2.y)), Color("#c86a1a"))
	var c2 := c1 + up * 9
	_im_box(img, c2, up, 14, 4, IM_MID)
	for row in [4, 9]:  # 판 이음새
		for j in range(-3, 4):
			var q: Vector2 = c2 + up * row + n * j
			_p(img, int(round(q.x)), int(round(q.y)), IM_RUST)
	var c3 := c2 + up * 14
	_im_box(img, c3, up, 2, 2, IM_DK)
	var head := c3 + up * 9
	EnemyArt._ellipse(img, head.x, head.y, 8.5, 8.5, IM_DK)
	EnemyArt._ellipse(img, head.x, head.y, 7.5, 7.5, IM_BALL)
	EnemyArt._ellipse(img, head.x - 2.0, head.y - 2.5, 3.5, 3.0, Color("#4a4232"))
	_p(img, int(head.x) - 3, int(head.y) - 4, Color("#8a7a58"))
	for k in 5:  # 긁힌 자국
		_p(img, int(head.x) - 2 + k, int(head.y) + 1 + (k % 2), Color("#3a3428"))
	if pose == "swung":  # 내려찍은 자리: 먼지
		_blend(img, int(head.x) - 8, int(head.y) + 5, 16, 3, Color(0.7, 0.6, 0.45, 0.5))
	if hurt:
		_r(img, int(c2.x) - 2, int(c2.y) - 6, 5, 1, Color("#ffffff"))


# ───────────────────────── 완성된 톱니 기계 로봇 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 녹슨 무한궤도 차체, 목 위의 네모 머리(주황 창, 안테나),
# 관절 팔 끝의 둥근 톱날(검은 톱니). 오른쪽을 본다. 공격 때 팔을 뻗어 돌아가는 톱으로 간다.

static func _saw_blade(img: Image, c: Vector2, r: float, phase: float) -> void:
	for k in 12:  # 검은 톱니 (뒤로 휜 세모)
		var a := TAU * k / 12.0 + phase
		var tip := c + Vector2(cos(a + 0.12), sin(a + 0.12)) * (r + 4.0)
		for m in 4:
			var b := c + Vector2(cos(a - 0.1 + m * 0.07), sin(a - 0.1 + m * 0.07)) * r
			EnemyArt._ln(img, b, tip, IM_DK)
	EnemyArt._ellipse(img, c.x, c.y, r + 0.5, r + 0.5, IM_DK)
	EnemyArt._ellipse(img, c.x, c.y, r - 0.5, r - 0.5, Color("#8a7a4a"))
	EnemyArt._ellipse(img, c.x - 1.0, c.y - 1.0, r - 2.5, r - 2.5, Color("#a8965e"))
	EnemyArt._ellipse(img, c.x, c.y, r - 4.5, r - 4.5, Color("#6e5e38"))
	EnemyArt._ellipse(img, c.x, c.y, 2.2, 2.2, IM_DK)
	for k in 3:  # 볼트
		var a := TAU * k / 3.0 + phase * 0.5
		_p(img, int(c.x + cos(a) * (r - 3.5)), int(c.y + sin(a) * (r - 3.5)), IM_DK)


static func _saw_machine(img: Image, pose: String) -> void:
	var hurt := pose == "hurt"
	var bob := {"rest1": 1, "walk1": 1}.get(pose, 0) as int
	var gy := 72
	var tx := 46  # 차체 가운데 (그림 한가운데 근처: 발 위치 기준)
	# 무한궤도 (좌우 두 줄이 겹쳐 보임)
	_r(img, tx - 20, gy - 18, 40, 18, IM_DK)
	_r(img, tx - 19, gy - 17, 38, 16, Color("#3a2e1e"))
	var shift := 2 if pose in ["walk1", "swing"] else 0
	for x in range(tx - 18 + shift, tx + 18, 4):  # 궤도 판
		_r(img, x, gy - 17, 2, 16, IM_RUST)
		_r(img, x, gy - 17, 2, 1, IM_MID)
	_r(img, tx - 19, gy - 10, 38, 1, IM_DK)
	for wx in [tx + 12, tx + 16]:  # 앞쪽 톱니바퀴
		EnemyArt._ellipse(img, wx, gy - 5, 2.5, 2.5, IM_DK)
		_p(img, wx, gy - 5, IM_HI)
	# 차체 (사다리꼴 상자) + 배기관
	_r(img, tx + 10, gy - 32 + bob, 3, 12, IM_DK)
	for y in range(gy - 30 + bob, gy - 17):
		var inset := (gy - 17 - y) / 3
		_r(img, tx - 16 + inset, y, 32 - inset * 2, 1, IM_METAL)
		_p(img, tx - 16 + inset, y, IM_DK)
		_p(img, tx + 15 - inset, y, IM_DK)
	_r(img, tx - 12, gy - 30 + bob, 24, 1, IM_DK)
	for y in [gy - 27 + bob, gy - 23 + bob, gy - 19]:  # 판 줄무늬·녹
		_r(img, tx - 12, y, 24, 1, IM_RUST)
	_r(img, tx - 4, gy - 24 + bob, 8, 7, IM_MID)
	_r(img, tx - 4, gy - 24 + bob, 8, 1, IM_HI)
	# 목 + 네모 머리 (주황 창, 안테나)
	var hy := gy - 46 + bob
	_r(img, tx - 2, hy + 12, 5, 6, IM_DK)
	_r(img, tx - 1, hy + 12, 3, 6, IM_METAL)
	_r(img, tx - 8, hy, 17, 13, IM_DK)
	_r(img, tx - 7, hy + 1, 15, 11, IM_MID)
	_r(img, tx - 7, hy + 1, 15, 1, IM_HI)
	_r(img, tx + 6, hy + 1, 2, 11, IM_METAL)
	_r(img, tx - 1, hy + 3, 4, 7, IM_DK)
	for y in range(hy + 4, hy + 9, 2):
		_r(img, tx, y, 2, 1, IM_ORANGE if not hurt else Color("#a86a2a"))
	_r(img, tx - 5, hy + 12, 11, 1, IM_ORANGE if not hurt else Color("#a86a2a"))
	_r(img, tx + 7, hy - 8, 1, 9, IM_DK)  # 안테나
	_r(img, tx - 16, hy - 2, 9, 12, IM_DK)  # 뒤의 어깨 상자
	_r(img, tx - 15, hy - 1, 7, 10, IM_METAL)
	_r(img, tx - 15, hy - 1, 7, 1, IM_HI)
	# 팔: 어깨 → 팔꿈치 → 톱날 (자세에 따라)
	var sh := Vector2(tx + 8, hy + 8)
	var tab := {
		"raised": [Vector2(tx + 14, hy - 2), Vector2(tx + 22, hy - 10)],
		"swing": [Vector2(tx + 22, hy + 6), Vector2(tx + 40, hy + 10)],
		"swung": [Vector2(tx + 20, hy + 12), Vector2(tx + 36, hy + 22)],
	}
	var pts: Array = tab.get(pose, [Vector2(tx + 18, hy + 10), Vector2(tx + 32, hy + 16)])
	var el: Vector2 = pts[0]
	var hand: Vector2 = pts[1]
	_im_box(img, sh, (el - sh).normalized(), int((el - sh).length()), 2, IM_METAL)
	_im_box(img, el, (hand - el).normalized(), int((hand - el).length()), 2, IM_MID)
	_r(img, int(el.x) - 2, int(el.y) - 2, 5, 5, IM_DK)
	_r(img, int(el.x) - 1, int(el.y) - 1, 3, 3, IM_METAL)
	var phase := {"rest0": 0.0, "rest1": 0.1, "walk1": 0.2, "raised": 0.3, "swing": 1.1, "swung": 1.9, "hurt": 0.0}.get(pose, 0.0) as float
	var blade := hand + (hand - el).normalized() * 6.0
	_saw_blade(img, blade, 9.0, phase)
	if pose in ["swing", "swung"]:  # 갈리는 불꽃
		for k in 4:
			_p(img, int(blade.x) + 7 + k, int(blade.y) + 3 + (k % 2) * 2, Color("#ffd870"))
	if hurt:
		_r(img, tx - 6, hy + 4, 4, 1, Color("#ffffff"))


# ───────────────────────── 베테랑 장미스패너 공방 해결사 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 뒤로 넘긴 검은 머리, 감은 듯한 눈, 자주색 가죽 재킷(흰 박음질), 검은 목폴라,
# 자주색 바지, 흰 끈 검은 운동화, 톱니바퀴가 박힌 거대한 망치(긴 손잡이, 붉은 감개). 오른쪽을 본다.

const RS_JACKET := Color("#5a2438")
const RS_JACKET_DK := Color("#3a1424")
const RS_STITCH := Color("#d8c8d0")
const RS_SKIN := Color("#d8c8b0")


static func _rs_hammer(img: Image, grip: Vector2, d: Vector2) -> void:
	# 손잡이: grip 에서 뒤로 8, 앞으로 22 → 앞 끝에 망치 머리 (d 에 수직으로 긴 상자)
	var n := Vector2(-d.y, d.x)
	for i in range(-8, 23):
		var q := grip + d * i
		_p(img, int(round(q.x)), int(round(q.y)), IM_DK)
		var q2 := q + n
		_p(img, int(round(q2.x)), int(round(q2.y)), Color("#3a3a3a") if not i in [-6, -5, 2, 3] else Color("#a03a2a"))
	var hc := grip + d * 26  # 망치 머리 가운데
	for a in range(-4, 5):
		for b in range(-10, 11):
			var q := hc + d * a + n * b
			var c := IM_METAL
			if absi(a) == 4 or absi(b) == 10:
				c = IM_DK
			elif a == -3:
				c = IM_HI
			elif (a + b) % 5 == 0:
				c = IM_RUST
			_p(img, int(round(q.x)), int(round(q.y)), c)
	for g: int in [-5, 4]:  # 박힌 톱니바퀴 둘
		var gc := hc + n * g
		EnemyArt._ellipse(img, gc.x, gc.y, 2.6, 2.6, Color("#8a6a3a"))
		_p(img, int(gc.x), int(gc.y), IM_DK)
	for b: int in [-8, -3, 2, 7]:  # 바닥면 리벳
		var q := hc + d * 4 + n * b
		_p(img, int(round(q.x)), int(round(q.y)), IM_HI)


## 톱날 검 (떨고있는 해결사): 긴 검은 체인톱 날, 가장자리 톱니, 가운데 금빛 홈
static func _rs_chainsaw(img: Image, grip: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for i in range(-5, 3):  # 손잡이
		var q := grip + d * i
		_p(img, int(round(q.x)), int(round(q.y)), IM_DK)
	for a in range(-3, 4):  # 날밑 상자
		for b in range(-4, 5):
			var q := grip + d * (3 + a * 0.5) + n * b
			_p(img, int(round(q.x)), int(round(q.y)), Color("#2a2a2e"))
	for i in range(5, 36):  # 날
		for b in range(-3, 4):
			var q := grip + d * i + n * b
			var c := Color("#1c1c20")
			if absi(b) == 3:
				c = IM_DK if (i % 2) else Color("#4a4a50")  # 톱니
			elif b == 0 and i > 7 and i < 33:
				c = Color("#8a6a3a")  # 금빛 홈
			_p(img, int(round(q.x)), int(round(q.y)), c)
	var tip := grip + d * 36
	_p(img, int(round(tip.x)), int(round(tip.y)), IM_DK)


static func _rose_spanner(img: Image, pose: String, shaky: bool) -> void:
	var gy := 60
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 8 + bob
	var cx := 40 + (-1 if hurt else 0)
	if shaky:  # 떨고있다: 프레임마다 좌우로 1픽셀씩 흔들림
		cx += {"rest0": -1, "rest1": 1, "walk1": -1, "raised": 1, "swing": 0, "swung": 1}.get(pose, 0) as int
	# 다리 (자주 바지) + 검은 운동화
	for lx in [cx - 6, cx + 1]:
		var l := lift if lx == cx - 6 else 0
		_r(img, lx, top + 30, 5, gy - top - 33 - l, RS_JACKET if lx > cx else RS_JACKET_DK)
		_r(img, lx - 1, gy - 3 - l, 7, 3, Color("#1a1a1e"))
		_r(img, lx, gy - 3 - l, 3, 1, Color("#e8e8e8"))
		_r(img, lx - 1, gy - 1 - l, 7, 1, Color("#e8e8e8"))
	# 몸통: 검은 목폴라 + 자주 재킷(앞섶 열림, 흰 박음질), 대각선 가방끈
	_r(img, cx - 8, top + 12, 16, 19, RS_JACKET)
	_r(img, cx + 6, top + 12, 2, 19, RS_JACKET_DK)
	_r(img, cx - 2, top + 11, 5, 19, Color("#16161a"))
	EnemyArt._ln(img, Vector2(cx - 3, top + 12), Vector2(cx - 3, top + 29), RS_STITCH)
	EnemyArt._ln(img, Vector2(cx + 3, top + 12), Vector2(cx + 3, top + 29), RS_STITCH)
	_r(img, cx - 8, top + 30, 16, 1, RS_STITCH)
	EnemyArt._ln(img, Vector2(cx + 6, top + 13), Vector2(cx - 6, top + 25), Color("#6a4a2a"))
	# 머리: 감은 눈, 뒤로 넘긴 검은 머리
	EnemyArt._ellipse(img, cx + 0.5, top + 5.5, 4.5, 5.0, RS_SKIN)
	_r(img, cx - 4, top, 10, 3, Color("#141418"))
	_r(img, cx - 5, top + 1, 3, 6, Color("#141418"))
	_r(img, cx - 1, top + 6, 2, 1, Color("#5a4a40"))
	_r(img, cx + 2, top + 6, 2, 1, Color("#5a4a40"))
	_r(img, cx - 2, top + 10, 6, 2, Color("#16161a"))  # 목폴라 깃
	if shaky:  # 눈을 덮는 앞머리, 입을 가린 검은 마스크
		_r(img, cx - 4, top + 2, 8, 4, Color("#141418"))
		_r(img, cx + 3, top + 2, 2, 5, Color("#141418"))
		_r(img, cx - 3, top + 7, 8, 4, Color("#16161a"))
		_p(img, cx + 2, top + 6, Color("#e8d8c8"))  # 앞머리 사이로 보이는 눈
	if hurt:
		_r(img, cx - 2, top + 5, 6, 1, Color("#ffffff"))
	if shaky:  # 톱날 검: 평소 앞쪽 아래로 늘어뜨린다
		var tb := {
			"raised": [Vector2(cx, top + 14), Vector2(-1, -0.45)],
			"swing": [Vector2(cx + 10, top + 16), Vector2(1, -0.1)],
			"swung": [Vector2(cx + 10, top + 22), Vector2(1, 0.45)],
		}
		var sp: Array = tb.get(pose, [Vector2(cx + 6, top + 26), Vector2(1, 0.9)])
		var sg: Vector2 = sp[0]
		var sd: Vector2 = (sp[1] as Vector2).normalized()
		EnemyArt._ln(img, Vector2(cx + 7, top + 14), sg, RS_JACKET, 2)
		EnemyArt._ln(img, Vector2(cx - 7, top + 14), sg - sd * 4, RS_JACKET_DK, 2)
		_rs_chainsaw(img, sg, sd)
		_r(img, int(sg.x) - 1, int(sg.y) - 1, 3, 3, Color("#16161a"))
		if pose in ["swing", "swung"]:  # 갈리는 불꽃
			var tip := sg + sd * 30
			for k in 4:
				_p(img, int(tip.x) + k, int(tip.y) - 4 + k * 2, Color("#ffd870"))
		return
	# 망치: 자세별 쥔 손 위치와 방향
	var tab := {
		"raised": [Vector2(cx - 2, top + 14), Vector2(-1, -0.35)],
		"swing": [Vector2(cx + 10, top + 12), Vector2(1, -0.35)],
		"swung": [Vector2(cx + 10, top + 22), Vector2(1, 0.55)],
	}
	var hp: Array = tab.get(pose, [Vector2(cx + 8, top + 24), Vector2(1, 0.75)])
	var grip: Vector2 = hp[0]
	var d: Vector2 = (hp[1] as Vector2).normalized()
	# 두 팔 (재킷 소매 + 검은 장갑)
	EnemyArt._ln(img, Vector2(cx + 7, top + 14), grip, RS_JACKET, 2)
	EnemyArt._ln(img, Vector2(cx - 7, top + 14), grip - d * 5, RS_JACKET_DK, 2)
	_rs_hammer(img, grip, d)
	_r(img, int(grip.x) - 1, int(grip.y) - 1, 3, 3, Color("#16161a"))
	var g2 := grip - d * 5
	_r(img, int(g2.x) - 1, int(g2.y) - 1, 3, 3, Color("#16161a"))
	if pose == "swung":
		var hc := grip + d * 26
		_blend(img, int(hc.x) - 10, int(hc.y) + 3, 20, 3, Color(0.85, 0.75, 0.4, 0.5))


# ───────────────────────── 장미스패너 공방 대표 니코 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 회색 단발, 진홍 긴 코트(주황 테·안쪽 장미 무늬 자리), 회색 셔츠, 검은 바지·구두,
# 끝이 벌어진 톱니 스패너(연두 빛 전구)가 달린 긴 지팡이, 손잡이에서 늘어진 검은 줄. 오른쪽을 본다.

const NK_COAT := Color("#8a1a34")
const NK_COAT_DK := Color("#5a0e22")
const NK_TRIM := Color("#e88a3a")
const NK_HAIR := Color("#9a9a9e")
const NK_HAIR_DK := Color("#6a6a70")
const NK_SHIRT := Color("#8a8a90")


static func _nk_spanner(img: Image, grip: Vector2, d: Vector2) -> void:
	# 손잡이 (grip 에서 뒤로 14, 앞으로 22, 붉은 갈색 나무 + 검은 감개) → 앞 끝에 벌어진 스패너 머리
	var n := Vector2(-d.y, d.x)
	for i in range(-14, 23):
		var q := grip + d * i
		_p(img, int(round(q.x)), int(round(q.y)), Color("#6a2a1e") if i % 7 != 0 else IM_DK)
		var q2 := q + n
		_p(img, int(round(q2.x)), int(round(q2.y)), Color("#8a3a26") if i % 7 != 0 else IM_DK)
	var base := grip + d * 22
	for a in range(0, 6):  # 목 상자
		for b in range(-3, 5):
			var q := base + d * a + n * b
			_p(img, int(round(q.x)), int(round(q.y)), IM_DK if absi(b) == 3 or b == 4 or a == 0 else Color("#4a4640"))
	for side: int in [-1, 1]:  # 벌어진 두 집게 (바깥쪽에 톱니)
		for a in range(5, 17):
			var spread := side * (3 + (a - 5) * 0.25)
			for w in range(0, 3):
				var q := base + d * a + n * (spread + side * w)
				var c := Color("#4a4640") if w < 2 else IM_DK
				_p(img, int(round(q.x)), int(round(q.y)), c)
			if a % 2 == 0:
				var t := base + d * a + n * (spread + side * 4)
				_p(img, int(round(t.x)), int(round(t.y)), IM_DK)
	var bulb := base + d * 3 + n * 2  # 연두 전구
	_p(img, int(round(bulb.x)), int(round(bulb.y)), Color("#c8f04a"))
	_p(img, int(round(bulb.x)) + 1, int(round(bulb.y)), Color("#e8ff9a"))


static func _nikolai(img: Image, pose: String) -> void:
	var gy := 90
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 36 + bob
	var cx := 40 + (-1 if hurt else 0)
	# 긴 코트 뒷자락
	_r(img, cx - 10, top + 14, 20, 30, NK_COAT_DK)
	# 다리 (검은 바지) + 검은 구두
	for lx in [cx - 5, cx + 1]:
		var l := lift if lx == cx - 5 else 0
		_r(img, lx, top + 30, 4, gy - top - 33 - l, Color("#1e1a1e"))
		_r(img, lx - 1, gy - 3 - l, 6, 3, Color("#121014"))
	# 몸통: 회색 셔츠 + 허리띠, 열린 진홍 코트 (주황 테)
	_r(img, cx - 5, top + 12, 10, 18, NK_SHIRT)
	_r(img, cx - 5, top + 25, 10, 1, Color("#5a3a2a"))
	_r(img, cx - 10, top + 12, 5, 31, NK_COAT)
	_r(img, cx + 5, top + 12, 5, 31, NK_COAT)
	_r(img, cx - 5, top + 12, 1, 31, NK_TRIM)
	_r(img, cx + 4, top + 12, 1, 31, NK_TRIM)
	_r(img, cx - 10, top + 42, 20, 1, NK_TRIM)
	_r(img, cx + 7, top + 34, 2, 3, Color("#c84a5a"))  # 안쪽 장미 무늬 자리
	_r(img, cx - 2, top + 12, 4, 2, Color("#e8e0e0"))  # 셔츠 깃
	# 머리: 창백한 얼굴, 회색 단발, 귀걸이
	EnemyArt._ellipse(img, cx + 0.5, top + 6.0, 4.5, 5.0, Color("#e8dcd0"))
	_r(img, cx - 5, top, 11, 3, NK_HAIR)
	_r(img, cx - 6, top + 2, 3, 8, NK_HAIR)
	_r(img, cx + 4, top + 2, 2, 6, NK_HAIR_DK)
	_r(img, cx - 2, top + 2, 4, 2, NK_HAIR)
	_r(img, cx - 1, top + 6, 2, 1, Color("#5a3a3a"))
	_r(img, cx + 2, top + 6, 2, 1, Color("#5a3a3a"))
	_p(img, cx - 5, top + 9, NK_TRIM)
	if hurt:
		_r(img, cx - 2, top + 5, 6, 1, Color("#ffffff"))
	# 스패너: 평소 곧게 세워 든다
	var tab := {
		"raised": [Vector2(cx + 4, top + 10), Vector2(-0.8, -1)],
		"swing": [Vector2(cx + 10, top + 14), Vector2(1, -0.3)],
		"swung": [Vector2(cx + 10, top + 22), Vector2(1, 0.6)],
	}
	var sp: Array = tab.get(pose, [Vector2(cx + 9, top + 20), Vector2(0.12, -1)])
	var grip: Vector2 = sp[0]
	var d: Vector2 = (sp[1] as Vector2).normalized()
	EnemyArt._ln(img, Vector2(cx + 7, top + 14), grip, NK_SHIRT, 2)
	_nk_spanner(img, grip, d)
	_r(img, int(grip.x) - 1, int(grip.y) - 1, 3, 3, Color("#e8dcd0"))
	for i in 14:  # 손잡이 끝에서 늘어진 검은 줄
		var t := i / 13.0
		var end := grip - d * 14
		var q := _bez(end, end + Vector2(6, 8), Vector2(cx + 4, gy - 4), t)
		_p(img, int(q.x), int(q.y), IM_DK)
	# 왼팔 (코트 소매)
	EnemyArt._ln(img, Vector2(cx - 8, top + 14), Vector2(cx - 9, top + 26), NK_COAT, 2)
	_r(img, cx - 10, top + 26, 3, 2, Color("#e8dcd0"))
	if pose in ["swing", "swung"]:  # 진동 불꽃
		var tip := grip + d * 36
		for k in 4:
			_p(img, int(tip.x) + k - 2, int(tip.y) - 3 + k * 2, Color("#e8c84a"))


# ───────────────────────── 로보토미 E.G.O::출렁임 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 갈색 단발, 검은 눈가리개, 흰 셔츠·붉은 넥타이, 초록 점액이 흘러내리는
# 회녹색 갑옷, 등 뒤의 옅은 하늘색 날개, 초록 점액이 뚝뚝 떨어지는 대검. 오른쪽을 본다.

const SL_GOO := Color("#2ad890")
const SL_GOO_DK := Color("#108a5a")
const SL_GOO_HI := Color("#9affd0")
const SL_PLATE := Color("#9ab0a8")
const SL_PLATE_DK := Color("#5a706a")


static func _sl_drips(img: Image, x: int, y: int, w: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for i in maxi(1, w / 3):
		var dx := x + rng.randi_range(0, maxi(0, w - 1))
		var ln := rng.randi_range(1, 4)
		_r(img, dx, y, 1, ln, SL_GOO)
		_p(img, dx, y + ln, SL_GOO_DK)


static func _sl_sword(img: Image, grip: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for i in range(-4, 2):
		var q := grip + d * i
		_p(img, int(round(q.x)), int(round(q.y)), Color("#1a2a24"))
	for i in range(2, 34):  # 점액에 덮인 날 (울퉁불퉁)
		var hw := 2 + int(1.5 + sin(i * 0.9) * 1.5)
		for b in range(-hw, hw + 1):
			var q := grip + d * i + n * b
			var c := SL_GOO if absi(b) < hw else SL_GOO_DK
			if b == -hw + 1 and i % 3 != 0:
				c = SL_GOO_HI
			_p(img, int(round(q.x)), int(round(q.y)), c)
		if i % 5 == 2:  # 떨어지는 방울
			var q := grip + d * i + n * (hw + 1) + Vector2(0, 2)
			_p(img, int(round(q.x)), int(round(q.y)), SL_GOO)


static func _ego_slosh(img: Image, pose: String) -> void:
	var gy := 64
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 10 + bob
	var cx := 46 + (-1 if hurt else 0)
	# 등 뒤 옅은 날개 (반투명 하늘색 결정): 어깨 뒤에서 위로 비스듬히 펼친 작은 날개 둘씩
	for side: int in [-1, 1]:
		for k in 2:
			var root := Vector2(cx + side * 9, top + 15 + k * 4)
			var tip := root + Vector2(side * (9 - k * 2), -6 + k * 3)
			for t in 8:
				var q := root.lerp(tip, t / 7.0)
				var hw := 1.6 * sin(PI * t / 7.0) + 0.4
				_blend(img, int(q.x), int(q.y - hw), 1, int(hw * 2.0) + 1, Color(0.65, 0.95, 1.0, 0.5))
			_p(img, int(tip.x), int(tip.y), Color(0.85, 1.0, 1.0, 0.8))
	# 다리 (점액 덮인 갑옷 다리) + 검은 장화
	for lx in [cx - 7, cx + 1]:
		var l := lift if lx == cx - 7 else 0
		_r(img, lx, top + 32, 7, gy - top - 35 - l, SL_GOO_DK)
		_r(img, lx + 1, top + 32, 5, gy - top - 36 - l, SL_GOO)
		_r(img, lx + 1, top + 38, 5, 5, SL_PLATE)  # 무릎 판
		_r(img, lx + 1, top + 42, 5, 1, SL_PLATE_DK)
		_r(img, lx, gy - 3 - l, 7, 3, Color("#141818"))
	# 몸통: 부푼 점액 갑옷 + 가슴판 + 허리띠
	EnemyArt._ellipse(img, cx + 0.5, top + 22.0, 11.0, 11.0, SL_GOO_DK)
	EnemyArt._ellipse(img, cx + 0.5, top + 21.5, 10.0, 10.0, SL_GOO)
	EnemyArt._ellipse(img, cx - 3.0, top + 18.0, 4.0, 3.0, SL_GOO_HI)
	_r(img, cx - 5, top + 14, 11, 10, SL_PLATE)
	_r(img, cx - 5, top + 23, 11, 1, SL_PLATE_DK)
	_r(img, cx - 3, top + 24, 7, 4, SL_PLATE_DK)
	_r(img, cx - 9, top + 29, 19, 2, SL_PLATE)
	_sl_drips(img, cx - 9, top + 31, 19, 5)
	_sl_drips(img, cx - 5, top + 24, 11, 9)
	_r(img, cx - 11, top + 13, 6, 4, SL_PLATE)  # 어깨 판
	_r(img, cx + 6, top + 13, 6, 4, SL_PLATE)
	# 흰 셔츠 깃 + 붉은 넥타이
	_r(img, cx - 2, top + 11, 5, 3, Color("#f0f0f0"))
	_r(img, cx, top + 12, 1, 5, Color("#b02a2a"))
	# 머리: 갈색 단발, 검은 눈가리개
	EnemyArt._ellipse(img, cx + 0.5, top + 5.5, 4.5, 5.0, Color("#f0e4d8"))
	_r(img, cx - 6, top - 1, 13, 4, Color("#6a5040"))
	_r(img, cx - 6, top + 2, 3, 9, Color("#6a5040"))
	_r(img, cx + 4, top + 2, 3, 9, Color("#5a4234"))
	_r(img, cx - 4, top + 4, 9, 3, Color("#101014"))
	_r(img, cx - 6, top + 9, 2, 3, SL_GOO)  # 머리끝에 묻은 점액
	if hurt:
		_r(img, cx - 2, top + 8, 6, 1, Color("#ffffff"))
	# 대검: 평소 앞쪽 아래로 늘어뜨린다
	var tab := {
		"raised": [Vector2(cx + 2, top + 14), Vector2(-1, -0.5)],
		"swing": [Vector2(cx + 12, top + 14), Vector2(1, -0.2)],
		"swung": [Vector2(cx + 12, top + 22), Vector2(1, 0.55)],
	}
	var sp: Array = tab.get(pose, [Vector2(cx + 8, top + 28), Vector2(0.9, 0.7)])
	var grip: Vector2 = sp[0]
	var d: Vector2 = (sp[1] as Vector2).normalized()
	EnemyArt._ln(img, Vector2(cx + 9, top + 16), grip, SL_GOO_DK, 2)
	_sl_sword(img, grip, d)
	_r(img, int(grip.x) - 1, int(grip.y) - 1, 3, 3, Color("#e8e0d8"))
	if pose == "swung":  # 바닥에 튄 점액
		var tip := grip + d * 30
		_blend(img, int(tip.x) - 8, int(tip.y) + 2, 16, 3, Color(SL_GOO, 0.55))


# ───────────────────────── 로보토미 E.G.O::홍적 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 짙은 갈색 단발과 머리띠, 그늘진 눈, 갈색 승복풍 옷(여밈 깃·검은 허리띠·넓은 바지),
# 온몸에 붙은 주황 부적, 양 끝이 주황 장식인 긴 몽둥이(부적이 감김). 오른쪽을 본다.

const HJ_ROBE := Color("#4a3426")
const HJ_ROBE_DK := Color("#2e1e16")
const HJ_ROBE_HI := Color("#6a4c38")
const HJ_TAG := Color("#f0a03a")
const HJ_TAG_DK := Color("#b8621e")


static func _hj_tag(img: Image, x: int, y: int) -> void:
	_r(img, x, y, 3, 2, HJ_TAG)
	_p(img, x + 1, y, HJ_TAG_DK)


static func _hj_staff(img: Image, grip: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for i in range(-22, 26):
		var q := grip + d * i
		var c := Color("#3a2418") if i % 5 != 0 else HJ_TAG
		_p(img, int(round(q.x)), int(round(q.y)), c)
		var q2 := q + n
		_p(img, int(round(q2.x)), int(round(q2.y)), Color("#5a3a26") if i % 5 != 0 else HJ_TAG_DK)
	for e: int in [-23, 26]:  # 양 끝 주황 장식
		var q := grip + d * e
		EnemyArt._ellipse(img, q.x + 0.5, q.y + 0.5, 1.8, 1.8, HJ_TAG)
		_p(img, int(round(q.x)), int(round(q.y)), HJ_TAG_DK)


static func _ego_hongjeok(img: Image, pose: String) -> void:
	var gy := 72
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 14 + bob
	var cx := 40 + (-1 if hurt else 0)
	# 넓은 바지 (발목에서 조임) + 검은 신
	for lx in [cx - 8, cx + 1]:
		var l := lift if lx == cx - 8 else 0
		_r(img, lx, top + 33, 8, gy - top - 38 - l, HJ_ROBE)
		_r(img, lx + 6, top + 33, 2, gy - top - 38 - l, HJ_ROBE_DK)
		_r(img, lx + 1, gy - 5 - l, 6, 2, HJ_ROBE_DK)
		_r(img, lx + 1, gy - 3 - l, 6, 3, Color("#1a1410"))
		_hj_tag(img, lx + 1, gy - 9 - l)
		_hj_tag(img, lx + 4, top + 38)
	# 웃옷: 여밈 깃, 허벅지까지 오는 앞자락, 검은 허리띠
	_r(img, cx - 9, top + 12, 18, 22, HJ_ROBE)
	_r(img, cx + 7, top + 12, 2, 22, HJ_ROBE_DK)
	_r(img, cx - 9, top + 12, 18, 1, HJ_ROBE_HI)
	EnemyArt._ln(img, Vector2(cx - 4, top + 12), Vector2(cx + 4, top + 22), HJ_ROBE_DK)
	_r(img, cx - 9, top + 23, 18, 2, Color("#121010"))
	_r(img, cx - 1, top + 25, 2, 6, Color("#121010"))  # 늘어진 띠
	_r(img, cx - 6, top + 26, 12, 8, HJ_ROBE_HI)  # 앞치마 자락
	_r(img, cx - 6, top + 33, 12, 1, HJ_ROBE_DK)
	_hj_tag(img, cx - 8, top + 15)
	_hj_tag(img, cx + 4, top + 17)
	_hj_tag(img, cx - 6, top + 20)
	# 목: 셔츠 깃 + 가는 검은 넥타이
	_r(img, cx - 2, top + 10, 5, 3, Color("#5a4234"))
	_r(img, cx, top + 11, 1, 8, Color("#121010"))
	# 머리: 짙은 갈색 단발, 주황 머리띠, 그늘진 눈
	EnemyArt._ellipse(img, cx + 0.5, top + 5.5, 4.5, 5.0, Color("#e8dcd0"))
	_r(img, cx - 5, top - 1, 11, 4, Color("#2a1e18"))
	_r(img, cx - 5, top + 2, 2, 6, Color("#2a1e18"))
	_r(img, cx + 4, top + 2, 2, 5, Color("#2a1e18"))
	_r(img, cx - 4, top, 9, 1, HJ_TAG)
	_r(img, cx - 3, top + 4, 7, 2, Color("#6a5a50"))  # 그늘진 눈
	if hurt:
		_r(img, cx - 2, top + 7, 6, 1, Color("#ffffff"))
	# 왼팔 (부적 감은 소매)
	_r(img, cx - 12, top + 13, 4, 12, HJ_ROBE)
	_hj_tag(img, cx - 12, top + 17)
	_r(img, cx - 12, top + 25, 3, 3, Color("#d8ccc0"))
	# 몽둥이: 평소 세워 든다 → 예고 때 뒤로 젖히고 → 앞으로 휘두른다
	var tab := {
		"raised": [Vector2(cx + 8, top + 8), Vector2(-0.7, -1)],
		"swing": [Vector2(cx + 12, top + 16), Vector2(1, -0.15)],
		"swung": [Vector2(cx + 11, top + 22), Vector2(1, 0.7)],
	}
	var sp: Array = tab.get(pose, [Vector2(cx + 11, top + 20), Vector2(0.05, -1)])
	var grip: Vector2 = sp[0]
	var d: Vector2 = (sp[1] as Vector2).normalized()
	EnemyArt._ln(img, Vector2(cx + 8, top + 14), grip, HJ_ROBE, 2)
	_hj_staff(img, grip, d)
	_r(img, int(grip.x) - 1, int(grip.y) - 1, 3, 3, Color("#d8ccc0"))


# ───────────────────────── 로보토미 E.G.O::홍적 - 마리르 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 금테 검은 두건, 입을 가린 검은 마스크(금빛 고리), 붉은 넥타이, 짙은 줄무늬 승복풍 옷,
# 검은 허리띠, 온몸과 얼굴에 붙은 주황 부적, 흰 맨손, 부적이 빼곡히 감긴 긴 몽둥이(양손으로 비스듬히). 오른쪽을 본다.

static func _ego_marir(img: Image, pose: String) -> void:
	var gy := 68
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 12 + bob
	var cx := 44 + (-1 if hurt else 0)
	var robe := Color("#2e2620")
	var robe_ln := Color("#4a3e34")
	# 두건 뒷자락
	_r(img, cx - 8, top + 2, 16, 18, Color("#141210"))
	# 넓은 바지 + 검은 신
	for lx in [cx - 8, cx + 1]:
		var l := lift if lx == cx - 8 else 0
		_r(img, lx, top + 32, 8, gy - top - 35 - l, robe)
		for y in range(top + 33, gy - 3 - l, 2):
			_p(img, lx + 2, y, robe_ln)
		_r(img, lx + 1, gy - 3 - l, 6, 3, Color("#121010"))
		_hj_tag(img, lx + 2, gy - 8 - l)
		_hj_tag(img, lx + 4, top + 36)
	# 웃옷 (줄무늬) + 허리띠
	_r(img, cx - 8, top + 13, 16, 20, robe)
	for x in range(cx - 7, cx + 8, 2):
		_r(img, x, top + 14, 1, 18, robe_ln)
	EnemyArt._ln(img, Vector2(cx - 4, top + 13), Vector2(cx + 4, top + 22), Color("#121010"))
	_r(img, cx - 8, top + 23, 16, 2, Color("#0e0c0a"))
	_r(img, cx - 2, top + 25, 2, 6, Color("#0e0c0a"))
	_hj_tag(img, cx + 3, top + 15)
	_hj_tag(img, cx - 7, top + 27)
	_r(img, cx, top + 12, 1, 7, Color("#b8402a"))  # 넥타이
	# 머리: 금테 검은 두건, 얼굴의 부적, 검은 마스크
	EnemyArt._ellipse(img, cx + 0.5, top + 6.5, 4.5, 5.0, Color("#e8dcd0"))
	_r(img, cx - 7, top - 2, 14, 4, Color("#141210"))
	_r(img, cx - 7, top + 2, 3, 14, Color("#141210"))
	_r(img, cx + 5, top + 2, 2, 12, Color("#141210"))
	_r(img, cx - 6, top - 1, 12, 1, Color("#a8823a"))  # 금테
	_r(img, cx - 2, top + 8, 7, 4, Color("#121010"))  # 마스크
	_p(img, cx + 1, top + 9, Color("#c8a040"))
	_hj_tag(img, cx - 3, top + 3)  # 얼굴의 부적
	_p(img, cx + 2, top + 5, Color("#3a2a20"))
	if hurt:
		_r(img, cx - 2, top + 6, 6, 1, Color("#ffffff"))
	# 왼손: 흰 맨손을 들어 올림 (부적 감은 소매)
	_r(img, cx - 12, top + 12, 4, 9, robe)
	_hj_tag(img, cx - 12, top + 15)
	_r(img, cx - 13, top + 8, 4, 4, Color("#e8e4dc"))
	_p(img, cx - 13, top + 7, Color("#e8e4dc"))
	_p(img, cx - 11, top + 7, Color("#e8e4dc"))
	# 몽둥이: 평소 비스듬히 아래로 → 예고 때 머리 위로 → 앞으로 내려친다
	var tab := {
		"raised": [Vector2(cx + 4, top + 10), Vector2(-0.8, -0.6)],
		"swing": [Vector2(cx + 10, top + 16), Vector2(1, -0.1)],
		"swung": [Vector2(cx + 10, top + 22), Vector2(1, 0.6)],
	}
	var sp: Array = tab.get(pose, [Vector2(cx + 4, top + 24), Vector2(-1, 0.55)])
	var grip: Vector2 = sp[0]
	var d: Vector2 = (sp[1] as Vector2).normalized()
	EnemyArt._ln(img, Vector2(cx + 7, top + 14), grip, robe, 2)
	_hj_staff(img, grip, d)
	_r(img, int(grip.x) - 1, int(grip.y) - 1, 3, 3, Color("#e8e4dc"))
	for k in range(-18, 22, 6):  # 몽둥이에 빼곡한 부적
		var q := grip + d * k
		_hj_tag(img, int(q.x) - 1, int(q.y) - 1)


# ───────────────────────── T사 징수직 3등급 직원 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 황동빛 전신 갑옷(짙은 판 사이 금테), 주황 글자가 빛나는 네모난 투구,
# 등 뒤의 원통 장비와 검은 관, 톱니바퀴가 달린 긴 자루 끝의 넓은 판 날(가장자리가 주황으로 빛남)과 반대쪽 창끝.

const TC_GOLD := Color("#c8a040")
const TC_GOLD_HI := Color("#f0d070")
const TC_DARK := Color("#2a2018")
const TC_GLOW := Color("#ff8a2a")


static func _tc_weapon(img: Image, grip: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for i in range(-22, 20):  # 자루 (뒤쪽 끝은 창끝)
		var q := grip + d * i
		_p(img, int(round(q.x)), int(round(q.y)), TC_DARK)
		var q2 := q + n
		_p(img, int(round(q2.x)), int(round(q2.y)), TC_GOLD if i % 6 != 0 else TC_GOLD_HI)
	var tip := grip - d * 24  # 창끝
	EnemyArt._ln(img, tip + n * 1.5, tip - d * 4, TC_GOLD_HI)
	EnemyArt._ln(img, tip - n * 1.0, tip - d * 4, TC_DARK)
	for g: int in [8, 12]:  # 자루의 톱니바퀴
		var gc := grip + d * g + n * 3
		EnemyArt._ellipse(img, gc.x, gc.y, 2.8, 2.8, TC_DARK)
		EnemyArt._ellipse(img, gc.x, gc.y, 1.8, 1.8, TC_GOLD)
		_p(img, int(gc.x), int(gc.y), TC_DARK)
	# 넓은 판 날: 자루 끝에서 자루와 거의 나란히 길게 (주황 테두리 빛)
	var bc := grip + d * 30
	for a in range(-16, 17):
		var hw := 4 - int(absf(a) / 6.0)
		for b in range(-hw - 1, hw + 2):
			var q := bc + d * a + n * b
			var c := TC_GOLD
			if absi(b) == hw + 1 or absi(a) == 16:
				c = TC_GLOW
			elif absi(b) == hw:
				c = TC_DARK
			elif b == 0:
				c = TC_GOLD_HI if a % 4 != 0 else TC_DARK
			_p(img, int(round(q.x)), int(round(q.y)), c)


static func _t_collector(img: Image, pose: String) -> void:
	var gy := 90
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var top := 30 + bob
	var cx := 54 + (-1 if hurt else 0)
	# 등 뒤 원통 장비 + 검은 관
	_r(img, cx - 14, top + 16, 6, 18, TC_DARK)
	_r(img, cx - 13, top + 17, 4, 16, TC_GOLD)
	_r(img, cx - 13, top + 17, 1, 16, TC_GOLD_HI)
	for i in 10:
		var q := _bez(Vector2(cx + 9, top + 14), Vector2(cx + 16, top + 22), Vector2(cx + 9, top + 30), i / 9.0)
		_p(img, int(q.x), int(q.y), Color("#121010"))
	# 다리: 짙은 판 + 금테, 금빛 장화
	for lx in [cx - 8, cx + 1]:
		var l := lift if lx == cx - 8 else 0
		_r(img, lx, top + 33, 7, gy - top - 36 - l, TC_DARK)
		_r(img, lx, top + 33, 1, gy - top - 36 - l, TC_GOLD)
		_r(img, lx + 6, top + 33, 1, gy - top - 36 - l, TC_GOLD)
		_r(img, lx, top + 42, 7, 1, TC_GOLD)
		_r(img, lx - 1, gy - 4 - l, 9, 4, TC_GOLD)
		_r(img, lx - 1, gy - 4 - l, 9, 1, TC_GOLD_HI)
	# 몸통: 가슴판 겹 + 허리
	_r(img, cx - 9, top + 13, 18, 21, TC_DARK)
	for k in 4:
		_r(img, cx - 8 + k, top + 15 + k * 4, 16 - k * 2, 3, TC_GOLD)
		_r(img, cx - 8 + k, top + 15 + k * 4, 16 - k * 2, 1, TC_GOLD_HI)
	_r(img, cx - 10, top + 12, 5, 5, TC_GOLD)  # 어깨 판
	_r(img, cx + 5, top + 12, 5, 5, TC_GOLD)
	# 네모난 투구 + 주황 글자
	_r(img, cx - 7, top - 4, 15, 16, TC_DARK)
	_r(img, cx - 6, top - 3, 13, 14, TC_GOLD)
	_r(img, cx - 6, top - 3, 13, 1, TC_GOLD_HI)
	_r(img, cx - 4, top - 1, 9, 10, TC_DARK)
	var glow := TC_GLOW if not hurt else Color("#a85a1a")
	_r(img, cx - 2, top, 5, 1, glow)
	_r(img, cx, top + 1, 1, 6, glow)
	_r(img, cx - 2, top + 7, 5, 1, glow)
	for y in range(top + 1, top + 8, 2):  # 글자 옆 회로 줄
		_p(img, cx - 3, y, TC_GOLD)
		_p(img, cx + 3, y, TC_GOLD)
	if hurt:
		_r(img, cx - 5, top + 3, 4, 1, Color("#ffffff"))
	# 무기: 평소 판 날을 뒤쪽 위로 세워 든다 → 예고 때 머리 위 → 앞으로 내려친다
	var tab := {
		"raised": [Vector2(cx - 2, top + 16), Vector2(-1, -0.95)],
		"swing": [Vector2(cx + 10, top + 16), Vector2(1, -0.35)],
		"swung": [Vector2(cx + 10, top + 22), Vector2(1, 0.5)],
	}
	var sp: Array = tab.get(pose, [Vector2(cx + 2, top + 24), Vector2(-0.85, -1)])
	var grip: Vector2 = sp[0]
	var d: Vector2 = (sp[1] as Vector2).normalized()
	EnemyArt._ln(img, Vector2(cx + 8, top + 15), grip, TC_DARK, 2)
	EnemyArt._ln(img, Vector2(cx - 8, top + 15), grip - d * 6, TC_DARK, 2)
	_tc_weapon(img, grip, d)
	_r(img, int(grip.x) - 1, int(grip.y) - 1, 3, 3, TC_GOLD_HI)
	if pose == "swung":
		var bc := grip + d * 40
		_blend(img, int(bc.x) - 10, int(bc.y) + 2, 20, 3, Color(1.0, 0.6, 0.2, 0.5))


# ───────────────────────── 놋쇠 황소 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 검붉은 몸(아래로 갈수록 불붙은 듯한 주황·빨강), 검은 뿔, 주황 눈,
# 벌린 붉은 입, 굵은 다리와 술 달린 꼬리, 몸과 다리를 타고 흐르는 정체 불명의 파란 액체. 오른쪽을 본다.

const BB_DK := Color("#140a08")
const BB_BODY := Color("#4a1e14")
const BB_MID := Color("#7a2a16")
const BB_HOT := Color("#d8461a")
const BB_HI := Color("#ff7a2a")
const BB_BLUE := Color("#40c8ff")
const BB_BLUE_HI := Color("#b8f0ff")


static func _bb_leg(img: Image, top: Vector2, foot: Vector2, front: bool) -> void:
	var d := foot - top
	for i in int(d.length()) + 1:
		var q := top + d.normalized() * i
		var hw := 3 if i < d.length() * 0.5 else 2
		for j in range(-hw, hw + 1):
			var c := BB_BODY if front else BB_DK.lightened(0.05)
			if absi(j) == hw:
				c = BB_DK
			elif front and i < d.length() * 0.5 and j < 0:
				c = BB_MID
			_p(img, int(q.x) + j, int(q.y), c)
	_r(img, int(foot.x) - 3, int(foot.y) - 2, 7, 3, BB_DK)  # 발굽
	_p(img, int(foot.x) - 2, int(foot.y), BB_BLUE)  # 발굽에 고인 파란 액체
	_p(img, int(foot.x) + 2, int(foot.y), BB_BLUE)


static func _bb_streak(img: Image, x: int, y: int, ln: int, seed_v: int) -> void:
	# 몸을 타고 흐르는 파란 액체 줄기 (구불구불, 끝에 방울)
	var xx := x
	for k in ln:
		_p(img, xx, y + k, BB_BLUE if k % 3 else BB_BLUE_HI)
		if (k + seed_v) % 4 == 0:
			xx += 1 if (seed_v + k) % 2 == 0 else -1
	_p(img, xx, y + ln, BB_BLUE_HI)
	_p(img, xx, y + ln + 2, BB_BLUE)


static func _brazen_bull(img: Image, pose: String) -> void:
	var gy := 60
	var hurt := pose == "hurt"
	var dx := {"raised": -3, "swing": 4, "swung": 3, "hurt": -1}.get(pose, 0) as int
	var crouch := {"raised": 3, "swing": -1, "rest1": 1}.get(pose, 0) as int
	var bx := 44 + dx
	var by := 30 + crouch
	var step := 3 if pose == "walk1" else (5 if pose == "swing" else 0)
	# 꼬리 (뒤로 휘어 술이 달림)
	for i in 30:
		var q := _bez(Vector2(bx - 24, by - 6), Vector2(bx - 34, by - 2), Vector2(bx - 32, by + 14), i / 29.0)
		_r(img, int(q.x), int(q.y), 2, 2, BB_DK)
	for k in 4:
		EnemyArt._ln(img, Vector2(bx - 32, by + 13), Vector2(bx - 36 + k * 2, by + 19), BB_DK)
	# 뒷다리 둘 (뒤쪽 것 먼저, 어둡게)
	_bb_leg(img, Vector2(bx - 14, by + 6), Vector2(bx - 18 - step, gy - 2), false)
	_bb_leg(img, Vector2(bx + 12, by + 6), Vector2(bx + 14 + step, gy - 2), false)
	# 몸통: 큰 덩어리 + 어깨 혹, 아래쪽은 불붙은 듯 주황·빨강
	EnemyArt._ellipse(img, bx, by, 25.0, 13.5, BB_DK)
	EnemyArt._ellipse(img, bx, by, 24.0, 12.5, BB_BODY)
	EnemyArt._ellipse(img, bx + 12.0, by - 6.0, 11.0, 9.0, BB_DK)
	EnemyArt._ellipse(img, bx + 12.0, by - 6.0, 10.0, 8.0, BB_BODY)
	for y in range(by - 2, by + 13):
		var heat := float(y - (by - 2)) / 14.0
		for x in range(bx - 22, bx + 22):
			if img.get_pixel(clampi(x, 0, img.get_width() - 1), clampi(y, 0, img.get_height() - 1)) == BB_BODY:
				var n := sin(x * 0.7 + y * 1.3) * 0.5 + 0.5
				var c := BB_BODY.lerp(BB_MID, heat).lerp(BB_HOT, maxf(0.0, heat - 0.45) * n)
				_p(img, x, y, c)
	_r(img, bx + 4, by - 13, 10, 2, BB_MID)  # 어깨 혹 위의 빛
	_r(img, bx - 6, by + 4, 8, 2, BB_HI)  # 옆구리 달아오른 자리
	# 앞다리 둘
	_bb_leg(img, Vector2(bx - 10, by + 8), Vector2(bx - 12 + step, gy - 1), true)
	_bb_leg(img, Vector2(bx + 16, by + 8), Vector2(bx + 20 - step, gy - 1), true)
	# 머리: 낮게 숙인 머리, 검은 뿔, 주황 눈, 벌린 붉은 입
	var hx := bx + 26
	var hy := by + 2 + (3 if pose == "raised" else 0) - (2 if pose == "swung" else 0)
	EnemyArt._ellipse(img, hx, hy, 9.0, 8.0, BB_DK)
	EnemyArt._ellipse(img, hx, hy, 8.0, 7.0, BB_BODY)
	EnemyArt._ellipse(img, hx + 5.0, hy + 4.0, 5.0, 4.0, BB_DK)
	EnemyArt._ellipse(img, hx + 5.0, hy + 4.0, 4.0, 3.0, BB_MID)  # 주둥이
	_r(img, hx + 2, hy + 5, 7, 4, Color("#8a1a1a"))  # 벌린 입
	_r(img, hx + 3, hy + 6, 5, 2, Color("#c8303a"))
	_r(img, hx - 3, hy - 3, 3, 2, BB_HI if not hurt else Color("#ffffff"))  # 주황 눈
	_p(img, hx - 2, hy - 3, Color("#ffe080"))
	_r(img, hx - 5, hy - 9, 3, 4, BB_BODY)  # 귀
	for side in 2:  # 큰 검은 뿔: 뒤로 휘어 올라갔다가 끝이 앞으로 (뒤쪽 뿔은 작게)
		var root := Vector2(hx - 3 + side * 5, hy - 6)
		var sc := 1.0 if side == 1 else 0.75
		var tip := root + Vector2(4, -14) * sc
		for i in 16:
			var t := i / 15.0
			var q := _bez(root, root + Vector2(-8, -8) * sc, tip, t)
			var r := lerpf(2.4, 0.6, t) * sc
			EnemyArt._ellipse(img, q.x, q.y, r + 0.5, r + 0.5, BB_DK)
		var hi := _bez(root, root + Vector2(-8, -8) * sc, tip, 0.35)
		_p(img, int(hi.x), int(hi.y) - 1, Color("#3a2a26"))
	# 정체 불명의 파란 액체: 입에서 흘러내리고, 몸·다리를 타고 흐른다
	_bb_streak(img, hx + 4, hy + 9, 6, 1)
	_bb_streak(img, hx + 7, hy + 8, 4, 2)
	_bb_streak(img, bx + 6, by - 10, 14, 3)
	_bb_streak(img, bx - 4, by - 4, 12, 5)
	_bb_streak(img, bx - 16, by - 2, 10, 7)
	_bb_streak(img, bx + 16, by + 10, 10, 2)
	_bb_streak(img, bx - 10, by + 12, 9, 4)
	if pose == "swing":  # 박치기 충격: 머리 앞의 불꽃 호
		for k in 3:
			for i in 9:
				var a := -0.9 + i * 0.22
				var q := Vector2(hx + 4, hy) + Vector2(cos(a), sin(a)) * (9.0 + k * 2.5)
				_p(img, int(q.x), int(q.y), BB_HI if k < 2 else Color("#ffd080"))


# ───────────────────────── 동백 1페이즈: 로보토미 E.G.O::여우비 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 작은 몸을 덮는 해진 갈색 두건 망토(물방울 얼룩), 흰 앞머리가 한쪽 눈을 가리고 노란 눈,
# 검은 셔츠와 흰 넥타이, 갈색 장화, 등 뒤로 펼쳐진 찢어진 검은 우산(청록·올리브 얼룩, 살대),
# 한 손에 접은 긴 우산(창처럼 길고 끝이 뾰족, 얼룩진 은회색). 오른쪽을 본다.

const FR_CLOAK := Color("#6a4628")
const FR_CLOAK_DK := Color("#4a2e18")
const FR_CLOAK_HI := Color("#8a6038")
const FR_UMB := Color("#141a18")
const FR_TEAL := Color("#2a5a52")
const FR_OLIVE := Color("#5a5a2a")


static func _fr_canopy(img: Image, c: Vector2, rx: float, ry: float, tilt: float, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var holes: Array = []
	for i in 7:
		holes.append([Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 0.1)), rng.randf_range(0.08, 0.16)])
	for y in range(int(c.y - ry - 4), int(c.y + ry * 0.5)):
		for x in range(int(c.x - rx - 4), int(c.x + rx + 4)):
			var p := (Vector2(x, y) - c).rotated(-tilt)
			var u := Vector2(p.x / rx, p.y / ry)
			# 둥근 지붕 + 살대 사이마다 아래로 처지는 가장자리 (평평한 부채처럼 보이지 않게)
			if u.length() > 1.0 or u.y > -0.02 + 0.16 * absf(sin((u.x + 1.0) * PI * 3.0)) * (1.0 - absf(u.x) * 0.3):
				continue
			# 찢어진 가장자리: 끝에서 불규칙하게 비운다
			var edge := 1.0 - u.length()
			if edge < 0.12 and (int(x * 7 + y * 13 + seed_v) % 5) < 2:
				continue
			var hole := false
			for h: Array in holes:
				if (u - (h[0] as Vector2) * 0.75).length() < float(h[1]):
					hole = true
			if hole:
				continue
			var n := sin(x * 0.5 + seed_v) + cos(y * 0.6 - x * 0.2)
			var col := FR_UMB
			if u.y < -0.15 and n > 0.9:
				col = FR_TEAL
			elif u.y < -0.1 and n < -1.1:
				col = FR_OLIVE
			_p(img, x, y, col)
	for k in 7:  # 살대: 꼭대기에서 가장자리 처진 사이 끝으로
		var ux := -1.0 + k / 3.0
		var e := c + Vector2(ux * rx * 0.96, -0.02 * ry).rotated(tilt)
		var top_c := c + Vector2(0, -ry * 0.92).rotated(tilt)
		EnemyArt._ln(img, top_c, top_c.lerp(e, 0.5) + Vector2(0, -ry * 0.25 * (1.0 - absf(ux))).rotated(tilt), Color("#3a4240"))
		EnemyArt._ln(img, top_c.lerp(e, 0.5) + Vector2(0, -ry * 0.25 * (1.0 - absf(ux))).rotated(tilt), e, Color("#3a4240"))


static func _fr_umbrella(img: Image, grip: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for i in range(-6, 46):  # 손잡이 뒤쪽 6, 앞으로 46
		var q := grip + d * i
		var w := 0 if i < 0 else (3 if i < 8 else int(round(lerpf(3.0, 0.0, (i - 8) / 38.0))))
		for s in range(-w, w + 1):
			var pp := q + n * s
			var c := Color("#c8ccd0") if s <= 0 else Color("#8a9094")
			if (i + s * 3) % 9 < 2 and i > 4:
				c = Color("#6a6a3a")  # 얼룩
			if i < 0:
				c = Color("#2a2420")
			_p(img, int(round(pp.x)), int(round(pp.y)), c)
	var tip := grip + d * 47
	_p(img, int(round(tip.x)), int(round(tip.y)), Color("#101010"))


static func _ego_fox_rain(img: Image, pose: String) -> void:
	var gy := 76
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var cx := 44 + (-1 if hurt else 0) + {"swing": 3, "swung": 3, "raised": -2}.get(pose, 0) as int
	var top := 36 + bob + {"swung": 2, "raised": -1}.get(pose, 0) as int
	# 등 뒤 찢어진 우산 (몸보다 먼저)
	_fr_canopy(img, Vector2(cx - 3, top + 4), 30.0, 22.0, -0.25 if not hurt else -0.4, 7)
	# 장화
	_r(img, cx - 6, gy - 5 - lift, 5, 5, Color("#5a3a22"))
	_r(img, cx + 1, gy - 5, 5, 5, Color("#5a3a22"))
	_r(img, cx - 6, gy - 5 - lift, 5, 1, Color("#7a5232"))
	_r(img, cx + 1, gy - 5, 5, 1, Color("#7a5232"))
	# 망토: 머리에서 무릎 아래까지 넓어지는 자락, 해진 밑단
	for y in range(top + 6, gy - 5):
		var t := float(y - top - 6) / float(gy - top - 11)
		var half := int(round(lerpf(6.0, 13.0, t)))
		for x in range(cx - half, cx + half + 1):
			if y > gy - 12 and (x * 5 + 3) % 7 < (y - (gy - 12)) - 1:
				continue  # 해진 밑단
			var c := FR_CLOAK
			if x >= cx + half - 2:
				c = FR_CLOAK_DK
			elif x <= cx - half + 1:
				c = FR_CLOAK_HI
			_p(img, x, y, c)
	for k in 6:  # 흰 물방울 얼룩
		_p(img, cx - 8 + (k * 5) % 15, top + 14 + (k * 7) % 18, Color("#e8e4dc"))
		_p(img, cx - 7 + (k * 5) % 15, top + 15 + (k * 7) % 18, Color("#e8e4dc"))
	# 두건과 얼굴
	EnemyArt._ellipse(img, cx + 0.5, top + 3.0, 7.0, 7.5, FR_CLOAK)
	EnemyArt._ellipse(img, cx + 1.5, top + 4.0, 4.5, 5.0, Color("#e8dcd0"))
	_r(img, cx - 3, top - 1, 8, 3, Color("#f0f0ec"))  # 흰 앞머리
	_r(img, cx - 3, top + 2, 4, 4, Color("#f0f0ec"))  # 한쪽 눈을 가림
	_r(img, cx - 2, top + 3, 1, 1, Color("#3a3a3a"))
	_p(img, cx + 3, top + 4, Color("#e8c83a"))  # 노란 눈
	_r(img, cx + 1, top + 9, 2, 3, Color("#1a1a1a"))  # 검은 셔츠
	_r(img, cx + 1, top + 10, 1, 3, Color("#e8e8e8"))  # 흰 넥타이
	EnemyArt._ln(img, Vector2(cx - 6, top - 2), Vector2(cx + 7, top - 2), FR_CLOAK_DK)
	if hurt:
		_r(img, cx + 2, top + 7, 3, 1, Color("#ffffff"))
	# 접은 우산: 평소 아래로 비스듬히 → 예고 때 뒤로 당겨 겨눔 → 앞으로 찌름
	var tab := {  # 머리 위로 높이 들어 뒤로 젖힘 → 앞 위에서 내리그음 → 끝이 바닥을 향함 (사용자 제공 영상 참고)
		"raised": [Vector2(cx - 1, top + 2), Vector2(0.35, -1)],
		"swing": [Vector2(cx + 9, top + 8), Vector2(1, 0.25)],
		"swung": [Vector2(cx + 9, top + 16), Vector2(0.08, 1)],
	}
	var sp: Array = tab.get(pose, [Vector2(cx + 6, top + 20), Vector2(-1, 0.62)])
	_fr_umbrella(img, sp[0], (sp[1] as Vector2).normalized())
	_r(img, int((sp[0] as Vector2).x) - 1, int((sp[0] as Vector2).y) - 1, 3, 3, FR_CLOAK_DK)


# ───────────────────────── 동백 2페이즈: 개화 E.G.O::동백 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 회녹색 긴 겉옷(넓은 소매), 흰 저고리와 옷고름, 흰 바지와 감은 각반, 짚신,
# 눈을 가린 검은 띠, 머리를 뒤덮은 노란 꽃 무더기, 등에서 뻗어 나온 검은 가지들과 끝마다 핀 노란 꽃,
# 꽃에 파묻힌 오른손, 긴 검은 가지(끝에 꽃 무더기)를 무기로 든다. 오른쪽을 본다.

const CM_YEL := Color("#ffc81a")
const CM_YEL_DK := Color("#e8920e")
const CM_BRANCH := Color("#141010")
const CM_ROBE := Color("#7a8478")
const CM_ROBE_DK := Color("#55605a")
const CM_WHITE := Color("#ecebe4")


static func _cm_flowers(img: Image, c: Vector2, r: float, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for i in int(r * 0.8) + 2:  # 꽃술 선 (검은 가는 선 + 노란 실)
		var a := rng.randf() * TAU
		var ln := r + rng.randf_range(1.5, 4.0)
		EnemyArt._ln(img, c, c + Vector2(cos(a), sin(a)) * ln, CM_BRANCH if i % 2 == 0 else CM_YEL)
	EnemyArt._ellipse(img, c.x, c.y, r, r * 0.9, CM_YEL)
	for i in int(r) + 2:
		var q := c + Vector2(rng.randf_range(-r, r), rng.randf_range(-r, r) * 0.85) * 0.75
		_p(img, int(q.x), int(q.y), CM_YEL_DK)
	_p(img, int(c.x), int(c.y), Color("#6a3a0a"))


static func _cm_branch(img: Image, a: Vector2, ctrl: Vector2, b: Vector2, w0: float) -> void:
	var steps := int(a.distance_to(b)) + 4
	for i in steps + 1:
		var t := float(i) / steps
		var q := _bez(a, ctrl, b, t)
		var w := lerpf(w0, 0.6, t)
		EnemyArt._ellipse(img, q.x, q.y, w, w, CM_BRANCH)
		if i % 6 == 3 and t < 0.85:  # 짧은 잔가지
			var nb := Vector2(-(b - a).y, (b - a).x).normalized() * (3.0 if i % 12 == 3 else -3.0)
			EnemyArt._ln(img, q, q + nb + (b - a).normalized() * 2.0, CM_BRANCH)


static func _bloom_camellia(img: Image, pose: String) -> void:
	var gy := 82
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var cx := 48 + (-1 if hurt else 0) + {"raised": -2, "swing": 4, "swung": 3}.get(pose, 0) as int
	var top := 30 + bob + {"swing": 1, "swung": 2}.get(pose, 0) as int
	var sway := {"raised": -2.0, "swing": 2.0, "swung": 1.0, "hurt": -1.0}.get(pose, 0.0) as float
	# 등의 가지 (몸보다 먼저)
	var back := Vector2(cx - 2, top + 12)
	var tips := [Vector2(cx - 26 + sway, top - 18), Vector2(cx - 4 + sway, top - 26), Vector2(cx + 20 + sway, top - 16), Vector2(cx - 34 + sway, top + 2), Vector2(cx + 30 + sway, top + 2)]
	for i in tips.size():
		var tp: Vector2 = tips[i]
		_cm_branch(img, back, (back + tp) * 0.5 + Vector2(0, -4 + i * 2), tp, 2.0)
	for i in tips.size():
		_cm_flowers(img, tips[i], 3.0 + (i % 2), 11 + i)
	_cm_flowers(img, (back + (tips[0] as Vector2)) * 0.5 + Vector2(-2, -3), 2.5, 21)
	_cm_flowers(img, (back + (tips[2] as Vector2)) * 0.5 + Vector2(2, -3), 2.5, 22)
	# 짚신 + 감은 각반 + 흰 바지
	for lx in [cx - 7, cx + 2]:
		var l := lift if lx == cx - 7 else 0
		_r(img, lx, top + 32, 6, gy - top - 38 - l, CM_WHITE)
		_r(img, lx + 4, top + 32, 2, gy - top - 38 - l, Color("#c8c6be"))
		_r(img, lx + 1, gy - 8 - l, 5, 5, Color("#d8d4c8"))
		for k in 3:
			_r(img, lx + 1, gy - 8 - l + k * 2, 5, 1, Color("#3a3430"))
		_r(img, lx, gy - 3 - l, 7, 3, Color("#8a6a4a"))
	# 회녹색 겉옷 (앞이 열려 흰 저고리가 보임)
	_r(img, cx - 10, top + 10, 20, 28, CM_ROBE)
	_r(img, cx + 7, top + 10, 3, 28, CM_ROBE_DK)
	_r(img, cx - 3, top + 10, 6, 24, CM_WHITE)
	_r(img, cx - 3, top + 16, 5, 1, Color("#c8c6be"))
	_r(img, cx - 1, top + 17, 2, 6, CM_WHITE)  # 옷고름
	_r(img, cx + 1, top + 17, 1, 5, Color("#c8c6be"))
	_r(img, cx - 10, top + 37, 20, 1, CM_ROBE_DK)
	# 왼팔: 넓은 소매가 늘어짐
	_r(img, cx - 15, top + 12, 6, 15, CM_ROBE)
	_r(img, cx - 15, top + 26, 6, 1, CM_ROBE_DK)
	_r(img, cx - 13, top + 27, 3, 2, Color("#e0d4c8"))
	# 머리: 검은 눈가리개 + 머리를 덮은 노란 꽃 무더기
	EnemyArt._ellipse(img, cx + 0.5, top + 4.5, 4.5, 5.0, Color("#e8dcd0"))
	_r(img, cx - 4, top + 3, 10, 2, Color("#121010"))
	if hurt:
		_r(img, cx - 1, top + 7, 4, 1, Color("#ffffff"))
	_cm_flowers(img, Vector2(cx - 1, top - 2), 5.0, 31)
	_cm_flowers(img, Vector2(cx + 4, top - 1), 3.5, 32)
	_cm_flowers(img, Vector2(cx - 5, top + 2), 3.0, 33)
	# 오른팔 + 가지 무기: 평소 아래로 비스듬히 → 예고 때 머리 위로 → 앞으로 휘두름
	var tab := {  # 뒤로 크게 감음 → 몸을 숙이며 앞으로 길게 찌름 → 비스듬히 베어 내림 (사용자 제공 영상 참고)
		"raised": [Vector2(cx + 9, top + 4), Vector2(0.4, -1)],
		"swing": [Vector2(cx + 15, top + 14), Vector2(1, -0.05)],
		"swung": [Vector2(cx + 13, top + 20), Vector2(0.75, 0.75)],
	}
	if pose in ["swing", "swung"]:  # 휘두를 때 겉옷 자락이 뒤로 날림
		for k in 4:
			_r(img, cx - 12 - k * 2, top + 22 + k * 4, 4, 4, CM_ROBE if k % 2 == 0 else CM_ROBE_DK)
	var sp: Array = tab.get(pose, [Vector2(cx + 13, top + 20), Vector2(0.55, 0.85)])
	var grip: Vector2 = sp[0]
	var d: Vector2 = (sp[1] as Vector2).normalized()
	EnemyArt._ln(img, Vector2(cx + 8, top + 13), grip, CM_ROBE, 3)
	var end := grip + d * 30.0
	_cm_branch(img, grip - d * 6.0, grip + d * 14.0 + Vector2(-d.y, d.x) * 3.0, end, 1.8)
	_cm_flowers(img, end, 4.5, 41)
	_cm_flowers(img, grip, 4.0, 42)  # 꽃에 파묻힌 손


# ───────────────────────── 신사 요정 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 반들거리는 초록 점액 덩어리 몸(밝은 얼룩·흰 반짝임, 아래로 흘러내림),
# 머리 위 아주 작은 검은 실크해트, 뾰족한 귀와 얼굴 양옆으로 늘어진 긴 귀, 감은 눈과 꿰맨 듯한 이빨의 웃음,
# 흰 옷깃과 검은 넥타이, 배를 가로지르는 커다란 입(이빨 줄)과 그 밑으로 늘어진 술잔 모양 혀,
# 한 손에 든 작은 잔, 등 뒤 청록 유리 같은 날개. 정면을 본다.

const GF_MID := Color("#2fb87a")
const GF_HI := Color("#62f0b4")
const GF_DK := Color("#1a6a4a")
const GF_DEEP := Color("#0e3626")


static func _gf_shade(x: int, y: int, c: Vector2, rx: float, ry: float) -> Color:
	var u := Vector2((x - c.x) / rx, (y - c.y) / ry)
	var lit := -u.x * 0.35 - u.y * 0.45
	var n := sin(x * 0.45 + y * 0.2) + cos(y * 0.5 - x * 0.31)
	var col := GF_MID
	if lit > 0.3 or n > 1.35:
		col = GF_HI
	elif lit < -0.35 or n < -1.3:
		col = GF_DK
	if u.length() > 0.9:
		col = GF_DK
	return col


static func _gf_blob(img: Image, c: Vector2, rx: float, ry: float) -> void:
	for y in range(int(c.y - ry) - 1, int(c.y + ry) + 2):
		for x in range(int(c.x - rx) - 1, int(c.x + rx) + 2):
			if Vector2((x - c.x) / rx, (y - c.y) / ry).length() <= 1.0:
				_p(img, x, y, _gf_shade(x, y, c, rx, ry))


static func _gf_drips(img: Image, x0: int, x1: int, y: int, seed_v: int) -> void:
	for x in range(x0, x1):
		var ln := (x * 7 + seed_v) % 9
		if ln < 3:
			continue
		for k in ln:
			_p(img, x, y + k, GF_DK if k < ln - 1 else GF_DEEP)


static func _gf_wing(img: Image, root: Vector2, tip: Vector2, w: float) -> void:
	var d := (tip - root)
	var n := Vector2(-d.y, d.x).normalized()
	var steps := int(d.length())
	for i in steps:
		var t := float(i) / steps
		var hw := w * sin(t * PI) + 1.0
		for s in range(-int(hw), int(hw) + 1):
			var q := root + d * t + n * s
			var line := (i % 6 == 0) or absi(s) == int(hw) or (i + s * 2) % 9 == 0
			var col := Color(0.55, 0.95, 0.95, 0.85) if line else Color(0.3, 0.8, 0.82, 0.45)
			var px := int(round(q.x))
			var py := int(round(q.y))
			if px >= 0 and py >= 0 and px < img.get_width() and py < img.get_height():
				img.set_pixel(px, py, img.get_pixel(px, py).blend(col))


static func _gentleman_fairy(img: Image, pose: String) -> void:
	var gy := 90
	var bob := 1 if pose == "rest1" else 0
	var hurt := pose == "hurt"
	var squash := {"raised": -3, "swing": 3, "swung": 4, "hurt": 1}.get(pose, 0) as int  # 깔아뭉갤 때 몸이 눌린다
	var cx := 55 + (-1 if hurt else 0)
	var by := 52 + bob + squash
	# 등 뒤 유리 날개 (오른쪽 둘)
	_gf_wing(img, Vector2(cx + 16, by - 18), Vector2(cx + 46, by - 30), 7.0)
	_gf_wing(img, Vector2(cx + 18, by - 6), Vector2(cx + 46, by + 4), 6.0)
	# 다리 (짙은 그늘 덩어리)
	_gf_blob(img, Vector2(cx - 14, gy - 8), 8.0, 8.0)
	_gf_blob(img, Vector2(cx + 15, gy - 8), 8.0, 8.0)
	_r(img, cx - 22, gy - 4, 16, 4, GF_DEEP)
	_r(img, cx + 7, gy - 4, 16, 4, GF_DEEP)
	# 몸통: 서양배 모양 큰 덩어리
	var rx := 25.0 + squash * 0.8
	var ry := 25.0 - squash * 0.8
	_gf_blob(img, Vector2(cx, by), rx, ry)
	_gf_drips(img, cx - int(rx) + 3, cx + int(rx) - 3, by + int(ry * 0.75), 3)
	# 머리 (몸과 이어짐)
	var hy := by - int(ry) - 6
	_gf_blob(img, Vector2(cx, hy), 11.0, 10.0)
	_gf_blob(img, Vector2(cx, hy + 7), 14.0, 6.0)
	# 뾰족한 귀 (위) + 늘어진 긴 귀 (얼굴 양옆)
	for sgn: int in [-1, 1]:
		for i in 6:
			_r(img, cx + sgn * (9 + i), hy - 6 - (5 - i), 2, 2 + i % 2, GF_DK)
		for i in 18:
			var q := Vector2(cx + sgn * (8 + i * 0.25), hy + 1 + i)
			_r(img, int(q.x) - 1, int(q.y), 3, 1, GF_MID if i % 5 != 0 else GF_HI)
			_p(img, int(q.x) + sgn, int(q.y), GF_DEEP)
	# 작은 실크해트
	_r(img, cx + 1, hy - 10, 6, 1, Color("#0a0a0a"))
	_r(img, cx + 2, hy - 14, 4, 4, Color("#0a0a0a"))
	_r(img, cx + 2, hy - 11, 4, 1, Color("#3a3a3a"))
	# 감은 눈 + 꿰맨 이빨 웃음
	_r(img, cx - 5, hy - 2, 3, 1, GF_DEEP)
	_r(img, cx + 3, hy - 2, 3, 1, GF_DEEP)
	_r(img, cx - 7, hy + 3, 15, 3, GF_DEEP)
	for k in 7:
		_p(img, cx - 6 + k * 2, hy + 4, Color("#b8f0d0"))
	if hurt:
		_r(img, cx - 5, hy - 2, 3, 2, Color("#ffffff"))
		_r(img, cx + 3, hy - 2, 3, 2, Color("#ffffff"))
	# 흰 옷깃 + 검은 넥타이
	_r(img, cx - 4, hy + 9, 3, 2, Color("#f0f0ea"))
	_r(img, cx + 2, hy + 9, 3, 2, Color("#f0f0ea"))
	_r(img, cx - 1, hy + 9, 3, 10, Color("#0a0a0a"))
	_r(img, cx - 2, hy + 17, 5, 2, Color("#0a0a0a"))
	# 배의 큰 입 (이빨 줄) + 술잔 모양 혀
	var my := by + 6
	_r(img, cx - 17, my, 34, 6, GF_DEEP)
	for k in 16:
		_p(img, cx - 16 + k * 2, my, Color("#b8f0d0"))
		_p(img, cx - 15 + k * 2, my + 5, Color("#b8f0d0"))
	EnemyArt._ellipse(img, cx + 0.5, my + 9.0, 7.0, 5.0, GF_HI)
	_r(img, cx - 6, my + 4, 13, 4, GF_HI)
	_r(img, cx, my + 13, 2, gy - my - 16, GF_MID)
	_r(img, cx - 4, gy - 3, 10, 2, GF_HI)
	# 흰 반짝임
	for k in 10:
		_p(img, cx - 18 + (k * 11) % 36, by - 18 + (k * 7) % 22, Color("#e8fff4"))
	# 팔: 평소 왼팔에 잔을 들고 오른팔은 늘어뜨림 → 예고 때 두 팔을 치켜듦 → 앞으로 내려친다
	var lh: Vector2 = {"raised": Vector2(cx - 30, by - 34), "swing": Vector2(cx - 26, by + 16), "swung": Vector2(cx - 24, by + 22)}.get(pose, Vector2(cx - 32, by - 18))
	var rh: Vector2 = {"raised": Vector2(cx + 30, by - 34), "swing": Vector2(cx + 26, by + 16), "swung": Vector2(cx + 24, by + 22)}.get(pose, Vector2(cx + 30, by + 18))
	for side: Array in [[Vector2(cx - 20, by - 12), lh], [Vector2(cx + 20, by - 12), rh]]:
		var a: Vector2 = side[0]
		var b: Vector2 = side[1]
		var steps := int(a.distance_to(b)) + 1
		for i in steps:
			var q := a.lerp(b, float(i) / steps)
			var rr := lerpf(6.5, 5.0, float(i) / steps)
			EnemyArt._ellipse(img, q.x, q.y, rr, rr, GF_MID)
		for i in steps:  # 그늘·윤기를 한 번 더 (마디가 보이지 않게 한 덩어리로)
			var q := a.lerp(b, float(i) / steps)
			_p(img, int(q.x) - 2, int(q.y) - 3, GF_HI)
			_p(img, int(q.x) + 3, int(q.y) + 3, GF_DK)
		_gf_blob(img, b, 7.0, 6.5)
	if not pose in ["raised", "swing", "swung"]:  # 작은 잔
		_r(img, int(lh.x) - 2, int(lh.y) - 10, 5, 4, Color(0.85, 0.95, 0.95))
		_r(img, int(lh.x), int(lh.y) - 6, 1, 3, Color(0.85, 0.95, 0.95))
		_r(img, int(lh.x) - 1, int(lh.y) - 9, 3, 2, Color("#1a4a3a"))


# ───────────────────────── 누구도 울지 않도록 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 네모난 나무토막을 이어 붙인 키 큰 인형 — 비스듬히 기운 네모 머리, 넓은 몸통,
# 토막 팔다리와 둥근 주먹, 납작한 발판. 검붉은 나무에 갈라진 검은 결, 온몸에 붙은 노란 부적(붉은 글씨 자리). 정면을 본다.

const NC_WOOD := Color("#5a1a14")
const NC_WOOD_LT := Color("#7a2a1e")
const NC_WOOD_DK := Color("#2a0a08")
const NC_TAG := Color("#f0b040")
const NC_INK := Color("#b02a1a")


## 나무토막 하나 (a→b 방향 길이, 너비 half*2) + 결 + 부적
static func _nc_block(img: Image, a: Vector2, b: Vector2, half: float, seed_v: int, tags: int) -> void:
	var d := b - a
	var ln := d.length()
	var u := d / maxf(1.0, ln)
	var n := Vector2(-u.y, u.x)
	for i in int(ln) + 1:
		for s in range(-int(half), int(half) + 1):
			var q := a + u * i + n * s
			var c := NC_WOOD
			if absi(s) == int(half) or i == 0 or i == int(ln):
				c = NC_WOOD_DK
			elif (s * 5 + seed_v) % 7 == 0:
				c = NC_WOOD_DK  # 세로 결
			elif s < -half * 0.4:
				c = NC_WOOD_LT
			elif (i * 3 + s * 7 + seed_v) % 11 == 0:
				c = Color("#8a1a10")
			_p(img, int(round(q.x)), int(round(q.y)), c)
	for k in tags:  # 부적 (기울어진 작은 노란 종이 + 붉은 글씨)
		var t := (k + 0.5) / tags
		var q := a + u * ln * t + n * (((seed_v + k * 3) % 3) - 1) * half * 0.35
		var tw := 1 + int(half >= 6.0)
		for yy in range(-tw - 1, tw + 1):
			for xx in range(-tw, tw + 1):
				var pp := q + Vector2(xx, yy).rotated(0.3 * (((k + seed_v) % 3) - 1))
				_p(img, int(round(pp.x)), int(round(pp.y)), NC_TAG)
		_p(img, int(q.x), int(q.y), NC_INK)
		_p(img, int(q.x), int(q.y) - 1, NC_INK)
	# 갈라진 가장자리 (짧은 검은 가시)
	for k in int(ln / 4.0):
		var q := a + u * (k * 4 + 2) + n * (half + 1) * (1 if k % 2 == 0 else -1)
		_p(img, int(round(q.x)), int(round(q.y)), Color("#0a0404"))


static func _no_one_cries(img: Image, pose: String) -> void:
	var gy := 104
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var cx := 40 + (-1 if hurt else 0)
	var top := 16 + bob
	# 다리 + 발판
	for side: int in [-1, 1]:
		var lx := cx + side * 6
		var l := lift if side < 0 else 0
		_nc_block(img, Vector2(lx, top + 50), Vector2(lx, top + 69 - l), 4.0, 3 + side, 1)
		_nc_block(img, Vector2(lx, top + 70 - l), Vector2(lx, gy - 5 - l), 4.0, 5 + side, 1)
		_r(img, lx - 6, gy - 4 - l, 12, 4, NC_WOOD_DK)
		_r(img, lx - 5, gy - 4 - l, 10, 1, NC_WOOD)
	# 허리 토막 + 몸통
	_nc_block(img, Vector2(cx, top + 42), Vector2(cx, top + 50), 9.0, 2, 1)
	_nc_block(img, Vector2(cx, top + 18), Vector2(cx, top + 41), 13.0, 9, 3)
	# 머리: 비스듬히 기운 네모 토막 (짧은 목)
	_r(img, cx - 1, top + 14, 3, 4, NC_WOOD_DK)
	var tilt := Vector2(1, -2.4).normalized() if not hurt else Vector2(1.6, -2).normalized()
	_nc_block(img, Vector2(cx + 1, top + 15), Vector2(cx + 1, top + 15) + tilt * 14.0, 6.0, 4, 2)
	# 팔: 위팔 + 아래팔 + 둥근 주먹. 예고 때 두 팔을 치켜들고 → 내리친다
	# [팔꿈치, 주먹] 어깨 기준 (x 는 바깥쪽이 +)
	var arms := {
		"raised": [Vector2(4, -12), Vector2(0, -24)],
		"swing": [Vector2(2, 12), Vector2(-4, 22)],
		"swung": [Vector2(1, 14), Vector2(-6, 28)],
	}
	var ar: Array = arms.get(pose, [Vector2(1, 15), Vector2(1, 30)])
	for side: int in [-1, 1]:
		var sh := Vector2(cx + side * 16, top + 20)
		var el := sh + Vector2((ar[0] as Vector2).x * side, (ar[0] as Vector2).y)
		var hd := sh + Vector2((ar[1] as Vector2).x * side, (ar[1] as Vector2).y)
		_nc_block(img, sh, el, 4.0, 7 + side, 1)
		_nc_block(img, el, hd, 4.0, 8 + side, 1)
		EnemyArt._ellipse(img, hd.x + 0.5, hd.y + 0.5, 4.5, 4.5, NC_WOOD_DK)
		EnemyArt._ellipse(img, hd.x, hd.y, 3.6, 3.6, Color("#8a1a10"))
		_p(img, int(hd.x) - 1, int(hd.y) - 1, NC_TAG)


# ───────────────────────── 동랑 1페이즈: 뒤틀림 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 네 발 짐승 — 겨자빛 네모 머리(흰 뿔, 붉은 송곳니 입)와 흰 털 갈기·짙은 잎,
# 녹 얼룩 겨자색 망토를 두른 몸, 덩굴 감긴 앞다리, 얼룩 박힌 나무 같은 뒷다리, 술 달린 가는 꼬리,
# 머리에서 휘날리는 짙은 초록 띠, 앞발에 묶은 밧줄 끝의 흰 꽃 덩이 철퇴(덩굴·잎·아래로 휜 낫 날). 오른쪽을 본다.

const DR_MUST := Color("#b07a2a")
const DR_MUST_DK := Color("#7a4e1a")
const DR_RUST := Color("#8a3a1a")
const DR_FUR := Color("#d8d4c8")
const DR_FUR_DK := Color("#a8a498")
const DR_VINE := Color("#2a3a1e")
const DR_WOOD := Color("#6a3018")


static func _dr_spots(img: Image, x: int, y: int, w: int, h: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v * 977 + w * 31 + h
	for k in maxi(2, w * h / 45):  # 불규칙한 녹 얼룩 덩어리
		var cx := x + rng.randi_range(0, maxi(0, w - 1))
		var cy := y + rng.randi_range(0, maxi(0, h - 1))
		var c := DR_RUST if k % 3 else Color("#4a2410")
		for j in rng.randi_range(2, 5):
			var px := cx + rng.randi_range(-1, 1)
			var py := cy + rng.randi_range(-1, 1)
			if px >= 0 and py >= 0 and px < img.get_width() and py < img.get_height() and img.get_pixel(px, py).a > 0.5:
				_p(img, px, py, c)


static func _dr_flail(img: Image, c: Vector2) -> void:
	# 흰 꽃 덩이 + 덩굴 + 잎, 아래로 휜 낫 날
	for i in 14:
		var t := i / 13.0
		var q := c + Vector2(2 + t * 3, 5 + t * 9)
		_r(img, int(q.x) - 1, int(q.y), 3 - int(t * 2), 1, Color("#3a3a3e"))
		_p(img, int(q.x) + 1, int(q.y), Color("#8a2a1a") if i > 8 else Color("#5a5a60"))
	for k in 8:  # 잎
		var a := TAU * k / 8.0
		EnemyArt._ln(img, c + Vector2.from_angle(a) * 4.0, c + Vector2.from_angle(a + 0.2) * 8.0, DR_VINE, 2)
	EnemyArt._ellipse(img, c.x, c.y, 5.5, 5.0, DR_FUR)
	EnemyArt._ellipse(img, c.x + 1, c.y + 1, 3.0, 2.5, DR_FUR_DK)
	EnemyArt._ln(img, c + Vector2(-5, -1), c + Vector2(4, 3), DR_VINE)
	EnemyArt._ln(img, c + Vector2(-2, -5), c + Vector2(1, 5), DR_VINE)


static func _dongrang_twist(img: Image, pose: String) -> void:
	var gy := 82
	var bob := 1 if pose == "rest1" else 0
	var hurt := pose == "hurt"
	var dx := {"raised": -3, "swing": 4, "swung": 3, "hurt": -1}.get(pose, 0) as int
	var step := 2 if pose == "walk1" else 0
	var bx := 50 + dx
	var by := 50 + bob + {"swing": 2, "swung": 3, "raised": -1}.get(pose, 0) as int  # 돌진할 때 몸을 낮춤
	# 꼬리 (뒤로 길게, 끝에 술)
	for i in 30:
		var q := _bez(Vector2(bx - 22, by - 6), Vector2(bx - 34, by - 26), Vector2(bx - 42, by - 10), i / 29.0)
		_r(img, int(q.x), int(q.y), 2, 1, Color("#3a2010"))
	_r(img, bx - 44, by - 10, 3, 6, Color("#5a3018"))
	# 뒷다리 (나무 같은 다리, 얼룩)
	for lx: int in [bx - 18, bx - 10]:
		var s := step if lx == bx - 18 else -step
		_r(img, lx + s, by + 2, 5, gy - by - 4, DR_WOOD)
		_r(img, lx + s + 3, by + 2, 2, gy - by - 4, Color("#4a200e"))
		_r(img, lx + s - 1, gy - 3, 7, 3, Color("#3a1a0a"))
		_dr_spots(img, lx + s, by + 2, 5, gy - by - 4, lx)
	# 앞다리 (덩굴 감김)
	for lx: int in [bx + 10, bx + 17]:
		var s := -step if lx == bx + 10 else step
		_r(img, lx + s, by + 4, 4, gy - by - 6, DR_VINE)
		for k in range(by + 6, gy - 3, 4):
			_r(img, lx + s - 1, k, 6, 1, Color("#3e5228"))
		_r(img, lx + s - 1, gy - 3, 6, 3, Color("#1a2210"))
	# 몸통 + 망토 (겨자색, 녹 얼룩, 짙은 테두리)
	_r(img, bx - 22, by - 12, 42, 16, DR_MUST)
	_r(img, bx - 22, by + 2, 42, 3, DR_MUST_DK)
	_r(img, bx - 22, by - 12, 42, 1, Color("#c8963a"))
	for x in range(bx - 22, bx + 20, 6):  # 망토 아랫단 뾰족
		_r(img, x, by + 5, 4, 2, DR_MUST_DK)
		_p(img, x + 1, by + 7, DR_MUST_DK)
	_dr_spots(img, bx - 22, by - 12, 42, 16, 5)
	# 가슴의 베이지 천 + 리본
	_r(img, bx + 8, by - 14, 10, 16, Color("#8a6a50"))
	_r(img, bx + 11, by - 12, 4, 2, Color("#c8b098"))
	_r(img, bx + 12, by - 10, 2, 8, Color("#a8886a"))
	# 휘날리는 초록 띠 (머리 뒤로)
	for i in 26:
		var q := _bez(Vector2(bx + 10, by - 30), Vector2(bx - 4, by - 42), Vector2(bx - 18, by - 30), i / 25.0)
		_r(img, int(q.x), int(q.y) + int(sin(i * 0.6) * 1.5), 2, 2, DR_VINE)
	# 머리: 흰 갈기 + 기울어진 겨자색 네모 머리 + 뿔 + 송곳니 입
	var hx := bx + 16 + {"swing": 4, "swung": 3, "raised": -1}.get(pose, 0) as int  # 예고 때 머리를 치켜들고 → 물 때 앞으로 내밂
	var hy := by - 26 + (2 if hurt else 0) + {"raised": -5, "swing": 3, "swung": 2}.get(pose, 0) as int
	for k in 10:  # 짙은 잎이 섞인 갈기
		var a := TAU * k / 10.0
		EnemyArt._ln(img, Vector2(hx, hy), Vector2(hx, hy) + Vector2.from_angle(a) * 13.0, DR_VINE, 2)
	EnemyArt._ellipse(img, hx, hy + 2, 11.0, 11.0, DR_FUR)
	EnemyArt._ellipse(img, hx + 2, hy + 6, 7.0, 5.0, DR_FUR_DK)
	for y in range(-8, 7):
		for x in range(-7, 10):
			var q := Vector2(x, y).rotated(-0.25)
			_p(img, hx + int(round(q.x)), hy - 2 + int(round(q.y)), DR_MUST if x < 8 else DR_MUST_DK)
	_dr_spots(img, hx - 7, hy - 10, 17, 15, 9)
	_r(img, hx - 1, hy - 6, 2, 3, Color("#f0ece4"))  # 뿔
	_p(img, hx, hy - 7, Color("#f0ece4"))
	var mh := {"raised": 7, "swing": 9, "swung": 2}.get(pose, 3) as int  # 입을 크게 벌렸다가 → 물고 다묾
	_r(img, hx + 3, hy + 6, 8, mh, Color("#5a0a0a"))  # 벌린 입
	if mh > 4:
		_r(img, hx + 4, hy + 7, 6, mh - 2, Color("#2a0404"))
	for k in 4:
		_p(img, hx + 4 + k * 2, hy + 6, Color("#f0ece4"))
		if mh > 3:
			_p(img, hx + 4 + k * 2, hy + 5 + mh, Color("#f0ece4"))
	if hurt:
		_r(img, hx + 2, hy - 3, 3, 1, Color("#ffffff"))
	# 밧줄 + 꽃 덩이 철퇴: 평소 앞쪽 바닥에 → 예고 때 뒤로 끌어당김 → 돌진하며 앞으로 휘두름
	var paw := Vector2(bx + 12, by + 8)
	var fc: Vector2 = {"raised": Vector2(bx - 8, gy - 8), "swing": Vector2(bx + 44, by - 4), "swung": Vector2(bx + 42, by + 10)}.get(pose, Vector2(bx + 36, gy - 12))
	for i in 20:
		var q := _bez(paw, (paw + fc) * 0.5 + Vector2(0, 8), fc, i / 19.0)
		_p(img, int(q.x), int(q.y), Color("#c8b898") if i % 2 else Color("#8a7a5a"))
	_dr_flail(img, fc)


# ───────────────────────── 동랑 2페이즈: 개화 E.G.O::마름 (사용자 지정, 아직 미연결) ─────────────────────────
# 참고 그림을 보고 새로 그림: 겨자빛 네모 머리(흰 뿔 둘), 녹 얼룩 겨자색 겉옷, 흰 앞치마와 검은 리본, 꼬인 밧줄,
# 검은 장화, 밧줄을 감은 커다란 나무 쟁기(검은 쇠 보습). 오른쪽을 본다.

static func _dr_plough(img: Image, grip: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for i in range(-12, 40):  # 굵은 나무 자루
		var q := grip + d * i
		_r(img, int(round(q.x)), int(round(q.y)), 2, 2, Color("#4a3428") if i % 7 else Color("#2a1a12"))
	var head := grip + d * 40.0
	for i in range(-8, 10):  # 가로 나무 틀
		var q := head + n * i
		_r(img, int(round(q.x)), int(round(q.y)), 2, 2, Color("#5a4030"))
	for i in 3:  # 틀의 세로 살
		var a := head + n * (-5 + i * 5)
		EnemyArt._ln(img, a, a - d * 5.0, Color("#3a2a20"), 2)
	# 검은 쇠 보습 (넓적하고 끝이 휜 날)
	for i in 20:
		var t := i / 19.0
		var c := head + d * (2 + i) + n * (-7 + t * 9)
		var hw := int(round(lerpf(8.0, 0.0, t * t)))
		for s in range(-hw, hw + 1):
			var q := c + n * s
			_p(img, int(round(q.x)), int(round(q.y)), Color("#3a3a3e") if s > -hw else Color("#6a6a70"))
	for i in 10:  # 감긴 밧줄
		var q := grip + d * (6 + i) + n * (1 if i % 2 else -1)
		_p(img, int(round(q.x)), int(round(q.y)), Color("#c8b898"))


static func _withering_dongrang(img: Image, pose: String) -> void:
	var gy := 96
	var bob := 1 if pose == "rest1" else 0
	var lift := 1 if pose == "walk1" else 0
	var hurt := pose == "hurt"
	var cx := 40 + (-1 if hurt else 0) + {"raised": -2, "swing": 3, "swung": 4}.get(pose, 0) as int  # 쟁기를 들며 뒤로 젖혔다가 → 내리찍으며 앞으로 숙임
	var top := 40 + bob + {"raised": -2, "swing": 1, "swung": 3}.get(pose, 0) as int
	# 장화 + 다리
	for lx: int in [cx - 7, cx + 1]:
		var l := lift if lx == cx - 7 else 0
		_r(img, lx, top + 38, 6, gy - top - 38 - l, Color("#2a2a2e"))
		_r(img, lx, gy - 3 - l, 7, 3, Color("#141418"))
	# 겉옷 + 흰 앞치마
	_r(img, cx - 11, top + 12, 22, 26, DR_MUST)
	_r(img, cx + 8, top + 12, 3, 26, DR_MUST_DK)
	_r(img, cx - 11, top + 12, 22, 1, Color("#c8963a"))
	_dr_spots(img, cx - 11, top + 12, 22, 26, 3)
	_r(img, cx - 5, top + 16, 10, 25, Color("#e8e4dc"))
	_r(img, cx + 3, top + 16, 2, 25, Color("#c0bcb4"))
	_r(img, cx - 2, top + 13, 4, 3, Color("#1a1210"))  # 검은 리본
	_r(img, cx, top + 16, 1, 6, Color("#1a1210"))
	for k in 12:  # 꼬인 밧줄 (양쪽)
		_p(img, cx - 8 + (k % 2), top + 13 + k * 2, Color("#c8b898"))
		_p(img, cx + 7 - (k % 2), top + 13 + k * 2, Color("#c8b898"))
	# 머리: 기울어진 겨자색 네모 + 흰 뿔 둘
	for y in range(-9, 8):
		for x in range(-8, 9):
			var q := Vector2(x, y).rotated(0.12)
			_p(img, cx + int(round(q.x)), top + 2 + int(round(q.y)), DR_MUST if x < 6 else DR_MUST_DK)
	_dr_spots(img, cx - 8, top - 7, 17, 17, 7)
	for hx: int in [cx - 3, cx + 4]:
		_r(img, hx, top - 2, 2, 3, Color("#f0ece4"))
		_p(img, hx + 1, top - 3, Color("#f0ece4"))
	if hurt:
		_r(img, cx - 2, top + 3, 5, 1, Color("#ffffff"))
	# 왼팔 (뒤)
	_r(img, cx - 14, top + 14, 4, 14, DR_MUST)
	# 쟁기: 평소 앞쪽으로 비스듬히 세워 듦 → 예고 때 머리 위로 → 앞으로 내리찍음
	var tab := {
		"raised": [Vector2(cx + 4, top + 8), Vector2(-0.2, -1)],
		"swing": [Vector2(cx + 12, top + 14), Vector2(1, -0.15)],
		"swung": [Vector2(cx + 12, top + 18), Vector2(1, 0.55)],
	}
	var sp: Array = tab.get(pose, [Vector2(cx + 12, top + 20), Vector2(0.95, -0.3)])
	var grip: Vector2 = sp[0]
	EnemyArt._ln(img, Vector2(cx + 9, top + 14), grip, DR_MUST, 3)
	_dr_plough(img, grip, (sp[1] as Vector2).normalized())
	_r(img, int(grip.x) - 1, int(grip.y) - 1, 3, 3, Color("#3a2a20"))


## 리카르도 (보스, 아직 스테이지에 넣지 않음). 사용자 제공 그림·영상을 참고만 해 새로 그린 픽셀 아트:
## 넘긴 분홍빛 붉은 머리, 보라로 빛나는 선글라스, 문신 있는 맨가슴, 검은 가시 깃털 테두리의 보라 표범 무늬 모피 코트,
## 금사슬 (목걸이·주먹·종아리), 사슬에 매달린 보라 상자, 흰 바지, 보라 표범 무늬 신발.
## 포즈: 기본·걷기·주먹(raised/swing/swung)·hurt + 강력한 공격용 dash(몸 낮춰 돌진) / crouch(넓게 웅크려 주먹을 얼굴 옆으로) / slam(낮게 엎어지며 땅을 내리침)
const RC_FUR := Color("#7a3ab0")
const RC_FUR_LT := Color("#a868d8")
const RC_FUR_DK := Color("#3a1458")
const RC_SPOT := Color("#1a0828")
const RC_FEATHER := Color("#100814")
const RC_SKIN := Color("#e0a888")
const RC_SKIN_DK := Color("#a86a58")
const RC_INK := Color("#3a2a4a")
const RC_HAIR := Color("#e05a6a")
const RC_HAIR_LT := Color("#ff8a9a")
const RC_GLASS := Color("#d060ff")
const RC_GOLD := Color("#f0c040")
const RC_GOLD_DK := Color("#a87a18")
const RC_WHITE := Color("#ece8f0")
const RC_WHITE_DK := Color("#b8b0c4")
const RC_W := 64
const RC_GY := 46


static func _rc_poly(img: Image, pts: PackedVector2Array, col: Color) -> void:
	var r := Rect2(pts[0], Vector2.ZERO)
	for q: Vector2 in pts:
		r = r.expand(q)
	for y in range(maxi(0, int(r.position.y)), mini(img.get_height(), int(r.end.y) + 1)):
		for x in range(maxi(0, int(r.position.x)), mini(img.get_width(), int(r.end.x) + 1)):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
				img.set_pixel(x, y, col)


static func _rc_chain(img: Image, a: Vector2, b: Vector2) -> void:
	var n := int(maxf(1.0, a.distance_to(b)))
	for k in n + 1:
		var q := a.lerp(b, float(k) / n)
		_p(img, int(round(q.x)), int(round(q.y)), RC_GOLD if k % 2 == 0 else RC_GOLD_DK)


## 털 부분에만 표범 무늬 점
static func _rc_spots(img: Image, r: Rect2, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for k in int(r.get_area() / 14.0):
		var px := int(r.position.x) + rng.randi_range(0, maxi(0, int(r.size.x) - 1))
		var py := int(r.position.y) + rng.randi_range(0, maxi(0, int(r.size.y) - 1))
		if px < 0 or py < 0 or px >= img.get_width() - 1 or py >= img.get_height():
			continue
		if not img.get_pixel(px, py).is_equal_approx(RC_FUR) or not img.get_pixel(px + 1, py).is_equal_approx(RC_FUR):
			continue
		_p(img, px, py, RC_SPOT)
		_p(img, px + 1, py, RC_FUR_LT)


static func _rc_feathers(img: Image, a: Vector2, b: Vector2, out: Vector2, n: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for k in n:
		var q := a.lerp(b, (k + 0.5) / n)
		EnemyArt._ln(img, q, q + out * rng.randf_range(2.0, 4.0) + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)), RC_FEATHER)


static func _rc_leg(img: Image, hip: Vector2, foot: Vector2, bend: float) -> void:
	var knee := (hip + foot) * 0.5 + Vector2(bend, 0)
	EnemyArt._ln(img, hip, knee, RC_WHITE, 3)
	EnemyArt._ln(img, knee, foot + Vector2(0, -2), RC_WHITE, 3)
	EnemyArt._ln(img, knee + Vector2(1, 0), foot + Vector2(1, -2), RC_WHITE_DK)
	for k in 2:  # 종아리 금사슬
		var c := knee.lerp(foot, 0.55 + k * 0.2)
		_rc_chain(img, c + Vector2(-2, 0), c + Vector2(2, 1))
	var f := Vector2i(int(foot.x), int(foot.y))
	_r(img, f.x - 2, f.y - 2, 5, 2, RC_FUR)  # 보라 표범 신발
	_p(img, f.x - 1, f.y - 2, RC_SPOT)
	_p(img, f.x + 2, f.y - 1, RC_SPOT)


static func _rc_fist(img: Image, at: Vector2) -> void:
	var f := Vector2i(int(at.x), int(at.y))
	_r(img, f.x - 1, f.y - 1, 4, 3, RC_SKIN)
	_rc_chain(img, Vector2(f.x - 1, f.y - 1), Vector2(f.x + 2, f.y))
	_rc_chain(img, Vector2(f.x - 1, f.y + 1), Vector2(f.x + 2, f.y + 1))


static func _ricardo(img: Image, pose: String) -> void:
	var gy := RC_GY
	var cx := 32
	var bob := 1 if pose == "rest1" else 0
	# 뼈대: 엉덩이 / 목 / 머리 / 두 발 / 앞·뒤 주먹 / 코트 자락 끌림
	var sk := {
		"hip": Vector2(cx, gy - 17), "neck": Vector2(cx, gy - 28 + bob), "head": Vector2(cx + 1, gy - 32 + bob),
		"fl": Vector2(cx - 4, gy), "fr": Vector2(cx + 4, gy),
		"ff": Vector2(cx + 7, gy - 19 + bob), "fb": Vector2(cx - 7, gy - 18 + bob), "trail": Vector2.ZERO,
	}
	match pose:
		"walk1":
			sk["fl"] = Vector2(cx - 7, gy - 1)
			sk["fr"] = Vector2(cx + 6, gy)
		"raised":
			sk["neck"] = Vector2(cx - 1, gy - 28)
			sk["head"] = Vector2(cx, gy - 32)
			sk["ff"] = Vector2(cx - 3, gy - 31)
		"swing":
			sk["neck"] = Vector2(cx + 2, gy - 28)
			sk["head"] = Vector2(cx + 4, gy - 32)
			sk["ff"] = Vector2(cx + 17, gy - 26)
			sk["fr"] = Vector2(cx + 7, gy)
		"swung":
			sk["neck"] = Vector2(cx + 3, gy - 27)
			sk["head"] = Vector2(cx + 5, gy - 31)
			sk["ff"] = Vector2(cx + 21, gy - 25)
			sk["fr"] = Vector2(cx + 9, gy)
			sk["trail"] = Vector2(-3, 0)
		"hurt":
			sk["neck"] = Vector2(cx - 3, gy - 27)
			sk["head"] = Vector2(cx - 4, gy - 31)
			sk["ff"] = Vector2(cx + 3, gy - 20)
		"dash":
			sk["hip"] = Vector2(cx - 2, gy - 13)
			sk["neck"] = Vector2(cx + 7, gy - 22)
			sk["head"] = Vector2(cx + 11, gy - 25)
			sk["fl"] = Vector2(cx - 11, gy - 2)
			sk["fr"] = Vector2(cx + 6, gy)
			sk["ff"] = Vector2(cx + 9, gy - 14)
			sk["fb"] = Vector2(cx - 7, gy - 14)
			sk["trail"] = Vector2(-12, -8)
		"crouch":
			sk["hip"] = Vector2(cx, gy - 12)
			sk["neck"] = Vector2(cx - 1, gy - 23)
			sk["head"] = Vector2(cx, gy - 27)
			sk["fl"] = Vector2(cx - 10, gy)
			sk["fr"] = Vector2(cx + 9, gy)
			sk["ff"] = Vector2(cx + 4, gy - 29)
			sk["fb"] = Vector2(cx - 9, gy - 12)
			sk["trail"] = Vector2(-4, 0)
		"slam":
			sk["hip"] = Vector2(cx - 4, gy - 10)
			sk["neck"] = Vector2(cx + 7, gy - 14)
			sk["head"] = Vector2(cx + 11, gy - 16)
			sk["fl"] = Vector2(cx - 13, gy)
			sk["fr"] = Vector2(cx + 3, gy)
			sk["ff"] = Vector2(cx + 21, gy - 2)
			sk["fb"] = Vector2(cx - 2, gy - 5)
			sk["trail"] = Vector2(-10, 2)
	var hip: Vector2 = sk["hip"]
	var neck: Vector2 = sk["neck"]
	var head: Vector2 = sk["head"]
	var trail: Vector2 = sk["trail"]
	var sl := neck + Vector2(-5, 1)  # 어깨
	var sr := neck + Vector2(5, 1)
	# 뒤쪽 팔 (모피 소매 + 사슬 주먹)
	EnemyArt._ln(img, sl, sk["fb"], RC_FUR_DK, 2)
	_rc_fist(img, sk["fb"])
	# 모피 코트 뒤 자락 (어깨에서 무릎 아래까지, 뒤로 끌림)
	var hem_l := Vector2(hip.x - 11, gy - 4) + trail
	var hem_r := Vector2(hip.x + 8, gy - 5)
	var coat := PackedVector2Array([sl + Vector2(-2, -1), sr + Vector2(2, -1), hem_r, hip + Vector2(0, 10) + trail * 0.4, hem_l])
	_rc_poly(img, coat, RC_FUR)
	EnemyArt._ln(img, sl + Vector2(-2, 1), hem_l, RC_FUR_LT)
	EnemyArt._ln(img, sr + Vector2(2, 1), hem_r, RC_FUR_DK)
	_rc_spots(img, Rect2(hem_l.x - 2, sl.y - 2, sr.x - hem_l.x + 6, gy - sl.y + 2), 7)
	_rc_feathers(img, sl + Vector2(-2, 0), hem_l, (Vector2(-1, 0.3) + trail.normalized() * 0.5).normalized(), 7, 3)
	_rc_feathers(img, hem_l, hem_r, Vector2(0, 1), 8, 5)
	# 다리 (흰 바지)
	_rc_leg(img, hip + Vector2(-2, 1), sk["fl"], -2.0)
	_rc_leg(img, hip + Vector2(2, 1), sk["fr"], 2.0)
	# 맨가슴 (문신·복근)
	var torso := PackedVector2Array([neck + Vector2(-4, 0), neck + Vector2(4, 0), hip + Vector2(3, 0), hip + Vector2(-3, 0)])
	_rc_poly(img, torso, RC_SKIN)
	EnemyArt._ln(img, neck + Vector2(4, 1), hip + Vector2(3, -1), RC_SKIN_DK)
	EnemyArt._ln(img, neck.lerp(hip, 0.45), hip + Vector2(0, -1), RC_SKIN_DK)
	for k in 2:
		var c := neck.lerp(hip, 0.55 + k * 0.18)
		_p(img, int(c.x) - 1, int(c.y), RC_SKIN_DK)
		_p(img, int(c.x) + 1, int(c.y), RC_SKIN_DK)
	for k in 3:  # 문신 (가슴 양쪽)
		var c := neck.lerp(hip, 0.15 + k * 0.12)
		_p(img, int(c.x) - 3, int(c.y), RC_INK)
		_p(img, int(c.x) + 3, int(c.y) + (k % 2), RC_INK)
	# 허리띠 + 금 버클
	EnemyArt._ln(img, hip + Vector2(-4, 0), hip + Vector2(4, 0), Color("#2a1a30"), 1)
	_p(img, int(hip.x), int(hip.y), RC_GOLD)
	# 금 목걸이 + 사슬에 매달린 보라 상자
	var nk := neck.lerp(hip, 0.3)
	_rc_chain(img, neck + Vector2(-3, 0), nk)
	_rc_chain(img, neck + Vector2(3, 0), nk)
	_r(img, int(nk.x) - 1, int(nk.y) + 1, 3, 3, Color("#8a3ad8"))
	_p(img, int(nk.x) - 1, int(nk.y) + 1, Color("#c88aff"))
	# 코트 앞섶 (가슴 양옆)
	EnemyArt._ln(img, sl + Vector2(1, 0), hip + Vector2(-4, 6), RC_FUR, 2)
	EnemyArt._ln(img, sr + Vector2(-1, 0), hip + Vector2(4, 5), RC_FUR, 2)
	_rc_spots(img, Rect2(sl.x - 1, sl.y, sr.x - sl.x + 3, hip.y - sl.y + 6), 11)
	# 어깨 모피 + 위로 솟은 검은 깃털
	for s: Vector2 in [sl, sr]:
		EnemyArt._ellipse(img, s.x, s.y, 3.5, 2.5, RC_FUR)
		_p(img, int(s.x) - 1, int(s.y), RC_SPOT)
	_rc_feathers(img, sl + Vector2(-4, -1), sr + Vector2(4, -1), Vector2(0, -1), 9, 9)
	# 머리 + 뒤로 넘긴 분홍빛 붉은 머리 + 보라 선글라스
	_r(img, int(neck.x) - 1, int(neck.y) - 2, 3, 3, RC_SKIN_DK)
	EnemyArt._ellipse(img, head.x, head.y, 3.0, 3.5, RC_SKIN)
	EnemyArt._ellipse(img, head.x - 1.5, head.y - 3.0, 3.8, 2.2, RC_HAIR)
	EnemyArt._ln(img, head + Vector2(2, -4), head + Vector2(-5, -1), RC_HAIR_LT)
	EnemyArt._ln(img, head + Vector2(0, -2), head + Vector2(-5, 1), RC_HAIR)
	_r(img, int(head.x) - 1, int(head.y), 5, 1, RC_GLASS)
	_p(img, int(head.x) + 3, int(head.y), Color("#f4d8ff"))
	_p(img, int(head.x), int(head.y) + 2, Color("#7a3a3a"))
	_p(img, int(head.x) + 1, int(head.y) + 2, Color("#7a3a3a"))
	# 앞쪽 팔 (모피 소매 → 사슬 감은 주먹)
	var ff: Vector2 = sk["ff"]
	EnemyArt._ln(img, sr, ff, RC_FUR, 2)
	EnemyArt._ln(img, sr + Vector2(0, 1), ff + Vector2(0, 1), RC_FUR_DK)
	_rc_fist(img, ff)
	if pose == "swing" or pose == "swung" or pose == "slam":
		_p(img, int(ff.x) + 3, int(ff.y), Color("#fff4c0"))
	if pose == "crouch":  # 주먹에 모이는 보라 빛
		_p(img, int(ff.x) + 1, int(ff.y) - 2, Color("#f0c8ff"))
		_p(img, int(ff.x) - 1, int(ff.y) - 2, RC_GLASS)


# ───────────────────────── 걷는 진주 (사용자 지정 환상체, 거울 던전 '이상한 기척' 방) ─────────────────────────
# 사용자 제공 그림·영상을 참고만 해서 새로 그림: 어둡게 얼룩진 큰 조개 껍데기, 마디진 긴 검은 거미 다리와 발톱,
# 껍데기 테두리를 따라 박힌 흰 눈, 입 속의 옅은 진주, 흘러내리는 초록 점액. 공격 때 윗껍데기가 위로 열리고
# (안쪽은 크림색 골), 점액을 앞으로 뿜는다. 오른쪽을 본다.

const WP_SHELL := Color("#3a3428")
const WP_SHELL_DK := Color("#1e1a14")
const WP_MOTTLE := [Color("#5a4e36"), Color("#2c2a1e"), Color("#4a4a30"), Color("#6a5a40")]
const WP_INNER := Color("#d8ccaa")
const WP_INNER_DK := Color("#a89a78")
const WP_LEG := Color("#0e0e10")
const WP_LEG_HI := Color("#2a2a30")
const WP_SLIME := Color("#6ae03a")
const WP_SLIME_DK := Color("#2a7a1a")
const WP_SLIME_HI := Color("#c8ff8a")
const WP_PEARL := Color("#e8e4dc")


## 마디진 거미 다리: 몸 → 높은 무릎 → 땅의 발, 끝에 발톱
static func _wp_leg(img: Image, root: Vector2, knee: Vector2, foot: Vector2, back: bool) -> void:
	var c := WP_LEG if not back else Color("#18181c")
	EnemyArt._ln(img, root, knee, c, 2)
	EnemyArt._ln(img, knee, foot, c, 1)
	_p(img, int(knee.x), int(knee.y) - 1, WP_LEG_HI)  # 무릎 마디
	_p(img, int(knee.x) + 1, int(knee.y), c)
	var mid := (knee + foot) * 0.5
	_p(img, int(mid.x) + 1, int(mid.y), c)  # 가운데 마디
	var out := signf(foot.x - root.x)
	EnemyArt._ln(img, foot, foot + Vector2(3.0 * out, 1), c)  # 발톱
	EnemyArt._ln(img, foot, foot + Vector2(-2.0 * out, 1), c)


## 얼룩진 껍데기 반쪽 (타원 안을 무늬로 채움)
static func _wp_valve(img: Image, c: Vector2, rx: float, ry: float, seed_v: int) -> void:
	EnemyArt._ellipse(img, c.x, c.y, rx + 1.0, ry + 1.0, WP_SHELL_DK)
	for y in range(int(c.y - ry), int(c.y + ry) + 1):
		for x in range(int(c.x - rx), int(c.x + rx) + 1):
			var d := Vector2((x + 0.5 - c.x) / rx, (y + 0.5 - c.y) / ry)
			if d.length() > 1.0:
				continue
			var n := sin(x * 0.9 + seed_v) * cos(y * 1.3 - seed_v * 0.7) + sin((x + y) * 0.45 + seed_v * 2.0)
			var col := WP_SHELL
			if n > 0.9:
				col = WP_MOTTLE[(x * 3 + y + seed_v) % 4]
			elif n < -0.9:
				col = WP_MOTTLE[1]
			if d.length() > 0.86:
				col = col.darkened(0.3)
			# 껍데기 결: 가장자리를 따라 동심 줄
			if absf(fmod(d.length() * 5.0, 1.0) - 0.5) < 0.07 and d.length() > 0.4:
				col = col.darkened(0.25)
			_p(img, x, y, col)


static func _wp_drip(img: Image, x: int, y: int, ln: int) -> void:
	for k in ln:
		_p(img, x, y + k, WP_SLIME if k < ln - 1 else WP_SLIME_HI)
		if k > 1:
			_p(img, x - 1, y + k - 1, WP_SLIME_DK)
	_p(img, x, y + ln + 1, WP_SLIME)


static func _walking_pearl(img: Image, pose: String) -> void:
	var gy := 72
	var hurt := pose == "hurt"
	var open := {"raised": 1.0, "swing": 0.85, "swung": 0.55}.get(pose, 0.0) as float
	var bob := {"rest1": 1, "walk1": -1, "raised": -3, "swing": 2, "swung": 1, "hurt": 2}.get(pose, 0) as int
	var lean := {"swing": 4, "swung": 3, "raised": -3, "hurt": -2}.get(pose, 0) as int
	var bx := 56 + lean
	var by := 46 + bob
	var step := 1.0 if pose == "walk1" else (-0.6 if pose == "rest1" else 0.0)
	# 다리 8개: 뒤쪽 넷(어둡게) 먼저, 앞쪽 넷 나중 — 몸보다 훨씬 높이 올라간 무릎, 넓게 벌어진 발
	var legs := [
		[Vector2(-12, 3), Vector2(-32, -26), Vector2(-50, 0)], [Vector2(-5, 5), Vector2(-18, -30), Vector2(-32, 0)],
		[Vector2(6, 5), Vector2(22, -30), Vector2(34, 0)], [Vector2(13, 3), Vector2(34, -26), Vector2(52, 0)],
	]
	for back in [true, false]:
		for i in legs.size():
			var L: Array = legs[i]
			var sh := Vector2(-3, -2) if back else Vector2(3, 2)
			var swing_x := step * (4.0 if (i % 2 == 0) == back else -4.0)
			var root := Vector2(bx, by) + (L[0] as Vector2) + sh * 0.5
			var knee := Vector2(bx, by) + (L[1] as Vector2) + sh + Vector2(swing_x * 0.5, 0)
			var foot := Vector2(bx + (L[2] as Vector2).x + sh.x + swing_x, gy - (0 if back else -1) - (3 if back else 1))
			if pose == "raised" and not back:  # 껍데기를 여는 동안 앞다리로 버팀
				knee.y -= 3
			_wp_leg(img, root, knee, foot, back)
		if back:
			# 아래 껍데기 (몸통)
			_wp_valve(img, Vector2(bx, by + 4), 22.0, 10.0, 3)
	# 입 속: 초록 점액 덩어리와 진주 (어두운 점액 + 밝은 거품·윤곽)
	var mouth := Vector2(bx + 6, by - 2)
	var mh := 1.5 + open * 4.0
	EnemyArt._ellipse(img, mouth.x, mouth.y + 1, 14.0, mh + 1.0, Color("#16300e"))
	EnemyArt._ellipse(img, mouth.x + 1, mouth.y + 1, 12.0, mh, WP_SLIME_DK)
	for k in 9:  # 덩어리진 점액 알갱이
		var q := mouth + Vector2(-10 + k * 2.6, sin(k * 1.7) * mh * 0.6)
		_p(img, int(q.x), int(q.y), WP_SLIME if k % 3 else WP_SLIME_HI)
		_p(img, int(q.x) + 1, int(q.y), WP_SLIME)
	EnemyArt._ellipse(img, mouth.x + 8, mouth.y - open * 1.5, 2.6 + open * 0.6, 2.6 + open * 0.6, WP_PEARL if not hurt else Color.WHITE)  # 진주
	_p(img, int(mouth.x + 7), int(mouth.y - 1 - open * 1.5), Color.WHITE)
	_p(img, int(mouth.x + 9), int(mouth.y + 1 - open * 1.5), Color("#b8b0a4"))
	# 윗껍데기: 닫혀 있으면 몸을 덮는 얼룩 껍데기, 열리면 뒤쪽 경첩을 축으로 위로 솟아 크림색 안쪽 골이 보인다
	var hinge := Vector2(bx - 17, by - 1)
	if open <= 0.0:
		_wp_valve(img, Vector2(bx - 1, by - 5), 22.0, 8.0, 7)
		_r(img, bx + 12, by - 1, 8, 2, WP_SLIME_DK)  # 껍데기 틈으로 새는 점액
		_p(img, bx + 14, by - 1, WP_SLIME_HI)
	else:
		_wp_open_valve(img, hinge, deg_to_rad(-90.0 + (1.0 - open) * 40.0), 30.0 + open * 6.0, 11.0)
	# 테두리를 따라 박힌 흰 눈 (아래 껍데기 윗선)
	for k in 7:
		var ex := bx - 15 + k * 5
		var ey := by - 1 + int(absf(k - 3) * 0.6)
		_r(img, ex, ey, 2, 2, Color.WHITE if not hurt else Color("#ffb0b0"))
		_p(img, ex + 1, ey + 1, Color("#202018"))  # 눈동자
	# 흘러내리는 초록 점액 (입·껍데기 아래로)
	_wp_drip(img, bx + 12, by + 2, 6 + int(open * 4))
	_wp_drip(img, bx + 3, by + 6, 8)
	_wp_drip(img, bx - 8, by + 8, 5)
	_wp_drip(img, bx + 17, by + 4, 4)
	# 발밑에 고인 점액
	for x in range(bx - 14, bx + 20):
		if (x * 7) % 5 != 0:
			_p(img, x, gy - 1, WP_SLIME_DK)
	_r(img, bx - 6, gy - 2, 8, 1, WP_SLIME)
	if pose == "swing" or pose == "swung":  # 입에서 앞으로 뿜는 점액 덩어리 (굵게 부풀며 퍼진다)
		var reach := 20.0 if pose == "swing" else 13.0
		var i := 0.0
		while i < reach:
			var q := mouth + Vector2(12 + i, -1 - i * 0.2 + sin(i * 0.9) * 2.0)
			var r := 2.2 + i / reach * 3.5
			EnemyArt._ellipse(img, q.x, q.y, r + 0.8, r + 0.6, Color("#16300e"))
			EnemyArt._ellipse(img, q.x, q.y, r, r * 0.85, WP_SLIME_DK)
			_p(img, int(q.x - r * 0.4), int(q.y - r * 0.5), WP_SLIME)
			_p(img, int(q.x), int(q.y - r * 0.7), WP_SLIME_HI)
			i += 3.0


## 열린 윗껍데기: 경첩에서 ang 방향으로 길쭉한 타원 반쪽. 안쪽은 크림색, 경첩에서 퍼지는 골, 가장자리는 어두운 얼룩 테
static func _wp_open_valve(img: Image, hinge: Vector2, ang: float, length: float, width: float) -> void:
	var ax := Vector2(cos(ang), sin(ang))
	var side := Vector2(-ax.y, ax.x)
	var c := hinge + ax * length * 0.5
	var rx := length * 0.5
	var ry := width
	for y in range(int(c.y - length), int(c.y + length) + 1):
		for x in range(int(c.x - length), int(c.x + length) + 1):
			var d := Vector2(x + 0.5, y + 0.5) - c
			var u := d.dot(ax) / rx
			var v := d.dot(side) / ry
			var r := Vector2(u, v).length()
			if r > 1.0:
				continue
			var col := WP_INNER
			var from_h := Vector2(x + 0.5, y + 0.5) - hinge
			var rib := sin(atan2(from_h.dot(side), from_h.dot(ax)) * 22.0)
			if rib > 0.55:
				col = WP_INNER_DK
			if r > 0.8:
				col = WP_MOTTLE[(x + y * 3) % 4] if r < 0.9 else WP_SHELL_DK
			_p(img, x, y, col)
	var tip := hinge + ax * length
	for k in 3:  # 끝의 이빨 같은 돌기
		var q := tip - ax * (2 + k * 3) + side * (width * 0.75 - k)
		_p(img, int(q.x), int(q.y), Color.WHITE)


# ───────────────────────── 경멸의 나선 (사용자 지정 환상체, 거울 던전 정예 방) ─────────────────────────
# 사용자 제공 일러스트·스킬 영상을 참고만 해서 새로 그림: 공중에 떠 있는 몸. 금빛 가시 격자로 엮인 머리와 붉은 눈,
# 위로 솟은 검은 뿔, 왼쪽 위로 치켜든 검붉은 기둥(핏물이 흘러내림), 오른쪽으로 뻗은 금빛 가지 발톱,
# 아래로 갈수록 가늘게 꼬인 검은 지그재그 몸과 회색 판, 끝은 뾰족하게. 오른쪽을 본다.

const CS_INK := Color("#0c0806")
const CS_GOLD := Color("#d8a030")
const CS_GOLD_HI := Color("#f8d870")
const CS_GOLD_DK := Color("#8a5a14")
const CS_ORANGE := Color("#e87a24")
const CS_RED := Color("#d81818")
const CS_BLOCK := Color("#3a1414")
const CS_BLOCK_HI := Color("#5a2020")
const CS_SLATE := Color("#3a3a3e")


## 금빛 가지 하나 (검은 외곽 + 금빛 + 끝은 주황), 꺾이며 뻗는다
static func _cs_branch(img: Image, a: Vector2, ang: float, ln: float, seed_v: int, forks: bool) -> void:
	var p := a
	var d := Vector2.from_angle(ang)
	for seg in 4:
		var q := p + d * ln * 0.25
		EnemyArt._ln(img, p + Vector2(0, 1), q + Vector2(0, 1), CS_INK, 2)
		EnemyArt._ln(img, p, q, CS_GOLD if seg < 2 else (CS_GOLD_HI if seg == 2 else CS_ORANGE))
		if forks and seg == 1:
			var fq := q + d.rotated(-0.9 if seed_v % 2 else 0.9) * ln * 0.22
			EnemyArt._ln(img, q + Vector2(0, 1), fq + Vector2(0, 1), CS_INK)
			EnemyArt._ln(img, q, fq, CS_GOLD)
		p = q
		d = d.rotated(sin(seed_v * 2.1 + seg * 1.9) * 0.55)


static func _contempt_spiral(img: Image, pose: String) -> void:
	var hurt := pose == "hurt"
	var bob := {"rest1": -2, "walk1": -1, "raised": -4, "swing": 1, "swung": 0, "hurt": 2}.get(pose, 0) as int
	var lean := {"raised": -3, "swing": 4, "swung": 3, "hurt": -3}.get(pose, 0) as int
	var cx := 44 + lean
	var cy := 44 + bob
	# 아래로 꼬인 지그재그 몸 (검은 띠 + 금빛 줄이 감김), 끝으로 갈수록 가늘다
	var p := Vector2(cx - 2, cy + 10)
	for k in 8:
		var w := 12.0 - k * 1.3
		var q := Vector2(cx - 2 + (6.0 if k % 2 == 0 else -6.0) * (1.0 - k * 0.07), cy + 16 + k * 6.0)
		for o in range(-int(w * 0.5), int(w * 0.5) + 1):
			EnemyArt._ln(img, p + Vector2(o, 0), q + Vector2(o * 0.8, 0), CS_INK)
		if k % 2 == 1:
			EnemyArt._ln(img, p + Vector2(-w * 0.4, 0), q + Vector2(w * 0.2, 0), CS_GOLD)
			EnemyArt._ln(img, p + Vector2(-w * 0.4, -1), q + Vector2(w * 0.2, -1), CS_GOLD_DK)
		p = q
	_p(img, int(p.x), int(p.y) + 2, CS_INK)
	_p(img, int(p.x), int(p.y) + 3, CS_ORANGE)
	# 허리의 회색 판들 (엇갈린 두꺼운 판)
	for k in 4:
		var a := Vector2(cx - 10 + k * 5, cy + 18 + (k % 2) * 3)
		var b := a + Vector2(4 + k, 12 - k)
		EnemyArt._ln(img, a, b, CS_INK, 2)
		EnemyArt._ln(img, a + Vector2(1, 0), b + Vector2(1, -1), CS_SLATE)
	_r(img, cx - 6, cy + 16, 8, 3, Color("#5a3418"))  # 갈색 띠
	# 몸통 가슴: 검은 가시 덩어리
	EnemyArt._ellipse(img, cx, cy + 6, 10.0, 9.0, CS_INK)
	for k in 7:  # 사방으로 삐죽한 검은 가시
		var a := TAU * k / 7.0 + 0.3
		EnemyArt._ln(img, Vector2(cx, cy + 6), Vector2(cx, cy + 6) + Vector2.from_angle(a) * 13.0, CS_INK, 2)
	# 왼쪽 위로 치켜든 검붉은 기둥 (핏물이 흘러내림)
	var lift := {"raised": -2, "swing": -1, "swung": -1}.get(pose, 0) as int
	var bx := cx - 27
	var by := cy - 34 + lift + bob / 2
	for o in range(-2, 3):  # 굵은 팔 (금빛 결)
		EnemyArt._ln(img, Vector2(cx - 6, cy + o), Vector2(bx + 8 + o, by + 26), CS_INK)
	EnemyArt._ln(img, Vector2(cx - 6, cy - 1), Vector2(bx + 9, by + 25), CS_GOLD)
	EnemyArt._ln(img, Vector2(cx - 4, cy + 2), Vector2(bx + 11, by + 27), CS_GOLD_DK)
	_r(img, bx - 1, by - 1, 15, 28, CS_INK)
	_r(img, bx, by, 13, 26, CS_BLOCK)
	_r(img, bx + 2, by + 2, 3, 20, CS_BLOCK_HI)
	for k in 4:  # 윗면 톱니 (주먹 마디처럼)
		_r(img, bx + k * 3 + 1, by - 3, 2, 3, CS_INK)
		_p(img, bx + k * 3 + 1, by - 2, CS_BLOCK_HI)
	_r(img, bx, by + 18, 13, 2, CS_GOLD)  # 금빛 띠
	for k in 3:  # 흘러내리는 핏줄기 (기둥 아래로 길게)
		var dx := bx + 3 + k * 4
		var ln := 8 + k * 5
		_r(img, dx, by + 4 + k * 3, 1, ln, CS_RED)
		_p(img, dx, by + 4 + k * 3 + ln, Color("#ff5050"))
	# 가슴을 감싼 금빛 가시 틀 (뾰족하게 꺾인 굵은 금빛 선들)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var prev := Vector2(cx, cy + 6) + Vector2.from_angle(0.0) * 11.0
	for k in range(1, 15):
		var a := TAU * k / 14.0
		var q := Vector2(cx, cy + 6) + Vector2.from_angle(a) * (9.0 if k % 2 else 14.0)
		EnemyArt._ln(img, prev + Vector2(0, 1), q + Vector2(0, 1), CS_INK)
		EnemyArt._ln(img, prev, q, CS_GOLD if k % 3 else CS_GOLD_HI)
		prev = q
	for k in 4:  # 안쪽 엇갈린 금빛 살
		var a := Vector2(cx + rng.randi_range(-7, 7), cy + rng.randi_range(-1, 12))
		EnemyArt._ln(img, a, a + Vector2(rng.randi_range(-6, 6), rng.randi_range(-5, 5)), CS_GOLD_DK)
	# 머리: 금빛 가시 격자 (뾰족한 고리들), 붉은 눈, 위로 솟은 검은 뿔
	var hx := cx + 6
	var hy := cy - 12
	EnemyArt._ln(img, Vector2(hx - 2, hy - 4), Vector2(hx + 6, hy - 26 + lift / 2), CS_INK, 2)  # 뿔
	EnemyArt._ln(img, Vector2(hx + 6, hy - 26 + lift / 2), Vector2(hx + 14, hy - 30 + lift / 2), CS_INK)
	EnemyArt._ellipse(img, hx, hy, 9.0, 8.0, CS_INK)
	for k in 8:  # 격자: 머리를 감싸는 날카로운 금빛 고리
		var a0 := TAU * k / 8.0
		var q0 := Vector2(hx, hy) + Vector2.from_angle(a0) * 7.0
		var q1 := Vector2(hx, hy) + Vector2.from_angle(a0 + 0.9) * 10.0
		EnemyArt._ln(img, q0, q1, CS_GOLD if k % 3 else CS_GOLD_HI)
		_p(img, int(q1.x), int(q1.y), CS_GOLD_DK)
	EnemyArt._ln(img, Vector2(hx - 6, hy - 2), Vector2(hx + 6, hy + 3), CS_GOLD)
	EnemyArt._ln(img, Vector2(hx - 5, hy + 4), Vector2(hx + 5, hy - 4), CS_GOLD_DK)
	EnemyArt._ellipse(img, hx + 1, hy, 2.6, 2.6, CS_INK)
	EnemyArt._ellipse(img, hx + 1, hy, 1.8, 1.8, CS_RED if not hurt else Color.WHITE)  # 붉은 눈
	_p(img, hx + 1, hy - 1, Color("#ffb0a0"))
	# 오른쪽으로 뻗은 금빛 가지 발톱 (공격 때 더 넓게, 앞으로)
	var spread := {"raised": 1.35, "swing": 1.15, "swung": 1.0}.get(pose, 0.85) as float
	var aim := {"swing": 0.35, "swung": 0.25, "raised": -0.4}.get(pose, 0.0) as float
	var root := Vector2(cx + 8, cy + 2)
	for k in 4:
		var ang := -0.9 + k * 0.42 * spread + aim
		_cs_branch(img, root + Vector2(0, k - 2), ang, 30.0 + (6.0 if k == 1 else 0.0) * spread, k + 3, k != 3)
	_cs_branch(img, Vector2(cx - 4, cy + 4), PI * 0.75, 16.0, 9, false)  # 왼쪽 아래 짧은 가지
	if pose == "swing":  # 가지 끝에 모이는 빛
		for k in 3:
			var tip := root + Vector2.from_angle(-0.5 + k * 0.4 + aim) * 32.0
			_r(img, int(tip.x), int(tip.y), 2, 2, CS_GOLD_HI)


# ───────────────── 나는 비워내느니 (사용자 지정 환상체, 참고 그림을 보고 새로 그림) ─────────────────
# 깨진 돌 고리를 등에 진, 피 얼룩진 회색 석상. 관을 쓰고 한쪽 눈만 붉게 빛나며, 한 손을 들어 올렸다.
# 아래는 테두리에 무늬가 있는 청동 그릇 받침과 기둥 받침.
const RB_INK := Color("#0a0808")
const RB_STONE := Color("#5e5a58")
const RB_STONE_HI := Color("#8a8480")
const RB_STONE_DK := Color("#3a3634")
const RB_BLOOD := Color("#6a1414")
const RB_BLOOD_HI := Color("#9a2020")
const RB_BRONZE := Color("#5a4030")
const RB_BRONZE_HI := Color("#8a6a48")
const RB_EYE := Color("#ff2a2a")


static func _red_buddha(img: Image, pose: String) -> void:
	var bob := {"rest1": -1, "raised": -2, "swing": 0, "swung": 0, "hurt": 1}.get(pose, 0) as int
	var cx := 38
	var hurt := pose == "hurt"
	var glow := pose in ["raised", "swing"]
	# 등 뒤의 깨진 돌 고리 (조각 사이가 끊김)
	var rc := Vector2(cx, 44 + bob)
	for k in 22:
		if k in [3, 4, 15]:  # 떨어져 나간 자리
			continue
		var a0 := -PI * 0.5 + TAU * k / 22.0 + 0.04
		var a1 := a0 + TAU / 22.0 - 0.1
		for r in range(30, 36):
			for t in 6:
				var a := lerpf(a0, a1, t / 5.0)
				var c := RB_INK if r == 30 or r == 35 else (RB_STONE_HI if r == 31 else RB_STONE_DK)
				_p(img, int(rc.x + cos(a) * r), int(rc.y + sin(a) * r), c)
	# 기둥 받침 (맨 아래)
	_r(img, cx - 15, 94, 30, 14, RB_INK)
	_r(img, cx - 14, 95, 28, 12, RB_BRONZE)
	for x in range(cx - 13, cx + 14, 5):
		_r(img, x, 97, 2, 8, RB_BRONZE_HI)
	_r(img, cx - 14, 103, 28, 1, RB_INK)
	# 청동 그릇 받침: 위가 넓은 사발 + 테두리 톱니 무늬
	EnemyArt._ellipse(img, cx, 82, 26.0, 13.0, RB_INK)
	EnemyArt._ellipse(img, cx, 82, 25.0, 12.0, RB_BRONZE)
	EnemyArt._ellipse(img, cx, 79, 22.0, 6.0, RB_BRONZE_HI)
	_r(img, cx - 26, 72, 53, 6, RB_INK)
	_r(img, cx - 25, 73, 51, 4, RB_BRONZE_HI)
	for x in range(cx - 24, cx + 25, 4):
		_r(img, x, 74, 2, 2, RB_INK)
	for x in range(cx - 20, cx + 21, 6):
		_r(img, x, 84, 3, 3, RB_INK)
	# 앉은 몸: 넓게 퍼진 다리 위 법의 (아래가 넓은 사다리꼴)
	var by := 38 + bob
	for y in range(by, 74):
		var t := float(y - by) / float(74 - by)
		var w := int(lerpf(10.0, 24.0, t))
		_r(img, cx - w - 1, y, w * 2 + 3, 1, RB_INK)
		_r(img, cx - w, y, w * 2 + 1, 1, RB_STONE)
		_r(img, cx - w, y, maxi(1, w / 2), 1, RB_STONE_HI)  # 빛 받는 왼쪽
		_r(img, cx + w - maxi(1, w / 3), y, maxi(1, w / 3) + 1, 1, RB_STONE_DK)  # 그늘진 오른쪽
	# 무릎 (가로로 길게)
	EnemyArt._ellipse(img, cx, 68, 25.0, 6.0, RB_INK)
	EnemyArt._ellipse(img, cx, 67, 24.0, 5.0, RB_STONE_HI)
	# 법의 주름 (어두운 사선)
	for k in 3:  # 아래로 퍼지는 큰 주름 세 줄
		EnemyArt._ln(img, Vector2(cx - 3 + k * 3, by + 12), Vector2(cx - 12 + k * 12, 64), RB_STONE_DK)
	EnemyArt._ln(img, Vector2(cx - 8, by + 4), Vector2(cx + 6, by + 16), RB_STONE_DK)  # 어깨에서 비스듬히 걸친 가사 자락
	EnemyArt._ln(img, Vector2(cx - 8, by + 5), Vector2(cx + 6, by + 17), RB_STONE_HI)
	# 피 얼룩 (가슴·무릎·받침)
	for sp: Array in [[cx + 4, by + 10, 4.0, 3.0], [cx - 10, 64, 5.0, 2.5], [cx + 12, 60, 3.0, 4.0], [cx - 4, by + 20, 2.5, 3.5], [cx + 16, 80, 4.0, 2.0], [cx - 18, 76, 3.0, 2.0]]:
		EnemyArt._ellipse(img, float(sp[0]), float(sp[1]), float(sp[2]), float(sp[3]), RB_BLOOD)
		_p(img, int(sp[0]) - 1, int(sp[1]) - 1, RB_BLOOD_HI)
	for k in 4:  # 흘러내린 핏줄기
		var x0 := cx - 12 + k * 8
		EnemyArt._ln(img, Vector2(x0, by + 14 + k * 3), Vector2(x0 + 1, by + 24 + k * 4), RB_BLOOD)
	# 머리 위로 늘어진 두건 + 관
	var hy := 20 + bob + (1 if hurt else 0)
	EnemyArt._ellipse(img, cx, hy + 12, 10.0, 12.0, RB_INK)
	EnemyArt._ellipse(img, cx, hy + 12, 9.0, 11.0, RB_STONE)
	_r(img, cx - 10, hy + 12, 3, 16, RB_STONE_DK)  # 늘어진 두건 자락
	_r(img, cx + 8, hy + 12, 3, 16, RB_STONE_DK)
	# 관: 위가 들쭉날쭉한 띠
	_r(img, cx - 8, hy - 1, 17, 6, RB_INK)
	_r(img, cx - 7, hy, 15, 4, RB_STONE_HI)
	for k in 4:
		_r(img, cx - 7 + k * 4, hy - 4 - (k % 2) * 2, 3, 4 + (k % 2) * 2, RB_INK)
		_r(img, cx - 6 + k * 4, hy - 3 - (k % 2) * 2, 1, 3 + (k % 2) * 2, RB_STONE_HI)
	# 얼굴: 눈 감은 쪽 선 + 붉게 빛나는 한쪽 눈
	EnemyArt._ellipse(img, cx, hy + 11, 6.0, 7.0, RB_STONE_HI)
	EnemyArt._ln(img, Vector2(cx - 5, hy + 9), Vector2(cx - 1, hy + 9), RB_INK)
	EnemyArt._ln(img, Vector2(cx - 2, hy + 15), Vector2(cx + 2, hy + 15), RB_STONE_DK)  # 미소
	var ey := Vector2(cx + 3, hy + 9)
	var er := 3.2 if glow else 2.6
	EnemyArt._ellipse(img, ey.x, ey.y, er + 1.0, er + 1.0, RB_INK)
	EnemyArt._ellipse(img, ey.x, ey.y, er, er, RB_EYE)
	_p(img, int(ey.x), int(ey.y), Color("#ffe0d0"))
	if glow:  # 공격 전: 눈 둘레에 붉은 빛 번짐
		for k in 8:
			var a := TAU * k / 8.0
			_p(img, int(ey.x + cos(a) * (er + 2.5)), int(ey.y + sin(a) * (er + 2.5)), Color(1.0, 0.2, 0.2, 0.7))
	# 들어 올린 손 (보는 쪽 왼편): 손바닥을 펴고 손가락 세 개를 세운다
	var lift := {"raised": -6, "swing": -3, "swung": 0, "hurt": 2}.get(pose, 0) as int
	var hx := cx - 16
	var hyy := by + 2 + lift
	EnemyArt._ln(img, Vector2(cx - 9, by + 14), Vector2(hx + 2, hyy + 8), RB_INK, 3)  # 팔
	EnemyArt._ln(img, Vector2(cx - 9, by + 14), Vector2(hx + 2, hyy + 8), RB_STONE)
	_r(img, hx - 3, hyy, 8, 9, RB_INK)
	_r(img, hx - 2, hyy + 1, 6, 7, RB_STONE_HI)
	for f in 3:
		_r(img, hx - 3 + f * 3, hyy - 6 + (1 if f == 1 else 0), 3, 7, RB_INK)
		_r(img, hx - 2 + f * 3, hyy - 5 + (1 if f == 1 else 0), 1, 5, RB_STONE_HI)
	# 깨진 금 (몸 곳곳의 검은 균열)
	for cr: Array in [[cx + 6, by + 4, cx + 10, by + 12], [cx - 14, 56, cx - 8, 62], [cx + 14, 50, cx + 18, 58]]:
		EnemyArt._ln(img, Vector2(cr[0], cr[1]), Vector2(cr[2], cr[3]), RB_INK)
	if hurt:  # 맞음: 돌 부스러기
		for k in 5:
			_p(img, cx - 20 + k * 9, 30 + (k * 7) % 11, RB_STONE_HI)


# ───────────────────────── 단수어 (사용자 지정 환상체, 거울 던전 '이상한 기척' 방) ─────────────────────────
# 사용자 제공 일러스트·스킬 영상을 참고만 해서 새로 그림: 웅크린 짙은 회색 상어 같은 몸, 높이 솟은 등지느러미,
# 붉게 빛나는 눈구멍, 드러난 붉은 살의 배, 발톱 달린 지느러미로 바닥을 짚는다. 꼬리는 왼쪽 바닥으로 늘어진다. 오른쪽을 본다.

const FS_INK := Color("#0a0c10")
const FS_SKIN := Color("#3c454c")
const FS_SKIN_HI := Color("#5e6a72")
const FS_SKIN_DK := Color("#232a30")
const FS_PALE := Color("#b8bcb8")
const FS_PALE_DK := Color("#80847e")
const FS_FLESH := Color("#8a1620")
const FS_FLESH_HI := Color("#e0343a")
const FS_EYE := Color("#ff2a2a")


## 다각형 채우기 + 검은 외곽선
static func _fs_poly(img: Image, pts: PackedVector2Array, c: Color, outline: bool = true) -> void:
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	for y in range(int(r.position.y) - 1, int(r.end.y) + 2):
		for x in range(int(r.position.x) - 1, int(r.end.x) + 2):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
				_p(img, x, y, c)
	if outline:
		for i in pts.size():
			EnemyArt._ln(img, pts[i], pts[(i + 1) % pts.size()], FS_INK)


## 굵은 팔다리 한 마디 (원을 이어 그린다)
static func _fs_limb(img: Image, a: Vector2, b: Vector2, r0: float, r1: float, c: Color) -> void:
	var n := maxi(2, int(a.distance_to(b)))
	for i in n + 1:
		var t := float(i) / n
		var q := a.lerp(b, t)
		var r := lerpf(r0, r1, t)
		EnemyArt._ellipse(img, q.x, q.y, r, r, c)


## 발톱 달린 지느러미 팔: 어깨 → 팔꿈치 → 손, 팔꿈치 뒤로 얇은 막, 손끝에 갈고리 발톱 3개
static func _fs_arm(img: Image, sh: Vector2, el: Vector2, hand: Vector2, claw_dir: Vector2, back: bool) -> void:
	var sk := FS_SKIN_DK if back else FS_SKIN
	var fin := el + (el - sh).normalized().rotated(-1.9) * 7.0
	_fs_poly(img, PackedVector2Array([sh, el, fin]), FS_SKIN_DK, true)
	_fs_limb(img, sh, el, 3.6, 2.6, FS_INK)
	_fs_limb(img, el, hand, 2.6, 2.0, FS_INK)
	_fs_limb(img, sh, el, 2.6, 1.7, sk)
	_fs_limb(img, el, hand, 1.7, 1.2, sk)
	if not back:
		EnemyArt._ln(img, sh + Vector2(0, -1.5), el + Vector2(0, -1.2), FS_SKIN_HI)
	for k in 3:
		var cd := claw_dir.rotated((k - 1) * 0.5)
		var a := hand + cd * 1.5
		var m := a + cd * 3.5
		var b := m + cd.rotated(PI * 0.45) * 2.5
		EnemyArt._ln(img, a, m, FS_INK, 2)
		EnemyArt._ln(img, m, b, FS_INK)
		_p(img, int(m.x), int(m.y), FS_PALE)
		_p(img, int(b.x), int(b.y), FS_PALE)


static func _dansu_fish(img: Image, pose: String) -> void:
	var gy := 68
	var hurt := pose == "hurt"
	var bob := {"rest1": 1, "walk1": -1, "raised": -3, "swing": 2, "swung": 1, "hurt": 1}.get(pose, 0) as int
	var lean := {"swing": 5, "swung": 3, "raised": -3, "hurt": -3}.get(pose, 0) as int
	var gape := {"raised": 0.6, "swing": 1.0, "swung": 0.7}.get(pose, 0.15) as float
	var bx := 50 + lean
	var by := 42 + bob
	var step := 1.0 if pose == "walk1" else 0.0
	# 뒤쪽 발톱 지느러미 (어둡게)
	_fs_arm(img, Vector2(bx - 8, by + 8), Vector2(bx - 15, by + 16), Vector2(bx - 13 - step * 3, gy - 2), Vector2(-0.3, 1).normalized(), true)
	# 꼬리: 몸에서 왼쪽 아래로 휘어 바닥에 늘어지고 끝은 갈라진 꼬리지느러미
	var tail := PackedVector2Array()
	var top := PackedVector2Array()
	var bot := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		var c := Vector2(bx - 14 - t * 34, by + 6 + t * 16 + sin(t * PI) * 2.0)
		var w := lerpf(10.0, 2.0, t)
		top.append(c + Vector2(0, -w * 0.7))
		bot.append(c + Vector2(0, w * 0.6))
	for p in top:
		tail.append(p)
	for i in range(bot.size() - 1, -1, -1):
		tail.append(bot[i])
	_fs_poly(img, tail, FS_SKIN_DK)
	var tt := Vector2(bx - 48, by + 22)
	_fs_poly(img, PackedVector2Array([tt + Vector2(2, -1), tt + Vector2(-9, -11), tt + Vector2(-4, 0), tt + Vector2(-10, 6), tt + Vector2(2, 2)]), FS_SKIN_DK)
	# 등지느러미: 몸 위로 높이 솟아 뒤로 살짝 젖혀진 칼날 같은 지느러미 (찢긴 뒷가장자리)
	var dfin := PackedVector2Array([Vector2(bx - 10, by - 10), Vector2(bx - 6, by - 26), Vector2(bx - 10, by - 38), Vector2(bx - 13, by - 41), Vector2(bx - 11, by - 33), Vector2(bx - 15, by - 27), Vector2(bx - 13, by - 22), Vector2(bx - 18, by - 12)])
	if pose == "raised":
		for i in dfin.size():
			dfin[i] += Vector2(0, -2)
	_fs_poly(img, dfin, FS_SKIN)
	EnemyArt._ln(img, Vector2(bx - 8, by - 12), Vector2(bx - 7, by - 26), FS_SKIN_HI)
	EnemyArt._ln(img, Vector2(bx - 7, by - 26), Vector2(bx - 11, by - 37), FS_SKIN_HI)
	# 몸통: 웅크린 둥근 몸 (등은 짙은 회색, 위쪽 빛)
	EnemyArt._ellipse(img, bx - 2, by + 2, 23.0, 15.0, FS_INK)
	EnemyArt._ellipse(img, bx - 2, by + 2, 22.0, 14.0, FS_SKIN)
	EnemyArt._ellipse(img, bx - 4, by - 4, 17.0, 7.0, FS_SKIN_HI)
	EnemyArt._ellipse(img, bx - 3, by - 2, 17.0, 6.0, FS_SKIN)
	for k in 5:  # 거친 등 결
		EnemyArt._ln(img, Vector2(bx - 18 + k * 7, by - 7 + absi(k - 2)), Vector2(bx - 15 + k * 7, by - 2 + absi(k - 2)), FS_SKIN_DK)
	# 배: 몸 아래쪽을 따라 희끄무레한 배, 그 가운데 찢겨 드러난 붉은 살 (들쭉날쭉한 상처 가장자리)
	for y in range(by + 4, by + 17):
		for x in range(bx - 20, bx + 20):
			var u := Vector2((x + 0.5 - (bx - 2)) / 22.0, (y + 0.5 - (by + 2)) / 14.0)
			if u.length() <= 0.97 and y > by + 5 + int(absf(x - bx - 4) * 0.12):
				_p(img, x, y, (FS_PALE if not hurt else Color("#e0c0c0")) if y < by + 13 else FS_PALE_DK)
	var gash := PackedVector2Array()
	for k in 14:
		var a := TAU * k / 14.0
		var rr := (1.0 if k % 2 == 0 else 0.72)
		gash.append(Vector2(bx + 4 + cos(a) * 11.0 * rr, by + 9 + sin(a) * 5.0 * rr))
	_fs_poly(img, gash, FS_FLESH)
	for k in 7:  # 살결 (붉은 근육 줄)
		var q := Vector2(bx - 1 + k * 2, by + 7 + (k % 2))
		EnemyArt._ln(img, q, q + Vector2(1, 3), FS_FLESH_HI if k % 2 == 0 else Color("#b8242c"))
	_p(img, bx + 3, by + 7, Color("#ff8080"))
	for k in 4:  # 배의 검은 얼룩
		_r(img, bx - 14 + k * 9, by + 13 - (k % 2), 2, 1, FS_INK)
	# 머리: 몸 앞쪽(오른쪽)으로 뻗은 뭉툭한 상어 머리
	var hx := bx + 20 + int(gape * 2.0)
	var hy := by - 4
	var head := PackedVector2Array([Vector2(hx - 12, hy - 9), Vector2(hx + 2, hy - 10), Vector2(hx + 12, hy - 6), Vector2(hx + 19, hy - 1), Vector2(hx + 20, hy + 2), Vector2(hx + 10, hy + 3), Vector2(hx - 10, hy + 6)])
	_fs_poly(img, head, FS_SKIN)
	EnemyArt._ln(img, Vector2(hx - 8, hy - 8), Vector2(hx + 10, hy - 6), FS_SKIN_HI)
	# 아래턱: 벌어지는 만큼 아래로 내려간다. 입속은 붉은 살과 흰 이빨
	var jaw_drop := 2.0 + gape * 8.0
	var jaw := PackedVector2Array([Vector2(hx - 8, hy + 5), Vector2(hx + 10, hy + 3), Vector2(hx + 17, hy + 3 + jaw_drop), Vector2(hx + 6, hy + 6 + jaw_drop), Vector2(hx - 6, hy + 9)])
	_fs_poly(img, PackedVector2Array([Vector2(hx - 4, hy + 3), Vector2(hx + 19, hy + 2), Vector2(hx + 16, hy + 3 + jaw_drop), Vector2(hx - 2, hy + 7)]), FS_FLESH)
	if gape > 0.3:
		EnemyArt._ellipse(img, hx + 6, hy + 3 + jaw_drop * 0.45, 4.0, jaw_drop * 0.3, Color("#2a0408"))  # 목구멍
		EnemyArt._ellipse(img, hx + 6, hy + 3 + jaw_drop * 0.45, 1.5, jaw_drop * 0.15, FS_FLESH_HI if pose == "swing" else FS_FLESH)
	_fs_poly(img, jaw, FS_SKIN_DK)
	for k in 6:  # 윗니 / 아랫니
		var ux := hx - 1 + k * 3
		_p(img, ux, hy + 3, Color.WHITE)
		_p(img, ux, hy + 4, FS_PALE)
		var lx := hx + k * 3
		var ly := int(hy + 3 + jaw_drop * (0.3 + k * 0.12))
		_p(img, lx, ly, Color.WHITE)
	# 눈구멍: 붉게 빛나는 움푹한 구멍 (테두리 어둡게)
	var eye := Vector2(hx + 6, hy - 5)
	EnemyArt._ellipse(img, eye.x, eye.y, 4.0, 3.2, FS_INK)
	EnemyArt._ellipse(img, eye.x, eye.y, 3.0, 2.3, FS_FLESH)
	EnemyArt._ellipse(img, eye.x + 0.5, eye.y, 1.8, 1.4, FS_EYE if not hurt else Color.WHITE)
	_p(img, int(eye.x) + 1, int(eye.y) - 1, Color("#ffc0c0"))
	if pose in ["raised", "swing"]:  # 눈빛이 번진다
		for k in 4:
			_p(img, int(eye.x) + 3 + k, int(eye.y) - 1 - k / 2, Color(1.0, 0.2, 0.2, 0.7 - k * 0.15))
	# 아가미 틈
	for k in 3:
		EnemyArt._ln(img, Vector2(hx - 10 + k * 3, hy - 4), Vector2(hx - 11 + k * 3, hy + 3), FS_SKIN_DK)
	# 앞쪽 발톱 지느러미: 평소엔 바닥을 짚고, 강력한 공격 예고(raised)엔 양팔을 활짝 들어 올린다
	if pose == "raised":
		_fs_arm(img, Vector2(bx - 6, by - 2), Vector2(bx - 20, by - 14), Vector2(bx - 30, by - 24), Vector2(-0.4, -1).normalized(), false)
		_fs_arm(img, Vector2(bx + 12, by), Vector2(bx + 22, by - 12), Vector2(bx + 30, by - 24), Vector2(0.4, -1).normalized(), false)
	elif pose == "swing" or pose == "swung":
		_fs_arm(img, Vector2(bx + 10, by + 8), Vector2(bx + 20, by + 14), Vector2(bx + 30 - (4 if pose == "swung" else 0), by + 14), Vector2(1, 0.1).normalized(), false)
	else:
		_fs_arm(img, Vector2(bx + 10, by + 8), Vector2(bx + 17, by + 15), Vector2(bx + 20 + step * 3, gy - 2), Vector2(0.4, 1).normalized(), false)
	# 발밑 그림자
	for x in range(bx - 30, bx + 26):
		if (x * 5) % 7 != 0:
			_p(img, x, gy + 1, Color(0, 0, 0, 0.35))


# ───────────────────────── 떠돌이 여우 (사용자 지정 환상체, 거울 던전 '이상한 기척' 방) ─────────────────────────
# 사용자 제공 일러스트·스킬 영상을 참고만 해서 새로 그림: 가시처럼 뻗친 갈색 털의 마른 여우, 등에 얹힌 찢어진 짙은 청록 우산 두 개와
# 그 사이로 솟은 검은 조각들, 입에 문 접힌 우산(앞쪽 위로 뻗음), 끝이 잿빛인 크고 거친 꼬리, 가늘고 검은 다리와 발톱. 오른쪽을 본다.

const SF_INK := Color("#0c0a08")
const SF_FUR := Color("#8a6440")
const SF_FUR_HI := Color("#b08a5e")
const SF_FUR_DK := Color("#4e3622")
const SF_UMB := Color("#2a4a50")
const SF_UMB_HI := Color("#6a9a9a")
const SF_UMB_DK := Color("#16282c")
const SF_TAIL_TIP := Color("#b8bcbc")


## 뻗친 털 가장자리: a→b 선을 따라 바깥쪽(n)으로 뾰족한 털 가시들
static func _sf_spikes(img: Image, a: Vector2, b: Vector2, n: Vector2, count: int, ln: float, c: Color) -> void:
	for i in count:
		var p := a.lerp(b, (i + 0.5) / count)
		var tip := p + n * ln * (0.6 + 0.4 * absf(sin(i * 2.3))) + (b - a).normalized() * -2.0
		_fs_poly(img, PackedVector2Array([p - (b - a).normalized() * 2.0, tip, p + (b - a).normalized() * 2.0]), c, false)
		EnemyArt._ln(img, tip, p + (b - a).normalized() * 2.0, SF_INK)


## 등에 얹힌 찢어진 우산 덮개: 반원 돔 + 살대 + 얼룩, 아래 가장자리는 찢겨 들쭉날쭉
static func _sf_umbrella(img: Image, c: Vector2, rx: float, ry: float, seed_v: int) -> void:
	for y in range(int(c.y - ry) - 1, int(c.y) + 3):
		for x in range(int(c.x - rx) - 1, int(c.x + rx) + 2):
			var u := Vector2((x + 0.5 - c.x) / rx, (y + 0.5 - c.y) / ry)
			if y > c.y and (x + seed_v) % 4 < 2:
				continue  # 찢긴 아래 가장자리
			var r := u.length()
			if r <= 1.0 or (y > c.y and absf(u.x) <= 1.0):
				var col := SF_UMB
				if r > 0.88:
					col = SF_INK
				elif sin(x * 1.3 + y * 0.7 + seed_v) > 0.75:
					col = SF_UMB_HI  # 빛바랜 얼룩
				elif sin(x * 0.6 - y * 1.1 + seed_v * 2.0) > 0.7:
					col = SF_UMB_DK
				_p(img, x, y, col)
	for k in 5:  # 살대
		var ang := PI + PI * (k + 0.5) / 5.0
		EnemyArt._ln(img, c, c + Vector2(cos(ang) * rx * 0.9, sin(ang) * ry * 0.9), SF_INK)
	_p(img, int(c.x), int(c.y - ry) - 1, SF_INK)


static func _stray_fox(img: Image, pose: String) -> void:
	var gy := 61
	var hurt := pose == "hurt"
	var crouch := {"raised": 3, "swing": -1, "swung": 0, "hurt": 1, "rest1": 1}.get(pose, 0) as int
	var stretch := {"swing": 8, "swung": 5, "raised": -3}.get(pose, 0) as int
	var bx := 48
	var by := 38 + crouch
	var step := 1.0 if pose == "walk1" else 0.0
	var fur := SF_FUR if not hurt else Color("#c89a7a")
	# 뒤쪽 다리 (어둡게)
	var legs := [[Vector2(bx - 14, by + 4), -1.0], [Vector2(bx + 14 + stretch, by + 4), 1.0]]
	for L: Array in legs:
		var hip: Vector2 = L[0]
		var sgn: float = L[1]
		var knee := hip + Vector2(-3.0 * sgn + step * 2.0 * sgn, 9)
		var foot := Vector2(hip.x + 2.0 * sgn - step * 3.0 * sgn + (stretch * 0.4 * sgn), gy - 1)
		_fs_limb(img, hip, knee, 2.2, 1.6, SF_INK)
		_fs_limb(img, knee, foot, 1.6, 1.2, SF_INK)
		_fs_limb(img, hip, knee, 1.4, 0.9, SF_FUR_DK)
	# 꼬리: 몸 뒤에서 위로 휘어 올라가는 크고 거친 꼬리, 끝은 잿빛
	var tb := Vector2(bx - 20, by - 2)
	var tail := PackedVector2Array([tb + Vector2(2, -4), tb + Vector2(-10, -10), tb + Vector2(-20, -22), tb + Vector2(-22, -32), tb + Vector2(-16, -36), tb + Vector2(-12, -30), tb + Vector2(-6, -24), tb + Vector2(2, -16), tb + Vector2(6, 4)])
	_fs_poly(img, tail, fur)
	_sf_spikes(img, tb + Vector2(-20, -22), tb + Vector2(-10, -10), Vector2(-0.8, 0.4).normalized(), 3, 6.0, fur)
	_sf_spikes(img, tb + Vector2(-6, -24), tb + Vector2(2, -16), Vector2(0.8, -0.3).normalized(), 2, 5.0, fur)
	_fs_poly(img, PackedVector2Array([tb + Vector2(-20, -22), tb + Vector2(-22, -32), tb + Vector2(-16, -38), tb + Vector2(-13, -33), tb + Vector2(-10, -28), tb + Vector2(-14, -24)]), SF_TAIL_TIP)
	EnemyArt._ln(img, tb + Vector2(-18, -32), tb + Vector2(-15, -27), Color("#7a7e80"))
	EnemyArt._ln(img, tb + Vector2(-4, -12), tb + Vector2(-14, -22), SF_FUR_HI)
	# 몸통: 가늘고 긴 몸, 위아래로 뻗친 털
	var body := PackedVector2Array([Vector2(bx - 22, by - 4), Vector2(bx, by - 7), Vector2(bx + 20 + stretch, by - 6), Vector2(bx + 24 + stretch, by), Vector2(bx + 14 + stretch, by + 6), Vector2(bx - 8, by + 6), Vector2(bx - 22, by + 3)])
	_fs_poly(img, body, fur)
	_sf_spikes(img, Vector2(bx - 18, by + 4), Vector2(bx + 16 + stretch, by + 6), Vector2(0.2, 1).normalized(), 7, 5.0, fur)
	EnemyArt._ln(img, Vector2(bx - 18, by - 3), Vector2(bx + 18 + stretch, by - 4), SF_FUR_HI)
	for k in 5:  # 털결
		var q := Vector2(bx - 14 + k * 7 + stretch * k / 5.0, by)
		EnemyArt._ln(img, q, q + Vector2(3, 3), SF_FUR_DK)
	# 등의 찢어진 우산 두 개와 사이로 솟은 검은 조각
	_fs_poly(img, PackedVector2Array([Vector2(bx - 2, by - 8), Vector2(bx + 1, by - 26), Vector2(bx + 4, by - 18), Vector2(bx + 7, by - 28), Vector2(bx + 9, by - 8)]), SF_INK, false)
	_fs_poly(img, PackedVector2Array([Vector2(bx - 12, by - 10), Vector2(bx - 10, by - 22), Vector2(bx - 6, by - 12)]), SF_INK, false)
	_sf_umbrella(img, Vector2(bx - 8 + stretch * 0.3, by - 8), 13.0, 11.0, 1)
	_sf_umbrella(img, Vector2(bx + 12 + stretch * 0.6, by - 8), 11.0, 10.0, 3)
	# 앞쪽 다리
	for L: Array in legs:
		var hip: Vector2 = (L[0] as Vector2) + Vector2(3, 1)
		var sgn: float = L[1]
		var knee := hip + Vector2(-2.0 * sgn - step * 2.0 * sgn, 9)
		var foot := Vector2(hip.x + 3.0 * sgn + step * 3.0 * sgn + (stretch * 0.6 * sgn), gy)
		_fs_limb(img, hip, knee, 2.4, 1.8, SF_INK)
		_fs_limb(img, knee, foot, 1.8, 1.3, SF_INK)
		_fs_limb(img, hip, knee, 1.6, 1.0, SF_FUR_DK)
		for c in 3:  # 발톱
			_p(img, int(foot.x) + c - 1 + int(sgn), gy, SF_INK)
			_p(img, int(foot.x) + c - 1 + int(sgn) * 2, gy, Color("#5a5a5a"))
	# 머리: 몸 앞쪽, 뾰족한 주둥이와 귀
	var hx := bx + 24 + stretch
	var hy := by - 3 + (2 if pose == "raised" else 0)
	var head := PackedVector2Array([Vector2(hx - 6, hy - 6), Vector2(hx + 2, hy - 7), Vector2(hx + 10, hy - 2), Vector2(hx + 17, hy + 1), Vector2(hx + 15, hy + 3), Vector2(hx + 4, hy + 5), Vector2(hx - 6, hy + 4)])
	_fs_poly(img, head, fur)
	_fs_poly(img, PackedVector2Array([Vector2(hx - 4, hy - 5), Vector2(hx - 3, hy - 14), Vector2(hx + 2, hy - 6)]), fur)  # 귀
	_fs_poly(img, PackedVector2Array([Vector2(hx + 1, hy - 6), Vector2(hx + 4, hy - 13), Vector2(hx + 6, hy - 4)]), fur)
	_p(img, int(hx - 2), int(hy - 9), SF_FUR_DK)
	_sf_spikes(img, Vector2(hx - 6, hy + 3), Vector2(hx + 2, hy + 5), Vector2(0, 1), 3, 4.0, fur)  # 뺨 털
	EnemyArt._ln(img, Vector2(hx + 3, hy - 3), Vector2(hx + 7, hy - 2), SF_INK)  # 가늘게 뜬 눈
	_p(img, hx + 5, hy - 3, Color("#e8d070") if not hurt else Color.WHITE)
	EnemyArt._ln(img, Vector2(hx + 6, hy + 2), Vector2(hx + 15, hy + 1), SF_INK)  # 입 선 + 이빨
	_p(img, hx + 9, hy + 3, Color.WHITE)
	_p(img, hx + 12, hy + 2, Color.WHITE)
	_p(img, hx + 17, hy + 1, SF_INK)  # 코
	# 입에 문 접힌 우산: 주둥이에서 앞쪽 위로 길게, 끝은 뾰족한 검은 꼭지
	var ua := Vector2(hx + 9, hy + 2)
	var ud := Vector2(1, -0.75).normalized() if pose != "swing" else Vector2(1, -0.35).normalized()
	var ub := ua + ud * 20.0
	var un := Vector2(-ud.y, ud.x)
	_fs_poly(img, PackedVector2Array([ua + un * 1.0, ua - un * 1.0, ub - un * 3.2, ub + ud * 4.0, ub + un * 3.2]), SF_UMB)
	for k in 3:  # 접힌 주름
		EnemyArt._ln(img, ua.lerp(ub, 0.25), ub + un * (k - 1) * 2.2, SF_UMB_HI if k == 1 else SF_UMB_DK)
	EnemyArt._ln(img, ub + ud * 4.0, ub + ud * 7.0, SF_INK)
	_fs_limb(img, ua - ud * 3.0, ua, 1.0, 1.0, SF_INK)  # 손잡이 (입 속)
	# 발밑 그림자
	for x in range(bx - 26, bx + 34 + stretch):
		if (x * 5) % 7 != 0:
			_p(img, x, gy + 1, Color(0, 0, 0, 0.35))



# ───────────────────────── 키다리 요정 (사용자 지정 환상체, 거울 던전 '이상한 기척' 방) ─────────────────────────
# 사용자 제공 일러스트·스킬 영상을 참고만 해서 새로 그림: 등 뒤로 어깨에 걸쳐 든 커다란 네잎클로버(줄기를 한 손으로 쥠),
# 아주 가늘고 긴 초록 몸, 뾰족한 코·귀와 히죽 웃는 얼굴, 흰 띠의 검은 중절모, 흰 깃과 검은 넥타이,
# 등의 청록 잠자리 날개(벌집 무늬), 피로 물든 한쪽 긴 다리. 오른쪽을 본다.
# 공격: 예비 동작에 다리를 접어 들고, 찌를 때 그 다리를 앞으로 곧게 뻗었다가 피 묻은 다리를 위로 치켜든다.

const LL_INK := Color("#04100b")
const LL_SKIN := Color("#3aa878")
const LL_SKIN_HI := Color("#72dca8")
const LL_SKIN_DK := Color("#1e6a4a")
const LL_CLOVER := Color("#17603f")
const LL_CLOVER_HI := Color("#2f8c62")
const LL_CLOVER_DK := Color("#0c3c27")
const LL_WING := Color("#3ae0c8")
const LL_WING_HI := Color("#b4fff0")
const LL_BLOOD := Color("#a8141a")
const LL_BLOOD_HI := Color("#e0282e")


## 네잎클로버: 극좌표로 하트 모양 잎 넷 (잎 사이 틈, 잎 끝 오목), 가장자리 검은 선 + 안쪽 밝은 띠
static func _ll_clover(img: Image, c: Vector2, rr: float, glow: float) -> void:
	for y in range(int(c.y - rr) - 1, int(c.y + rr) + 2):
		for x in range(int(c.x - rr) - 1, int(c.x + rr) + 2):
			var d := Vector2(x + 0.5, y + 0.5) - c
			var r := d.length()
			var th := atan2(d.y, d.x)
			var lobe := pow(absf(sin(2.0 * th)), 0.28)
			var center_a := absf(wrapf(th - PI * 0.25, -PI * 0.25, PI * 0.25))  # 잎 가운데 줄에서 떨어진 각도
			var f := rr * (0.3 + 0.7 * lobe) - rr * 0.13 * maxf(0.0, 1.0 - center_a / 0.2)
			if r > f:
				continue
			var u := r / maxf(1.0, f)
			var col := LL_CLOVER
			if u > 0.9:
				col = LL_INK
			elif u > 0.62 and u < 0.8:
				col = LL_CLOVER_HI
			elif u < 0.28:
				col = LL_CLOVER_DK
			if glow > 0.0:
				col = col.lerp(Color("#7affc8"), glow * (0.25 + 0.5 * (1.0 - u)))
			_p(img, x, y, col)
	for k in 4:  # 잎 사이 검은 갈라짐
		var a := PI * 0.5 * k
		EnemyArt._ln(img, c, c + Vector2(cos(a), sin(a)) * rr * 0.3, LL_INK)


## 잠자리 날개: 길쭉한 육각형 + 벌집 무늬 칸
static func _ll_wing(img: Image, root: Vector2, tip: Vector2, wd: float) -> void:
	var d := (tip - root).normalized()
	var n := Vector2(-d.y, d.x)
	var pts := PackedVector2Array([root, root.lerp(tip, 0.25) + n * wd, root.lerp(tip, 0.8) + n * wd * 0.9, tip, root.lerp(tip, 0.8) - n * wd * 0.7, root.lerp(tip, 0.25) - n * wd * 0.8])
	_fs_poly(img, pts, LL_WING, false)
	var ln := root.distance_to(tip)
	for i in range(1, 5):  # 칸 무늬
		var q := root + d * ln * i / 5.0
		EnemyArt._ln(img, q + n * wd * 0.85, q - n * wd * 0.7, LL_WING_HI)
	EnemyArt._ln(img, root, tip, LL_WING_HI)
	for i in range(1, 5, 2):
		var q := root + d * ln * (i + 0.5) / 5.0
		_p(img, int(q.x + n.x * wd * 0.4), int(q.y + n.y * wd * 0.4), Color("#1a8a7a"))
		_p(img, int(q.x - n.x * wd * 0.35), int(q.y - n.y * wd * 0.35), Color("#1a8a7a"))
	for i in pts.size():
		EnemyArt._ln(img, pts[i], pts[(i + 1) % pts.size()], Color("#1a9a88"))


## 가늘고 긴 다리 (엉덩이 → 무릎 → 발). bloody 면 무릎 아래가 피로 물든다
static func _ll_leg(img: Image, hip: Vector2, knee: Vector2, foot: Vector2, skin: Color, bloody: bool) -> void:
	_fs_limb(img, hip, knee, 3.0, 2.4, LL_INK)
	_fs_limb(img, knee, foot, 2.4, 1.7, LL_INK)
	_fs_limb(img, hip, knee, 2.0, 1.5, skin)
	_fs_limb(img, knee, foot, 1.5, 1.0, skin)
	EnemyArt._ln(img, hip + Vector2(-1, 0), knee + Vector2(-1, 0), LL_SKIN_HI)
	if bloody:  # 무릎 아래가 피로 흠뻑 젖음 (위쪽은 얼룩덜룩, 아래로 갈수록 빈틈없이), 밝은 핏빛 결
		var n := maxi(4, int(knee.distance_to(foot)))
		for i in n + 1:
			var t := float(i) / n
			if t < 0.1 or (t < 0.4 and (i * 7) % 5 >= 3):
				continue
			var q := knee.lerp(foot, t)
			_fs_limb(img, q, q, 1.5 - t * 0.5, 1.5 - t * 0.5, LL_BLOOD)
			if i % 4 == 1:
				_p(img, int(q.x), int(q.y) - 1, LL_BLOOD_HI)
		var nrm := (foot - knee).normalized().orthogonal()
		for i in 4:  # 다리 옆으로 흘러내린 핏방울
			var q3 := knee.lerp(foot, 0.35 + i * 0.15) + nrm * (2.5 if i % 2 == 0 else -2.5)
			_p(img, int(q3.x), int(q3.y), LL_BLOOD)
		for i in 3:  # 허벅지까지 튄 핏자국
			var q2 := hip.lerp(knee, 0.5 + i * 0.18)
			_p(img, int(q2.x), int(q2.y), LL_BLOOD)
	# 발 (뾰족한 발끝)
	var fd := (foot - knee).normalized()
	EnemyArt._ln(img, foot, foot + Vector2(signf(fd.x + 0.001) * 4.0, 0) if absf(fd.y) > 0.6 else foot + fd * 3.0, LL_INK)


static func _long_legs_fairy(img: Image, pose: String) -> void:
	var gy := 109
	var hurt := pose == "hurt"
	var skin := LL_SKIN if not hurt else Color("#a8f0c8")
	var step := 1.0 if pose == "walk1" else 0.0
	var bob := 1 if pose == "rest1" else 0
	var lean := {"swing": -5, "swung": -3, "raised": 2, "hurt": -2}.get(pose, 0) as int
	var bx := 40 + lean
	var hip := Vector2(40, 64 + bob)
	var neck := Vector2(bx + 2, 36 + bob)
	# 날개 (몸 뒤, 양쪽으로)
	_ll_wing(img, neck + Vector2(-3, 8), neck + Vector2(-20, 22 + bob), 4.5)
	_ll_wing(img, neck + Vector2(-2, 12), neck + Vector2(-16, 32), 3.5)
	_ll_wing(img, neck + Vector2(3, 8), neck + Vector2(20, 20 + bob), 4.0)
	_ll_wing(img, neck + Vector2(3, 12), neck + Vector2(16, 30), 3.2)
	# 네잎클로버 (머리 뒤, 어깨에 걸쳐 듦) + 줄기
	var cc := Vector2(bx - 6, 24 + bob)
	var glow := 0.55 if pose == "raised" else 0.0
	EnemyArt._ln(img, cc, Vector2(bx - 18, 78), LL_INK)
	EnemyArt._ln(img, cc + Vector2(1, 0), Vector2(bx - 17, 78), LL_CLOVER_HI)
	EnemyArt._ln(img, cc + Vector2(2, 0), Vector2(bx - 16, 78), LL_INK)
	_ll_clover(img, cc, 23.0, glow)
	# 서 있는 뒷다리 (곧게 아래로)
	var back_foot := Vector2(hip.x - 3 + step * 3.0, gy)
	_ll_leg(img, hip + Vector2(-2, 0), Vector2(hip.x - 3, 86), back_foot, skin.darkened(0.12), false)
	# 몸통: 아주 가늘고 긴 몸 (어깨 → 허리)
	var torso := PackedVector2Array([neck + Vector2(-5, 2), neck + Vector2(5, 2), hip + Vector2(3, 0), hip + Vector2(-4, 0)])
	_fs_poly(img, torso, skin)
	EnemyArt._ln(img, neck + Vector2(-4, 3), hip + Vector2(-3, -1), LL_SKIN_HI)
	EnemyArt._ln(img, neck + Vector2(4, 3), hip + Vector2(2, -1), LL_SKIN_DK)
	for k in 3:  # 갈비뼈 결
		EnemyArt._ln(img, neck + Vector2(-3, 7 + k * 3), neck + Vector2(0, 8 + k * 3), LL_SKIN_DK)
	# 흰 깃 + 검은 넥타이 (흰 점 무늬)
	_p(img, int(neck.x) - 1, int(neck.y) + 2, Color.WHITE)
	_p(img, int(neck.x) + 2, int(neck.y) + 2, Color.WHITE)
	var tie_end := neck.lerp(hip, 0.85) + Vector2(1, 0)
	EnemyArt._ln(img, neck + Vector2(1, 3), tie_end, LL_INK)
	EnemyArt._ln(img, neck + Vector2(2, 3), tie_end + Vector2(1, 0), LL_INK)
	for k in 4:
		var tq := neck.lerp(tie_end, 0.2 + k * 0.2)
		_p(img, int(tq.x) + 1, int(tq.y) + 2, Color("#e8f0ee"))
	# 피 묻은 앞다리: 평소엔 비스듬히 앞으로 뻗어 바닥을 짚고, 예비 동작엔 접어 들고, 찌르기엔 곧게 앞으로, 끝나면 위로 치켜듦
	var fk: Vector2
	var ff: Vector2
	match pose:
		"raised":
			fk = Vector2(hip.x + 14, hip.y + 4)
			ff = Vector2(hip.x + 6, hip.y + 22)
		"swing":  # 앞으로 비스듬히 내리찌름 (발끝이 대상 몸통 높이)
			fk = Vector2(hip.x + 25, hip.y + 6)
			ff = Vector2(hip.x + 58, hip.y + 26)
		"swung":
			fk = Vector2(hip.x + 16, hip.y - 14)
			ff = Vector2(hip.x + 26, hip.y - 46)
		_:
			fk = Vector2(hip.x + 13 - step * 3.0, 86)
			ff = Vector2(hip.x + 32 - step * 8.0, gy)
	_ll_leg(img, hip + Vector2(2, 0), fk, ff, skin, true)
	# 팔: 뒤쪽 팔은 클로버 줄기를 쥐고(어깨 높이), 앞쪽 팔은 길게 늘어뜨림
	var sh_b := neck + Vector2(-4, 3)
	var hand_b := Vector2(bx - 12, 44 + bob)
	_fs_limb(img, sh_b, Vector2(bx - 8, 54), 1.8, 1.4, LL_INK)
	_fs_limb(img, Vector2(bx - 8, 54), hand_b, 1.4, 1.2, LL_INK)
	_fs_limb(img, sh_b, Vector2(bx - 8, 54), 1.0, 0.8, skin)
	_fs_limb(img, Vector2(bx - 8, 54), hand_b, 0.8, 0.8, skin)
	EnemyArt._ellipse(img, hand_b.x, hand_b.y, 1.8, 2.2, skin.darkened(0.1))
	var sh_f := neck + Vector2(4, 3)
	var el_f := sh_f + (Vector2(6, 10) if pose != "swing" else Vector2(-2, 10))
	var hand_f := el_f + (Vector2(1, 12) if pose != "swing" else Vector2(-6, 6))
	_fs_limb(img, sh_f, el_f, 1.8, 1.4, LL_INK)
	_fs_limb(img, el_f, hand_f, 1.4, 1.1, LL_INK)
	_fs_limb(img, sh_f, el_f, 1.0, 0.8, skin)
	_fs_limb(img, el_f, hand_f, 0.8, 0.7, skin)
	# 머리: 작은 머리, 앞으로 길게 뻗은 뾰족한 코, 뒤로 뾰족한 귀, 히죽 웃는 입
	var hc := neck + Vector2(1, -7)
	var head := PackedVector2Array([hc + Vector2(-4, 5), hc + Vector2(-5, -2), hc + Vector2(-1, -6), hc + Vector2(4, -5), hc + Vector2(13, -3), hc + Vector2(5, 1), hc + Vector2(3, 6)])
	_fs_poly(img, head, skin)
	_fs_poly(img, PackedVector2Array([hc + Vector2(-4, -1), hc + Vector2(-11, -5), hc + Vector2(-3, 2)]), skin)  # 귀
	EnemyArt._ln(img, hc + Vector2(-1, -4), hc + Vector2(11, -3), LL_SKIN_HI)
	EnemyArt._ln(img, hc + Vector2(1, 2), hc + Vector2(5, 3), LL_INK)  # 히죽 웃는 입
	_p(img, int(hc.x) + 5, int(hc.y) + 2, LL_INK)
	_p(img, int(hc.x) + 3, int(hc.y) - 2, LL_INK)  # 가늘게 뜬 눈
	_p(img, int(hc.x) + 4, int(hc.y) - 2, Color("#d8ffe8") if not hurt else Color.WHITE)
	if pose == "raised":
		for k in 3:
			_p(img, int(hc.x) + 5 + k, int(hc.y) - 3 - k / 2, Color(0.6, 1.0, 0.8, 0.7 - k * 0.2))
	# 흰 띠의 검은 중절모 (살짝 기울어짐)
	var hat := hc + Vector2(0, -6)
	_r(img, int(hat.x) - 5, int(hat.y), 11, 1, LL_INK)
	_fs_poly(img, PackedVector2Array([hat + Vector2(-3, 0), hat + Vector2(-3, -4), hat + Vector2(-1, -5), hat + Vector2(3, -5), hat + Vector2(4, 0)]), Color("#0a0c0c"), false)
	_r(img, int(hat.x) - 3, int(hat.y) - 1, 7, 1, Color("#e8ecec"))
	# 발밑 그림자
	for x in range(int(hip.x) - 14, int(hip.x) + 40):
		if (x * 5) % 7 != 0:
			_p(img, x, gy + 1, Color(0, 0, 0, 0.35))
