class_name PlaceholderArt
extends RefCounted
## 임시 에셋 (최종 에셋 아님).
## 외부 이미지 없이 코드로 그린 플레이스홀더 픽셀 아트다. 6단계에서 실제 픽셀 아트로 교체한다.

const TILE := 16

static var _cache: Dictionary = {}


static func _make(key: String, w: int, h: int, painter: Callable) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	painter.call(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), c)


static func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	for y in range(int(cy - r) - 1, int(cy + r) + 2):
		for x in range(int(cx - r) - 1, int(cx + r) + 2):
			if Vector2(x + 0.5, y + 0.5).distance_to(Vector2(cx, cy)) <= r:
				_px(img, x, y, c)


## 단테 (16x24, 발 위치가 아래 가운데). 시계 머리 + 어두운 코트. 임시 실루엣.
static func dante() -> ImageTexture:
	return _make("dante", 16, 24, func(img: Image) -> void:
		var coat := Color("#24242c")
		var coat_hi := Color("#34343f")
		var leg := Color("#15151a")
		# 다리
		_rect(img, 5, 20, 2, 4, leg)
		_rect(img, 9, 20, 2, 4, leg)
		# 코트
		_rect(img, 4, 11, 8, 10, coat)
		_rect(img, 3, 12, 10, 3, coat)
		_rect(img, 4, 11, 1, 9, coat_hi)
		# 셔츠 깃
		_rect(img, 7, 11, 2, 2, Color("#e8e6df"))
		# 시계 머리
		_disc(img, 8, 6, 5.5, Color("#c9a227"))
		_disc(img, 8, 6, 4.5, Color("#f2efe6"))
		_rect(img, 8, 3, 1, 3, Color("#111111"))
		_rect(img, 8, 6, 3, 1, Color("#111111"))
		_px(img, 8, 6, Color("#b03030"))
	)


## 소환된 수감자 실루엣 (16x24). tint 로 수감자를 구분한다. 임시.
static func sinner_silhouette(key: String, tint: Color) -> ImageTexture:
	return _make("sinner_" + key, 16, 24, func(img: Image) -> void:
		var dark := tint.darkened(0.45)
		_disc(img, 8, 5, 3.5, tint.lightened(0.15))
		_rect(img, 5, 1, 6, 3, dark)  # 머리카락
		_rect(img, 4, 9, 8, 11, tint)
		_rect(img, 3, 10, 10, 3, tint)
		_rect(img, 5, 20, 2, 4, dark)
		_rect(img, 9, 20, 2, 4, dark)
		# 칼날 (오른손)
		_rect(img, 13, 6, 1, 10, Color("#d9dde3"))
		_rect(img, 12, 15, 3, 1, Color("#3a3a3a"))
	)


## 뒷골목 불량배 (16x24). 게임 오리지널 일반 적. 임시.
static func thug() -> ImageTexture:
	return _make("thug", 16, 24, func(img: Image) -> void:
		var hood := Color("#5b5f66")
		var pants := Color("#30343a")
		_rect(img, 5, 19, 2, 5, pants)
		_rect(img, 9, 19, 2, 5, pants)
		_rect(img, 4, 10, 8, 10, hood)
		_rect(img, 3, 11, 10, 3, hood)
		_disc(img, 8, 6, 4, Color("#d8b48c"))
		_rect(img, 4, 3, 8, 2, Color("#a83232"))  # 두건
		_px(img, 6, 6, Color("#111111"))
		_px(img, 9, 6, Color("#111111"))
		# 쇠파이프
		_rect(img, 13, 8, 1, 11, Color("#8a8f96"))
	)


## 타일 아틀라스 (48x16): 0 바닥, 1 벽, 2 상자.
static func tileset_texture() -> ImageTexture:
	return _make("tiles", TILE * 3, TILE, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		# 바닥: 어두운 아스팔트
		_rect(img, 0, 0, 16, 16, Color("#2b2a30"))
		for i in 22:
			var c := Color("#34333a") if rng.randf() < 0.5 else Color("#232228")
			_px(img, rng.randi_range(0, 15), rng.randi_range(0, 15), c)
		_px(img, 3, 11, Color("#1d1c21"))
		_px(img, 4, 12, Color("#1d1c21"))
		_px(img, 5, 12, Color("#1d1c21"))
		# 벽: 어두운 벽돌
		_rect(img, 16, 0, 16, 16, Color("#4a3b3b"))
		for row in 4:
			var y := row * 4
			_rect(img, 16, y, 16, 1, Color("#2a2020"))
			var off := 0 if row % 2 == 0 else 4
			for col in range(off, 16, 8):
				_rect(img, 16 + col, y, 1, 4, Color("#2a2020"))
		_rect(img, 16, 0, 16, 1, Color("#5e4a4a"))
		# 상자
		_rect(img, 32, 0, 16, 16, Color("#2b2a30"))
		_rect(img, 33, 1, 14, 14, Color("#6b4f2e"))
		_rect(img, 33, 1, 14, 2, Color("#80603a"))
		_rect(img, 33, 7, 14, 2, Color("#4e3920"))
		_rect(img, 33, 13, 14, 2, Color("#4e3920"))
	)


## 아이템 아이콘 (12x12).
static func item_icon(id: String) -> ImageTexture:
	return _make("item_" + id, 12, 12, func(img: Image) -> void:
		match id:
			"ahn":
				_disc(img, 6, 6, 5, Color("#c9a227"))
				_disc(img, 6, 6, 3.5, Color("#e2c044"))
				_rect(img, 5, 3, 2, 6, Color("#9a7a18"))
			"scrap_metal":
				_rect(img, 2, 4, 8, 5, Color("#8a8f96"))
				_rect(img, 3, 3, 4, 2, Color("#a9aeb5"))
				_rect(img, 7, 8, 3, 2, Color("#6c7076"))
			"cloth_scrap":
				_rect(img, 2, 2, 8, 8, Color("#b9a98a"))
				_rect(img, 2, 5, 8, 1, Color("#8f8167"))
				_px(img, 9, 9, Color(0, 0, 0, 0))
			"bandage":
				_rect(img, 1, 3, 10, 6, Color("#ece8e0"))
				_rect(img, 5, 3, 2, 6, Color("#c03535"))
				_rect(img, 3, 5, 6, 2, Color("#c03535"))
			"rusty_knife":
				_rect(img, 5, 1, 2, 7, Color("#a39b8f"))
				_rect(img, 5, 1, 1, 7, Color("#c7c0b4"))
				_rect(img, 3, 8, 6, 1, Color("#4a3a2a"))
				_rect(img, 5, 9, 2, 3, Color("#6b4f2e"))
			_:
				_rect(img, 2, 2, 8, 8, Color("#7a7a90"))
	)


## 시계 얼굴 아이콘 (HUD 초상화용, 14x14).
static func clock_icon() -> ImageTexture:
	return _make("clock_icon", 14, 14, func(img: Image) -> void:
		_disc(img, 7, 7, 6.5, Color("#c9a227"))
		_disc(img, 7, 7, 5.2, Color("#f2efe6"))
		_rect(img, 7, 3, 1, 4, Color("#111111"))
		_rect(img, 7, 7, 3, 1, Color("#111111"))
	)
