class_name Stage4Art
extends RefCounted
## 이름을 받은 배경 테마 9종 (코드로 그림, 원작 이미지 추출 아님). 사용자 제공 배경 그림 9장을 분위기 참고로만 삼아
## 위에서 내려다본 모습으로 새로 그렸다. 아직 어느 스테이지에도 연결하지 않은 미리보기 단계.
## Stage3Art 가 이 테마들을 여기로 넘긴다 (Stage3Art.has 가 true).
##  kcorp_lab / kcorp_lab_dark: K사 연구소 (그림 두 장) — 밝은 청록빛 바닥 패널과 빛나는 이음매, 유리 수조·서버 장
##                              / 어두운 복도 바닥과 초록 네온 줄, 창이 빛나는 실험실 벽
##  kcorp_lab_ruined: 파괴된 K사 연구소 — 마름모 무늬 철판 바닥과 굵은 전선, 금 간 청록 유리 수조, 고철 더미
##  lobotomy_branch:  로보토미 코퍼레이션 지부 — 아주 어두운 콘크리트, 검게 그을린 얼룩, 파란·노란 화면이 켜진 책상, 부서진 잔해
##  duel_plaza:       결투 — 어두운 돌 광장에 튄 옅은 청록 자국, 가운데 둥근 단, 쇠기둥, 알록달록한 조각 기념물
##  spicy_flowers:    알싸한 꽃향기 — 어두운 물가 땅과 가로지르는 개울, 노란 꽃덤불, 검은 바위, 마른 나무
##  the_past:         과거 — 남빛 허공 위 갈색 돌 타일 바닥(군데군데 빠진 칸 아래로 별빛), 떠 있는 타일 조각, 금빛 불티
##  ego_depth_dusk / ego_depth_sunset: 자아심도 (그림 두 장) — 마른 풀 들판 가운데 네모난 맨흙 마당과 나무 울타리,
##                              앙상한 나무 / 같은 곳의 어두운 잿빛 하늘 · 붉은 노을
##  pearl_swamp:  이름 미정 (걷는 진주 배경) — 탁한 초록 점액 물 위 밝은 연두 물결, 무너진 녹슨 철골, 연두 테두리가 빛나는 점액 더미
##  spiral_blood: 이름 미정 (경멸의 나선 배경) — 금빛이 비치는 검붉은 핏물 웅덩이, 금빛 판자가 둥글게 선 고리 잔해,
##                흘러내리는 붉은 핏물 장막, 바닥에서 솟은 금빛 가시 덩굴
##  karma_gate:   이름 미정 (나는 비워내느니 배경) — 금 간 검은 돌바닥에 고인 핏자국, 붉은 빛이 새어 나오는 둥근 돌문,
##                굵은 돌기둥, 피가 흘러내린 돌벽
##  deep_water:   이름 미정 (단수어 배경) — 푸른 물속 바닥, 위에서 비스듬히 내리꽂는 빛줄기와 물결 빛 무늬,
##                검은 바위, 흔들리는 해초, 부서진 나무 판자 잔해
##  paint_factory: 너 맞아볼래? 매우? (거울 던전 3층 정예 방 배경, 너 맞아볼래? 매우? 가 나오는 곳) — 노랑·초록·빨강·파랑 물감이 마구 튄 어두운 공장 콘크리트 바닥,
##                붉은 리벳 테의 컨베이어 벨트, 집게 달린 노란 로봇 팔, 붉은 기계·제어판, 네온 물감이 번진 파란 철골 벽
##  umbrella_rain: 이름 미정 (떠돌이 여우 배경) — 비에 젖은 어두운 잿빛 길과 물웅덩이, 빗방울 물결, 찢어진 초록 우산이 산처럼
##                쌓인 더미(앞면에 검은 굴), 접힌 채 서 있는 우산들, 창이 줄지어 난 잿빛 건물 벽과 난간
##  heart_forest: 이름 미정 (키다리 요정 배경) — 청록 안개가 낀 깊은 숲, 금 간 젖은 청록 돌바닥과 빛이 비친 물기,
##                하트 모양 잎이 빛나는 풀숲, 줄지어 선 굵은 청록 나무 기둥

const T := 16
const RISE := StageArt.RISE
const FACADE := StageArt.FACADE
const TILE := BackstreetArt.Tile

const THEMES := ["kcorp_lab", "kcorp_lab_dark", "kcorp_lab_ruined", "lobotomy_branch", "duel_plaza", "spicy_flowers", "the_past", "ego_depth_dusk", "ego_depth_sunset", "pearl_swamp", "spiral_blood", "karma_gate", "deep_water", "paint_factory", "umbrella_rain", "heart_forest"]

## 사용자가 정한 이름
const NAMES := {
	"kcorp_lab": "K사 연구소",
	"kcorp_lab_dark": "K사 연구소",
	"kcorp_lab_ruined": "파괴된 K사 연구소",
	"lobotomy_branch": "로보토미 코퍼레이션 지부",
	"duel_plaza": "결투",
	"spicy_flowers": "알싸한 꽃향기",
	"the_past": "과거",
	"ego_depth_dusk": "자아심도",
	"ego_depth_sunset": "자아심도",
	"pearl_swamp": "이름 미정 (걷는 진주 배경)",
	"spiral_blood": "이름 미정 (경멸의 나선 배경)",
	"karma_gate": "이름 미정 (나는 비워내느니 배경)",
	"deep_water": "이름 미정 (단수어 배경)",
	"paint_factory": "너 맞아볼래? 매우?",
	"umbrella_rain": "이름 미정 (떠돌이 여우 배경)",
	"heart_forest": "이름 미정 (키다리 요정 배경)",
}

const PROP_KINDS := {
	"kcorp_lab": ["lab_cart", "lab_case", "floor_light", "floor_light"],
	"kcorp_lab_dark": ["lab_case", "lab_case", "neon_post", "floor_light"],
	"kcorp_lab_ruined": ["glass_shards", "glass_shards", "cable_coil", "scrap"],
	"lobotomy_branch": ["scrap", "paper_pile", "paper_pile", "broken_light"],
	"duel_plaza": ["iron_pole", "iron_pole", "splash_stone", "glass_shards"],
	"spicy_flowers": ["flower_tuft", "flower_tuft", "flower_tuft", "river_rock", "dead_branch"],
	"the_past": ["float_tile", "float_tile", "gold_mote", "dry_grass"],
	"ego_depth_dusk": ["dry_grass", "dry_grass", "fence_post", "dead_branch"],
	"ego_depth_sunset": ["dry_grass", "dry_grass", "fence_post", "dead_branch"],
	"pearl_swamp": ["slime_blob", "slime_blob", "girder_scrap", "slime_bubble"],
	"spiral_blood": ["gold_thorn", "gold_thorn", "blood_spear", "gold_plank"],
	"karma_gate": ["blood_pool", "blood_pool", "stone_shard", "red_candle"],
	"deep_water": ["kelp_strand", "kelp_strand", "drift_plank", "sea_bubble", "blue_pebble"],
	"paint_factory": ["paint_splat", "paint_splat", "paint_can", "bolt_scrap", "claw_part"],
	"umbrella_rain": ["open_umbrella", "open_umbrella", "closed_umbrella", "wet_rubble", "rain_ring"],
	"heart_forest": ["heart_leaf", "heart_leaf", "heart_sprout", "teal_pebble", "fern"],
}

## [바닥 바탕, 밝은 점, 어두운 점, 강조선, 빛 색, 화면 색조, 안개, 장애물 수]
const SPEC := {
	"kcorp_lab": [Color("#3e5a56"), Color("#4e6e68"), Color("#2e4642"), Color("#9affe0"), Color("#5af0c8"), Color(0.86, 1.0, 0.98), Color(0.5, 1.0, 0.85, 0.07), 11],
	"kcorp_lab_dark": [Color("#1e2624"), Color("#283230"), Color("#141a19"), Color("#6aff7a"), Color("#6aff8a"), Color(0.78, 0.92, 0.86), Color(0.3, 0.8, 0.5, 0.08), 11],
	"kcorp_lab_ruined": [Color("#2e3335"), Color("#4a5254"), Color("#1e2224"), Color("#3ae8c0"), Color("#3ae8c0"), Color(0.82, 0.94, 0.94), Color(0.25, 0.8, 0.75, 0.08), 12],
	"lobotomy_branch": [Color("#1e2018"), Color("#262820"), Color("#141610"), Color("#e8c84a"), Color("#5ab0ff"), Color(0.70, 0.74, 0.66), Color(0.1, 0.12, 0.1, 0.16), 13],
	"duel_plaza": [Color("#1a2224"), Color("#222c2e"), Color("#121818"), Color("#9ad8d0"), Color("#6ae8d8"), Color(0.78, 0.9, 0.92), Color(0.3, 0.6, 0.65, 0.10), 10],
	"spicy_flowers": [Color("#1e2a1c"), Color("#283622"), Color("#141e12"), Color("#ffd02a"), Color("#ffe060"), Color(0.98, 1.0, 0.86), Color(0.9, 0.85, 0.3, 0.06), 14],
	"the_past": [Color("#6a4a2e"), Color("#7e5a38"), Color("#4e3622"), Color("#ffc860"), Color("#ffb040"), Color(0.9, 0.86, 1.04), Color(0.3, 0.3, 0.8, 0.10), 10],
	"ego_depth_dusk": [Color("#3a342a"), Color("#4a4234"), Color("#2a261e"), Color("#7a6a52"), Color("#c8b898"), Color(0.80, 0.78, 0.74), Color(0.5, 0.48, 0.44, 0.14), 8],
	"pearl_swamp": [Color("#1e3214"), Color("#2a4418"), Color("#12200c"), Color("#b8ff4a"), Color("#8aff3a"), Color(0.84, 1.0, 0.74), Color(0.45, 0.9, 0.2, 0.12), 11],
	"spiral_blood": [Color("#2c080a"), Color("#3a0e10"), Color("#1c0406"), Color("#e8b040"), Color("#ffa030"), Color(1.06, 0.78, 0.66), Color(0.9, 0.2, 0.1, 0.12), 10],
	"karma_gate": [Color("#1e1c1e"), Color("#2a2628"), Color("#121012"), Color("#c81c24"), Color("#ff2028"), Color(0.96, 0.8, 0.8), Color(0.9, 0.08, 0.1, 0.10), 10],
	"deep_water": [Color("#123048"), Color("#1a4262"), Color("#0a1e30"), Color("#7ae0ff"), Color("#4ac0ff"), Color(0.78, 0.92, 1.08), Color(0.2, 0.55, 0.95, 0.14), 10],
	"paint_factory": [Color("#26282e"), Color("#30323a"), Color("#1a1c22"), Color("#e83040"), Color("#a05aff"), Color(0.94, 0.9, 1.06), Color(0.55, 0.3, 0.95, 0.10), 11],
	"umbrella_rain": [Color("#262b27"), Color("#2f3530"), Color("#191d1a"), Color("#a8c8a0"), Color("#d0e8b8"), Color(0.86, 0.96, 0.88), Color(0.55, 0.68, 0.58, 0.16), 11],
	"heart_forest": [Color("#143430"), Color("#1c443e"), Color("#0a201d"), Color("#6af0d8"), Color("#5affe0"), Color(0.8, 1.0, 0.96), Color(0.3, 0.9, 0.8, 0.14), 12],
	"ego_depth_sunset": [Color("#6a5228"), Color("#8a6a30"), Color("#4a3a1e"), Color("#ffb050"), Color("#ff8a3a"), Color(1.06, 0.86, 0.68), Color(1.0, 0.5, 0.2, 0.10), 8],
}

static var _glows: Dictionary = {}


static func has(theme: String) -> bool:
	return theme in THEMES


static func glow_color(theme: String) -> Color:
	return SPEC[theme][4]


static func tint(theme: String) -> Color:
	return SPEC[theme][5]


static func fog_color(theme: String) -> Color:
	return SPEC[theme][6]


static func mote_color(theme: String, i: int) -> Color:
	match theme:
		"spicy_flowers": return Color(1.0, 0.9, 0.3, 0.55) if i % 2 == 0 else Color(1.0, 1.0, 0.8, 0.35)  # 꽃가루
		"the_past", "ego_depth_sunset": return Color(1.0, 0.75, 0.35, 0.55) if i % 2 == 0 else Color(1.0, 0.9, 0.6, 0.4)  # 금빛 불티
		"ego_depth_dusk": return Color(0.8, 0.78, 0.72, 0.35)  # 재
		"lobotomy_branch": return Color(0.6, 0.6, 0.5, 0.25)  # 먼지
		"pearl_swamp": return Color(0.6, 1.0, 0.3, 0.5) if i % 2 == 0 else Color(0.85, 1.0, 0.6, 0.35)  # 점액 거품
		"spiral_blood": return Color(1.0, 0.65, 0.2, 0.55) if i % 2 == 0 else Color(0.9, 0.15, 0.1, 0.45)  # 금빛 불티·핏방울
		"karma_gate": return Color(1.0, 0.15, 0.15, 0.5) if i % 2 == 0 else Color(0.5, 0.45, 0.45, 0.3)  # 붉은 불티·돌먼지
		"deep_water": return Color(0.75, 0.95, 1.0, 0.5) if i % 2 == 0 else Color(0.4, 0.75, 1.0, 0.35)  # 물방울·떠다니는 부유물
		"paint_factory": return [Color(1.0, 0.9, 0.2, 0.5), Color(0.3, 1.0, 0.4, 0.45), Color(0.7, 0.4, 1.0, 0.45), Color(1.0, 0.3, 0.3, 0.45)][i % 4]  # 튀는 물감 방울
		"umbrella_rain": return Color(0.8, 0.9, 0.85, 0.45) if i % 2 == 0 else Color(0.6, 0.75, 0.65, 0.3)  # 빗방울
		"heart_forest": return Color(0.45, 1.0, 0.9, 0.55) if i % 2 == 0 else Color(0.8, 1.0, 0.95, 0.35)  # 떠다니는 청록 빛 포자
	var g: Color = SPEC[theme][4]
	return Color(g, 0.4) if i % 2 == 0 else Color(1, 1, 1, 0.3)


static func block_limit(theme: String) -> int:
	return SPEC[theme][7]


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	PlaceholderArt._px(img, x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w > 0 and h > 0:
		img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height())), c)


static func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	PlaceholderArt._disc(img, cx, cy, r, c)


static func _speckle(img: Image, r: Rect2i, rng: RandomNumberGenerator, n: int, colors: Array) -> void:
	BackstreetArt._speckle(img, r, rng, n, colors)


static func _line(img: Image, a: Vector2, b: Vector2, c: Color) -> void:
	SinnerArt._line(img, a, b, c)


## 타일 안에서 감아 그리는 작은 사각형 (이음매가 안 보이게)
static func _wrap_rect(img: Image, ox: int, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in h:
		for xx in w:
			_px(img, ox + posmod(x + xx, T), posmod(y + yy, T), c)


# ───────────────────────── 바닥 ─────────────────────────

## variant 0~2: 바탕, 3: 두 번째 바닥면 (floor_override 가 정한 구역)
static func _floor_base(img: Image, ox: int, theme: String, rng: RandomNumberGenerator, variant: int) -> void:
	var base: Color = SPEC[theme][0]
	var lt: Color = SPEC[theme][1]
	var dk: Color = SPEC[theme][2]
	var line: Color = SPEC[theme][3]
	_rect(img, ox, 0, T, T, base)
	match theme:
		"kcorp_lab":  # 큼직한 밝은 바닥 패널, 빛이 비치는 이음매
			_speckle(img, Rect2i(ox, 0, T, T), rng, 4, [lt])
			_rect(img, ox, 15, T, 1, dk)
			_rect(img, ox + 15, 0, 1, T, dk)
			if variant == 1:
				_rect(img, ox, 0, T, T, base.lerp(Color("#8ad8c8"), 0.18))  # 천장 빛이 비친 판
				_rect(img, ox, 15, T, 1, dk)
			if variant == 2:
				_rect(img, ox + 2, 7, 10, 1, lt)
			if variant == 3:  # 빛나는 이음매 줄
				_rect(img, ox, 0, T, T, base.lightened(0.1))
				_rect(img, ox, 7, T, 2, line.darkened(0.3))
				_rect(img, ox, 7, T, 1, line)
		"kcorp_lab_dark":  # 어두운 복도 바닥 판
			_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [lt, dk])
			_rect(img, ox, 15, T, 1, Color("#0c100f"))
			if variant == 1:
				_rect(img, ox + 15, 0, 1, T, Color("#0c100f"))
			if variant == 3:  # 초록 네온 줄
				_rect(img, ox, 6, T, 4, Color("#1a3a22"))
				_rect(img, ox, 7, T, 2, line)
				_rect(img, ox, 7, T, 1, line.lightened(0.4))
		"kcorp_lab_ruined":  # 마름모 무늬 철판
			for y in range(0, T, 4):
				for x in range(0, T, 4):
					_px(img, ox + x + (2 if (y / 4) % 2 else 0) % T, y + 1, lt)
					_px(img, ox + (x + 1 + (2 if (y / 4) % 2 else 0)) % T, y + 2, lt)
			_rect(img, ox, 15, T, 1, dk)
			if variant == 2:  # 녹물 얼룩
				_disc(img, ox + 8, 8, 3.0, Color("#3a3226"))
			if variant == 3:  # 바닥을 가로지르는 굵은 전선 다발
				_rect(img, ox, 4, T, 3, Color("#0e1012"))
				_rect(img, ox, 9, T, 2, Color("#14181a"))
				_rect(img, ox, 4, T, 1, Color("#2a3034"))
				_px(img, ox + 5, 10, line)
		"lobotomy_branch":  # 아주 어두운 콘크리트
			_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [lt, dk])
			if variant == 1:
				_rect(img, ox, 15, T, 1, Color("#0e100a"))
			if variant == 3:  # 검게 그을린 얼룩
				_rect(img, ox, 0, T, T, base.darkened(0.25))
				for k in 5:
					_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(3, 7), rng.randi_range(1, 3), Color("#050604"))
		"duel_plaza":  # 어두운 돌판 + 옅은 청록 자국
			_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [lt, dk])
			_rect(img, ox, 15, T, 1, Color("#0a0e0e"))
			if variant == 2:
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), 5, 1, line.darkened(0.4))
			if variant == 3:  # 튀어 번진 청록 자국 (광장 가운데)
				_rect(img, ox, 0, T, T, base.lerp(line, 0.28))
				for k in 6:
					_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(2, 6), 1, line.lerp(Color.WHITE, 0.2))
				for k in 3:
					_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(2, 4), 2, base)
		"spicy_flowers":  # 이끼 낀 어두운 물가 땅 (가끔 노란 꽃잎)
			_speckle(img, Rect2i(ox, 0, T, T), rng, 12, [lt, dk])
			if variant == 1:
				_px(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), line)
			if variant == 3:  # 개울: 짙은 청록 물에 흰 물결
				_rect(img, ox, 0, T, T, Color("#1a3a3a"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [Color("#224a48"), Color("#12302e")])
				for k in 3:
					_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(2, 5), 1, Color("#8ac8c0"))
		"the_past":  # 갈색 돌 타일 (가끔 빠진 칸 아래로 남빛 허공)
			_rect(img, ox, 0, T, T, base)
			_rect(img, ox, 7, T, 1, dk)
			_rect(img, ox, 15, T, 1, dk)
			_rect(img, ox + 7, 0, 1, 7, dk)
			_rect(img, ox + 15, 8, 1, 7, dk)
			_rect(img, ox, 0, 7, 1, lt)
			_rect(img, ox + 8, 8, 7, 1, lt)
			if variant == 2:
				_rect(img, ox + 8, 0, 7, 7, base.darkened(0.15))
			if variant == 3:  # 빠진 칸: 별이 보이는 허공
				_rect(img, ox, 0, T, T, Color("#14183a"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [Color("#2a3070"), Color("#0c0e24")])
				_px(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), Color("#ffe0a0"))
				_px(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), Color("#c8d0ff"))
		"pearl_swamp":  # 탁한 초록 점액 물: 어두운 결 + 짧은 연두 물결 빛
			_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [lt, dk])
			for k in (2 if variant != 2 else 4):
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(2, 5), 1, line.darkened(0.45))
			if variant == 1:
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), 3, 1, line.darkened(0.1))
			if variant == 3:  # 빛나는 점액 웅덩이 (짙은 연두 바탕에 드문 밝은 물결)
				_rect(img, ox, 0, T, T, Color("#2a4c14"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 18, [Color("#335c18"), Color("#22400f"), Color("#3a6a1a")])
				var y0 := rng.randi_range(0, 15)
				var x0 := rng.randi_range(0, 15)
				for i in rng.randi_range(3, 6):
					_px(img, ox + posmod(x0 + i, T), posmod(y0 + int(round(sin(i * 0.9 + x0))), T), line.darkened(0.15))
				if rng.randf() < 0.5:
					_px(img, ox + rng.randi_range(0, 15), rng.randi_range(0, 15), line.lightened(0.4))
		"spiral_blood":  # 금빛이 비치는 검붉은 핏물: 어두운 결 + 가는 붉은 물결 + 드문 금빛 반사
			_speckle(img, Rect2i(ox, 0, T, T), rng, 8, [lt, dk])
			for k in 2:
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(3, 6), 1, Color("#6a1a1a"))
			if variant == 2 and rng.randf() < 0.5:
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), 2, 1, line.darkened(0.45))
			if variant == 3:  # 금빛 판자가 비친 자리 (세로 반사 줄무늬)
				_rect(img, ox, 0, T, T, Color("#3e0e0e"))
				for x in range(0, T, 3):
					if rng.randf() < 0.7:
						_rect(img, ox + x, rng.randi_range(0, 6), 1, rng.randi_range(4, 9), Color("#7a3a18") if x % 2 == 0 else Color("#5a2010"))
				_px(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), line)
		"karma_gate":  # 금 간 검은 돌 판석: 판 이음매 + 잔 얼룩, 붉은 빛이 비친 판
			_speckle(img, Rect2i(ox, 0, T, T), rng, 7, [lt, dk])
			_rect(img, ox, 15, T, 1, dk.darkened(0.3))
			_rect(img, ox + 15, 0, 1, T, dk.darkened(0.3))
			if variant == 1:
				_rect(img, ox, 7, 15, 1, dk.darkened(0.2))  # 반으로 나뉜 판
			if variant == 2 and rng.randf() < 0.6:  # 마른 핏자국
				_disc(img, ox + rng.randi_range(4, 11), rng.randi_range(4, 11), rng.randf_range(1.5, 3.0), Color("#3a0a0c"))
			if variant == 3:  # 붉은 문빛이 비친 판석
				_rect(img, ox, 0, T, T, Color("#3a1416"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 8, [Color("#4a1a1c"), Color("#2a0c0e")])
				_rect(img, ox, 15, T, 1, Color("#1a0608"))
				_rect(img, ox + 15, 0, 1, T, Color("#1a0608"))
				if rng.randf() < 0.4:
					_px(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), line)
		"deep_water":  # 푸른 물속 바닥: 고운 모래 결 + 일렁이는 물결 빛 무늬
			_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [lt, dk])
			for k in (2 if variant != 2 else 3):  # 물결 빛 (짧게 휘어진 밝은 선)
				var y0 := rng.randi_range(1, 14)
				var x0 := rng.randi_range(0, 15)
				for d in rng.randi_range(3, 6):
					_px(img, ox + (x0 + d) % T, clampi(y0 + int(round(sin(d * 1.1) * 1.0)), 0, 15), line.darkened(0.45))
			if variant == 1 and rng.randf() < 0.6:  # 작은 조개 껍데기
				_px(img, ox + rng.randi_range(2, 13), rng.randi_range(2, 13), Color("#c8d8e0"))
			if variant == 3:  # 빛줄기가 닿은 자리: 밝은 바닥 + 또렷한 물결 무늬
				_rect(img, ox, 0, T, T, Color("#18405e"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 9, [Color("#1e4c6e"), Color("#143a56")])
				for k in 3:
					var y1 := rng.randi_range(1, 14)
					var x1 := rng.randi_range(0, 15)
					for d in 5:
						_px(img, ox + (x1 + d) % T, clampi(y1 + int(round(sin(d * 1.3))), 0, 15), line if k == 0 else line.darkened(0.25))
		"paint_factory":  # 어두운 공장 콘크리트: 잔 얼룩 + 가는 금, 군데군데 작은 물감 방울
			_speckle(img, Rect2i(ox, 0, T, T), rng, 9, [lt, dk])
			if variant == 1:
				_rect(img, ox, 15, T, 1, dk.darkened(0.25))  # 바닥 판 이음매
			if variant == 2 and rng.randf() < 0.7:
				_disc(img, ox + rng.randi_range(3, 12), rng.randi_range(3, 12), rng.randf_range(0.8, 1.6), PAINTS[rng.randi_range(0, PAINTS.size() - 1)].darkened(0.25))
			if variant == 3:  # 물감이 크게 번진 자리: 칸을 가득 채운 보랏빛 파란 물감 (이웃 칸과 이어져 큰 얼룩이 된다)
				_paint_fill(img, ox, rng, Color("#2e3276"))
		"umbrella_rain":  # 비에 젖은 어두운 길: 잔 얼룩 + 번들거리는 젖은 자국, 빗방울 물결
			_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [lt, dk])
			if variant == 1:
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(3, 6), 1, lt.lightened(0.08))  # 젖어 번들거리는 결
			if variant == 2 and rng.randf() < 0.7:  # 빗방울이 떨어진 작은 물결
				var q := Vector2i(ox + rng.randi_range(3, 12), rng.randi_range(3, 12))
				for o: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					_px(img, q.x + o.x, q.y + o.y, line.darkened(0.45))
			if variant == 3:  # 물웅덩이: 어둡게 비치는 물 + 빛 반사 + 빗방울 동심원
				_rect(img, ox, 0, T, T, Color("#16201c"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [Color("#1c2a24"), Color("#101814")])
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(4, 8), 1, Color("#2e443a"))  # 흐린 빛 반사
		"heart_forest":  # 금 간 젖은 청록 돌바닥: 잔 얼룩 + 검은 금 + 물기에 비친 밝은 결
			_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [lt, dk])
			if variant == 0 and rng.randf() < 0.5:
				var q := Vector2i(ox + rng.randi_range(0, 5), rng.randi_range(3, 12))
				for k in rng.randi_range(5, 10):  # 돌판 사이 가는 금 (드물게, 흐리게)
					_px(img, q.x, q.y, dk.darkened(0.3))
					q.x = mini(ox + 15, q.x + 1)
					if rng.randf() < 0.35:
						q.y = clampi(q.y + (1 if rng.randf() < 0.5 else -1), 0, 15)
			if variant == 1:
				_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(3, 6), 1, line.darkened(0.55))  # 물기 결
			if variant == 2 and rng.randf() < 0.6:
				_px(img, ox + rng.randi_range(2, 13), rng.randi_range(2, 13), line.darkened(0.3))
			if variant == 3:  # 빛이 비친 물기: 조금 밝은 청록 판 + 드문 반사
				_rect(img, ox, 0, T, T, Color("#18443e"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 14, [Color("#1e4e47"), Color("#123a35"), Color("#16403a")])
				if rng.randf() < 0.6:
					_wrap_rect(img, ox, rng.randi_range(0, 15), rng.randi_range(0, 15), rng.randi_range(3, 6), 1, line.darkened(0.45))
				if rng.randf() < 0.5:
					_px(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), line.lightened(0.4))
		"ego_depth_dusk", "ego_depth_sunset":  # 마른 풀 (짧은 세로 획)
			for k in 22:
				var x := rng.randi_range(0, 15)
				var y := rng.randi_range(0, 15)
				var c: Color = [lt, dk, line][k % 3]
				_px(img, ox + x, y, c)
				_px(img, ox + x, (y + 1) % T, c.darkened(0.15))
			if variant == 3:  # 맨흙 마당
				_rect(img, ox, 0, T, T, base.darkened(0.2).lerp(Color("#5a4a3a"), 0.3))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [base.darkened(0.3), base.darkened(0.1)])


static func floor_override(theme: String, c: Vector2i, w: int, h: int, top_row: int) -> int:
	var cy := (top_row + h) * 0.5
	match theme:
		"kcorp_lab":  # 빛나는 이음매가 일정 간격으로 가로지른다
			if (c.y - top_row) % 7 == 3:
				return TILE.PUDDLE
		"kcorp_lab_dark":  # 위·아래 초록 네온 줄
			if c.y == top_row + 3 or c.y == h - 4:
				return TILE.PUDDLE
		"kcorp_lab_ruined":  # 구불구불 가로지르는 전선 다발 두 줄
			for base_y: float in [h * 0.35, h * 0.7]:
				if c.y == int(round(base_y + 2.0 * sin(c.x * 0.15))):
					return TILE.PUDDLE
		"lobotomy_branch", "duel_plaza":  # 가운데 넓게 그을린 / 청록 자국이 번진 자리
			var d := Vector2((c.x - w * 0.5) / (w * 0.3), (c.y - cy) / (h * 0.26))
			if d.length() < 1.0 - 0.2 * sin(c.x * 0.9 + c.y * 1.7) * (1.0 if theme == "lobotomy_branch" else 0.4):
				return TILE.PUDDLE
		"spicy_flowers":  # 가운데를 흐르는 넓은 개울
			var mid := cy + 3.0 * sin(c.x * 0.12)
			if absf(c.y - mid) <= 2.0 + sin(c.x * 0.31):
				return TILE.PUDDLE
		"pearl_swamp":  # 가운데와 구석에 고인 빛나는 점액 웅덩이
			var d := Vector2((c.x - w * 0.5) / (w * 0.34), (c.y - cy) / (h * 0.24))
			if d.length() < 1.0 - 0.2 * sin(c.x * 0.7 + c.y * 1.3):
				return TILE.PUDDLE
			if Vector2((c.x - w * 0.15) / 5.0, (c.y - h * 0.8) / 3.0).length() < 1.0:
				return TILE.PUDDLE
		"spiral_blood":  # 위쪽(핏물 장막 아래)에서 가운데로 길게 비친 금빛 반사
			if absi(c.x - w / 2) <= 2 + int(c.y < cy) and c.y >= top_row + 2 and c.y <= int(cy + h * 0.2):
				return TILE.PUDDLE
		"karma_gate":  # 위쪽 문에서 아래로 부채꼴로 번진 붉은 빛 + 가운데 고인 핏물
			var fan := (c.y - top_row) * 0.18 + 1.5 + sin(c.y * 0.9) * 0.6
			if absf(c.x - w * 0.5) <= fan and c.y <= top_row + int(h * 0.38):
				return TILE.PUDDLE
		"deep_water":  # 위에서 비스듬히 내리꽂는 빛줄기 세 갈래 (위쪽일수록 또렷)
			var lane := posmod(c.x + int((c.y - top_row) * 0.6), 13)
			if lane == 0 and c.y <= top_row + int(h * 0.7) and (c.x * 3 + c.y) % 9 != 0:
				return TILE.PUDDLE
		"paint_factory":  # 가로지르는 컨베이어 벨트 한 줄 + 바닥 곳곳에 크게 튄 물감 얼룩
			if c.y == top_row + int(h * 0.3) and c.x > 1 and c.x < w - 2:
				return TILE.ROAD_LINE
			var n := sin(c.x * 0.43 + c.y * 0.17) + sin(c.x * 0.11 - c.y * 0.37) + 0.6 * sin(c.x * 0.9 + c.y * 1.3)
			if n > 1.35:  # 얼룩마다 색이 다르다: 파랑 / 노랑
				return TILE.PUDDLE if sin(c.x * 0.07 + c.y * 0.05) > 0.0 else TILE.MANHOLE
		"umbrella_rain":  # 길 곳곳에 고인 물웅덩이
			var pn := sin(c.x * 0.37 + c.y * 0.21) + sin(c.x * 0.13 - c.y * 0.41) + 0.5 * sin(c.x * 1.1 + c.y * 0.7)
			if pn > 1.4:
				return TILE.PUDDLE
		"heart_forest":  # 나무 사이로 빛이 비쳐 번들거리는 물기 자리 (가운데로 길게 + 군데군데)
			var hn := sin(c.x * 0.29 + c.y * 0.23) + sin(c.x * 0.17 - c.y * 0.37) + 0.5 * sin(c.x * 0.9 + c.y * 0.6)
			if hn > 1.75:
				return TILE.PUDDLE
		"the_past":  # 드문드문 빠진 타일
			if (c.x * 7 + c.y * 13 + (c.x * c.y) % 5) % 47 == 0:
				return TILE.PUDDLE
		"ego_depth_dusk", "ego_depth_sunset":  # 네모난 맨흙 마당 + 둘레의 나무 울타리
			var hx := int(w * 0.22)
			var hy := int(h * 0.24)
			var dx := absi(c.x - w / 2)
			var dy := absi(c.y - int(cy))
			if dx <= hx and dy <= hy:
				return TILE.ROAD_LINE if (dx == hx or dy == hy) else TILE.PUDDLE
	return -1


static func tileset(theme: String) -> ImageTexture:
	return PlaceholderArt._make("st4_tiles_" + theme, T * BackstreetArt.TILE_COUNT, T, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 401 + THEMES.find(theme)
		var base: Color = SPEC[theme][0]
		var dk: Color = SPEC[theme][2]
		var line: Color = SPEC[theme][3]
		var variants := {TILE.ASPHALT: 0, TILE.ASPHALT_B: 1, TILE.ASPHALT_C: 2, TILE.CRACK: 0, TILE.PUDDLE: 3, TILE.ROAD_LINE: 3, TILE.DEBRIS: 1, TILE.MANHOLE: 0, TILE.ASPHALT_SOLID: 0}
		for i: int in variants:
			_floor_base(img, i * T, theme, rng, variants[i])
		var ox := TILE.ROAD_LINE * T
		if theme.begins_with("ego_depth"):  # 울타리 (마당 테두리, 낮은 나무 가로대)
			_rect(img, ox, 6, T, 2, Color("#5a4632") if theme == "ego_depth_sunset" else Color("#4a4238"))
			_rect(img, ox, 10, T, 2, Color("#4a3a28") if theme == "ego_depth_sunset" else Color("#3a342c"))
			_rect(img, ox + 2, 3, 2, 11, Color("#3a2a1c"))
			_rect(img, ox + 11, 3, 2, 11, Color("#3a2a1c"))
		if theme == "paint_factory":  # 컨베이어 벨트: 위아래 붉은 리벳 테 + 검은 벨트 위 진행 방향 화살표
			_rect(img, ox, 0, T, T, Color("#16161a"))
			_rect(img, ox, 3, T, 10, Color("#24242a"))
			for x in range(0, T, 4):
				_rect(img, ox + x, 3, 1, 10, Color("#1a1a1e"))  # 벨트 마디
			_line(img, Vector2(ox + 6, 5), Vector2(ox + 9, 8), Color("#e83040"))
			_line(img, Vector2(ox + 9, 8), Vector2(ox + 6, 11), Color("#e83040"))
			for y0: int in [0, 13]:
				_rect(img, ox, y0, T, 3, Color("#a01a24"))
				_rect(img, ox, y0, T, 1, Color("#d83040"))
				_px(img, ox + 3, y0 + 1, Color("#e8c8c8"))
				_px(img, ox + 11, y0 + 1, Color("#e8c8c8"))
		ox = TILE.CRACK * T  # 드물게 나오는 자국
		match theme:
			"kcorp_lab", "kcorp_lab_dark":
				_rect(img, ox + 3, 5, 9, 6, base.darkened(0.2))
				_rect(img, ox + 4, 6, 7, 1, line.darkened(0.2))  # 바닥 점검구
			"kcorp_lab_ruined", "lobotomy_branch", "duel_plaza":
				var q := Vector2i(ox + 1, 7)
				for k in 13:
					_px(img, q.x, q.y, Color("#08090a"))
					q.x += 1
					q.y = clampi(q.y + rng.randi_range(-1, 1), 1, 14)
			"spicy_flowers":
				_disc(img, ox + 8, 8, 3.0, Color("#ffd02a"))
				_disc(img, ox + 8, 8, 1.0, Color("#c88a10"))
			"the_past":
				_line(img, Vector2(ox + 2, 3), Vector2(ox + 12, 12), dk.darkened(0.3))
			"pearl_swamp":  # 떠다니는 점액 덩어리
				_disc(img, ox + 8, 8, 2.5, Color("#5aa82a"))
				_px(img, ox + 7, 7, line)
			"karma_gate":  # 판석의 검은 금
				var q := Vector2i(ox + 2, rng.randi_range(4, 11))
				for k in 12:
					_px(img, q.x, q.y, Color("#060506"))
					q.x += 1
					q.y = clampi(q.y + rng.randi_range(-1, 1), 1, 14)
			"deep_water":  # 반쯤 묻힌 소라 껍데기
				_disc(img, ox + 8, 8, 2.6, Color("#5a6a78"))
				_disc(img, ox + 8, 8, 1.4, Color("#a8b8c4"))
				_px(img, ox + 9, 7, Color("#e8f0f4"))
			"paint_factory":  # 떨어진 볼트와 너트
				_disc(img, ox + 7, 8, 2.2, Color("#6a6e78"))
				_disc(img, ox + 7, 8, 0.9, Color("#1a1c22"))
				_rect(img, ox + 10, 9, 3, 1, Color("#8a8e98"))
			"umbrella_rain":  # 빗방울 동심원
				for k in 10:
					var a := TAU * k / 10.0
					_px(img, ox + 8 + int(round(cos(a) * 4.0)), 8 + int(round(sin(a) * 2.5)), line.darkened(0.35))
				_px(img, ox + 8, 8, line.darkened(0.2))
			"heart_forest":  # 바닥에 떨어진 빛나는 하트 잎
				_heart(img, Vector2(ox + 8, 7), 2.2, Color("#1e6a5e"))
				_heart(img, Vector2(ox + 7, 6.5), 1.1, Color("#3a9a88"))
			"spiral_blood":  # 핏물 위 동그란 잔물결
				_px(img, ox + 6, 8, Color("#5a1416"))
				_px(img, ox + 10, 8, Color("#5a1416"))
				_rect(img, ox + 7, 7, 3, 1, Color("#5a1416"))
				_rect(img, ox + 7, 9, 3, 1, Color("#5a1416"))
			_:
				_line(img, Vector2(ox + 2, 12), Vector2(ox + 5, 5), Color("#c8b060"))
				_line(img, Vector2(ox + 7, 13), Vector2(ox + 9, 6), Color("#a89050"))
		ox = TILE.DEBRIS * T
		match theme:
			"kcorp_lab", "kcorp_lab_dark":
				_rect(img, ox + 4, 6, 7, 4, Color("#e8f0ee"))  # 떨어진 서류
				_rect(img, ox + 5, 7, 5, 1, Color("#7a9a94"))
			"kcorp_lab_ruined", "lobotomy_branch":
				_speckle(img, Rect2i(ox + 2, 4, 12, 9), rng, 12, [Color("#4a4e50"), Color("#2a2e30"), Color("#6a6e70")])
			"duel_plaza":
				_px(img, ox + 6, 7, line)
				_px(img, ox + 9, 9, line)
			"spicy_flowers":
				_disc(img, ox + 6, 9, 2.5, Color("#2a302a"))
				_px(img, ox + 10, 6, Color("#ffd02a"))
			"the_past":
				_px(img, ox + 4, 4, Color("#ffd080"))
			"pearl_swamp":  # 잠긴 녹슨 쇠막대
				_line(img, Vector2(ox + 1, 10), Vector2(ox + 14, 6), Color("#2a2418"))
				_px(img, ox + 6, 8, Color("#5a4a2a"))
			"karma_gate":  # 튄 핏자국 (작고 불규칙한 얼룩 몇 개)
				var cxp := rng.randi_range(5, 10)
				var cyp := rng.randi_range(5, 10)
				_disc(img, ox + cxp, cyp, 2.2, Color("#3a080c"))
				for k in 5:
					var a := rng.randf() * TAU
					var dd := rng.randf_range(2.5, 5.5)
					_px(img, ox + clampi(cxp + int(cos(a) * dd), 0, 15), clampi(cyp + int(sin(a) * dd), 0, 15), Color("#4a0a0e") if k % 2 else Color("#6a1016"))
			"deep_water":  # 가라앉은 부서진 나무 조각
				_line(img, Vector2(ox + 2, 10), Vector2(ox + 13, 6), Color("#2a2218"))
				_line(img, Vector2(ox + 2, 9), Vector2(ox + 13, 5), Color("#4a3a28"))
				_px(img, ox + 13, 4, Color("#4a3a28"))
			"paint_factory":  # 작게 튄 초록·빨강 물감 방울
				_disc(img, ox + 6, 7, 2.0, Color("#2a9a44"))
				_px(img, ox + 9, 5, Color("#2a9a44"))
				_disc(img, ox + 11, 11, 1.3, Color("#b8242e"))
				_px(img, ox + 5, 6, Color("#6ae88a"))
			"umbrella_rain":  # 찢겨 떨어진 초록 우산 천 조각
				_line(img, Vector2(ox + 3, 10), Vector2(ox + 12, 6), Color("#3a5a3a"))
				_line(img, Vector2(ox + 3, 11), Vector2(ox + 11, 8), Color("#2a4228"))
				_px(img, ox + 7, 8, Color("#8a7a3a"))
			"heart_forest":  # 이끼 낀 잔돌 + 시든 잎
				_disc(img, ox + 6, 9, 2.0, Color("#0c2420"))
				_px(img, ox + 6, 8, Color("#2a6a5e"))
				_line(img, Vector2(ox + 9, 6), Vector2(ox + 12, 8), Color("#1e5a50"))
			"spiral_blood":  # 굳은 검은 핏덩이
				_disc(img, ox + 8, 9, 2.5, Color("#1a0406"))
				_px(img, ox + 7, 8, Color("#8a1a1a"))
			_:
				_disc(img, ox + 8, 9, 2.0, base.darkened(0.3))
		ox = TILE.MANHOLE * T
		if theme == "paint_factory":  # 노란 물감이 가득 번진 칸 (다른 색 얼룩)
			_paint_fill(img, ox, rng, Color("#6e6420"))
		else:
			_disc(img, ox + 8, 8, 5.0, base.lerp(SPEC[theme][4], 0.2))
		# 막힌 칸 + 테두리 벽
		ox = TILE.RUBBLE * T
		_rect(img, ox, 0, T, T, dk.darkened(0.3))
		for k in 7:
			_rect(img, ox + rng.randi_range(0, 11), rng.randi_range(1, 11), rng.randi_range(3, 5), rng.randi_range(3, 4), [dk, base, dk.darkened(0.4)][k % 3])
		ox = TILE.FENCE * T
		match theme:
			"kcorp_lab", "kcorp_lab_dark":  # 연구소 벽: 짙은 판 + 빛나는 창
				_rect(img, ox, 0, T, T, Color("#101816"))
				_rect(img, ox + 2, 2, 12, 8, SPEC[theme][4].darkened(0.5))
				_rect(img, ox + 3, 3, 10, 1, SPEC[theme][4])
				_rect(img, ox, 12, T, 1, line.darkened(0.4))
			"kcorp_lab_ruined":
				_rect(img, ox, 0, T, T, Color("#14181a"))
				_line(img, Vector2(ox + 2, 0), Vector2(ox + 12, 15), Color("#2a3a3a"))
				_rect(img, ox + 9, 3, 4, 6, Color("#1a5a50"))
			"lobotomy_branch":
				_rect(img, ox, 0, T, T, Color("#0a0c08"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 12, [Color("#161810"), Color("#050604")])
				_px(img, ox + 4, 5, Color("#5ab0ff"))
			"duel_plaza":
				_rect(img, ox, 0, T, T, Color("#0c1214"))
				_rect(img, ox + 6, 0, 2, T, Color("#2a3438"))
			"spicy_flowers":  # 노란 꽃덤불 벽
				_rect(img, ox, 0, T, T, Color("#3a3a12"))
				for k in 10:
					_disc(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), rng.randf_range(1.5, 3.0), [Color("#ffd02a"), Color("#e8b01a"), Color("#5a5a1a")][k % 3])
			"pearl_swamp":  # 점액이 늘어진 녹슨 철골 벽
				_rect(img, ox, 0, T, T, Color("#0c1408"))
				_line(img, Vector2(ox, 2), Vector2(ox + 15, 13), Color("#2a2418"))
				_line(img, Vector2(ox, 13), Vector2(ox + 15, 2), Color("#2a2418"))
				_rect(img, ox, 0, T, 3, Color("#4a8a1e"))
				_rect(img, ox, 0, T, 1, line)
				_rect(img, ox + 4, 3, 1, 4, Color("#4a8a1e"))
				_rect(img, ox + 11, 3, 1, 6, Color("#4a8a1e"))
			"karma_gate":  # 판 무늬가 새겨진 검은 돌벽, 흘러내린 핏줄기
				_rect(img, ox, 0, T, T, Color("#141214"))
				_rect(img, ox + 2, 2, 12, 10, Color("#1c1a1c"))
				_rect(img, ox + 2, 2, 12, 1, Color("#2a2628"))
				_rect(img, ox + 3, 3, 10, 8, Color("#100e10"))
				_rect(img, ox + rng.randi_range(3, 12), 0, 1, rng.randi_range(5, 14), Color("#6a0e12"))
				_rect(img, ox, 14, T, 2, Color("#2a0608"))
			"deep_water":  # 검은 바위 벽 + 위쪽에 늘어진 해초
				_rect(img, ox, 0, T, T, Color("#08121c"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [Color("#122232"), Color("#04080e")])
				_rect(img, ox, 0, T, 1, Color("#2a5a7a"))
				for k in 2:
					var kx := rng.randi_range(2, 13)
					for y in rng.randi_range(5, 12):
						_px(img, ox + clampi(kx + int(round(sin(y * 0.8) * 1.0)), 0, 15), y, Color("#1e5a3a") if y % 3 else Color("#2e7a4a"))
			"paint_factory":  # 파란 철골 벽에 번진 네온 물감, 위쪽 붉은 난간
				_rect(img, ox, 0, T, T, Color("#141a3a"))
				_rect(img, ox + 5, 0, 2, T, Color("#202a5a"))
				_disc(img, ox + rng.randi_range(3, 12), rng.randi_range(4, 11), rng.randf_range(2.5, 4.0), [Color("#5a2a9a"), Color("#1e7a4a"), Color("#8a2a5a")][rng.randi_range(0, 2)])
				_rect(img, ox, 0, T, 2, Color("#a01a24"))
				_rect(img, ox, 0, T, 1, Color("#d83040"))
				_rect(img, ox, 14, T, 2, Color("#0a0c1a"))
			"umbrella_rain":  # 잿빛 건물 벽: 줄지은 창, 위쪽 쇠난간
				_rect(img, ox, 0, T, T, Color("#3a423a"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 8, [Color("#444c44"), Color("#2e342e")])
				_rect(img, ox + 3, 5, 4, 6, Color("#1a201c"))
				_rect(img, ox + 9, 5, 4, 6, Color("#1a201c"))
				_rect(img, ox + 3, 5, 4, 1, Color("#5a6a5a"))
				_rect(img, ox + 9, 5, 4, 1, Color("#5a6a5a"))
				_rect(img, ox, 0, T, 2, Color("#5a645a"))
				for x in range(0, T, 4):
					_px(img, ox + x, 2, Color("#2a302a"))
				_rect(img, ox, 14, T, 2, Color("#1e231f"))
			"heart_forest":  # 숲 가장자리: 굵은 청록 나무 기둥이 촘촘히, 사이는 짙은 어둠
				_rect(img, ox, 0, T, T, Color("#04100e"))
				for x0: int in [1, 9]:
					var tw := rng.randi_range(4, 6)
					_rect(img, ox + x0, 0, tw, T, Color("#1a4a42"))
					_rect(img, ox + x0, 0, 1, T, Color("#3a8a7a"))
					_rect(img, ox + x0 + tw - 1, 0, 1, T, Color("#0e2a26"))
					_rect(img, ox + x0 + 2, rng.randi_range(0, 8), 1, rng.randi_range(4, 7), Color("#2e7266"))
				_rect(img, ox, 14, T, 2, Color("#071816"))
			"spiral_blood":  # 어둠 속 금빛 판자 고리 가장자리
				_rect(img, ox, 0, T, T, Color("#120406"))
				for x in range(1, T, 3):
					_rect(img, ox + x, rng.randi_range(0, 5), 2, T, Color("#4a2a10") if x % 2 else Color("#6a4218"))
				_rect(img, ox, 14, T, 2, Color("#2a0608"))
			"the_past":  # 허공 가장자리
				_rect(img, ox, 0, T, T, Color("#0e1230"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 8, [Color("#1a2050"), Color("#2a2a6a")])
				_px(img, ox + 5, 9, Color("#ffe0a0"))
			_:  # 자아심도: 들판 끝의 키 큰 풀과 먼 언덕
				_rect(img, ox, 0, T, T, dk.darkened(0.35))
				for x in range(0, T, 2):
					_rect(img, ox + x, rng.randi_range(0, 6), 1, T, dk.darkened(0.15) if x % 4 else line.darkened(0.3))
	)


# ───────────────────────── 장애물 ─────────────────────────

static func block_glows(key: String) -> Array:
	return _glows.get(key, [])


static func block(theme: String, wc: int, hc: int, seed_value: int) -> ImageTexture:
	var key := StageArt.block_key(theme, wc, hc, seed_value)
	var w := wc * T
	var h := hc * T + RISE
	return PlaceholderArt._make(key, w, h, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var glows: Array = []
		var small := wc <= 2 and hc <= 2
		match theme:
			"kcorp_lab", "kcorp_lab_dark":
				if small:
					_glass_tank(img, w, h, rng, glows, theme, false)
				else:
					_server_wall(img, w, h, rng, glows, theme)
			"kcorp_lab_ruined":
				if small:
					_glass_tank(img, w, h, rng, glows, theme, true)
				else:
					_scrap_heap(img, w, h, rng, glows, theme)
			"lobotomy_branch":
				if small:
					_scrap_heap(img, w, h, rng, glows, theme)
				else:
					_monitor_desk(img, w, h, rng, glows)
			"duel_plaza":
				if seed_value % 4 == 0 and not small:
					_monument(img, w, h, rng, glows)
				else:
					_dark_pillar(img, w, h, rng, glows)
			"spicy_flowers":
				if small:
					_river_rock(img, w, h, rng, glows)
				else:
					_flower_bush(img, w, h, rng, glows)
			"the_past":
				_floating_tiles(img, w, h, rng, glows)
			"pearl_swamp":
				if small or seed_value % 2 == 0:
					_girder(img, w, h, rng, glows)
				else:
					_slime_mound(img, w, h, rng, glows)
			"karma_gate":
				if small:
					_stone_column(img, w, h, rng, glows)
				elif seed_value % 3 == 0:
					_red_gate(img, w, h, rng, glows)
				else:
					_blood_wall(img, w, h, rng, glows)
			"deep_water":
				if small:
					_sea_rock(img, w, h, rng, glows)
				elif seed_value % 3 == 0:
					_wreck_planks(img, w, h, rng, glows)
				else:
					_kelp_rock(img, w, h, rng, glows)
			"paint_factory":
				if small:
					_paint_drums(img, w, h, rng, glows)
				elif seed_value % 3 == 0:
					_conveyor_machine(img, w, h, rng, glows)
				else:
					_robot_arm(img, w, h, rng, glows)
			"umbrella_rain":
				if small:
					_closed_umbrellas(img, w, h, rng, glows)
				elif seed_value % 3 == 0:
					_umbrella_mound(img, w, h, rng, glows)
				else:
					_rain_building(img, w, h, rng, glows)
			"heart_forest":
				if small:
					_heart_bush(img, w, h, rng, glows)
				elif seed_value % 3 == 0:
					_heart_bush(img, w, h, rng, glows)
				else:
					_forest_trunks(img, w, h, rng, glows)
			"spiral_blood":
				if small:
					_gold_thorns(img, w, h, rng, glows)
				elif seed_value % 3 == 0:
					_blood_curtain(img, w, h, rng, glows)
				else:
					_plank_arch(img, w, h, rng, glows)
			_:
				if small:
					_dead_tree(img, w, h, rng, glows, theme)
				else:
					_grass_mound(img, w, h, rng, glows, theme)
		_glows[key] = glows
	)


static func _frame(img: Image, w: int, h: int, rng: RandomNumberGenerator, top: Color, face: Color) -> int:
	var fy := h - FACADE
	_rect(img, 0, 0, w, fy, top)
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 16, [top.lightened(0.08), top.darkened(0.12)])
	_rect(img, 0, fy - 1, w, 1, top.lightened(0.15))
	_rect(img, 0, fy, w, FACADE, face)
	_rect(img, 0, fy, w, 2, face.darkened(0.45))
	_rect(img, 0, h - 2, w, 2, face.darkened(0.35))
	return fy


## 유리 수조: 위에서 본 둥근 청록 물 + 금속 테, 앞면은 빛나는 유리. broken 이면 금 간 유리와 빈 바닥
static func _glass_tank(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array, theme: String, broken: bool) -> void:
	var g: Color = SPEC[theme][4]
	var fy := _frame(img, w, h, rng, Color("#2a3634"), Color("#1a2422"))
	var cx := w / 2.0
	var cy := fy / 2.0
	_disc(img, cx, cy, minf(w, fy) * 0.45, Color("#5a6a68"))
	_disc(img, cx, cy, minf(w, fy) * 0.36, g.darkened(0.55) if broken else g.darkened(0.15))
	if not broken:
		_disc(img, cx - 2, cy - 2, minf(w, fy) * 0.12, g.lightened(0.5))
	_rect(img, 2, fy + 2, w - 4, FACADE - 4, g.darkened(0.6) if broken else g.darkened(0.25))
	for x in range(3, w - 3, 4):
		_rect(img, x, fy + 3, 1, FACADE - 6, g.lightened(0.3) if not broken else g.darkened(0.2))
	if broken:  # 금 간 유리
		_line(img, Vector2(3, fy + 3), Vector2(w - 4, h - 4), Color("#d8fff4"))
		_line(img, Vector2(w * 0.6, fy + 2), Vector2(w * 0.3, h - 3), Color("#a8e8d8"))
	glows.append([Vector2(cx, cy), g, 0.6 if broken else 1.3])


## 서버 장·실험 장비 벽: 짙은 판 위로 작은 불빛, 앞면은 화면 줄
static func _server_wall(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array, theme: String) -> void:
	var g: Color = SPEC[theme][4]
	var fy := _frame(img, w, h, rng, Color("#1e2a28"), Color("#121a18"))
	for x in range(4, w - 4, 8):
		_rect(img, x, 3, 5, fy - 6, Color("#16201e"))
		for y in range(5, fy - 4, 4):
			_px(img, x + 2, y, g if rng.randf() < 0.6 else Color("#ff5a4a"))
	for x in range(3, w - 6, 10):  # 앞면 화면
		_rect(img, x, fy + 3, 7, FACADE - 6, g.darkened(0.4))
		_rect(img, x + 1, fy + 4, 5, 1, g)
	glows.append([Vector2(w / 2, fy + FACADE / 2), g, 0.9])


## 고철·잔해 더미
static func _scrap_heap(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array, theme: String) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a2c2c"), Color("#1a1c1c"))
	for k in w * fy / 10:
		var x := rng.randi_range(0, w - 4)
		var y := rng.randi_range(0, maxi(1, fy - 3))
		_rect(img, x, y, rng.randi_range(2, 6), rng.randi_range(1, 3), [Color("#4a4e50"), Color("#3a3226"), Color("#5a5e60"), Color("#16181a")][k % 4])
	for k in maxi(1, w / 12):  # 삐죽 나온 철근
		var x := rng.randi_range(2, w - 3)
		_line(img, Vector2(x, fy - 2), Vector2(x + rng.randi_range(-4, 4), 1), Color("#6a6e70"))
	if theme == "kcorp_lab_ruined":
		_px(img, w / 2, fy / 2, SPEC[theme][4])
	glows.append([Vector2(w / 2, fy / 2), SPEC[theme][4], 0.3])


## 파란·노란 화면이 켜진 책상
static func _monitor_desk(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a2c22"), Color("#181a12"))
	for x in range(3, w - 8, 9):
		var c := Color("#5ab0ff") if (x / 9) % 3 != 2 else Color("#e8c84a")
		_rect(img, x, 3, 7, 5, Color("#0a0c0a"))
		_rect(img, x + 1, 4, 5, 3, c)
		_rect(img, x + 2, 9, 3, 2, Color("#3a3c32"))  # 자판
		glows.append([Vector2(x + 3, 5), c, 0.7])
	_speckle(img, Rect2i(0, 12, w, maxi(1, fy - 12)), rng, w, [Color("#e8e4d8"), Color("#3a3c32")])  # 흩어진 서류


## 어두운 쇠기둥 무리
static func _dark_pillar(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#202a2c"), Color("#10181a"))
	for x in range(2, w - 2, 5):
		_rect(img, x, fy + 2, 2, FACADE - 4, Color("#3a4a4e"))
	_rect(img, 0, 0, w, 1, Color("#4a5a5e"))
	glows.append([Vector2(w / 2, fy / 2), Color("#6ae8d8"), 0.3])


## 결투 광장 가운데의 조각 기념물: 둥근 단 위에 알록달록한 유리 조각이 뭉쳐 솟은 형상 (추상화)
static func _monument(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1a2224"), Color("#10181a"))
	var cx := w / 2.0
	var cy := fy / 2.0
	_disc(img, cx, cy, minf(w, fy) * 0.48, Color("#3a4a4e"))
	_disc(img, cx, cy, minf(w, fy) * 0.4, Color("#2a6a66"))
	for k in 18:
		var a := rng.randf() * TAU
		var r := rng.randf() * minf(w, fy) * 0.3
		_disc(img, cx + cos(a) * r, cy + sin(a) * r, rng.randf_range(1.2, 2.6), [Color("#e84a5a"), Color("#f0c83a"), Color("#4ab8f0"), Color("#9a5ae8"), Color("#5ae86a")][k % 5])
	_rect(img, int(cx - w * 0.3), fy + 3, int(w * 0.6), FACADE - 6, Color("#2a6a66"))
	glows.append([Vector2(cx, cy), Color("#6ae8d8"), 1.6])


static func _river_rock(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a302a"), Color("#1a201a"))
	_disc(img, w * 0.4, fy * 0.4, minf(w, fy) * 0.25, Color("#3a423a"))
	_px(img, w / 3, fy / 3, Color("#8a9a8a"))


## 노란 꽃덤불 (짙은 가지 위로 노란 꽃 송이가 빽빽)
static func _flower_bush(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#4a4a14"), Color("#2a2a0c"))
	for k in w * fy / 6:
		_disc(img, rng.randi_range(1, w - 2), rng.randi_range(1, maxi(2, fy - 2)), rng.randf_range(1.0, 2.4), [Color("#ffd02a"), Color("#f0b818"), Color("#ffe870"), Color("#6a6a1a")][k % 4])
	for x in range(1, w - 1, 3):  # 앞면: 늘어진 가지와 꽃
		_rect(img, x, fy + 2, 1, rng.randi_range(3, FACADE - 3), Color("#2a2410"))
		_px(img, x, fy + rng.randi_range(2, FACADE - 4), Color("#ffd02a"))
	glows.append([Vector2(w / 2, fy / 2), Color("#ffe060"), 0.6])


## 허공에 떠 있는 타일 조각 무더기 (아래는 허공 그림자)
static func _floating_tiles(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#7e5a38"), Color("#14183a"))
	for y in range(0, fy, 4):
		for x in range(0, w, 4):
			_rect(img, x, y, 3, 3, Color("#8a6a44") if (x + y) % 8 else Color("#6a4a2e"))
	for k in maxi(2, w / 8):  # 떨어져 나간 칸
		_rect(img, rng.randi_range(0, w - 4), rng.randi_range(0, maxi(1, fy - 4)), 4, 4, Color(0, 0, 0, 0))
	_speckle(img, Rect2i(0, fy + 2, w, FACADE - 2), rng, w / 2, [Color("#ffe0a0"), Color("#2a3070")])
	glows.append([Vector2(w / 2, fy + 4), Color("#ffb040"), 0.6])


static func _dead_tree(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array, theme: String) -> void:
	var fy := _frame(img, w, h, rng, SPEC[theme][2], SPEC[theme][2].darkened(0.3))
	var c := Vector2(w / 2.0, fy / 2.0)
	_disc(img, c.x, c.y, 3.0, Color("#1a1410"))
	for k in 6:  # 위에서 본 앙상한 가지
		var a := TAU * k / 6.0 + rng.randf() * 0.4
		_line(img, c, c + Vector2.from_angle(a) * minf(w, fy) * 0.45, Color("#221a12"))
	_rect(img, int(c.x) - 1, fy + 1, 3, FACADE - 2, Color("#1a1410"))


static func _grass_mound(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array, theme: String) -> void:
	var top: Color = SPEC[theme][1]
	var fy := _frame(img, w, h, rng, top, SPEC[theme][2])
	for k in w * fy / 4:  # 키 큰 마른 풀
		var x := rng.randi_range(0, w - 1)
		var y := rng.randi_range(0, maxi(1, fy - 1))
		_rect(img, x, y, 1, 2, [top.lightened(0.15), top.darkened(0.15), SPEC[theme][3]][k % 3])
	for x in range(0, w, 2):
		_rect(img, x, fy + rng.randi_range(0, 3), 1, FACADE - 2, top.darkened(0.2) if x % 4 else SPEC[theme][3].darkened(0.2))


## 무너진 녹슨 철골: 엇갈린 들보와 리벳, 위에 걸친 점액
static func _girder(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#0e160a"), Color("#0a1006"))
	for k in 2 + w / 24:  # 위에서 본 엇갈린 들보 (굵은 녹슨 강철, 밝은 윗면)
		var a := Vector2(rng.randi_range(0, w - 1), 0)
		var b := Vector2(rng.randi_range(0, w - 1), fy - 1)
		for o in [-2, -1, 0, 1, 2]:
			var col := Color("#1a140c") if absi(o) == 2 else (Color("#6a5632") if o == -1 else Color("#4a3c24"))
			_line(img, a + Vector2(o, 0), b + Vector2(o, 0), col)
		for i in 4:  # 리벳 줄
			var q := a.lerp(b, (i + 0.5) / 4.0)
			_px(img, int(q.x), int(q.y), Color("#9a8a5a"))
	for x in range(0, w, 4):  # 앞면: 세로 버팀대와 엑스자 보강
		_rect(img, x, fy + 2, 1, FACADE - 4, Color("#3a3020"))
	_line(img, Vector2(0, fy + 2), Vector2(w - 1, h - 3), Color("#2a2216"))
	_line(img, Vector2(0, h - 3), Vector2(w - 1, fy + 2), Color("#2a2216"))
	for k in maxi(2, w / 6):  # 걸쳐 늘어진 점액
		var x := rng.randi_range(0, w - 3)
		var y := rng.randi_range(0, maxi(1, fy - 3))
		_rect(img, x, y, rng.randi_range(2, 5), 2, Color("#5aa82a"))
		_px(img, x, y, Color("#b8ff4a"))
		_rect(img, x + 1, fy + 1, 1, rng.randi_range(2, FACADE - 3), Color("#4a8a1e"))
	glows.append([Vector2(w / 2, fy / 2), Color("#8aff3a"), 0.35])


## 점액 더미: 짙은 초록 덩어리들이 겹치고 둘레가 밝은 연두로 빛난다
static func _slime_mound(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1e3a12"), Color("#14280c"))
	for k in maxi(3, w * fy / 40):
		var cx := rng.randf_range(3, w - 3)
		var cy := rng.randf_range(3, maxf(4, fy - 3))
		var r := rng.randf_range(3.0, 6.5)
		_disc(img, cx, cy, r + 1.0, Color("#b8ff4a"))
		_disc(img, cx, cy, r, Color("#2e5a16"))
		_disc(img, cx - r * 0.3, cy - r * 0.3, r * 0.55, Color("#3e7a1e"))
	for x in range(0, w, 3):  # 앞면: 흘러내리는 점액 줄
		var ln := rng.randi_range(3, FACADE - 2)
		_rect(img, x, fy, 2, ln, Color("#3e7a1e"))
		_px(img, x, fy + ln - 1, Color("#b8ff4a"))
	glows.append([Vector2(w / 2, fy / 2), Color("#8aff3a"), 1.1])


## 금빛 가시 덩굴 (바닥에서 솟은 날카로운 금빛 가지들, 끝은 주황으로 달아오름)
static func _gold_thorns(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1e0608"), Color("#140304"))
	var c := Vector2(w / 2.0, fy / 2.0)
	for k in 8:  # 꺾이며 뻗는 굵은 금빛 가지 (어두운 외곽 + 금빛 + 달아오른 끝)
		var a := TAU * k / 8.0 + rng.randf() * 0.4
		var p := c
		var d := Vector2.from_angle(a)
		for seg in 3:
			var q := p + d * rng.randf_range(5.0, 8.0)
			for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, 1)]:
				_line(img, p + o, q + o, Color("#3a2008"))
			_line(img, p, q, Color("#e8b040") if seg == 0 else (Color("#c8902a") if seg == 1 else Color("#ff8a2a")))
			if seg == 1:  # 곁가지 가시
				_line(img, q, q + d.rotated(1.3) * 3.0, Color("#c8902a"))
			p = q
			d = d.rotated(rng.randf_range(-1.0, 1.0))
	_disc(img, c.x, c.y, 3.5, Color("#3a2008"))
	_disc(img, c.x, c.y, 2.2, Color("#e8b040"))
	for x in range(1, w - 1, 3):  # 앞면: 바닥에서 솟은 가시
		_line(img, Vector2(x, h - 2), Vector2(x + rng.randi_range(-2, 2), fy + 1), Color("#c8902a"))
		_px(img, x, h - 2, Color("#5a3a10"))
	glows.append([c, Color("#ffa030"), 0.9])


## 금빛 판자 고리 잔해: 위에서 본 둥근 테두리를 따라 세워진 판자들
static func _plank_arch(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#24080a"), Color("#160406"))
	var c := Vector2(w / 2.0, fy * 0.9)
	var r := minf(w * 0.48, fy * 0.85)
	for k in 22:  # 둥글게 선 판자 (위쪽 반원)
		var a := PI + PI * k / 21.0
		var p := c + Vector2.from_angle(a) * r
		var q := c + Vector2.from_angle(a) * (r - rng.randf_range(4.0, 8.0))
		var col := [Color("#c8902a"), Color("#a8742a"), Color("#6a4218")][k % 3] as Color
		_line(img, p, q, col)
		_line(img, p + Vector2(1, 0), q + Vector2(1, 0), col.darkened(0.3))
	for x in range(0, w, 3):  # 앞면: 세로 판자 벽
		_rect(img, x, fy + rng.randi_range(0, 2), 2, FACADE - 2, Color("#8a5a1e") if x % 2 == 0 else Color("#5a3a14"))
		_px(img, x, fy + 2, Color("#e8b040"))
	glows.append([Vector2(w / 2, fy), Color("#ffa030"), 0.9])


## 붉은 핏물 장막: 판자 벽 사이로 핏물이 폭포처럼 흘러내려 아래 웅덩이로 번진다
static func _blood_curtain(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#3a0a0c"), Color("#5a0e10"))
	for x in range(0, w):  # 위: 넘쳐흐르는 핏물 표면
		var dark := (x * 7 + rng.randi_range(0, 3)) % 5 == 0
		_rect(img, x, 0, 1, fy, Color("#7a1014") if not dark else Color("#4a080a"))
	_rect(img, 0, 0, 3, h, Color("#8a5a1e"))  # 양옆 금빛 판자 기둥
	_rect(img, w - 3, 0, 3, h, Color("#8a5a1e"))
	for x in range(3, w - 3):  # 앞면: 세로로 흘러내리는 핏줄기
		var col := Color("#9a1418") if x % 3 else Color("#c82028")
		_rect(img, x, fy, 1, FACADE, col)
		if rng.randf() < 0.2:
			_px(img, x, fy + rng.randi_range(2, FACADE - 2), Color("#ff5a5a"))
	for x in range(4, w - 4, 5):  # 아래 가시 울타리
		_line(img, Vector2(x, h - 1), Vector2(x + 2, h - 6), Color("#c8902a"))
	glows.append([Vector2(w / 2, fy + FACADE / 2), Color("#ff3a2a"), 1.0])


## 굵은 돌기둥: 위에서 본 둥근 기둥머리 + 앞면 세로 홈, 아래 받침 테, 가장자리에 붉은 빛
static func _stone_column(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1a181a"), Color("#121012"))
	var c := Vector2(w / 2.0, fy / 2.0)
	var r := minf(w, fy) * 0.46
	_disc(img, c.x, c.y, r, Color("#0a090a"))
	_disc(img, c.x, c.y, r - 1.0, Color("#2e2a2c"))
	_disc(img, c.x - 1, c.y - 1, r * 0.6, Color("#3a3638"))
	for x in range(2, w - 2, 3):  # 앞면 세로 홈
		_rect(img, x, fy + 2, 1, FACADE - 5, Color("#0a090a"))
		_rect(img, x + 1, fy + 2, 1, FACADE - 5, Color("#2a2628"))
	_rect(img, 0, h - 4, w, 2, Color("#3a3638"))  # 받침 테
	_rect(img, 0, fy + 2, 1, FACADE - 4, Color("#a01418"))  # 붉은 빛에 물든 가장자리
	_rect(img, w - 1, fy + 2, 1, FACADE - 4, Color("#a01418"))
	if rng.randf() < 0.6:
		_rect(img, rng.randi_range(2, w - 3), fy + 1, 1, rng.randi_range(4, FACADE - 4), Color("#5a0c10"))
	glows.append([Vector2(c.x, h - 6), Color("#ff2028"), 0.35])


## 검은 바위 (물속): 둥글게 닳은 윗면, 위쪽 가장자리에 푸른 빛
static func _sea_rock(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#14222e"), Color("#0a141e"))
	var c := Vector2(w / 2.0, fy / 2.0)
	var r := minf(w, fy) * 0.46
	_disc(img, c.x, c.y, r, Color("#04080c"))
	_disc(img, c.x, c.y, r - 1.0, Color("#1a2a38"))
	_disc(img, c.x - 1, c.y - 1.5, r * 0.6, Color("#24384a"))
	_px(img, int(c.x - r * 0.4), int(c.y - r * 0.5), Color("#6ab8e0"))
	for x in range(1, w - 1, 4):  # 앞면 울퉁불퉁한 결
		_rect(img, x, fy + 1, 2, rng.randi_range(3, FACADE - 3), Color("#122230"))
	_rect(img, 0, fy, w, 1, Color("#3a7aa0"))
	glows.append([Vector2(c.x, 2), Color("#4ac0ff"), 0.3])


## 해초 덤불이 자란 바위: 바위 윗면에서 흔들리듯 굽은 초록 해초 여러 가닥
static func _kelp_rock(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#12202c"), Color("#0a141c"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, maxi(8, w * fy / 10), [Color("#1a2c3a"), Color("#08121a")])
	for k in maxi(3, w / 5):  # 해초 가닥
		var x0 := rng.randf_range(2, w - 2)
		var y0 := rng.randf_range(fy * 0.4, maxf(fy * 0.5, fy - 1))
		var ln := rng.randi_range(6, maxi(7, int(fy * 0.9)))
		var ph := rng.randf() * TAU
		for i in ln:
			var x := int(round(x0 + sin(i * 0.5 + ph) * 1.6))
			var y := int(y0) - i
			if y < 0:
				break
			_px(img, x, y, Color("#2e8a52") if i % 4 else Color("#5ac87a"))
			_px(img, x + 1, y, Color("#1a5a34"))
	for x in range(0, w, 3):  # 앞면: 바위 + 늘어진 해초
		_rect(img, x, fy, 2, rng.randi_range(3, FACADE - 2), Color("#0e1a24"))
		if rng.randf() < 0.4:
			_rect(img, x, fy, 1, rng.randi_range(3, 7), Color("#1e5a3a"))
	_rect(img, 0, fy, w, 1, Color("#2a6a8a"))
	glows.append([Vector2(w / 2, fy / 2), Color("#4ac0ff"), 0.6])


## 부서진 나무 판자 잔해: 엇갈려 쌓인 판자, 부러진 끝, 녹슨 못
static func _wreck_planks(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1a1814"), Color("#100e0c"))
	for k in maxi(3, w / 6):
		var a := Vector2(rng.randf_range(0, w * 0.4), rng.randf_range(2, maxf(3, fy - 2)))
		var b := Vector2(rng.randf_range(w * 0.6, w), rng.randf_range(2, maxf(3, fy - 2)))
		for o in 3:
			_line(img, a + Vector2(0, o), b + Vector2(0, o), Color("#2a2016") if o == 2 else (Color("#5a4630") if o == 0 else Color("#4a3a26")))
		_px(img, int(a.x + (b.x - a.x) * 0.3), int(a.y + (b.y - a.y) * 0.3), Color("#8a5a3a"))  # 녹슨 못
	for x in range(0, w, 4):  # 앞면: 세로 판자
		_rect(img, x, fy, 3, FACADE - 2, Color("#3a2c1e"))
		_rect(img, x, fy, 1, FACADE - 2, Color("#4e3c28"))
		_rect(img, x + 3, fy, 1, FACADE - 2, Color("#141008"))
	_rect(img, 0, fy, w, 1, Color("#2a6a8a"))  # 물빛 테
	glows.append([Vector2(w / 2, 2), Color("#4ac0ff"), 0.35])


## 우산 천 색 (빛바랜 초록, 녹슨 얼룩)
const UMB_COLS := [Color("#3a5a3a"), Color("#4a6a40"), Color("#2e4a30"), Color("#5a6a3a")]


## 위에서 본 펼친 우산 하나: 팔각형 천 + 살대 + 녹슨 얼룩, 가운데 꼭지
static func _umb_top(img: Image, c: Vector2, r: float, col: Color, rng: RandomNumberGenerator) -> void:
	var pts := PackedVector2Array()
	for k in 8:
		pts.append(c + Vector2.from_angle(TAU * k / 8.0 + 0.2) * r)
	for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
		for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
				var sh := col.darkened(0.15) if int(atan2(y - c.y, x - c.x) / (TAU / 8.0) + 8.0) % 2 == 0 else col
				_px(img, x, y, sh)
	for k in 8:
		_line(img, c, pts[k], col.darkened(0.45))
		_line(img, pts[k], pts[(k + 1) % 8], Color("#141814"))
	for k in 2:
		_disc(img, c.x + rng.randf_range(-r * 0.5, r * 0.5), c.y + rng.randf_range(-r * 0.5, r * 0.5), rng.randf_range(0.8, 1.6), Color("#6a4a22"))
	_px(img, int(c.x), int(c.y), Color("#c8c8b0"))


## 찢어진 초록 우산이 산처럼 쌓인 더미: 위는 겹겹이 겹친 우산 천, 앞면 가운데에 검은 굴
static func _umbrella_mound(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1e2a1e"), Color("#162016"))
	for k in maxi(6, w * fy / 28):
		var c := Vector2(rng.randf_range(4, w - 4), rng.randf_range(4, maxf(5, fy - 3)))
		_umb_top(img, c, rng.randf_range(4.0, 7.5), UMB_COLS[rng.randi_range(0, UMB_COLS.size() - 1)], rng)
	for x in range(0, w, 3):  # 앞면: 늘어진 우산 천과 삐죽 나온 살대
		_rect(img, x, fy, 3, rng.randi_range(4, FACADE - 2), UMB_COLS[rng.randi_range(0, UMB_COLS.size() - 1)].darkened(0.25))
		if rng.randf() < 0.4:
			_line(img, Vector2(x, fy + rng.randi_range(2, 6)), Vector2(x + rng.randi_range(-3, 3), fy - 3), Color("#8a8a7a"))
	var cx := w / 2
	var hw := mini(w / 3, 14)
	for y in range(fy + 3, h - 2):  # 검은 굴 (아치)
		var half := int(hw * sqrt(clampf(1.0 - pow((fy + 3 + FACADE * 0.2 - y) / (FACADE * 0.6), 2.0) * 0.3, 0.0, 1.0)))
		_rect(img, cx - half, y, half * 2, 1, Color("#060806"))
	glows.append([Vector2(w / 2, fy / 2), Color("#d0e8b8"), 0.5])


## 접힌 채 비스듬히 서 있는 우산들 (작은 장애물)
static func _closed_umbrellas(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#262b27"), Color("#1a1e1b"))
	for k in maxi(2, w / 7):
		var x0 := rng.randf_range(3, w - 3)
		var col: Color = UMB_COLS[rng.randi_range(0, UMB_COLS.size() - 1)]
		var top := Vector2(x0 + rng.randf_range(-2, 2), 1)
		var bot := Vector2(x0, h - 3)
		for o in [-1, 0, 1]:
			_line(img, top + Vector2(o * 0.5, 0), bot + Vector2(o * 2.0, -FACADE * 0.4), col if o == 0 else col.darkened(0.3))
		_line(img, bot + Vector2(0, -FACADE * 0.4), bot, Color("#1a1a16"))  # 꼭지
		_px(img, int(top.x), 0, Color("#0e100e"))  # 손잡이
	glows.append([Vector2(w / 2, 2), Color("#d0e8b8"), 0.25])


## 잿빛 건물: 위에서 본 지붕(물 고인 자국), 앞면에 창이 줄지어 나고 쇠난간이 가로지른다
static func _rain_building(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#3a423a"), Color("#4a544a"))
	if rng.randf() < 0.6:
		_disc(img, rng.randf_range(4, w - 4), rng.randf_range(3, maxf(4, fy - 3)), rng.randf_range(2.0, 4.0), Color("#24302a"))
	for x in range(3, w - 5, 7):  # 창
		_rect(img, x, fy + 3, 4, FACADE - 9, Color("#141a16"))
		_rect(img, x, fy + 3, 4, 1, Color("#6a7a6a"))
		if rng.randf() < 0.25:
			_rect(img, x + 1, fy + 5, 2, 2, Color("#c8d8a0"))  # 불 켜진 창
	_rect(img, 0, h - 6, w, 1, Color("#2a302a"))  # 난간
	for x in range(0, w, 4):
		_rect(img, x, h - 6, 1, 3, Color("#2a302a"))
	for x in range(1, w - 1, 9):  # 빗물 자국
		_rect(img, x, fy + 1, 1, rng.randi_range(4, FACADE - 3), Color("#3e483e"))
	glows.append([Vector2(w / 2, fy + 6), Color("#d0e8b8"), 0.3])


## 하트 모양 (위 두 원 + 아래로 뾰족한 끝). c = 두 원 사이, s = 원 반지름
static func _heart(img: Image, c: Vector2, s: float, col: Color) -> void:
	_disc(img, c.x - s * 0.55, c.y, s * 0.62, col)
	_disc(img, c.x + s * 0.55, c.y, s * 0.62, col)
	var top := c.y
	var bot := c.y + s * 1.35
	var y := top
	while y <= bot:
		var half := s * 1.12 * (1.0 - (y - top) / (bot - top))
		_rect(img, int(round(c.x - half)), int(round(y)), int(round(half * 2.0)) + 1, 1, col)
		y += 1.0


## 빛나는 하트 잎 하나 (어두운 테두리 + 청록 잎 + 밝은 반사)
static func _heart_leaf(img: Image, c: Vector2, s: float) -> void:
	_heart(img, c + Vector2(0, 0.6), s + 0.8, Color("#041412"))
	_heart(img, c, s, Color("#2ab8a4"))
	_heart(img, c + Vector2(-s * 0.15, -s * 0.1), s * 0.62, Color("#5ae8d0"))
	_px(img, int(c.x - s * 0.6), int(c.y - s * 0.2), Color("#d8fff6"))


## 하트 잎 풀숲: 위에서 본 짙은 풀 위로 줄기 끝마다 빛나는 하트 잎, 앞면은 줄기와 늘어진 잎
static func _heart_bush(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#0e2a26"), Color("#081c1a"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, maxi(8, w * fy / 8), [Color("#143a34"), Color("#06140f")])
	for x in range(1, w - 1, 3):  # 앞면 줄기
		_rect(img, x, fy + rng.randi_range(0, 4), 1, rng.randi_range(5, FACADE - 2), Color("#1e5a4e"))
	for k in maxi(3, w * fy / 70):
		var c := Vector2(rng.randf_range(3, w - 3), rng.randf_range(2, maxf(3, fy - 2)))
		_line(img, c + Vector2(0, 2), c + Vector2(rng.randf_range(-2, 2), 6), Color("#1e5a4e"))
		_heart_leaf(img, c, rng.randf_range(1.8, 3.2))
	for k in maxi(2, w / 8):  # 앞면에 늘어진 잎
		_heart_leaf(img, Vector2(rng.randf_range(3, w - 3), fy + rng.randf_range(2, FACADE - 6)), rng.randf_range(1.6, 2.6))
	glows.append([Vector2(w / 2, fy / 2), Color("#5affe0"), 0.7])


## 나무 기둥 무리: 위는 짙은 우듬지 그늘, 앞면은 굵은 청록 줄기(밝은 결·어두운 틈), 밑동에 하트 잎
static func _forest_trunks(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#0a1e1b"), Color("#04100e"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, maxi(10, w * fy / 6), [Color("#12302b"), Color("#040e0c"), Color("#1a4038")])
	for k in maxi(4, w * fy / 30):  # 위에서 본 우듬지: 겹친 잎 덩어리 + 빛 받은 가장자리
		var lc := Vector2(rng.randf_range(2, w - 2), rng.randf_range(2, maxf(3, fy - 2)))
		var lr := rng.randf_range(3.0, 6.0)
		_disc(img, lc.x, lc.y, lr, Color("#0e2824"))
		_disc(img, lc.x - lr * 0.25, lc.y - lr * 0.25, lr * 0.6, Color("#163a34"))
		_px(img, int(lc.x - lr * 0.5), int(lc.y - lr * 0.5), Color("#3a8a7a"))
	var x := rng.randi_range(0, 3)
	while x < w - 3:
		var tw := rng.randi_range(5, 9)
		var cx := x + tw / 2.0
		if rng.randf() < 0.5:  # 우듬지 사이로 드러난 줄기 윗부분 (드문드문)
			_disc(img, cx, rng.randf_range(fy * 0.3, fy * 0.8), tw * 0.45, Color("#163e38"))
		_rect(img, x, fy, tw, FACADE - 1, Color("#1a4a42"))
		_rect(img, x, fy, 1, FACADE - 1, Color("#4aa08e"))  # 빛 받은 결
		_rect(img, x + tw - 1, fy, 1, FACADE - 1, Color("#0a2420"))
		for k in 3:
			_rect(img, x + rng.randi_range(1, tw - 2), fy + rng.randi_range(1, 6), 1, rng.randi_range(4, FACADE - 6), Color("#2e7266") if k % 2 else Color("#123a34"))
		x += tw + rng.randi_range(1, 4)
	for k in maxi(2, w / 9):
		_heart_leaf(img, Vector2(rng.randf_range(3, w - 3), h - rng.randf_range(4, 7)), rng.randf_range(1.6, 2.4))
	glows.append([Vector2(w / 2, h - 5), Color("#5affe0"), 0.45])


## 칸 하나를 물감으로 가득 채운다 (가장자리 없이 이어지도록 잔 얼룩·밝은 방울만)
static func _paint_fill(img: Image, ox: int, rng: RandomNumberGenerator, c: Color) -> void:
	_rect(img, ox, 0, T, T, c)
	_speckle(img, Rect2i(ox, 0, T, T), rng, 14, [c.lightened(0.12), c.darkened(0.15)])
	for k in 2:
		_px(img, ox + rng.randi_range(1, 14), rng.randi_range(1, 14), c.lightened(0.4))


## 물감 색 (참고 그림의 노랑·초록·빨강·파랑·보라·주황)
const PAINTS := [Color("#f0d020"), Color("#3ae05a"), Color("#e83040"), Color("#3a7aff"), Color("#a05aff"), Color("#ff8a2a")]


## 노란 로봇 팔: 위에서 본 회색 받침 원판 위로 꺾인 노란 팔 두 마디, 끝에 붉은 집게. 앞면은 리벳 박힌 받침대
static func _robot_arm(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a2c34"), Color("#1e2026"))
	var base := Vector2(w * 0.32, fy * 0.6)
	_disc(img, base.x, base.y, minf(w, fy) * 0.3, Color("#0e0e12"))
	_disc(img, base.x, base.y, minf(w, fy) * 0.3 - 1.0, Color("#4a4c56"))
	_disc(img, base.x, base.y, minf(w, fy) * 0.16, Color("#c82a34"))  # 붉은 회전축
	var el := base + Vector2(w * 0.26, -fy * 0.38)
	var hand := el + Vector2(w * 0.2, fy * 0.32)
	for seg: Array in [[base, el, 3.4], [el, hand, 2.6]]:
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var r: float = seg[2]
		var n := int(a.distance_to(b))
		for i in n + 1:
			var q := a.lerp(b, float(i) / maxf(1, n))
			_disc(img, q.x, q.y + 1, r + 0.8, Color("#3a2a08"))
		for i in n + 1:
			var q := a.lerp(b, float(i) / maxf(1, n))
			_disc(img, q.x, q.y, r, Color("#e8b020"))
			_px(img, int(q.x), int(q.y - r + 1), Color("#fff0a0"))
	_disc(img, el.x, el.y, 3.0, Color("#3a3c44"))
	_disc(img, el.x, el.y, 1.4, Color("#c82a34"))
	for k in 2:  # 붉은 집게
		var cd := Vector2(1, 0).rotated(-0.6 + k * 1.2)
		_line(img, hand, hand + cd * 5.0, Color("#c82a34"))
		_line(img, hand + Vector2(0, 1), hand + cd * 5.0 + Vector2(0, 1), Color("#6a1018"))
	for x in range(2, w - 2, 5):  # 앞면: 받침대 리벳
		_px(img, x, fy + 4, Color("#8a8c96"))
		_px(img, x, h - 5, Color("#8a8c96"))
	_rect(img, 0, fy + 2, w, 1, Color("#e8b020"))  # 노란 경고 띠
	glows.append([hand, Color("#ff4a4a"), 0.35])


## 붉은 컨베이어 기계: 리벳 박힌 붉은 틀 위로 벨트가 지나고, 한쪽에 화면이 켜진 제어판
static func _conveyor_machine(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#8a1620"), Color("#5a0e16"))
	_rect(img, 1, 2, w - 2, maxi(3, fy - 4), Color("#1e1e24"))  # 벨트
	for x in range(1, w - 1, 4):
		_rect(img, x, 2, 1, maxi(3, fy - 4), Color("#2c2c34"))
	_rect(img, 0, 0, w, 2, Color("#c82a34"))
	_rect(img, 0, fy - 2, w, 2, Color("#c82a34"))
	for x in range(2, w - 1, 6):
		_px(img, x, 0, Color("#f0c8c8"))
		_px(img, x, fy - 2, Color("#f0c8c8"))
	if rng.randf() < 0.8:  # 벨트 위의 상자
		var bx := rng.randi_range(3, maxi(4, w - 10))
		_rect(img, bx, 3, 6, maxi(2, fy - 7), Color("#6a5a3a"))
		_rect(img, bx, 3, 6, 1, Color("#8a7a52"))
	# 앞면: 제어판 화면과 붉은 화살표 표시등
	var px := w - 14 if w > 20 else 2
	_rect(img, px, fy + 3, 11, FACADE - 7, Color("#0e1014"))
	_rect(img, px + 1, fy + 4, 9, FACADE - 9, Color("#2a6a7a"))
	_rect(img, px + 2, fy + 5, 5, 1, Color("#8ae8f0"))
	for k in 3:
		var ax := 3 + k * 5
		if ax + 3 < px:
			_line(img, Vector2(ax, fy + 5), Vector2(ax + 2, fy + 7), Color("#ff3a4a"))
			_line(img, Vector2(ax + 2, fy + 7), Vector2(ax, fy + 9), Color("#ff3a4a"))
	glows.append([Vector2(px + 5, fy + 6), Color("#5ae0ff"), 0.45])
	glows.append([Vector2(8, fy + 7), Color("#ff3a4a"), 0.35])


## 물감 통 무더기: 위에서 본 둥근 뚜껑, 넘쳐 흘러내린 물감
static func _paint_drums(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a2c34"), Color("#1e2026"))
	var pc: Color = PAINTS[rng.randi_range(0, PAINTS.size() - 1)]
	var c := Vector2(w / 2.0, fy / 2.0)
	var r := minf(w, fy) * 0.44
	_disc(img, c.x, c.y, r, Color("#0e0e12"))
	_disc(img, c.x, c.y, r - 1.0, Color("#5a5e6a"))
	_disc(img, c.x, c.y, r - 2.5, pc.darkened(0.25))
	_disc(img, c.x - 1, c.y - 1, r * 0.35, pc)
	for x in range(1, w - 1, 3):  # 앞면: 통 몸통 + 흘러내린 물감
		_rect(img, x, fy + 1, 2, FACADE - 3, Color("#3a3e48"))
		if rng.randf() < 0.5:
			_rect(img, x, fy, 1, rng.randi_range(2, FACADE - 3), pc.darkened(0.15))
	glows.append([c, pc, 0.4])


## 붉은 빛이 새어 나오는 둥근 돌문: 위에서 본 두꺼운 돌 고리, 앞면 가운데 붉게 빛나는 원과 문짝
static func _red_gate(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1c1a1c"), Color("#141214"))
	var c := Vector2(w / 2.0, h - FACADE * 0.55)
	var r := minf(w * 0.46, FACADE * 0.9 + fy * 0.4)
	for y in range(0, h):
		for x in range(0, w):
			var d := Vector2(x, y).distance_to(c)
			if d <= r and d >= r - 3.0:  # 바깥 돌 고리
				_px(img, x, y, Color("#3a3436") if d > r - 1.0 else Color("#241f20"))
			elif d < r * 0.66 and y >= fy:  # 가운데 붉게 빛나는 문
				var k := 1.0 - d / (r * 0.66)
				_px(img, x, y, Color("#5a0a10").lerp(Color("#ff3a3a"), k * k))
	for k in 64:  # 안쪽 붉은 원 테두리
		var a := TAU * k / 64.0
		var p := c + Vector2.from_angle(a) * r * 0.42
		if p.y >= fy:
			_px(img, int(p.x), int(p.y), Color("#2a0408"))
	_line(img, Vector2(c.x, c.y - r * 0.6), Vector2(c.x, h - 2), Color("#8a1a1a"))  # 문짝 이음매
	for k in 4:  # 고리의 금 간 자리와 핏자국
		var a := rng.randf_range(PI, TAU)
		var p := c + Vector2.from_angle(a) * (r - 1.5)
		_disc(img, p.x, p.y, 1.6, Color("#5a0c10"))
	glows.append([c, Color("#ff2028"), 1.6])


## 피가 흘러내린 돌벽: 판 무늬가 새겨진 검은 벽, 위에서 아래로 가는 핏줄기 여러 줄
static func _blood_wall(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#181618"), Color("#121012"))
	for x in range(3, w - 6, 12):  # 앞면 판 무늬
		_rect(img, x, fy + 4, 9, FACADE - 9, Color("#1c1a1c"))
		_rect(img, x, fy + 4, 9, 1, Color("#2a2628"))
		_rect(img, x + 1, fy + 5, 7, FACADE - 11, Color("#0e0c0e"))
	for k in maxi(3, w / 6):  # 흘러내린 피
		var x := rng.randi_range(1, w - 2)
		var ln := rng.randi_range(4, FACADE - 2)
		_rect(img, x, fy + 1, 1, ln, Color("#7a1016"))
		_px(img, x, fy + ln, Color("#c02028"))
	glows.append([Vector2(w / 2, fy + FACADE / 2), Color("#c01018"), 0.4])


# ───────────────────────── 소품 ─────────────────────────

static func prop(theme: String, kind: String, variant: int = 0) -> ImageTexture:
	var key := "st4_%s_%s_%d" % [theme, kind, variant]
	var g: Color = SPEC[theme][4]
	match kind:
		"lab_cart":  # 바퀴 달린 실험 카트
			return PlaceholderArt._make(key, 16, 12, func(img: Image) -> void:
				_rect(img, 1, 2, 14, 7, Color("#c8d8d4"))
				_rect(img, 1, 2, 14, 1, Color("#e8f4f0"))
				_rect(img, 3, 4, 4, 3, g)
				_px(img, 3, 10, Color("#1a1a1a"))
				_px(img, 12, 10, Color("#1a1a1a"))
			)
		"lab_case":  # 흰 시료 상자
			return PlaceholderArt._make(key, 12, 10, func(img: Image) -> void:
				_rect(img, 1, 2, 10, 8, Color("#e0eae8"))
				_rect(img, 1, 2, 10, 1, Color("#ffffff"))
				_rect(img, 4, 5, 4, 2, g.darkened(0.2))
			)
		"floor_light":  # 바닥에 박힌 조명
			return PlaceholderArt._make(key, 10, 6, func(img: Image) -> void:
				_rect(img, 1, 1, 8, 4, Color("#1a2422"))
				_rect(img, 2, 2, 6, 2, g)
			)
		"neon_post":  # 초록 네온 기둥
			return PlaceholderArt._make(key, 6, 22, func(img: Image) -> void:
				_rect(img, 1, 0, 4, 22, Color("#141a18"))
				_rect(img, 2, 2, 2, 18, g)
			)
		"glass_shards":
			return PlaceholderArt._make(key, 14, 8, func(img: Image) -> void:
				for k in 5:
					var x := 1 + k * 3 - (variant % 2)
					_line(img, Vector2(x, 6), Vector2(x + 2, 2 + k % 3), Color("#a8f0e0"))
			)
		"cable_coil":
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				for k in 3:
					for i in 20:
						var a := TAU * i / 20.0
						_px(img, int(8 + cos(a) * (6 - k)), int(5 + sin(a) * (3.5 - k * 0.8)), Color("#0c0e10") if k % 2 == 0 else Color("#2a3034"))
			)
		"scrap":
			return PlaceholderArt._make(key, 14, 8, func(img: Image) -> void:
				_rect(img, 1, 4, 8, 3, Color("#4a4e50"))
				_rect(img, 6, 2, 6, 2, Color("#3a3226"))
				_line(img, Vector2(2, 7), Vector2(12, 1), Color("#6a6e70"))
			)
		"paper_pile":
			return PlaceholderArt._make(key, 14, 8, func(img: Image) -> void:
				_rect(img, 2, 3, 6, 4, Color("#d8d4c8"))
				_rect(img, 6, 2, 6, 4, Color("#c8c4b8"))
				_rect(img, 7, 3, 4, 1, Color("#6a6a60"))
			)
		"broken_light":  # 꺼져 가는 바닥 조명
			return PlaceholderArt._make(key, 10, 8, func(img: Image) -> void:
				_rect(img, 1, 2, 8, 5, Color("#1a1c14"))
				_rect(img, 2, 3, 3, 2, Color("#e8c84a"))
			)
		"iron_pole":  # 가는 쇠기둥
			return PlaceholderArt._make(key, 6, 28, func(img: Image) -> void:
				_rect(img, 2, 0, 2, 28, Color("#2a3438"))
				_rect(img, 2, 0, 1, 28, Color("#4a5a5e"))
				_rect(img, 0, 26, 6, 2, Color("#1a2224"))
			)
		"splash_stone":
			return PlaceholderArt._make(key, 14, 8, func(img: Image) -> void:
				_disc(img, 7, 4, 3.0, Color("#2a3a3c"))
				_px(img, 3, 6, Color("#9ad8d0"))
				_px(img, 11, 2, Color("#9ad8d0"))
			)
		"flower_tuft":  # 노란 꽃 한 무더기
			return PlaceholderArt._make(key, 14, 12, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 71 + variant
				for k in 7:
					var x := rng.randi_range(2, 11)
					var y := rng.randi_range(2, 9)
					_line(img, Vector2(x, y), Vector2(x, 11), Color("#3a3a14"))
					_disc(img, x, y, 1.6, Color("#ffd02a") if k % 2 else Color("#f0b818"))
			)
		"river_rock":
			return PlaceholderArt._make(key, 12, 8, func(img: Image) -> void:
				_disc(img, 6, 4, 3.5, Color("#2a302a"))
				_disc(img, 5, 3, 2.0, Color("#3a423a"))
			)
		"dead_branch":
			return PlaceholderArt._make(key, 16, 8, func(img: Image) -> void:
				_line(img, Vector2(1, 6), Vector2(14, 3), Color("#2a2016"))
				_line(img, Vector2(8, 5), Vector2(11, 1), Color("#2a2016"))
			)
		"float_tile":  # 떠 있는 작은 타일 조각 + 그림자
			return PlaceholderArt._make(key, 12, 14, func(img: Image) -> void:
				_rect(img, 3, 11, 6, 2, Color(0.05, 0.05, 0.15, 0.6))
				_rect(img, 2, 2, 8, 5, Color("#8a6a44"))
				_rect(img, 2, 2, 8, 1, Color("#a8845a"))
				_rect(img, 2, 7, 8, 1, Color("#4e3622"))
			)
		"gold_mote":
			return PlaceholderArt._make(key, 6, 6, func(img: Image) -> void:
				_px(img, 3, 3, Color("#ffe0a0"))
				_px(img, 2, 3, Color("#ffb040"))
				_px(img, 3, 2, Color("#ffb040"))
			)
		"dry_grass":
			return PlaceholderArt._make(key, 12, 12, func(img: Image) -> void:
				var c: Color = SPEC[theme][3]
				for k in 6:
					var x := 1 + k * 2
					_line(img, Vector2(x, 11), Vector2(x + (k % 3) - 1, 2 + k % 4), c if k % 2 else c.darkened(0.25))
			)
		"fence_post":
			return PlaceholderArt._make(key, 6, 14, func(img: Image) -> void:
				_rect(img, 2, 1, 2, 13, Color("#3a2a1c"))
				_px(img, 2, 1, Color("#5a4632"))
			)
		"slime_blob":  # 바닥에 고인 점액 덩어리 (밝은 테두리)
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				_disc(img, 8, 5, 4.6, Color("#b8ff4a"))
				_disc(img, 8, 5, 3.8, Color("#2e5a16"))
				_disc(img, 4 + variant % 2, 6, 2.6, Color("#b8ff4a"))
				_disc(img, 4 + variant % 2, 6, 1.9, Color("#3e7a1e"))
				_px(img, 7, 3, Color("#e8ffb0"))
			)
		"slime_bubble":
			return PlaceholderArt._make(key, 8, 8, func(img: Image) -> void:
				_disc(img, 4, 4, 2.8, Color("#8aff3a"))
				_disc(img, 4, 4, 2.0, Color("#2a5212"))
				_px(img, 3, 3, Color("#e8ffb0"))
			)
		"girder_scrap":  # 부러진 녹슨 쇠막대
			return PlaceholderArt._make(key, 18, 8, func(img: Image) -> void:
				_line(img, Vector2(1, 6), Vector2(16, 2), Color("#2e2618"))
				_line(img, Vector2(1, 5), Vector2(16, 1), Color("#5a4a2a"))
				_px(img, 8, 4, Color("#8aff3a"))
			)
		"blood_pool":  # 고인 작은 핏물
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				_disc(img, 8, 5, 4.5 + variant % 2, Color("#3a080c"))
				_disc(img, 7, 4, 2.5, Color("#6a1016"))
				_px(img, 6, 3, Color("#c83a3a"))
			)
		"stone_shard":  # 깨진 돌 조각
			return PlaceholderArt._make(key, 12, 8, func(img: Image) -> void:
				_rect(img, 2, 3, 6, 4, Color("#2a2628"))
				_rect(img, 2, 3, 6, 1, Color("#4a4446"))
				_rect(img, 8, 5, 3, 2, Color("#1e1a1c"))
				_px(img, 4, 5, Color("#5a0c10"))
			)
		"red_candle":  # 녹아내린 붉은 초
			return PlaceholderArt._make(key, 6, 12, func(img: Image) -> void:
				_rect(img, 1, 4, 4, 7, Color("#6a1014"))
				_rect(img, 1, 10, 4, 1, Color("#3a080a"))
				_px(img, 2, 2, Color("#ffb040"))
				_px(img, 2, 3, Color("#ff3a2a"))
			)
		"kelp_strand":  # 바닥에서 자란 해초 한 포기
			return PlaceholderArt._make(key, 10, 18, func(img: Image) -> void:
				for gi in 2:
					var x0 := 3 + gi * 3 + variant % 2
					for y in range(17, 2 + gi * 3, -1):
						var x := x0 + int(round(sin(y * 0.55 + gi) * 1.2))
						_px(img, x, y, Color("#2e8a52") if y % 4 else Color("#5ac87a"))
						_px(img, x + 1, y, Color("#1a5a34"))
			)
		"drift_plank":  # 가라앉은 부러진 판자
			return PlaceholderArt._make(key, 20, 8, func(img: Image) -> void:
				_line(img, Vector2(1, 5), Vector2(17, 2), Color("#4a3a26"))
				_line(img, Vector2(1, 6), Vector2(17, 3), Color("#3a2c1e"))
				_line(img, Vector2(1, 7), Vector2(17, 4), Color("#1a140c"))
				_px(img, 18, 2, Color("#4a3a26"))
				_px(img, 6, 5, Color("#8a5a3a"))
			)
		"sea_bubble":  # 떠오르는 물방울
			return PlaceholderArt._make(key, 8, 10, func(img: Image) -> void:
				_disc(img, 4, 6, 2.6, Color("#7ae0ff"))
				_disc(img, 4, 6, 1.8, Color("#1a4262"))
				_px(img, 3, 5, Color("#e8faff"))
				_px(img, 6, 2, Color("#7ae0ff"))
			)
		"blue_pebble":  # 검은 조약돌
			return PlaceholderArt._make(key, 10, 7, func(img: Image) -> void:
				_disc(img, 5, 4, 3.0, Color("#0a141c"))
				_disc(img, 5, 3.5, 2.0, Color("#1e3242"))
				_px(img, 4, 2, Color("#5aa8d0"))
			)
		"paint_splat":  # 바닥에 튄 물감 얼룩 (색은 무늬마다)
			return PlaceholderArt._make(key, 18, 12, func(img: Image) -> void:
				var pc: Color = PAINTS[variant % PAINTS.size()]
				_disc(img, 9, 6, 4.5, pc.darkened(0.3))
				_disc(img, 8, 5, 2.8, pc.darkened(0.1))
				_disc(img, 3, 9, 1.6, pc.darkened(0.3))
				_disc(img, 15, 3, 1.3, pc.darkened(0.3))
				_px(img, 7, 4, pc.lightened(0.35))
			)
		"paint_can":  # 엎어진 물감 통
			return PlaceholderArt._make(key, 14, 10, func(img: Image) -> void:
				var pc: Color = PAINTS[(variant + 2) % PAINTS.size()]
				_disc(img, 9, 6, 3.6, pc.darkened(0.25))
				_rect(img, 2, 3, 5, 5, Color("#5a5e6a"))
				_rect(img, 2, 3, 5, 1, Color("#8a8e98"))
				_rect(img, 6, 4, 1, 3, pc)
			)
		"bolt_scrap":  # 흩어진 볼트
			return PlaceholderArt._make(key, 10, 6, func(img: Image) -> void:
				_rect(img, 1, 2, 4, 1, Color("#8a8e98"))
				_px(img, 0, 2, Color("#5a5e6a"))
				_disc(img, 7, 3, 1.4, Color("#6a6e78"))
			)
		"claw_part":  # 떨어진 붉은 집게 부품
			return PlaceholderArt._make(key, 12, 10, func(img: Image) -> void:
				_line(img, Vector2(2, 8), Vector2(6, 4), Color("#c82a34"))
				_line(img, Vector2(6, 4), Vector2(10, 2), Color("#c82a34"))
				_line(img, Vector2(6, 4), Vector2(9, 7), Color("#c82a34"))
				_px(img, 6, 4, Color("#3a3c44"))
			)
		"open_umbrella":  # 바닥에 떨어진 펼친 우산 (위에서 본 모습)
			return PlaceholderArt._make(key, 16, 16, func(img: Image) -> void:
				var r2 := RandomNumberGenerator.new()
				r2.seed = 77 + variant
				_umb_top(img, Vector2(8, 8), 6.5, UMB_COLS[variant % UMB_COLS.size()], r2)
				_line(img, Vector2(8, 8), Vector2(14, 14), Color("#1a1a16"))
			)
		"closed_umbrella":  # 바닥에 누운 접힌 우산
			return PlaceholderArt._make(key, 18, 8, func(img: Image) -> void:
				var col: Color = UMB_COLS[(variant + 1) % UMB_COLS.size()]
				_line(img, Vector2(2, 5), Vector2(13, 3), col)
				_line(img, Vector2(2, 6), Vector2(13, 4), col.darkened(0.3))
				_line(img, Vector2(13, 3), Vector2(16, 3), Color("#1a1a16"))
				_px(img, 1, 6, Color("#3a2a1a"))
				_px(img, 1, 5, Color("#3a2a1a"))
			)
		"wet_rubble":  # 젖은 잔해 돌
			return PlaceholderArt._make(key, 12, 8, func(img: Image) -> void:
				_disc(img, 5, 4, 3.0, Color("#1a1e1a"))
				_disc(img, 5, 3.5, 2.0, Color("#3a423a"))
				_px(img, 4, 2, Color("#8a9a88"))
				_disc(img, 9, 5, 1.5, Color("#2a302a"))
			)
		"rain_ring":  # 빗방울이 떨어진 웅덩이 물결
			return PlaceholderArt._make(key, 14, 8, func(img: Image) -> void:
				for k in 12:
					var a := TAU * k / 12.0
					_px(img, 7 + int(round(cos(a) * 5.0)), 4 + int(round(sin(a) * 2.6)), Color(0.7, 0.85, 0.75, 0.6))
				_px(img, 7, 4, Color(0.8, 0.9, 0.85, 0.7))
			)
		"heart_leaf":  # 바닥에 핀 빛나는 하트 잎 한 무더기
			return PlaceholderArt._make(key, 16, 14, func(img: Image) -> void:
				_line(img, Vector2(8, 13), Vector2(5, 7), Color("#1e5a4e"))
				_line(img, Vector2(8, 13), Vector2(11, 8), Color("#1e5a4e"))
				_heart_leaf(img, Vector2(5, 5), 2.6 + (variant % 2) * 0.4)
				_heart_leaf(img, Vector2(11, 6), 2.2)
			)
		"heart_sprout":  # 막 돋은 작은 하트 잎
			return PlaceholderArt._make(key, 10, 10, func(img: Image) -> void:
				_line(img, Vector2(5, 9), Vector2(5, 5), Color("#1e5a4e"))
				_heart_leaf(img, Vector2(5, 3), 1.8)
			)
		"teal_pebble":  # 이끼 낀 청록 돌
			return PlaceholderArt._make(key, 12, 8, func(img: Image) -> void:
				_disc(img, 5, 4, 3.0, Color("#06140f"))
				_disc(img, 5, 3.5, 2.0, Color("#1e4a42"))
				_px(img, 4, 2, Color("#6ad8c0"))
				_disc(img, 9, 5, 1.5, Color("#123430"))
			)
		"fern":  # 낮은 고사리
			return PlaceholderArt._make(key, 14, 10, func(img: Image) -> void:
				for k in 5:
					var a := -PI * 0.9 + k * PI * 0.2
					_line(img, Vector2(7, 9), Vector2(7, 9) + Vector2(cos(a), sin(a)) * 6.0, Color("#1a5a4a") if k % 2 else Color("#2a7a66"))
			)
		"gold_thorn":  # 솟아난 금빛 가시 한 줄기
			return PlaceholderArt._make(key, 12, 16, func(img: Image) -> void:
				var x0 := 5 + variant % 2
				_line(img, Vector2(x0, 15), Vector2(x0 - 2, 9), Color("#a8742a"))
				_line(img, Vector2(x0 - 2, 9), Vector2(x0 + 2, 4), Color("#c8902a"))
				_line(img, Vector2(x0 + 2, 4), Vector2(x0 + 1, 0), Color("#ff8a2a"))
				_line(img, Vector2(x0 - 1, 11), Vector2(x0 + 3, 10), Color("#c8902a"))
			)
		"blood_spear":  # 핏물에 꽂힌 가는 창대
			return PlaceholderArt._make(key, 6, 22, func(img: Image) -> void:
				_rect(img, 2, 2, 1, 18, Color("#2a1a10"))
				_px(img, 2, 1, Color("#c8902a"))
				_rect(img, 0, 20, 6, 2, Color("#6a1014"))
			)
		"gold_plank":  # 쓰러진 금빛 판자 조각
			return PlaceholderArt._make(key, 16, 8, func(img: Image) -> void:
				_rect(img, 1, 3, 13, 3, Color("#8a5a1e"))
				_rect(img, 1, 3, 13, 1, Color("#e8b040"))
				_rect(img, 4, 1, 3, 6, Color("#6a4218"))
			)
	return PlaceholderArt._make("st4_none", 1, 1, func(_img: Image) -> void: pass)
