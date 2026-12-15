class_name Stage2Art
extends RefCounted
## 스테이지 2 배경 테마 임시 픽셀 아트 (코드로 그림, 원작 이미지 추출 아님). 6단계에서 교체.
## 사용자 제공 배경 그림 9장을 분위기 참고로 삼았다.
##  alley10:    10구 뒷골목 — 쌓인 폐차 더미, 붉은·보랏빛 하늘, 네온 간판, 갈라진 진흙 바닥
##  casino:     카지노 내부 — 붉은 중국풍 홀, 분홍 네온 슬롯머신, 붉은·보라 무늬 카펫
##  casino2:    카지노 2층 — 어두운 붉은 카펫, 탁자, 부서진 가구, 청록 조명 바 카운터
##  casino3:    카지노 3층 — 붉은 등롱, 기둥, 둥근 초록 탁자, 금 테두리 현판, 붉은 카펫 길
##  casino_top: 꼭대기층 — 나무 판자 바닥, 금빛이 비치는 창살 종이창, 항아리
##  tunnel:     지하 땅굴 — 어두운 동굴, 나무 갱목, 상자, 희미한 등
##  tunnel_lab: 지하 땅굴?! — 컨베이어 벨트, 주황 로봇 팔, 붉은 경고등, 매달린 집게
##  toyroom:    카지노 내부!!!!! — 어두운 동굴, 장난감·고철 더미, 분쇄기, 큰 압착기, 붉은 빛
##  frozen:     얼어붙은 곳 — 얼음 들판, 눈보라, 얼음 가시, 얼어붙은 가로등

const T := 16
const RISE := StageArt.RISE
const FACADE := StageArt.FACADE
const TILE := BackstreetArt.Tile

const THEMES := ["alley10", "casino", "casino2", "casino3", "casino_top", "tunnel", "tunnel_lab", "toyroom", "frozen"]

const PROP_KINDS := {
	"alley10": ["tires", "scrap", "scrap", "car_door", "neon_sign"],
	"casino": ["slot", "slot", "stool", "chips"],
	"casino2": ["table", "chair_broken", "chair_broken", "bottles"],
	"casino3": ["round_table", "round_table", "lantern_stand", "vase"],
	"casino_top": ["vase", "vase", "low_table"],
	"tunnel": ["crate", "crate", "lamp", "minecart"],
	"tunnel_lab": ["claw", "crate", "warning", "warning"],
	"toyroom": ["toys", "toys", "teddy", "gears"],
	"frozen": ["ice_spike", "ice_spike", "frozen_lamp", "snow_pile"],
}

static var _glows: Dictionary = {}


static func prop_kinds(theme: String) -> Array:
	if Stage4Art.has(theme):
		return Stage4Art.PROP_KINDS[theme]
	return Stage3Art.PROP_KINDS[theme] if Stage3Art.has(theme) else PROP_KINDS[theme]


static func has(theme: String) -> bool:
	return theme in THEMES or Stage3Art.has(theme)  # 스테이지 3 테마는 Stage3Art 가 그린다


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	PlaceholderArt._px(img, x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w > 0 and h > 0:
		img.fill_rect(Rect2i(x, y, w, h), c)


static func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	PlaceholderArt._disc(img, cx, cy, r, c)


static func _speckle(img: Image, r: Rect2i, rng: RandomNumberGenerator, n: int, colors: Array) -> void:
	BackstreetArt._speckle(img, r, rng, n, colors)


static func _line(img: Image, a: Vector2, b: Vector2, c: Color) -> void:
	SinnerArt._line(img, a, b, c)


static func glow_color(theme: String) -> Color:
	if Stage3Art.has(theme):
		return Stage3Art.glow_color(theme)
	match theme:
		"alley10": return Color("#e050c0")
		"casino": return Color("#ff70c0")
		"casino2": return Color("#40d8c8")
		"casino3": return Color("#ff5a3a")
		"casino_top": return Color("#ffc860")
		"tunnel": return Color("#e8b060")
		"tunnel_lab": return Color("#ff3a2a")
		"toyroom": return Color("#ff3a3a")
		"frozen": return Color("#c0e8ff")
	return BackstreetArt.GLOW_TEAL


static func tint(theme: String) -> Color:
	if Stage3Art.has(theme):
		return Stage3Art.tint(theme)
	match theme:
		"alley10": return Color(0.92, 0.74, 0.86)
		"casino": return Color(1.0, 0.82, 0.86)
		"casino2": return Color(0.84, 0.80, 0.86)
		"casino3": return Color(1.0, 0.84, 0.80)
		"casino_top": return Color(1.0, 0.94, 0.82)
		"tunnel": return Color(0.78, 0.72, 0.66)
		"tunnel_lab": return Color(0.90, 0.72, 0.70)
		"toyroom": return Color(0.86, 0.62, 0.62)
		"frozen": return Color(0.86, 0.94, 1.04)
	return Color(0.8, 0.8, 0.8)


## 안개·떠다니는 입자 색
static func fog_color(theme: String) -> Color:
	if Stage3Art.has(theme):
		return Stage3Art.fog_color(theme)
	match theme:
		"alley10": return Color(0.8, 0.4, 0.7, 0.07)
		"casino", "casino2", "casino3": return Color(1.0, 0.5, 0.6, 0.05)
		"casino_top": return Color(1.0, 0.85, 0.5, 0.06)
		"tunnel", "toyroom", "tunnel_lab": return Color(0.5, 0.42, 0.36, 0.08)
		"frozen": return Color(0.9, 0.95, 1.0, 0.16)
	return Color(0.75, 0.82, 0.86, 0.10)


static func mote_color(theme: String, i: int) -> Color:
	if Stage3Art.has(theme):
		return Stage3Art.mote_color(theme, i)
	match theme:
		"alley10": return Color(1.0, 0.45, 0.8, 0.45) if i % 2 == 0 else Color(0.7, 0.5, 1.0, 0.4)
		"casino", "casino3": return Color(1.0, 0.8, 0.4, 0.45)
		"casino2": return Color(0.4, 0.95, 0.85, 0.4)
		"casino_top": return Color(1.0, 0.9, 0.6, 0.4)
		"tunnel", "toyroom": return Color(0.8, 0.7, 0.55, 0.3)
		"tunnel_lab": return Color(1.0, 0.4, 0.3, 0.45)
	return Color(1, 1, 1, 0.6)


static func block_limit(theme: String) -> int:
	if Stage3Art.has(theme):
		return Stage3Art.block_limit(theme)
	match theme:
		"alley10": return 18
		"casino", "casino2", "casino3": return 16
		"casino_top": return 12
		"frozen": return 14
	return 15


# ───────────────────────── 바닥 타일 ─────────────────────────

static func _palette(theme: String) -> Dictionary:
	match theme:
		"alley10": return {"base": Color("#3e3430"), "lt": Color("#4a3e38"), "dk": Color("#2e2624"), "line": Color("#221a18")}
		"casino": return {"base": Color("#6a1a24"), "lt": Color("#7a2430"), "dk": Color("#4a1220"), "line": Color("#3a1a3e")}
		"casino2": return {"base": Color("#4a161a"), "lt": Color("#561c20"), "dk": Color("#3a1014"), "line": Color("#2a0c10")}
		"casino3": return {"base": Color("#7a1c1c"), "lt": Color("#8a2622"), "dk": Color("#5a1414"), "line": Color("#c8a040")}
		"casino_top": return {"base": Color("#6a4a2a"), "lt": Color("#7a5632"), "dk": Color("#583c22"), "line": Color("#3a2614")}
		"tunnel": return {"base": Color("#2e2620"), "lt": Color("#3a3028"), "dk": Color("#221c18"), "line": Color("#18140f")}
		"tunnel_lab": return {"base": Color("#2a2828"), "lt": Color("#363232"), "dk": Color("#1e1c1c"), "line": Color("#121010")}
		"toyroom": return {"base": Color("#2a2220"), "lt": Color("#362c28"), "dk": Color("#1e1816"), "line": Color("#120e0c")}
		"frozen": return {"base": Color("#c8dce8"), "lt": Color("#e0eef6"), "dk": Color("#a8c4d8"), "line": Color("#7aa0c0")}
	return {"base": Color("#333"), "lt": Color("#3a3a3a"), "dk": Color("#2a2a2a"), "line": Color("#222")}


static func _floor_base(img: Image, ox: int, theme: String, rng: RandomNumberGenerator, variant: int) -> void:
	var p := _palette(theme)
	_rect(img, ox, 0, T, T, p["base"])
	_speckle(img, Rect2i(ox, 0, T, T), rng, 18, [p["lt"], p["dk"], p["dk"]])
	match theme:
		"casino":  # 붉은 바탕에 보라 마름모 무늬와 금 점
			for k in T:
				_px(img, ox + k, (k + variant * 4) % T, p["line"])
				_px(img, ox + k, (T - 1 - k + variant * 4) % T, p["line"])
			_px(img, ox + 8, (8 + variant * 4) % T, Color("#d8a840"))
		"casino2":  # 잔잔한 사각 무늬
			_rect(img, ox, 15, T, 1, p["line"])
			_rect(img, ox + 15, 0, 1, T, p["line"])
			if variant == 1:
				_rect(img, ox + 6, 6, 4, 4, p["lt"])
		"casino3":  # 금 테두리 붉은 카펫 길
			_rect(img, ox, 0, T, 1, p["line"])
			_rect(img, ox, 15, T, 1, Color("#3a1010"))
			if variant == 2:
				_px(img, ox + 4, 7, p["line"])
				_px(img, ox + 12, 7, p["line"])
		"casino_top":  # 가로로 깐 나무 판자
			for y in [4, 9, 14]:
				_rect(img, ox, y, T, 1, p["line"])
			_rect(img, ox + rng.randi_range(2, 13), 0, 1, 4, p["line"])
			_rect(img, ox + rng.randi_range(2, 13), 10, 1, 4, p["line"])
		"tunnel", "toyroom":  # 흙과 자갈
			for k in 3:
				_rect(img, ox + rng.randi_range(1, 13), rng.randi_range(1, 13), 2, 1, p["lt"].lightened(0.1))
		"tunnel_lab":  # 바닥 철망
			if variant == 1:
				for k in range(1, T, 3):
					_rect(img, ox + k, 2, 1, 12, p["dk"])
		"frozen":  # 얼음 결 + 눈 알갱이
			_speckle(img, Rect2i(ox, 0, T, T), rng, 8, [Color("#f4fbff")])
			if variant == 2:
				_line(img, Vector2(ox + 1, 12), Vector2(ox + 10, 6), p["line"])
		_:  # 10구 뒷골목: 갈라진 진흙
			if variant != 0:
				var q := Vector2i(ox + rng.randi_range(0, 4), rng.randi_range(2, 13))
				for k in 10:
					_px(img, q.x, q.y, p["line"])
					q.x += 1
					q.y = clampi(q.y + rng.randi_range(-1, 1), 0, 15)


static func tileset(theme: String) -> ImageTexture:
	if Stage3Art.has(theme):
		return Stage3Art.tileset(theme)
	return PlaceholderArt._make("st2_tiles_" + theme, T * BackstreetArt.TILE_COUNT, T, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 91 + THEMES.find(theme)
		var p := _palette(theme)
		var variants := {TILE.ASPHALT: 0, TILE.ASPHALT_B: 1, TILE.ASPHALT_C: 2, TILE.CRACK: 2, TILE.PUDDLE: 0, TILE.ROAD_LINE: 0, TILE.DEBRIS: 1, TILE.MANHOLE: 0, TILE.ASPHALT_SOLID: 0}
		for i: int in variants:
			_floor_base(img, i * T, theme, rng, variants[i])
		var ox := TILE.DEBRIS * T
		match theme:
			"alley10":  # 떨어진 차 부품
				_rect(img, ox + 3, 9, 6, 3, Color("#5a3a2a"))
				_disc(img, ox + 11, 6, 2.5, Color("#1a1a1c"))
			"casino", "casino2", "casino3":  # 떨어진 칩·카드
				_disc(img, ox + 5, 6, 2.0, Color("#e8e0d0"))
				_disc(img, ox + 5, 6, 1.0, Color("#c83a3a"))
				_rect(img, ox + 9, 9, 4, 5, Color("#f0ece0"))
				_px(img, ox + 10, 10, Color("#c83a3a"))
			"casino_top":
				_rect(img, ox + 4, 7, 8, 1, Color("#3a2614"))
			"toyroom":  # 장난감 조각
				_rect(img, ox + 3, 4, 3, 3, Color("#d84a3a"))
				_rect(img, ox + 9, 9, 3, 2, Color("#3a8ad8"))
				_px(img, ox + 12, 4, Color("#e8d040"))
			"frozen":
				_disc(img, ox + 8, 9, 3.5, Color("#f4fbff"))
			_:
				_speckle(img, Rect2i(ox + 2, 2, 12, 12), rng, 8, [Color("#5a504a"), Color("#4a4038")])
		ox = TILE.MANHOLE * T
		match theme:
			"alley10":  # 기름 웅덩이 (보랏빛 반사)
				_disc(img, ox + 8, 9, 4.5, Color("#1e1820"))
				_px(img, ox + 6, 8, Color("#8a4ab0"))
			"tunnel", "toyroom":  # 작은 등잔 빛 자리
				_disc(img, ox + 8, 9, 2.0, Color("#6a5030"))
			"tunnel_lab":  # 경고 줄무늬 판
				for k in T:
					_px(img, ox + k, 7 + (k % 4) / 2, Color("#d8b030") if (k / 2) % 2 == 0 else Color("#1a1a1a"))
			"frozen":
				_line(img, Vector2(ox + 2, 3), Vector2(ox + 13, 12), p["line"])
				_line(img, Vector2(ox + 8, 8), Vector2(ox + 13, 3), p["line"])
			_:
				_disc(img, ox + 8, 8, 2.5, p["lt"])
		# 막힌 칸
		ox = TILE.RUBBLE * T
		_rect(img, ox, 0, T, T, p["dk"])
		for k in 8:
			_rect(img, ox + rng.randi_range(0, 11), rng.randi_range(1, 11), rng.randi_range(3, 5), rng.randi_range(3, 4), [p["lt"], p["dk"].darkened(0.2), p["base"]][k % 3])
		# 테두리 벽
		ox = TILE.FENCE * T
		match theme:
			"frozen":
				_rect(img, ox, 0, T, T, Color("#8ab0d0"))
				for k in 4:
					_line(img, Vector2(ox + k * 4, 15), Vector2(ox + k * 4 + 2, 2), Color("#e0f4ff"))
			"casino", "casino2", "casino3":
				_rect(img, ox, 0, T, T, Color("#2a0a10"))
				_rect(img, ox, 5, T, 1, Color("#c8a040"))
				_rect(img, ox, 10, T, 1, Color("#5a1a22"))
			"casino_top":
				_rect(img, ox, 0, T, T, Color("#3a2614"))
				_rect(img, ox + 2, 2, 12, 12, Color("#c8a060"))
				for k in range(2, 14, 4):
					_rect(img, ox + k, 2, 1, 12, Color("#3a2614"))
					_rect(img, ox + 2, k, 12, 1, Color("#3a2614"))
			_:
				_rect(img, ox, 0, T, T, p["dk"].darkened(0.4))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 14, [p["dk"], p["base"].darkened(0.3)])
	)


# ───────────────────────── 블록 (장애물) ─────────────────────────

static func block_glows(key: String) -> Array:
	return _glows.get(key, Stage3Art.block_glows(key))


static func block(theme: String, wc: int, hc: int, seed_value: int) -> ImageTexture:
	if Stage3Art.has(theme):
		return Stage3Art.block(theme, wc, hc, seed_value)
	var key := StageArt.block_key(theme, wc, hc, seed_value)
	var w := wc * T
	var h := hc * T + RISE
	return PlaceholderArt._make(key, w, h, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var glows: Array = []
		match theme:
			"alley10": _junk_cars(img, w, h, rng, glows)
			"casino": _slots(img, w, h, rng, glows)
			"casino2": _bar(img, w, h, rng, glows)
			"casino3": _lantern_wall(img, w, h, rng, glows)
			"casino_top": _paper_screen(img, w, h, rng, glows)
			"tunnel": _mine_rock(img, w, h, rng, glows, false)
			"tunnel_lab": _machine(img, w, h, rng, glows)
			"toyroom": _junk_pile(img, w, h, rng, glows)
			"frozen": _ice_block(img, w, h, rng, glows)
		_glows[key] = glows
	)


## 윗면(지붕)과 앞면 틀: 윗면 색, 앞면 색, 처마 그늘.
static func _frame(img: Image, w: int, h: int, rng: RandomNumberGenerator, top: Color, face: Color) -> int:
	var fy := h - FACADE
	_rect(img, 0, 0, w, fy, top)
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 16, [top.lightened(0.08), top.darkened(0.12)])
	_rect(img, 0, fy - 1, w, 1, top.lightened(0.15))
	_rect(img, 0, fy, w, FACADE, face)
	_rect(img, 0, fy, w, 2, face.darkened(0.45))
	_rect(img, 0, h - 2, w, 2, face.darkened(0.35))
	return fy


## 10구 뒷골목: 쌓인 폐차 더미 (색이 바랜 차체, 창, 바퀴), 넓은 더미엔 네온 간판.
static func _junk_cars(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2e2626"), Color("#2a2222"))
	var cols := [Color("#6a2a2a"), Color("#3a4a5a"), Color("#5a5a3a"), Color("#4a3a5a"), Color("#6a4a2a")]
	# 윗면: 겹쳐 쌓인 차 지붕
	for k in w * fy / 90 + 2:
		var cw := rng.randi_range(14, 22)
		var x := rng.randi_range(-4, w - cw + 4)
		var y := rng.randi_range(0, maxi(0, fy - 8))
		var c: Color = cols[rng.randi() % cols.size()]
		_rect(img, x, y, cw, 7, c.darkened(0.2))
		_rect(img, x + 3, y + 1, cw - 6, 3, Color("#1a2028"))
		_rect(img, x, y, cw, 1, c)
	# 앞면: 차 옆면이 줄지어 겹친 모습
	var x := -rng.randi_range(0, 8)
	while x < w:
		var cw := rng.randi_range(20, 30)
		var c: Color = cols[rng.randi() % cols.size()]
		var y0 := fy + rng.randi_range(2, 5)
		_rect(img, x, y0 + 5, cw, 10, c)
		_rect(img, x + 4, y0, cw - 9, 6, c.darkened(0.15))
		_rect(img, x + 6, y0 + 1, (cw - 13) / 2, 4, Color("#1a2028"))
		_rect(img, x + 7 + (cw - 13) / 2, y0 + 1, (cw - 13) / 2, 4, Color("#22303a"))
		_speckle(img, Rect2i(x, y0 + 5, cw, 10), rng, 10, [Color("#6a3a1a"), Color("#4a2a14")])
		_disc(img, x + 5, y0 + 15, 3.0, Color("#141416"))
		_disc(img, x + cw - 6, y0 + 15, 3.0, Color("#141416"))
		x += cw - rng.randi_range(2, 6)
	if w >= 80:  # 네온 간판
		var sx := rng.randi_range(8, w - 30)
		_rect(img, sx, fy - 12, 22, 9, Color("#1a0e1a"))
		_rect(img, sx + 2, fy - 10, 18, 1, Color("#ff60d0"))
		_rect(img, sx + 2, fy - 6, 18, 1, Color("#a060ff"))
		glows.append([Vector2(sx + 11, fy - 8), Color("#e050c0"), 1.3])


## 카지노 내부: 분홍 네온 화면의 슬롯머신이 줄지어 선 단.
static func _slots(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#3a0e16"), Color("#2a0a12"))
	_rect(img, 0, 2, w, 2, Color("#c8a040"))  # 금 테두리
	for x in range(2, w - 12, 14):
		_rect(img, x, fy + 2, 12, FACADE - 4, Color("#4a1a2a"))
		_rect(img, x + 1, fy + 3, 10, 7, Color("#1a0810"))
		_rect(img, x + 2, fy + 4, 8, 5, Color("#ff60b0"))
		for k in 3:
			_rect(img, x + 2 + k * 3, fy + 5, 2, 3, [Color("#f8e060"), Color("#ffffff"), Color("#60e0ff")][(k + x) % 3])
		_rect(img, x + 2, fy + 12, 8, 2, Color("#c8a040"))
		_rect(img, x + 11, fy + 6, 1, 6, Color("#8a8a92"))
		_px(img, x + 11, fy + 5, Color("#e04040"))
		glows.append([Vector2(x + 6, fy + 6), Color("#ff70c0"), 0.7])


## 카지노 2층: 청록 조명이 들어온 바 카운터와 술병 진열.
static func _bar(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a1a16"), Color("#4a2a1e"))
	for k in w / 6:  # 윗면 술병
		var x := rng.randi_range(1, w - 3)
		var y := rng.randi_range(1, maxi(2, fy - 6))
		_rect(img, x, y, 2, 5, [Color("#2a6a4a"), Color("#6a3a1a"), Color("#c8c0a0")][k % 3])
		_px(img, x, y - 1, Color("#1a1a1a"))
	_rect(img, 0, fy + 2, w, 3, Color("#6a3a26"))
	_rect(img, 0, fy + 5, w, 1, Color("#40d8c8"))  # 청록 조명 띠
	for x in range(0, w, 10):
		_rect(img, x, fy + 7, 1, FACADE - 9, Color("#2e1a12"))
	for x in range(8, w - 8, 24):
		glows.append([Vector2(x, fy + 5), Color("#40d8c8"), 1.0])


## 카지노 3층: 붉은 옻칠 기둥 벽, 매달린 붉은 등롱, 금 테두리 현판.
static func _lantern_wall(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#3a1010"), Color("#6a1616"))
	for x in range(0, w, 20):
		_rect(img, x, fy, 4, FACADE, Color("#8a1e1a"))
		_rect(img, x, fy, 1, FACADE, Color("#b03a2a"))
	_rect(img, 0, fy + 1, w, 1, Color("#c8a040"))
	if w >= 64:  # 금 테두리 현판 (글씨는 금빛 획으로만 표시)
		var sx := w / 2 - 22
		_rect(img, sx, fy + 4, 44, 11, Color("#c8a040"))
		_rect(img, sx + 1, fy + 5, 42, 9, Color("#141010"))
		for k in 4:
			var gx := sx + 4 + k * 10
			_rect(img, gx, fy + 7, 6, 1, Color("#e8c050"))
			_rect(img, gx + 2, fy + 6, 1, 7, Color("#e8c050"))
			_rect(img, gx, fy + 11, 6, 1, Color("#e8c050"))
	for x in range(10, w - 6, 20):  # 등롱
		_line(img, Vector2(x, fy - 8), Vector2(x, fy + 1), Color("#1a1010"))
		_disc(img, x + 0.5, fy + 5, 3.5, Color("#e0301e"))
		_rect(img, x - 2, fy + 1, 5, 1, Color("#c8a040"))
		_rect(img, x - 2, fy + 9, 5, 1, Color("#c8a040"))
		glows.append([Vector2(x, fy + 5), Color("#ff5a3a"), 0.9])


## 꼭대기층: 나무 틀의 창살 종이창, 뒤에서 금빛이 비친다.
static func _paper_screen(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#3a2614"), Color("#4a2e18"))
	for x in range(2, w - 14, 16):
		_rect(img, x, fy + 3, 14, FACADE - 5, Color("#e8c070"))
		for k in range(0, 14, 4):
			_rect(img, x + k, fy + 3, 1, FACADE - 5, Color("#4a2e18"))
		for k in range(0, FACADE - 5, 4):
			_rect(img, x, fy + 3 + k, 14, 1, Color("#4a2e18"))
		glows.append([Vector2(x + 7, fy + 10), Color("#ffc860"), 0.9])


## 지하 땅굴: 거친 바위벽과 나무 갱목, 희미한 등.
static func _mine_rock(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array, _lab: bool) -> void:
	var fy := _frame(img, w, h, rng, Color("#241e1a"), Color("#3a3028"))
	_speckle(img, Rect2i(0, fy, w, FACADE), rng, w, [Color("#4a3e34"), Color("#2a221c")])
	for x in range(4, w - 4, 26):
		_rect(img, x, fy + 2, 3, FACADE - 2, Color("#6a4a2a"))
		_rect(img, x + 18 if x + 21 < w else x, fy + 2, 3, FACADE - 2, Color("#6a4a2a"))
		_rect(img, x, fy + 2, mini(21, w - x), 3, Color("#7a5632"))
		if rng.randf() < 0.6:
			_rect(img, x + 9, fy + 6, 3, 4, Color("#e8b060"))
			glows.append([Vector2(x + 10, fy + 8), Color("#e8b060"), 0.8])


## 지하 땅굴?!: 컨베이어 벨트 기계, 위에 주황 로봇 팔, 붉은 경고등.
static func _machine(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a2a2c"), Color("#3a3a3e"))
	_rect(img, 0, fy + 4, w, 5, Color("#1a1a1c"))
	for x in range(0, w, 4):
		_rect(img, x, fy + 5, 2, 3, Color("#4a4a4e"))
	for x in range(0, w, 8):
		_disc(img, x + 3, fy + 14, 2.5, Color("#5a5a60"))
	for x in range(8, w - 10, 32):  # 로봇 팔
		_rect(img, x, fy - 4, 5, 5, Color("#d87020"))
		_line(img, Vector2(x + 2, fy - 4), Vector2(x + 8, fy - 12), Color("#e88a30"))
		_line(img, Vector2(x + 3, fy - 4), Vector2(x + 9, fy - 12), Color("#b85a18"))
		_line(img, Vector2(x + 8, fy - 12), Vector2(x + 13, fy - 6), Color("#e88a30"))
		_rect(img, x + 12, fy - 6, 3, 2, Color("#5a5a60"))
	for x in range(5, w - 4, 22):  # 경고등
		_rect(img, x, fy + 10, 3, 2, Color("#ff3a2a"))
		glows.append([Vector2(x + 1, fy + 11), Color("#ff3a2a"), 0.8])


## 카지노 내부!!!!!: 장난감·고철 더미, 큰 압착기, 붉은 빛.
static func _junk_pile(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#221a18"), Color("#2a2220"))
	var toy := [Color("#d84a3a"), Color("#3a8ad8"), Color("#e8d040"), Color("#4ab060"), Color("#e8e0d0"), Color("#8a5a3a")]
	for k in w * h / 30:
		var x := rng.randi_range(0, w - 4)
		var y := rng.randi_range(0, h - 4)
		_rect(img, x, y, rng.randi_range(2, 4), rng.randi_range(2, 3), toy[rng.randi() % toy.size()].darkened(rng.randf_range(0.1, 0.5)))
	if w >= 64:  # 압착기
		var px := w / 2 - 12
		_rect(img, px, 0, 24, fy - 2, Color("#4a4a50"))
		_rect(img, px + 2, fy - 8, 20, 6, Color("#2a2a2e"))
		for k in range(px, px + 24, 4):
			_px(img, k, 1, Color("#d8b030"))
		_rect(img, px + 10, fy + 2, 4, 3, Color("#ff3a3a"))
		glows.append([Vector2(px + 12, fy + 3), Color("#ff3a3a"), 1.2])


## 얼어붙은 곳: 얼음 가시 덩어리.
static func _ice_block(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#a8c8e0"), Color("#7aa8d0"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 10, [Color("#e0f0fa"), Color("#c0dcf0")])
	for k in w / 5:  # 위로 솟은 얼음 가시
		var x := rng.randi_range(0, w - 1)
		var top := rng.randi_range(0, fy + 6)
		var bottom := mini(h - 2, top + rng.randi_range(10, 22))
		for y in range(top, bottom):
			var half := int((y - top) * 0.22)
			_rect(img, x - half, y, half * 2 + 1, 1, Color("#c8e4f6") if y % 5 else Color("#e8f6ff"))
			_px(img, x - half, y, Color("#5a88b8"))
	glows.append([Vector2(w / 2, fy), Color("#c0e8ff"), 0.6])


# ───────────────────────── 소품 ─────────────────────────

static func prop(theme: String, kind: String, variant: int = 0) -> ImageTexture:
	if Stage3Art.has(theme):
		return Stage3Art.prop(theme, kind, variant)
	var key := "st2_%s_%s_%d" % [theme, kind, variant]
	match kind:
		"tires":
			return BackstreetArt.prop("tires", variant)
		"scrap":
			return PlaceholderArt._make(key, 16, 12, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 40 + variant
				for k in 6:
					_rect(img, rng.randi_range(0, 11), rng.randi_range(3, 9), rng.randi_range(3, 5), 2, [Color("#5a3a26"), Color("#4a4a50"), Color("#6a2a2a")][k % 3])
			)
		"car_door":
			return PlaceholderArt._make(key, 14, 14, func(img: Image) -> void:
				_rect(img, 1, 3, 12, 10, Color("#3a4a5a"))
				_rect(img, 2, 4, 8, 4, Color("#1a2028"))
				_rect(img, 9, 9, 2, 1, Color("#8a8a92"))
				_speckle(img, Rect2i(1, 8, 12, 5), RandomNumberGenerator.new(), 6, [Color("#6a3a1a")])
			)
		"neon_sign":
			return PlaceholderArt._make(key, 12, 24, func(img: Image) -> void:
				_rect(img, 5, 10, 2, 14, Color("#2a2a2e"))
				_rect(img, 0, 0, 12, 11, Color("#1a0e1a"))
				_rect(img, 1, 1, 10, 1, Color("#ff60d0"))
				_rect(img, 1, 9, 10, 1, Color("#ff60d0"))
				_rect(img, 3, 3, 6, 5, Color("#a060ff"))
			)
		"slot":
			return PlaceholderArt._make(key, 12, 22, func(img: Image) -> void:
				_rect(img, 0, 2, 12, 20, Color("#4a1a2a"))
				_rect(img, 1, 0, 10, 3, Color("#c8a040"))
				_rect(img, 1, 4, 10, 7, Color("#1a0810"))
				_rect(img, 2, 5, 8, 5, Color("#ff60b0"))
				_rect(img, 3, 6, 2, 3, Color("#f8e060"))
				_rect(img, 7, 6, 2, 3, Color("#f8e060"))
				_rect(img, 2, 14, 8, 2, Color("#c8a040"))
			)
		"stool":
			return PlaceholderArt._make(key, 10, 12, func(img: Image) -> void:
				_rect(img, 1, 2, 8, 3, Color("#a8202a"))
				_rect(img, 4, 5, 2, 6, Color("#c8a040"))
				_rect(img, 2, 10, 6, 1, Color("#c8a040"))
			)
		"chips":
			return PlaceholderArt._make(key, 10, 8, func(img: Image) -> void:
				for k in 4:
					_rect(img, 1 + (k % 2) * 4, 6 - k, 4, 1, [Color("#c83a3a"), Color("#e8e0d0"), Color("#3a6ac8"), Color("#1a1a1a")][k])
			)
		"table":
			return PlaceholderArt._make(key, 16, 14, func(img: Image) -> void:
				_rect(img, 0, 3, 16, 4, Color("#5a2a1e"))
				_rect(img, 0, 3, 16, 1, Color("#7a3e2a"))
				_rect(img, 2, 7, 2, 7, Color("#3a1a12"))
				_rect(img, 12, 7, 2, 7, Color("#3a1a12"))
			)
		"chair_broken":
			return PlaceholderArt._make(key, 14, 12, func(img: Image) -> void:
				_rect(img, 1, 6, 9, 2, Color("#5a2a1e"))
				_line(img, Vector2(2, 8), Vector2(0, 11), Color("#3a1a12"))
				_line(img, Vector2(9, 8), Vector2(12, 11), Color("#3a1a12"))
				_rect(img, 8, 0, 2, 6, Color("#4a2218"))
				_rect(img, 4, 10, 4, 1, Color("#6a3a26"))
			)
		"bottles":
			return PlaceholderArt._make(key, 10, 10, func(img: Image) -> void:
				for k in 3:
					_rect(img, 1 + k * 3, 3 + k % 2, 2, 6, [Color("#2a6a4a"), Color("#6a3a1a"), Color("#40d8c8")][k])
			)
		"round_table":
			return PlaceholderArt._make(key, 16, 14, func(img: Image) -> void:
				PlaceholderArt._disc(img, 8, 6, 7.0, Color("#3a1a12"))
				PlaceholderArt._disc(img, 8, 5.5, 6.0, Color("#2a6a3a"))
				_rect(img, 7, 9, 2, 5, Color("#3a1a12"))
			)
		"lantern_stand":
			return PlaceholderArt._make(key, 8, 24, func(img: Image) -> void:
				_rect(img, 3, 8, 2, 16, Color("#2a1410"))
				PlaceholderArt._disc(img, 4, 5, 3.5, Color("#e0301e"))
				_rect(img, 2, 1, 5, 1, Color("#c8a040"))
				_rect(img, 2, 8, 5, 1, Color("#c8a040"))
			)
		"vase":
			return PlaceholderArt._make(key, 10, 14, func(img: Image) -> void:
				PlaceholderArt._disc(img, 5, 9, 4.0, Color("#3a5a9a") if theme == "casino_top" else Color("#c83a2a"))
				_rect(img, 3, 2, 4, 4, Color("#e8e0d0"))
				_rect(img, 2, 9, 6, 1, Color("#e8c060"))
			)
		"low_table":
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				_rect(img, 0, 3, 16, 3, Color("#5a3a1e"))
				_rect(img, 0, 3, 16, 1, Color("#7a5632"))
				_rect(img, 1, 6, 2, 4, Color("#3a2614"))
				_rect(img, 13, 6, 2, 4, Color("#3a2614"))
			)
		"crate":
			return PlaceholderArt._make(key, 14, 14, func(img: Image) -> void:
				_rect(img, 1, 2, 12, 12, Color("#6a4a2a"))
				_rect(img, 1, 2, 12, 1, Color("#8a6a3a"))
				_line(img, Vector2(1, 2), Vector2(12, 13), Color("#4a3018"))
				_rect(img, 1, 7, 12, 1, Color("#4a3018"))
			)
		"lamp":
			return PlaceholderArt._make(key, 8, 22, func(img: Image) -> void:
				_rect(img, 3, 6, 2, 16, Color("#5a3a1a"))
				_rect(img, 1, 1, 6, 6, Color("#2a2a2a"))
				_rect(img, 2, 2, 4, 4, Color("#f0c070"))
			)
		"minecart":
			return PlaceholderArt._make(key, 16, 12, func(img: Image) -> void:
				_rect(img, 1, 2, 14, 7, Color("#4a4a50"))
				_rect(img, 1, 2, 14, 1, Color("#6a6a70"))
				_speckle(img, Rect2i(2, 0, 12, 3), RandomNumberGenerator.new(), 8, [Color("#3a3028"), Color("#2a221c")])
				PlaceholderArt._disc(img, 4, 10, 1.8, Color("#1a1a1c"))
				PlaceholderArt._disc(img, 12, 10, 1.8, Color("#1a1a1c"))
			)
		"claw":  # 매달린 집게
			return PlaceholderArt._make(key, 12, 26, func(img: Image) -> void:
				_rect(img, 5, 0, 2, 16, Color("#3a3a3e"))
				_rect(img, 3, 15, 6, 3, Color("#d87020"))
				_line(img, Vector2(3, 18), Vector2(1, 24), Color("#8a8a92"))
				_line(img, Vector2(8, 18), Vector2(10, 24), Color("#8a8a92"))
			)
		"warning":
			return PlaceholderArt._make(key, 10, 16, func(img: Image) -> void:
				_rect(img, 4, 5, 2, 11, Color("#2a2a2e"))
				_rect(img, 2, 0, 6, 5, Color("#3a1010"))
				_rect(img, 3, 1, 4, 3, Color("#ff3a2a"))
			)
		"toys":
			return PlaceholderArt._make(key, 16, 12, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 70 + variant
				for k in 8:
					_rect(img, rng.randi_range(0, 12), rng.randi_range(3, 9), 3, 3, [Color("#d84a3a"), Color("#3a8ad8"), Color("#e8d040"), Color("#4ab060")][k % 4])
			)
		"teddy":
			return PlaceholderArt._make(key, 12, 12, func(img: Image) -> void:
				PlaceholderArt._disc(img, 6, 8, 3.5, Color("#8a5a3a"))
				PlaceholderArt._disc(img, 6, 4, 2.6, Color("#8a5a3a"))
				_px(img, 4, 1, Color("#8a5a3a"))
				_px(img, 8, 1, Color("#8a5a3a"))
				_px(img, 5, 4, Color("#1a1a1a"))
				_px(img, 7, 4, Color("#1a1a1a"))
				_rect(img, 3, 7, 6, 1, Color("#c83a3a"))
			)
		"gears":
			return PlaceholderArt._make(key, 14, 10, func(img: Image) -> void:
				PlaceholderArt._disc(img, 4, 6, 3.5, Color("#6a6a70"))
				PlaceholderArt._disc(img, 4, 6, 1.2, Color("#2a2a2e"))
				PlaceholderArt._disc(img, 10, 7, 2.5, Color("#8a6a3a"))
			)
		"ice_spike":
			return PlaceholderArt._make(key, 12, 20, func(img: Image) -> void:
				for y in range(0, 20):
					var half := int(y * 0.25)
					_rect(img, 6 - half, y, half * 2 + 1, 1, Color("#c8e4f6"))
					_px(img, 6 - half, y, Color("#5a88b8"))
					_px(img, 6, y, Color("#f0faff"))
			)
		"frozen_lamp":
			return PlaceholderArt._make(key, 10, 34, func(img: Image) -> void:
				_rect(img, 4, 6, 2, 28, Color("#3a4a5a"))
				_rect(img, 1, 2, 8, 5, Color("#2a3a4a"))
				_rect(img, 2, 3, 6, 3, Color("#d8f0ff"))
				for y in range(8, 32, 5):
					_px(img, 3, y, Color("#e0f4ff"))
					_px(img, 6, y + 2, Color("#e0f4ff"))
				_rect(img, 0, 0, 10, 2, Color("#f0faff"))
			)
		"snow_pile":
			return PlaceholderArt._make(key, 16, 8, func(img: Image) -> void:
				PlaceholderArt._disc(img, 6, 6, 4.5, Color("#e8f4fa"))
				PlaceholderArt._disc(img, 11, 6.5, 3.5, Color("#d8eaf4"))
			)
	return PlaceholderArt._make("st2_none", 1, 1, func(_img: Image) -> void: pass)
