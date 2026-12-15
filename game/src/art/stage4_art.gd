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

const T := 16
const RISE := StageArt.RISE
const FACADE := StageArt.FACADE
const TILE := BackstreetArt.Tile

const THEMES := ["kcorp_lab", "kcorp_lab_dark", "kcorp_lab_ruined", "lobotomy_branch", "duel_plaza", "spicy_flowers", "the_past", "ego_depth_dusk", "ego_depth_sunset"]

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
			_:
				_disc(img, ox + 8, 9, 2.0, base.darkened(0.3))
		ox = TILE.MANHOLE * T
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
	return PlaceholderArt._make("st4_none", 1, 1, func(_img: Image) -> void: pass)
