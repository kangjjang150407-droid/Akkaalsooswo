class_name BackstreetArt
extends RefCounted
## 뒷골목 배경 임시 픽셀 아트 (코드로 그림, 원작 이미지 추출 아님).
## 사용자 제공 뒷골목 배경 그림을 분위기 참고로 삼았다: 비에 젖어 금 간 회색 아스팔트와 물웅덩이,
## 판자·함석으로 지은 판잣집과 기와지붕 집, 청록색으로 빛나는 창, 지붕 위 타이어, 전봇대와 늘어진 전선, 빨래,
## 쓰레기 봉투 더미, 쓰레기통, 수레, 빨간 소화전, 안개 낀 회청색 공기.
## 6단계에서 실제 픽셀 아트로 교체한다.

const T := 16
## 건물이 칸 위로 솟는 높이(px). 3/4 시점에서 건물 뒤쪽 칸에 선 캐릭터를 지붕이 가린다.
const RISE := 14
## 건물 앞면(파사드) 높이(px)
const FACADE := 22

## 타일 번호
enum Tile { ASPHALT, CRACK, PUDDLE, ROAD_LINE, DEBRIS, MANHOLE, RUBBLE, FENCE, ASPHALT_SOLID, ASPHALT_B, ASPHALT_C }
const TILE_COUNT := 11

const ASPHALT := Color("#33373d")
const ASPHALT_LT := Color("#3b4046")
const ASPHALT_DK := Color("#2c3035")
const CRACK_C := Color("#22252a")
const GLOW_TEAL := Color("#5fe0c4")

## 건물 키 → 창(청록 불빛) 사각형 목록 (텍스처 좌표)
static var _windows: Dictionary = {}


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	PlaceholderArt._px(img, x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w <= 0 or h <= 0:
		return
	img.fill_rect(Rect2i(x, y, w, h), c)


static func _speckle(img: Image, r: Rect2i, rng: RandomNumberGenerator, n: int, colors: Array) -> void:
	for i in n:
		_px(img, rng.randi_range(r.position.x, r.end.x - 1), rng.randi_range(r.position.y, r.end.y - 1), colors[rng.randi() % colors.size()])


# ───────────────────────── 바닥 타일 ─────────────────────────

static func _asphalt(img: Image, ox: int, rng: RandomNumberGenerator) -> void:
	_rect(img, ox, 0, T, T, ASPHALT)
	# 반복 무늬가 격자로 보이지 않게 낮은 대비의 잔점만
	_speckle(img, Rect2i(ox, 0, T, T), rng, 26, [ASPHALT_LT, ASPHALT_DK, ASPHALT_DK])


## 타일 아틀라스 (176x16): Tile 순서.
static func tileset() -> ImageTexture:
	return PlaceholderArt._make("bs_tiles", T * TILE_COUNT, T, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for i in [Tile.ASPHALT, Tile.CRACK, Tile.PUDDLE, Tile.ROAD_LINE, Tile.DEBRIS, Tile.MANHOLE, Tile.ASPHALT_SOLID, Tile.ASPHALT_B, Tile.ASPHALT_C]:
			_asphalt(img, i * T, rng)
		# 금 간 아스팔트
		var ox := Tile.CRACK * T
		var p := Vector2i(ox + 2, rng.randi_range(4, 11))
		for k in 14:
			_px(img, p.x, p.y, CRACK_C)
			if rng.randf() < 0.3:
				_px(img, p.x, p.y + (1 if rng.randf() < 0.5 else -1), CRACK_C)
			p.x += 1
			p.y = clampi(p.y + rng.randi_range(-1, 1), 1, 14)
		_px(img, ox + 7, 3, CRACK_C)
		_px(img, ox + 8, 4, CRACK_C)
		# 물웅덩이: 하늘빛이 비치는 밝은 회청색 + 빗방울 동심원
		ox = Tile.PUDDLE * T
		for y in range(3, 14):
			for x in range(1, 15):
				var d := Vector2((x - 7.5) / 6.8, (y - 8.0) / 4.6).length()
				if d < 1.0:
					_px(img, ox + x, y, Color("#434d55") if d < 0.85 else Color("#2b2f34"))
		_rect(img, ox + 4, 6, 4, 1, Color("#5c6872"))
		_rect(img, ox + 9, 10, 2, 1, Color("#56626c"))
		# 차선 (바랜 흰 점선)
		ox = Tile.ROAD_LINE * T
		_rect(img, ox + 2, 7, 10, 2, Color("#7e8286"))
		_speckle(img, Rect2i(ox + 2, 7, 10, 2), rng, 6, [ASPHALT_LT, Color("#5c6064")])
		# 쓰레기·낙엽·종이 조각
		ox = Tile.DEBRIS * T
		_speckle(img, Rect2i(ox + 1, 1, 14, 14), rng, 5, [Color("#6a5038"), Color("#5a4630")])
		_rect(img, ox + 9, 4, 3, 2, Color("#8a8c88"))
		_px(img, ox + 4, 11, Color("#9a9c98"))
		_px(img, ox + 5, 11, Color("#7a7c78"))
		# 맨홀
		ox = Tile.MANHOLE * T
		PlaceholderArt._disc(img, ox + 8, 8, 6.2, Color("#4a4e54"))
		PlaceholderArt._disc(img, ox + 8, 8, 5.2, Color("#2a2d32"))
		for k in range(4, 13, 2):
			_rect(img, ox + 4, k, 9, 1, Color("#383c42"))
		# 잔해 더미 (막힌 칸)
		ox = Tile.RUBBLE * T
		_rect(img, ox, 0, T, T, Color("#2c2f34"))
		for k in 9:
			var c: Color = [Color("#4a4d52"), Color("#55524c"), Color("#3c3f44")][k % 3]
			_rect(img, ox + rng.randi_range(0, 12), rng.randi_range(1, 12), rng.randi_range(2, 4), rng.randi_range(2, 3), c)
		for k in 9:
			_px(img, ox + 2 + k, 12 - k, Color("#5e4c3a"))
			_px(img, ox + 3 + k, 12 - k, Color("#4a3c2e"))
		# 함석 담장 (세로 골, 녹)
		ox = Tile.FENCE * T
		for x in T:
			_rect(img, ox + x, 0, 1, T, Color("#565c62") if x % 2 == 0 else Color("#3e4248"))
		_rect(img, ox, 0, T, 1, Color("#2a2d31"))
		_rect(img, ox, 15, T, 1, Color("#26292d"))
		_speckle(img, Rect2i(ox, 2, T, 12), rng, 9, [Color("#6c4c34"), Color("#5a3e2c")])
		for k in range(1, 15, 3):
			_px(img, ox + k, rng.randi_range(4, 14), Color("#2e3236"))
	)


# ───────────────────────── 건물 ─────────────────────────

static func building_key(wc: int, hc: int, style: int, seed_value: int) -> String:
	return "bs_bld_%d_%d_%d_%d" % [wc, hc, style, seed_value]


## 건물 텍스처 크기 (wc x hc 칸 + RISE).
static func building_size(wc: int, hc: int) -> Vector2i:
	return Vector2i(wc * T, hc * T + RISE)


## 청록 불빛 창 사각형 (텍스처 좌표). building() 을 먼저 불러야 채워진다.
static func building_windows(key: String) -> Array:
	return _windows.get(key, [])


## style 0: 판자 지붕 판잣집(지붕 위 타이어), 1: 기와지붕 + 옥상 난간, 2: 평평한 콘크리트 지붕
static func building(wc: int, hc: int, style: int, seed_value: int) -> ImageTexture:
	var key := building_key(wc, hc, style, seed_value)
	var size := building_size(wc, hc)
	return PlaceholderArt._make(key, size.x, size.y, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var w := size.x
		var fy := size.y - FACADE  # 앞면 윗선
		match style:
			1:
				_roof_tiles(img, w, fy, rng)
			2:
				_roof_flat(img, w, fy, rng)
			_:
				_roof_planks(img, w, fy, rng)
		# 처마: 지붕 끝 밝은 선 + 그 아래 어두운 그늘
		_rect(img, 0, fy - 2, w, 1, Color("#5c5650") if style == 0 else Color("#55595e"))
		_rect(img, 0, fy - 1, w, 2, Color("#1e1f23"))
		_windows[key] = _facade(img, w, fy + 1, FACADE - 1, style, rng)
	)


static func _roof_planks(img: Image, w: int, fy: int, rng: RandomNumberGenerator) -> void:
	_rect(img, 0, 0, w, fy, Color("#4c4640"))
	var x := 0
	while x < w:
		var pw := rng.randi_range(2, 4)
		var tone: Color = [Color("#4f4842"), Color("#58514a"), Color("#443e38"), Color("#5e564e")][rng.randi() % 4]
		var top := rng.randi_range(0, 2)  # 들뜬 판자
		_rect(img, x, top, pw, fy - top, tone)
		_rect(img, x + pw - 1, top, 1, fy - top, Color("#2c2824"))
		if rng.randf() < 0.25:
			_rect(img, x, rng.randi_range(4, maxi(5, fy - 6)), pw - 1, 1, Color("#3a3530"))
		x += pw
	# 군데군데 빠진 판자 구멍, 얹어 둔 함석
	for k in maxi(1, w / 40):
		_rect(img, rng.randi_range(2, w - 6), rng.randi_range(3, maxi(4, fy - 8)), 3, 2, Color("#18161a"))
	if rng.randf() < 0.6:
		var mx := rng.randi_range(0, maxi(0, w - 16))
		var my := rng.randi_range(2, maxi(3, fy - 12))
		for k in 14:
			_rect(img, mx + k, my, 1, 9, Color("#5e646a") if k % 2 == 0 else Color("#474c52"))
	# 지붕 위 타이어 (참고 그림 요소)
	if rng.randf() < 0.65 and fy > 14:
		var tx := rng.randi_range(6, w - 7)
		var ty := rng.randi_range(5, fy - 7)
		PlaceholderArt._disc(img, tx, ty, 4.2, Color("#141416"))
		PlaceholderArt._disc(img, tx, ty, 1.8, Color("#3a3530"))
		_px(img, tx - 2, ty - 3, Color("#2e2e32"))


static func _roof_tiles(img: Image, w: int, fy: int, rng: RandomNumberGenerator) -> void:
	_rect(img, 0, 0, w, fy, Color("#3b3e44"))
	var row := 0
	var y := 5
	while y < fy:
		_rect(img, 0, y, w, 1, Color("#292b30"))
		var off := 0 if row % 2 == 0 else 2
		for x in range(off, w, 4):
			_px(img, x, y - 1, Color("#4e5258"))
			_px(img, x + 1, y - 1, Color("#464a50"))
		y += 3
		row += 1
	_speckle(img, Rect2i(0, 5, w, maxi(1, fy - 5)), rng, w / 3, [Color("#33363b"), Color("#2e3034")])
	# 옥상 난간
	_rect(img, 0, 0, w, 5, Color("#2f3237"))
	_rect(img, 0, 0, w, 1, Color("#141518"))
	for x in range(0, w, 3):
		_rect(img, x, 0, 1, 5, Color("#141518"))
	_rect(img, 0, 4, w, 1, Color("#1c1d20"))


static func _roof_flat(img: Image, w: int, fy: int, rng: RandomNumberGenerator) -> void:
	_rect(img, 0, 0, w, fy, Color("#4a4d52"))
	_speckle(img, Rect2i(2, 2, w - 4, maxi(1, fy - 4)), rng, w, [Color("#42454a"), Color("#52555a"), Color("#3c3f44")])
	# 테두리 난간벽
	_rect(img, 0, 0, w, 2, Color("#5c6065"))
	_rect(img, 0, 0, 2, fy, Color("#565a5f"))
	_rect(img, w - 2, 0, 2, fy, Color("#3e4146"))
	# 물때 얼룩, 환기 박스
	for k in maxi(1, w / 30):
		var sx := rng.randi_range(4, w - 10)
		var sy := rng.randi_range(4, maxi(5, fy - 8))
		_rect(img, sx, sy, rng.randi_range(4, 8), rng.randi_range(2, 4), Color("#3a3d42"))
	if fy > 12:
		var bx := rng.randi_range(4, w - 12)
		_rect(img, bx, 4, 8, 6, Color("#6a6e72"))
		_rect(img, bx, 4, 8, 1, Color("#7c8084"))
		_rect(img, bx, 9, 8, 1, Color("#3a3d40"))


## 건물 앞면. 창(청록 불빛)·문·셔터·실외기·배관·빗물 얼룩. 빛나는 창 사각형 목록을 돌려준다.
static func _facade(img: Image, w: int, y0: int, h: int, style: int, rng: RandomNumberGenerator) -> Array:
	var planks := style == 0 or (style == 1 and rng.randf() < 0.4)
	if planks:
		_rect(img, 0, y0, w, h, Color("#45403b"))
		for y in range(y0, y0 + h, 3):
			_rect(img, 0, y, w, 1, Color("#2c2824"))
			var tone := Color("#4c4640") if (y / 3) % 2 == 0 else Color("#403b36")
			_rect(img, 0, y + 1, w, 2, tone)
		for k in w / 8:
			_rect(img, rng.randi_range(0, w - 1), y0, 1, h, Color("#2e2a26"))
	else:
		_rect(img, 0, y0, w, h, Color("#585c60"))
		_speckle(img, Rect2i(0, y0, w, h), rng, w, [Color("#4e5256"), Color("#62666a")])
	var glows: Array = []
	var x := rng.randi_range(2, 5)
	var door_done := false
	while x < w - 6:
		var roll := rng.randf()
		if not door_done and (roll < 0.3 or x > w - 16):
			# 문 (어두운 나무문 또는 철문)
			_rect(img, x, y0 + h - 14, 8, 14, Color("#1e1c1c"))
			_rect(img, x + 1, y0 + h - 13, 6, 13, Color("#2e2a28") if planks else Color("#3a3e42"))
			_px(img, x + 5, y0 + h - 7, Color("#8a8a80"))
			door_done = true
			x += 11
		elif roll < 0.62:
			# 창: 60%는 청록 불빛, 나머지는 판자로 막았거나 어두움
			var wy := y0 + 3
			_rect(img, x, wy, 8, 7, Color("#1a1c1e"))
			var kind := rng.randf()
			if kind < 0.6:
				_rect(img, x + 1, wy + 1, 6, 5, Color("#2f8f7e"))
				_rect(img, x + 2, wy + 2, 4, 3, Color("#7fe6cc"))
				_rect(img, x + 1, wy + 1, 6, 1, Color("#a8f4e0"))
				_rect(img, x + 4, wy + 1, 1, 5, Color("#1a2a28"))
				glows.append(Rect2i(x, wy, 8, 7))
			elif kind < 0.8:
				_rect(img, x + 1, wy + 1, 6, 5, Color("#141618"))
				for k in 6:
					_px(img, x + 1 + k, wy + 1 + int(k * 0.8), Color("#5a4c3c"))
					_px(img, x + 6 - k, wy + 1 + int(k * 0.8), Color("#4a3e30"))
			else:
				_rect(img, x + 1, wy + 1, 6, 5, Color("#22272b"))
				_px(img, x + 2, wy + 2, Color("#3e464c"))
			x += 11
		elif roll < 0.75 and not planks:
			# 셔터
			var sw := mini(14, w - x - 2)
			_rect(img, x, y0 + h - 15, sw, 15, Color("#6a6e72"))
			for y in range(y0 + h - 15, y0 + h, 2):
				_rect(img, x, y, sw, 1, Color("#4e5256"))
			_rect(img, x, y0 + h - 16, sw, 1, Color("#2a2c30"))
			x += sw + 3
		elif roll < 0.88:
			# 실외기
			_rect(img, x, y0 + h - 9, 8, 7, Color("#8a8e92"))
			_rect(img, x, y0 + h - 9, 8, 1, Color("#a2a6aa"))
			PlaceholderArt._disc(img, x + 4, y0 + h - 5.5, 2.4, Color("#55595d"))
			x += 11
		else:
			x += rng.randi_range(3, 6)
	# 배관, 빗물 얼룩
	if rng.randf() < 0.6:
		var px := rng.randi_range(1, w - 2)
		_rect(img, px, y0, 1, h, Color("#26282c"))
	for k in w / 10:
		var sx := rng.randi_range(0, w - 1)
		_rect(img, sx, y0, 1, rng.randi_range(3, h), img.get_pixel(sx, y0).blend(Color(0, 0, 0, 0.16)))
	_rect(img, 0, y0 + h - 1, w, 1, Color("#1c1d21"))
	return glows


# ───────────────────────── 소품 ─────────────────────────

## 소품 텍스처 (아래 가운데가 바닥에 닿는 기준). 장애물 칸 수는 prop_cells().
static func prop(kind: String, variant: int = 0) -> ImageTexture:
	match kind:
		"trash":
			return PlaceholderArt._make("bs_trash_%d" % variant, 22, 15, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 300 + variant
				for k in 7:
					var cx := rng.randf_range(4, 18)
					var cy := rng.randf_range(6, 11)
					var r := rng.randf_range(2.8, 4.2)
					var c := Color("#1c1e22") if k != 3 else Color("#34373c")
					PlaceholderArt._disc(img, cx, cy, r, c)
					_px(img, int(cx - r * 0.4), int(cy - r * 0.5), Color("#40444c"))
				_px(img, 11, 2, Color("#1c1e22"))
				_px(img, 11, 3, Color("#2a2c30"))
			)
		"dumpster":
			return PlaceholderArt._make("bs_dumpster", 32, 22, func(img: Image) -> void:
				_rect(img, 1, 7, 30, 13, Color("#3b4a45"))
				for x in range(3, 30, 4):
					_rect(img, x, 8, 1, 11, Color("#2c3834"))
				_rect(img, 2, 3, 28, 5, Color("#2f3b37"))
				_rect(img, 4, 2, 24, 1, Color("#2f3b37"))
				_rect(img, 4, 2, 24, 1, Color("#4e5e58"))
				_rect(img, 2, 7, 28, 1, Color("#1e2624"))
				_rect(img, 6, 21, 4, 1, Color("#111214"))
				_rect(img, 22, 21, 4, 1, Color("#111214"))
				for p: Vector2i in [Vector2i(5, 12), Vector2i(20, 16), Vector2i(26, 10)]:
					_rect(img, p.x, p.y, 2, 2, Color("#5a3e2c"))
			)
		"cart":
			return PlaceholderArt._make("bs_cart", 26, 18, func(img: Image) -> void:
				_rect(img, 2, 7, 18, 5, Color("#5a4630"))
				_rect(img, 2, 7, 18, 1, Color("#6e583e"))
				_rect(img, 2, 9, 18, 1, Color("#3e3020"))
				_rect(img, 19, 8, 7, 1, Color("#4a3a28"))
				_rect(img, 19, 10, 7, 1, Color("#4a3a28"))
				PlaceholderArt._disc(img, 8, 13.5, 4.0, Color("#161616"))
				PlaceholderArt._disc(img, 8, 13.5, 1.5, Color("#4a4a4c"))
				PlaceholderArt._disc(img, 12, 4.5, 4.0, Color("#141416"))
				PlaceholderArt._disc(img, 12, 4.5, 1.8, Color("#2c2a28"))
			)
		"tires":
			return PlaceholderArt._make("bs_tires", 14, 13, func(img: Image) -> void:
				for k in 3:
					var y := 10 - k * 3
					_rect(img, 1, y - 2, 12, 4, Color("#141416"))
					_rect(img, 2, y - 2, 10, 1, Color("#2c2c30"))
					_rect(img, 5, y - 1, 4, 1, Color("#202024"))
			)
		"planks":
			return PlaceholderArt._make("bs_planks", 22, 14, func(img: Image) -> void:
				for k in 18:
					_px(img, 2 + k, 11 - int(k * 0.5), Color("#5e5248"))
					_px(img, 2 + k, 12 - int(k * 0.5), Color("#463c34"))
				for k in 16:
					_px(img, 3 + k, 4 + int(k * 0.5), Color("#54483e"))
					_px(img, 3 + k, 5 + int(k * 0.5), Color("#3e352e"))
				_rect(img, 1, 11, 20, 2, Color("#4a4038"))
				_rect(img, 1, 11, 20, 1, Color("#5a5046"))
			)
		"crate":
			return PlaceholderArt._make("bs_crate", 15, 15, func(img: Image) -> void:
				_rect(img, 1, 1, 13, 13, Color("#5a4a3a"))
				_rect(img, 1, 1, 13, 2, Color("#6c5a46"))
				_rect(img, 1, 7, 13, 1, Color("#3e3226"))
				_rect(img, 1, 13, 13, 1, Color("#3a2e22"))
				for k in 11:
					_px(img, 2 + k, 12 - k, Color("#4a3c2e"))
			)
		"hydrant":
			return PlaceholderArt._make("bs_hydrant", 9, 13, func(img: Image) -> void:
				_rect(img, 2, 3, 5, 9, Color("#a82c26"))
				_rect(img, 2, 3, 1, 9, Color("#c8463c"))
				_rect(img, 1, 1, 7, 3, Color("#8a221e"))
				_rect(img, 3, 0, 3, 1, Color("#8a221e"))
				_rect(img, 0, 6, 9, 2, Color("#8a221e"))
				_rect(img, 1, 12, 7, 1, Color("#5a1814"))
			)
		"pole", "pole_lamp":
			var lamp := kind == "pole_lamp"
			return PlaceholderArt._make("bs_" + kind, 22, 64, func(img: Image) -> void:
				var x := 10
				_rect(img, x, 6, 2, 58, Color("#2a2622"))
				_rect(img, x, 6, 1, 58, Color("#3a3430"))
				_rect(img, x - 8, 9, 18, 2, Color("#2a2622"))  # 가로대
				for ix in [x - 8, x - 3, x + 4, x + 9]:
					_px(img, ix, 8, Color("#9a9e9a"))
				_rect(img, x + 2, 18, 4, 7, Color("#3a3d42"))  # 변압기
				_rect(img, x + 2, 18, 4, 1, Color("#50545a"))
				_rect(img, x - 1, 40, 4, 1, Color("#1c1a18"))
				if lamp:
					for k in 8:
						_px(img, x + 2 + k, 15 - int(k * 0.35), Color("#26231f"))
					_rect(img, x + 7, 12, 5, 2, Color("#2e2b27"))
					_rect(img, x + 8, 14, 3, 1, Color("#efe6c0"))
			)
	return PlaceholderArt._make("bs_none", 1, 1, func(_img: Image) -> void: pass)


## 소품이 막는 칸 수 (가로).
static func prop_cells(kind: String) -> int:
	match kind:
		"dumpster", "console": return 2
		"seat_long": return 3
	return 1


## 부드러운 원형 빛 (더하기 합성용).
static func glow() -> ImageTexture:
	return PlaceholderArt._make("bs_glow", 32, 32, func(img: Image) -> void:
		for y in 32:
			for x in 32:
				var d := Vector2(x + 0.5 - 16, y + 0.5 - 16).length() / 16.0
				if d < 1.0:
					var a := pow(1.0 - d, 2.0)
					img.set_pixel(x, y, Color(1, 1, 1, a))
	)
