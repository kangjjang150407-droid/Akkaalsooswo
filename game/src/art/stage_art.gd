class_name StageArt
extends RefCounted
## 스테이지 배경 테마 임시 픽셀 아트 (코드로 그림, 원작 이미지 추출 아님). 6단계에서 교체.
## 사용자 제공 배경 그림을 분위기 참고로 삼았다.
##  facility: 로보토미 코퍼레이션 D-02 지부 — 어두운 철판 복도, 녹슨 벽과 배관, 초록 점액, 붉은 경고등,
##            붉은 가시 덩굴, 나선 문이 달린 캐비닛, 금 간 둥근 창
##  forest:   흑단여왕의 사과 — 뒤틀린 검은 나무, 초록 빛, 뿌리가 뒤덮은 바닥
##  ruins:    종말 달력 — 붉은 하늘빛, 무너진 석탑, 금 간 돌바닥과 붉은 줄기
##  golden:   거짓 사과 — 같은 숲에 노란 초록 빛, 뿌리 위의 거대한 노란 사과
## 타일 번호는 BackstreetArt.Tile 과 같은 순서를 쓴다 (바닥 변형 3종, 금, 웅덩이, 줄, 잔해, 강조, 막힘, 테두리, 막힌 바닥).

const T := 16
const RISE := 14
const FACADE := 22
const TILE := BackstreetArt.Tile
const CLEAR_C := Color(0, 0, 0, 0)

const THEMES := ["facility", "forest", "ruins", "golden", "bus"]

const PROP_KINDS := {
	"facility": ["cabinet", "barrel", "barrel", "pipes", "vines", "vines", "metal_crate"],
	"forest": ["stump", "roots", "roots", "shrooms", "thorns"],
	"ruins": ["pillar", "stones", "stones", "slab"],
	"golden": ["stump", "roots", "roots", "shrooms", "apple"],
	"bus": ["seat"],
}

## 블록 키 → 빛 목록 [[텍스처 좌표, 색, 크기]]
static var _glows: Dictionary = {}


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
	if Stage2Art.has(theme):
		return Stage2Art.glow_color(theme)
	match theme:
		"facility": return Color("#7ae05a")
		"forest": return Color("#6ad890")
		"ruins": return Color("#e04030")
		"golden": return Color("#d8e050")
		"bus": return Color("#ffd8a0")
	return BackstreetArt.GLOW_TEAL


## 화면 전체 색조 (CanvasModulate)
static func tint(theme: String) -> Color:
	if Stage2Art.has(theme):
		return Stage2Art.tint(theme)
	match theme:
		"facility": return Color(0.78, 0.84, 0.80)
		"forest": return Color(0.66, 0.80, 0.72)
		"ruins": return Color(0.96, 0.70, 0.66)
		"golden": return Color(0.86, 0.88, 0.66)
		"bus": return Color(1.0, 0.92, 0.84)
	return Color(0.76, 0.82, 0.88)


# ───────────────────────── 바닥 타일 ─────────────────────────

static func _palette(theme: String) -> Dictionary:
	match theme:
		"facility":
			return {"base": Color("#2c302f"), "lt": Color("#363b39"), "dk": Color("#232625"), "line": Color("#1a1c1c")}
		"forest":
			return {"base": Color("#1f2622"), "lt": Color("#27302a"), "dk": Color("#181d1a"), "line": Color("#2e2a24")}
		"ruins":
			return {"base": Color("#3a3232"), "lt": Color("#443a39"), "dk": Color("#2e2828"), "line": Color("#1e1a1a")}
		"golden":
			return {"base": Color("#262a1e"), "lt": Color("#2f3424"), "dk": Color("#1d2018"), "line": Color("#34301e")}
		"bus":
			return {"base": Color("#5a4636"), "lt": Color("#66503e"), "dk": Color("#4a3a2c"), "line": Color("#2e241c")}
	return {"base": Color("#333"), "lt": Color("#3a3a3a"), "dk": Color("#2a2a2a"), "line": Color("#222")}


static func _floor_base(img: Image, ox: int, theme: String, rng: RandomNumberGenerator) -> void:
	var p := _palette(theme)
	_rect(img, ox, 0, T, T, p["base"])
	_speckle(img, Rect2i(ox, 0, T, T), rng, 22, [p["lt"], p["dk"], p["dk"]])
	match theme:
		"facility":  # 철판 이음매 + 리벳
			_rect(img, ox, 15, T, 1, p["line"])
			_rect(img, ox + 15, 0, 1, T, p["line"])
			_rect(img, ox, 0, T, 1, p["lt"])
			for q: Vector2i in [Vector2i(2, 2), Vector2i(13, 2), Vector2i(2, 13), Vector2i(13, 13)]:
				_px(img, ox + q.x, q.y, Color("#4a504e"))
		"bus":  # 가로로 길게 깐 나무 바닥판 (이음매는 드물게)
			_rect(img, ox, 7, T, 1, p["line"])
			_rect(img, ox, 15, T, 1, p["line"])
			_rect(img, ox, 8, T, 1, p["lt"])
			if rng.randf() < 0.3:
				_rect(img, ox + rng.randi_range(2, 13), 0, 1, 7, p["line"])
		"ruins":  # 돌판 줄눈
			_rect(img, ox, 15, T, 1, p["line"])
			_rect(img, ox + rng.randi_range(6, 10), 0, 1, 15, p["line"])
		_:  # 숲: 가는 뿌리 한 줄
			var y := rng.randi_range(3, 12)
			for x in range(rng.randi_range(0, 4), rng.randi_range(10, 16)):
				_px(img, ox + x, y, p["line"])
				if rng.randf() < 0.3:
					y = clampi(y + rng.randi_range(-1, 1), 1, 14)


## 타일 아틀라스 (176x16).
static func tileset(theme: String) -> ImageTexture:
	if Stage2Art.has(theme):
		return Stage2Art.tileset(theme)
	return PlaceholderArt._make("st_tiles_" + theme, T * BackstreetArt.TILE_COUNT, T, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 23 + THEMES.find(theme)
		var p := _palette(theme)
		for i in [TILE.ASPHALT, TILE.CRACK, TILE.PUDDLE, TILE.ROAD_LINE, TILE.DEBRIS, TILE.MANHOLE, TILE.ASPHALT_SOLID, TILE.ASPHALT_B, TILE.ASPHALT_C]:
			_floor_base(img, i * T, theme, rng)
		var ox := TILE.CRACK * T
		match theme:
			"facility":  # 바닥에 번진 초록 점액
				_disc(img, ox + 8, 9, 5.5, Color("#2e5a26"))
				_disc(img, ox + 7, 8, 3.5, Color("#4a8a34"))
				_px(img, ox + 6, 7, Color("#9ae070"))
			"ruins":  # 깨진 돌판
				var q := Vector2i(ox + 1, 3)
				for k in 15:
					_px(img, q.x, q.y, p["line"])
					q.x += 1
					q.y = clampi(q.y + rng.randi_range(0, 1), 1, 14)
				_px(img, ox + 8, 8, p["line"])
				_px(img, ox + 9, 9, p["line"])
			_:  # 굵은 뿌리
				for x in T:
					var y := 7 + int(round(sin(x * 0.6) * 2.0))
					_px(img, ox + x, y, Color("#3a3228"))
					_px(img, ox + x, y + 1, Color("#2a241c"))
		ox = TILE.DEBRIS * T
		match theme:
			"facility":  # 녹 얼룩
				_speckle(img, Rect2i(ox + 3, 3, 10, 10), rng, 18, [Color("#5a3a26"), Color("#6a4428"), Color("#4a3020")])
			"ruins":  # 돌 부스러기
				for k in 5:
					_rect(img, ox + rng.randi_range(1, 12), rng.randi_range(2, 12), 2, 2, Color("#5a504c"))
			"golden":  # 떨어진 노란 잎
				_speckle(img, Rect2i(ox + 1, 1, 14, 14), rng, 7, [Color("#8a8a30"), Color("#6a6a24")])
			_:  # 검은 낙엽
				_speckle(img, Rect2i(ox + 1, 1, 14, 14), rng, 7, [Color("#14181a"), Color("#2a3a2a")])
		ox = TILE.MANHOLE * T
		match theme:
			"facility":  # 바닥 환기구
				_rect(img, ox + 3, 3, 10, 10, Color("#1a1c1c"))
				for k in range(4, 13, 2):
					_rect(img, ox + 3, k, 10, 1, Color("#3a3e3c"))
			"ruins":  # 붉은 줄기
				for x in T:
					_px(img, ox + x, 6 + int(x * 0.3), Color("#8a1c18"))
					_px(img, ox + x, 7 + int(x * 0.3), Color("#5a1210"))
			"golden":
				_disc(img, ox + 8, 9, 3.0, Color("#c8c040"))
				_px(img, ox + 8, 8, Color("#f8f0a0"))
			_:  # 빛나는 버섯
				_disc(img, ox + 8, 9, 2.6, Color("#4ac080"))
				_px(img, ox + 8, 8, Color("#b0ffd0"))
		# 웅덩이/줄 타일은 바닥과 같게 둔다 (점액·핏자국은 바닥 장식으로 그린다)
		# 막힌 칸
		ox = TILE.RUBBLE * T
		_rect(img, ox, 0, T, T, p["dk"])
		for k in 8:
			var c: Color = [Color("#3e4442"), Color("#4a3a2a"), Color("#2c302e")][k % 3] if theme == "facility" else ([Color("#4a4240"), Color("#5a4e4a"), Color("#3a3230")][k % 3] if theme == "ruins" else [Color("#1a1e1a"), Color("#2a2a22"), Color("#101412")][k % 3])
			_rect(img, ox + rng.randi_range(0, 11), rng.randi_range(1, 11), rng.randi_range(3, 5), rng.randi_range(3, 4), c)
		# 테두리 벽
		ox = TILE.FENCE * T
		match theme:
			"bus":  # 버스 바깥 (어둠)
				_rect(img, ox, 0, T, T, Color("#140e0c"))
			"facility":
				_rect(img, ox, 0, T, T, Color("#3a3e3c"))
				_rect(img, ox, 4, T, 3, Color("#4e5452"))
				_rect(img, ox, 5, T, 1, Color("#6a706c"))
				_rect(img, ox, 11, T, 2, Color("#2a2e2c"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 12, [Color("#6a4428"), Color("#5a3a26")])
			"ruins":
				_rect(img, ox, 0, T, T, Color("#4a3e3c"))
				for y in [0, 5, 10]:
					_rect(img, ox, y, T, 1, Color("#2a2222"))
				_rect(img, ox + 7, 0, 1, 5, Color("#2a2222"))
				_rect(img, ox + 3, 5, 1, 5, Color("#2a2222"))
				_rect(img, ox + 11, 10, 1, 6, Color("#2a2222"))
			_:
				_rect(img, ox, 0, T, T, Color("#101412"))
				for k in 4:
					_rect(img, ox + k * 4 + 1, 0, 2, T, Color("#1c201c"))
	)


# ───────────────────────── 블록 (장애물) ─────────────────────────

static func block_key(theme: String, wc: int, hc: int, seed_value: int) -> String:
	return "st_blk_%s_%d_%d_%d" % [theme, wc, hc, seed_value]


static func block_glows(key: String) -> Array:
	return _glows.get(key, Stage2Art.block_glows(key))


static func block(theme: String, wc: int, hc: int, seed_value: int) -> ImageTexture:
	if Stage2Art.has(theme):
		return Stage2Art.block(theme, wc, hc, seed_value)
	var key := block_key(theme, wc, hc, seed_value)
	var w := wc * T
	var h := hc * T + RISE
	return PlaceholderArt._make(key, w, h, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var glows: Array = []
		match theme:
			"facility":
				_facility_block(img, w, h, rng, glows)
			"bus":
				_bus_wall(img, w, h, rng, glows)
			"ruins":
				_ruin_block(img, w, h, rng, glows)
			_:
				_tree_block(img, w, h, rng, glows, theme == "golden")
		_glows[key] = glows
	)


## D-02 지부: 녹슨 철제 구획. 윗면은 배관이 지나가는 천장, 앞면은 철판 벽(녹 줄기·리벳·경고등·둥근 창·나선 문 캐비닛·붉은 가시 덩굴).
static func _facility_block(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := h - FACADE
	_rect(img, 0, 0, w, fy, Color("#2a2e2d"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 14, [Color("#323736"), Color("#222625")])
	# 윗면 배관 (가로)
	for k in rng.randi_range(1, 2):
		var py := rng.randi_range(3, maxi(4, fy - 6))
		_rect(img, 0, py, w, 3, Color("#4a504c"))
		_rect(img, 0, py, w, 1, Color("#6a726c"))
		for x in range(rng.randi_range(4, 10), w, rng.randi_range(14, 22)):
			_rect(img, x, py - 1, 2, 5, Color("#3a3e3a"))
	# 처마 그늘
	_rect(img, 0, fy - 2, w, 1, Color("#4e5452"))
	_rect(img, 0, fy - 1, w, 2, Color("#151716"))
	# 앞면 철판
	var y0 := fy + 1
	_rect(img, 0, y0, w, FACADE - 1, Color("#3e4341"))
	for x in range(0, w, 12):
		_rect(img, x, y0, 1, FACADE - 1, Color("#2c302e"))
		_px(img, x + 2, y0 + 2, Color("#5a605c"))
		_px(img, x + 2, h - 3, Color("#5a605c"))
	_rect(img, 0, h - 2, w, 2, Color("#262a28"))
	# 녹 줄기
	for k in maxi(2, w / 10):
		var x := rng.randi_range(1, w - 2)
		var len := rng.randi_range(4, FACADE - 4)
		for yy in range(y0 + 1, y0 + len):
			_px(img, x, yy, Color("#6a4428") if yy % 3 != 0 else Color("#4a3020"))
	# 세로 배관
	if w >= 48:
		var px := rng.randi_range(4, w - 8)
		_rect(img, px, 2, 3, h - 4, Color("#4a504c"))
		_rect(img, px, 2, 1, h - 4, Color("#6a726c"))
	# 장치: 둥근 창 / 나선 문 캐비닛 / 경고등
	var x := rng.randi_range(4, 10)
	while x < w - 14:
		var roll := rng.randf()
		if roll < 0.35:  # 금 간 둥근 창 (초록 빛)
			_disc(img, x + 6, y0 + 9, 6.0, Color("#1a1c1c"))
			_disc(img, x + 6, y0 + 9, 4.6, Color("#2a4a2a"))
			_disc(img, x + 5, y0 + 8, 2.0, Color("#5a9a4a"))
			_line(img, Vector2(x + 3, y0 + 6), Vector2(x + 9, y0 + 12), Color("#101210"))
			_line(img, Vector2(x + 6, y0 + 9), Vector2(x + 9, y0 + 6), Color("#101210"))
			glows.append([Vector2(x + 6, y0 + 9), Color("#7ae05a"), 0.8])
			x += 18
		elif roll < 0.6:  # 나선 문 캐비닛
			_rect(img, x, y0 + 1, 12, FACADE - 3, Color("#2a2e2c"))
			_rect(img, x + 1, y0 + 2, 10, FACADE - 5, Color("#4a4e4a"))
			var c := Vector2(x + 6, y0 + 10)
			for k in 26:
				var a := k * 0.55
				var r := 0.4 + k * 0.17
				_px(img, int(round(c.x + cos(a) * r)), int(round(c.y + sin(a) * r)), Color("#1e2220"))
			_px(img, x + 6, y0 + 3, Color("#c03020"))
			glows.append([Vector2(x + 6, y0 + 3), Color("#ff3a2a"), 0.35])
			x += 16
		elif roll < 0.8:  # 붉은 경고등
			_rect(img, x + 2, y0 + 2, 5, 3, Color("#2a1210"))
			_rect(img, x + 3, y0 + 2, 3, 2, Color("#ff4a3a"))
			glows.append([Vector2(x + 4, y0 + 3), Color("#ff3a2a"), 0.9])
			x += 14
		else:
			x += rng.randi_range(8, 14)
	# 붉은 가시 덩굴: 위에서 늘어져 벽을 타고 내려온다
	for k in rng.randi_range(1, 2 + w / 48):
		var vx := float(rng.randi_range(2, w - 3))
		var vy := float(fy - rng.randi_range(2, 8))
		var dx := rng.randf_range(-0.6, 0.6)
		for s in rng.randi_range(12, 22):
			_px(img, int(vx), int(vy), Color("#8a1a1a"))
			_px(img, int(vx) + 1, int(vy), Color("#5a1010"))
			if s % 3 == 0:
				_px(img, int(vx) + (1 if s % 2 == 0 else -1) * 2, int(vy) - 1, Color("#c02a22"))
			vy += 1.0
			vx = clampf(vx + dx + rng.randf_range(-0.7, 0.7), 1, w - 2)
			if vy >= h - 1:
				break


## 종말 달력: 무너진 석탑. 윗면은 무너진 돌 더미, 앞면은 갈라진 돌벽과 아치 창, 흘러내린 붉은 줄기.
static func _ruin_block(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := h - FACADE
	_rect(img, 0, 0, w, fy, Color("#3a302e"))
	for k in w * fy / 24:
		var c: Color = [Color("#4a3e3a"), Color("#2e2624"), Color("#54484a")][k % 3]
		_rect(img, rng.randi_range(0, w - 4), rng.randi_range(0, fy - 3), rng.randi_range(2, 5), rng.randi_range(2, 3), c)
	# 깨진 탑 기둥: 윗면 위로 솟은 들쭉날쭉한 기둥
	_rect(img, 0, fy - 2, w, 1, Color("#5a4e4a"))
	_rect(img, 0, fy - 1, w, 2, Color("#1a1414"))
	var y0 := fy + 1
	_rect(img, 0, y0, w, FACADE - 1, Color("#4a3e3c"))
	for row in range(0, FACADE - 1, 5):
		_rect(img, 0, y0 + row, w, 1, Color("#2a2222"))
		var off := 0 if (row / 5) % 2 == 0 else 6
		for x in range(off, w, 12):
			_rect(img, x, y0 + row, 1, 5, Color("#2a2222"))
	_speckle(img, Rect2i(0, y0, w, FACADE - 1), rng, w, [Color("#5a4c48"), Color("#3a302e")])
	# 아치 창 (안쪽이 붉게 비침)
	var x := rng.randi_range(4, 10)
	while x < w - 12:
		if rng.randf() < 0.55:
			_rect(img, x, y0 + 6, 7, FACADE - 9, Color("#1a0e0e"))
			_disc(img, x + 3.5, y0 + 6, 3.5, Color("#1a0e0e"))
			_rect(img, x + 1, y0 + 8, 5, FACADE - 12, Color("#5a1612"))
			glows.append([Vector2(x + 3.5, y0 + 9), Color("#ff3a2a"), 0.55])
		x += rng.randi_range(14, 22)
	# 갈라진 금
	for k in 2:
		var p := Vector2(rng.randi_range(2, w - 3), y0 + 1)
		for s in 12:
			_px(img, int(p.x), int(p.y), Color("#1a1414"))
			p += Vector2(rng.randf_range(-1, 1), 1)
	# 흘러내린 붉은 줄기
	for k in rng.randi_range(1, 3):
		var sx := rng.randi_range(1, w - 2)
		for yy in range(y0, y0 + rng.randi_range(6, FACADE - 2)):
			_px(img, sx, yy, Color("#8a1c18"))
	_rect(img, 0, h - 2, w, 2, Color("#2a2222"))


## 숲: 뒤틀린 검은 나무 무리. 윗면은 짙은 수관, 앞면은 비틀린 줄기와 뿌리, 사이로 비치는 빛.
static func _tree_block(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array, golden: bool) -> void:
	var fy := h - FACADE
	var leaf := Color("#1a2a22") if not golden else Color("#2a3a1e")
	var leaf_lt := Color("#2a4a34") if not golden else Color("#4a5a24")
	var leaf_dk := Color("#0e1612") if not golden else Color("#161e10")
	var bark := Color("#2a2622")
	var bark_lt := Color("#4a4440")
	# 줄기 (앞면)
	var x := rng.randi_range(2, 6)
	while x < w - 3:
		var tw := rng.randi_range(3, 5)
		var lean := rng.randf_range(-0.25, 0.25)
		for yy in range(fy - 4, h - 1):
			var k := float(yy - fy) / FACADE
			var sx := int(x + lean * (yy - fy) + sin(yy * 0.4 + x) * 1.2)
			_rect(img, sx, yy, tw + (1 if k > 0.8 else 0), 1, bark)
			_px(img, sx, yy, bark_lt)
		# 뿌리
		_px(img, x - 1, h - 2, bark)
		_px(img, x - 2, h - 1, bark)
		_px(img, x + tw + 1, h - 2, bark)
		_px(img, x + tw + 2, h - 1, bark)
		x += tw + rng.randi_range(3, 7)
	# 수관 (윗면 + 앞면 위쪽으로 늘어짐)
	for k in w * fy / 30 + 6:
		var cx := rng.randf_range(2, w - 2)
		var cy := rng.randf_range(2, fy + 4)
		var r := rng.randf_range(4, 8)
		_disc(img, cx, cy, r, leaf_dk)
		_disc(img, cx - 1, cy - 1, r - 1.5, leaf)
	for k in w / 4:
		_px(img, rng.randi_range(1, w - 2), rng.randi_range(1, fy), leaf_lt)
	# 뒤틀린 가지 끝 (수관 밖으로 삐져나옴)
	for k in rng.randi_range(1, 3):
		var p := Vector2(rng.randi_range(4, w - 4), rng.randi_range(2, 6))
		var d := Vector2(rng.randf_range(-1, 1), -0.6).normalized()
		for s in 6:
			_px(img, int(p.x), int(p.y), bark)
			p += d
			d = d.rotated(rng.randf_range(-0.5, 0.5))
	# 빛 (수관 사이로 비치는 초록/노란 빛)
	var gc := Color("#6ad890") if not golden else Color("#d8e050")
	for k in rng.randi_range(1, 2):
		var g := Vector2(rng.randi_range(6, w - 6), rng.randi_range(fy - 2, h - 6))
		_px(img, int(g.x), int(g.y), gc.lightened(0.4))
		glows.append([g, gc, 0.6])


## 메피스토펠레스 내부 뒷벽 (사용자 제공 그림 참고): 검붉은 나무 벽판, 위 가로 손잡이 봉과 늘어진 손잡이,
## 햇빛이 드는 높은 창들. 윗면은 짙은 천장.
static func _bus_wall(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	_rect(img, 0, 0, w, h, Color("#3a2220"))
	_rect(img, 0, 0, w, 6, Color("#1e1414"))
	for x in range(0, w, 10):
		_rect(img, x, 0, 1, 6, Color("#2a1a18"))
	_rect(img, 0, 6, w, 1, Color("#5a3a30"))
	# 창: 검붉은 창틀 사이로 햇빛 (사이사이 벽판)
	var x := 8
	while x < w - 14:
		_rect(img, x, 9, 12, h - 16, Color("#24120e"))
		_rect(img, x + 2, 11, 8, h - 20, Color("#9ab0bc"))
		_rect(img, x + 2, 11, 3, h - 20, Color("#c8d8e0"))
		_rect(img, x + 6, 11, 1, h - 20, Color("#24120e"))
		_rect(img, x + 2, 11 + (h - 20) / 2, 8, 1, Color("#24120e"))
		glows.append([Vector2(x + 6, 11 + (h - 20) * 0.5), Color("#ffe0b0"), 0.7])
		_rect(img, x + 14, 10, 6, h - 17, Color("#4a2a24"))
		_rect(img, x + 16, 12, 2, h - 21, Color("#3a1e1a"))
		x += 22
	# 손잡이 봉 + 늘어진 손잡이
	_rect(img, 0, 8, w, 1, Color("#2a2420"))
	for hx in range(14, w - 4, 22):
		_rect(img, hx, 9, 1, 3, Color("#2a2420"))
		_rect(img, hx - 1, 12, 3, 2, Color("#4a4440"))
	# 아래 벽판 (붉은 나무)
	_rect(img, 0, h - 6, w, 6, Color("#5a2a24"))
	_rect(img, 0, h - 6, w, 1, Color("#7a3a30"))
	for px in range(0, w, 8):
		_rect(img, px, h - 5, 1, 5, Color("#3a1c18"))


# ───────────────────────── 거대한 황금 사과 (1-5 랜드마크) ─────────────────────────

const LANDMARK_CELLS := Vector2i(6, 3)  ## 막는 칸 (가로 x 세로)


static func golden_landmark() -> ImageTexture:
	var w := LANDMARK_CELLS.x * T + 16
	var h := 120
	return PlaceholderArt._make("st_golden_landmark", w, h, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		var cx := w / 2.0
		# 뒤 나무 줄기들과 수관
		for k in 5:
			var tx := 10 + k * (w - 20) / 4.0
			for y in range(18, h - 20):
				_rect(img, int(tx + sin(y * 0.12 + k) * 3.0), y, 4, 1, Color("#2a2622"))
		for k in 22:
			var c := Vector2(rng.randf_range(6, w - 6), rng.randf_range(6, 34))
			_disc(img, c.x, c.y, rng.randf_range(7, 12), Color("#161e10"))
			_disc(img, c.x - 1, c.y - 1, rng.randf_range(5, 9), Color("#2a3a1e"))
		# 뿌리 덩어리
		for k in 14:
			var a := PI + k * PI / 13.0
			var p0 := Vector2(cx, h - 28)
			var p1 := p0 + Vector2(cos(a) * -1.0, 0.0) * rng.randf_range(20, w * 0.5) + Vector2(0, rng.randf_range(10, 22))
			_line(img, p0, p1, Color("#3a3226"))
			_line(img, p0 + Vector2(0, 1), p1 + Vector2(0, 1), Color("#241e16"))
		_disc(img, cx, h - 24, 18, Color("#2e281e"))
		# 거대한 노란 사과
		var ay := h - 52.0
		_disc(img, cx, ay, 26, Color("#5a4a10"))
		_disc(img, cx, ay, 25, Color("#d8b020"))
		_disc(img, cx + 4, ay + 4, 19, Color("#b89018"))
		_disc(img, cx - 4, ay - 4, 15, Color("#e8c838"))
		_rect(img, int(cx - 13), int(ay - 14), 8, 3, Color("#f8e888"))
		_rect(img, int(cx - 15), int(ay - 10), 3, 4, Color("#f8e888"))
		_line(img, Vector2(cx, ay - 24), Vector2(cx + 3, ay - 32), Color("#3a2a1a"))
		_line(img, Vector2(cx + 1, ay - 24), Vector2(cx + 4, ay - 32), Color("#3a2a1a"))
		# 사과를 감싼 뿌리
		for k in 4:
			var sx := cx - 22 + k * 14
			_line(img, Vector2(sx, h - 26), Vector2(sx + rng.randf_range(-4, 4), ay + rng.randf_range(-6, 10)), Color("#3a3226"))
	)


# ───────────────────────── 소품 ─────────────────────────

static func prop_kinds(theme: String) -> Array:
	return Stage2Art.prop_kinds(theme) if Stage2Art.has(theme) else PROP_KINDS[theme]


static func prop(theme: String, kind: String, variant: int = 0) -> ImageTexture:
	if Stage2Art.has(theme):
		return Stage2Art.prop(theme, kind, variant)
	var key := "st_%s_%s_%d" % [theme, kind, variant]
	match kind:
		"cabinet":  # 나선 문 캐비닛
			return PlaceholderArt._make(key, 14, 24, func(img: Image) -> void:
				_rect(img, 0, 2, 14, 22, Color("#2a2e2c"))
				_rect(img, 1, 3, 12, 20, Color("#4a4e4a"))
				_rect(img, 0, 0, 14, 3, Color("#3a3e3a"))
				for k in 30:
					var a := k * 0.55
					var r := 0.4 + k * 0.17
					_px(img, int(round(7 + cos(a) * r)), int(round(13 + sin(a) * r)), Color("#1e2220"))
				_px(img, 11, 5, Color("#c03020"))
				_rect(img, 1, 22, 12, 1, Color("#5a3a26"))
			)
		"barrel":  # 초록 점액이 넘치는 통
			return PlaceholderArt._make(key, 12, 16, func(img: Image) -> void:
				_rect(img, 1, 3, 10, 12, Color("#3a3e3c"))
				_rect(img, 1, 3, 2, 12, Color("#4e5452"))
				_rect(img, 1, 6, 10, 1, Color("#2a2e2c"))
				_rect(img, 1, 11, 10, 1, Color("#2a2e2c"))
				_rect(img, 1, 2, 10, 2, Color("#4a8a34"))
				_rect(img, 3, 2, 4, 1, Color("#9ae070"))
				_rect(img, 8, 4, 1, 5 + variant % 3, Color("#4a8a34"))
				_speckle(img, Rect2i(2, 7, 8, 7), RandomNumberGenerator.new(), 5, [Color("#6a4428")])
			)
		"pipes":
			return PlaceholderArt._make(key, 24, 12, func(img: Image) -> void:
				for k in 3:
					var y := 9 - k * 3
					_rect(img, 1 + k * 2, y - 2, 22 - k * 3, 3, Color("#4a504c"))
					_rect(img, 1 + k * 2, y - 2, 22 - k * 3, 1, Color("#6a726c"))
					_rect(img, 1 + k * 2, y - 2, 2, 3, Color("#2a2e2c"))
			)
		"vines":  # 붉은 가시 덩굴 더미
			return PlaceholderArt._make(key, 20, 14, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 500 + variant
				for k in 4:
					var p := Vector2(rng.randf_range(1, 6), rng.randf_range(8, 13))
					var d := Vector2(1, rng.randf_range(-0.6, 0.2)).normalized()
					for s in 16:
						_px(img, int(p.x), int(p.y), Color("#7a1616"))
						if s % 4 == 1:
							_px(img, int(p.x), int(p.y) - 1, Color("#c02a22"))
						p += d
						d = d.rotated(rng.randf_range(-0.5, 0.5))
						p.y = clampf(p.y, 1, 13)
						p.x = clampf(p.x, 0, 19)
			)
		"metal_crate":
			return PlaceholderArt._make(key, 15, 15, func(img: Image) -> void:
				_rect(img, 1, 1, 13, 13, Color("#3e4341"))
				_rect(img, 1, 1, 13, 2, Color("#5a605c"))
				_rect(img, 1, 7, 13, 1, Color("#2a2e2c"))
				_rect(img, 2, 9, 4, 3, Color("#6a4428"))
			)
		"stump":
			return PlaceholderArt._make(key, 14, 12, func(img: Image) -> void:
				_rect(img, 3, 4, 8, 7, Color("#2a2622"))
				_rect(img, 3, 3, 8, 2, Color("#5a5048"))
				_rect(img, 5, 3, 4, 1, Color("#3a342e"))
				_px(img, 2, 10, Color("#2a2622"))
				_px(img, 11, 10, Color("#2a2622"))
				_px(img, 1, 11, Color("#2a2622"))
				_px(img, 12, 11, Color("#2a2622"))
			)
		"roots":
			return PlaceholderArt._make(key, 22, 10, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 600 + variant
				for k in 3:
					var p := Vector2(rng.randf_range(1, 5), rng.randf_range(4, 8))
					for s in 18:
						_px(img, int(p.x), int(p.y), Color("#3a3226"))
						_px(img, int(p.x), int(p.y) + 1, Color("#221c14"))
						p += Vector2(1, rng.randf_range(-0.7, 0.7))
						p.y = clampf(p.y, 1, 8)
			)
		"shrooms":
			var c := Color("#4ac080") if theme != "golden" else Color("#c8c040")
			return PlaceholderArt._make(key, 12, 10, func(img: Image) -> void:
				for q: Vector3 in [Vector3(3, 6, 2.2), Vector3(8, 5, 2.8), Vector3(6, 8, 1.6)]:
					_rect(img, int(q.x), int(q.y), 1, 10 - int(q.y), Color("#c8c4b0"))
					_disc(img, q.x + 0.5, q.y, q.z, c)
					_px(img, int(q.x), int(q.y) - 1, c.lightened(0.5))
			)
		"thorns":
			return PlaceholderArt._make(key, 18, 14, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 700 + variant
				for k in 7:
					var a := rng.randf_range(-PI * 0.9, -PI * 0.1)
					var p0 := Vector2(9, 13)
					_line(img, p0, p0 + Vector2(cos(a), sin(a)) * rng.randf_range(7, 12), Color("#141814"))
			)
		"seat", "seat_long":  # 붉은 벨벳 좌석 (1칸 / 3칸)
			var cw := 3 if kind == "seat_long" else 1
			return PlaceholderArt._make(key, cw * T, 22, func(img: Image) -> void:
				var w := cw * T
				_rect(img, 1, 2, w - 2, 9, Color("#6a2a2a"))
				_rect(img, 1, 2, w - 2, 1, Color("#9a4a44"))
				for k in cw:
					_rect(img, k * T + 1, 3, 1, 8, Color("#4a1a1a"))
				_rect(img, 0, 11, w, 6, Color("#7a3430"))
				_rect(img, 0, 11, w, 1, Color("#a85a50"))
				_rect(img, 0, 17, w, 2, Color("#3a1a18"))
				_rect(img, 1, 19, 2, 3, Color("#2a1c18"))
				_rect(img, w - 3, 19, 2, 3, Color("#2a1c18"))
			)
		"bus_pole":  # 바닥에서 천장까지 세운 손잡이 기둥
			return PlaceholderArt._make(key, 5, 40, func(img: Image) -> void:
				_rect(img, 2, 0, 2, 40, Color("#1e1e20"))
				_rect(img, 2, 0, 1, 40, Color("#4a4a4e"))
				_rect(img, 1, 38, 4, 2, Color("#2a2a2c"))
			)
		"console":  # 운전석: 나무 계기판과 핸들
			return PlaceholderArt._make(key, 2 * T, 26, func(img: Image) -> void:
				_rect(img, 2, 8, 28, 16, Color("#4a2c22"))
				_rect(img, 2, 8, 28, 1, Color("#6a4232"))
				_rect(img, 2, 14, 28, 1, Color("#2e1c16"))
				_rect(img, 4, 10, 6, 3, Color("#c8b890"))
				_rect(img, 12, 10, 3, 3, Color("#8a2a22"))
				PlaceholderArt._disc(img, 22, 6, 5.5, Color("#1a1a1c"))
				PlaceholderArt._disc(img, 22, 6, 4.0, CLEAR_C)
				_line(img, Vector2(18, 6), Vector2(26, 6), Color("#1a1a1c"))
				_line(img, Vector2(22, 6), Vector2(22, 12), Color("#1a1a1c"))
				_rect(img, 20, 11, 4, 4, Color("#2a2a2c"))
			)
		"red_door":  # 붉은 문 (왼쪽 끝)
			return PlaceholderArt._make(key, 14, 34, func(img: Image) -> void:
				_rect(img, 0, 0, 14, 34, Color("#2a1210"))
				_rect(img, 1, 1, 12, 32, Color("#8a1a16"))
				_rect(img, 2, 2, 4, 29, Color("#a8261e"))
				_rect(img, 8, 2, 4, 29, Color("#a8261e"))
				for y in range(4, 30, 5):
					_rect(img, 3, y, 2, 2, Color("#d84a30"))
					_rect(img, 9, y + 2, 2, 2, Color("#d84a30"))
				_rect(img, 11, 17, 1, 2, Color("#e8c070"))
			)
		"apple":  # 떨어진 작은 황금 사과
			return PlaceholderArt._make(key, 9, 8, func(img: Image) -> void:
				_disc(img, 4.5, 4.5, 3.5, Color("#d8b020"))
				_px(img, 3, 3, Color("#f8e888"))
				_px(img, 5, 0, Color("#3a2a1a"))
			)
		"pillar":  # 쓰러진 돌기둥 토막
			return PlaceholderArt._make(key, 12, 22, func(img: Image) -> void:
				_rect(img, 2, 4, 8, 17, Color("#4a3e3c"))
				_rect(img, 2, 4, 2, 17, Color("#5a4e4a"))
				_rect(img, 1, 19, 10, 3, Color("#3a302e"))
				for k in 4:
					_px(img, 2 + k * 2, 4 - (k % 2), Color("#4a3e3c"))
				_line(img, Vector2(5, 6), Vector2(8, 14), Color("#2a2222"))
				_rect(img, 7, 8, 1, 6, Color("#8a1c18"))
			)
		"stones":
			return PlaceholderArt._make(key, 18, 10, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 800 + variant
				for k in 6:
					var x := rng.randi_range(0, 13)
					var y := rng.randi_range(3, 7)
					_rect(img, x, y, rng.randi_range(3, 5), 3, Color("#4a3e3c"))
					_rect(img, x, y, 3, 1, Color("#5e524e"))
			)
		"slab":  # 금 간 석판 (붉은 문양)
			return PlaceholderArt._make(key, 18, 12, func(img: Image) -> void:
				_rect(img, 1, 3, 16, 8, Color("#3a302e"))
				_rect(img, 1, 3, 16, 1, Color("#5a4e4a"))
				_line(img, Vector2(4, 5), Vector2(13, 9), Color("#8a1c18"))
				_line(img, Vector2(12, 4), Vector2(9, 10), Color("#1a1414"))
			)
	return PlaceholderArt._make("st_none", 1, 1, func(_img: Image) -> void: pass)
