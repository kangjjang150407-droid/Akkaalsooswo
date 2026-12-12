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


## 단테 (20x32, 발 위치가 아래 가운데). 사용자 제공 공식 일러스트를 참고해 새로 그린 임시 픽셀 아트.
## 빨간 롱코트 + 노란 테두리, 소매 줄무늬, 검은 셔츠와 빨간 넥타이, 흰 벨트, 빨간 시계 머리와 노란 바늘, 머리 위 불꽃.
## frame 0/1: 불꽃 흔들림 2프레임.
static func dante(frame: int = 0) -> ImageTexture:
	return _make("dante_%d" % frame, 20, 32, func(img: Image) -> void:
		var coat := Color("#8e2a24")
		var coat_dk := Color("#6b1d19")
		var coat_hi := Color("#a8352d")
		var trim := Color("#e0b020")
		var black := Color("#141416")
		var white := Color("#d8d8d8")
		# 신발 (흰 리본)
		_rect(img, 6, 30, 3, 2, Color("#2a2020"))
		_rect(img, 11, 30, 3, 2, Color("#2a2020"))
		_px(img, 7, 30, white)
		_px(img, 12, 30, white)
		# 바지
		_rect(img, 7, 22, 2, 8, black)
		_rect(img, 11, 22, 2, 8, black)
		# 코트 몸판 (발목까지)
		_rect(img, 4, 15, 12, 15, coat)
		_rect(img, 4, 15, 1, 15, coat_dk)
		_rect(img, 15, 15, 1, 15, coat_dk)
		_rect(img, 5, 16, 1, 13, coat_hi)
		# 앞섶 열림: 가운데로 셔츠·바지가 보인다
		_rect(img, 8, 15, 4, 15, black)
		_rect(img, 9, 22, 2, 8, Color("#1c1c20"))
		# 노란 테두리 (앞섶 양쪽 + 아랫단)
		_rect(img, 7, 15, 1, 15, trim)
		_rect(img, 12, 15, 1, 15, trim)
		_rect(img, 4, 29, 4, 1, trim)
		_rect(img, 12, 29, 4, 1, trim)
		# 넥타이, 벨트
		_rect(img, 9, 15, 2, 6, Color("#b8312a"))
		_px(img, 9, 21, Color("#b8312a"))
		_rect(img, 8, 21, 4, 1, white)
		# 소매 (팔은 주머니 쪽으로 내림) + 노란·흰 줄무늬
		_rect(img, 2, 16, 2, 8, coat)
		_rect(img, 16, 16, 2, 8, coat)
		_rect(img, 2, 21, 2, 1, trim)
		_rect(img, 16, 21, 2, 1, trim)
		_rect(img, 2, 22, 2, 1, white)
		_rect(img, 16, 22, 2, 1, white)
		# 어깨
		_rect(img, 3, 15, 14, 2, coat)
		_rect(img, 3, 15, 14, 1, coat_hi)
		# 왼쪽 가슴 번호표 (흰 줄)
		_rect(img, 13, 17, 2, 1, white)
		# 시계 머리: 빨간 테 + 볼트, 어두운 얼굴, 노란 바늘
		_disc(img, 9.5, 9.0, 5.6, Color("#a8231f"))
		_disc(img, 9.5, 9.0, 4.1, Color("#2a1414"))
		for b: Vector2i in [Vector2i(9, 3), Vector2i(14, 8), Vector2i(9, 14), Vector2i(4, 9), Vector2i(13, 5), Vector2i(5, 12)]:
			_px(img, b.x, b.y, Color("#d0453a"))
		var hand := Color("#f2c230")
		_rect(img, 9, 6, 1, 3, hand)       # 분침 (위)
		_px(img, 8, 8, hand)              # 시침 (왼쪽 위)
		_px(img, 7, 7, hand)
		_px(img, 9, 9, hand)
		_px(img, 10, 9, Color("#b08a1a"))
		# 불꽃: 시계 테 바깥, 위쪽~오른쪽 위로 몰려 타오른다 (오른쪽 위로 갈수록 두껍다)
		var rng := RandomNumberGenerator.new()
		rng.seed = 91 + frame * 17
		var cx := 9.5
		var cy := 9.0
		for y in range(0, 12):
			for x in range(2, 20):
				var v := Vector2(x + 0.5 - cx, y + 0.5 - cy)
				var d := v.length()
				var ang := rad_to_deg(v.angle())  # 위쪽 = -90
				if ang < -150.0 or ang > 20.0 or d <= 5.7:
					continue
				var rmax := 6.8 + 4.2 * maxf(0.0, cos(deg_to_rad(ang + 45.0)))
				if d > rmax:
					continue
				var t := (d - 5.7) / (rmax - 5.7)
				if rng.randf() < t * 0.55:
					continue
				var c := Color("#f2c230") if t < 0.35 else (Color("#e07a1f") if t < 0.7 else Color("#2a1a14"))
				_px(img, x, y, c)
		# 흩날리는 불티
		for i in 3:
			_px(img, rng.randi_range(14, 19), rng.randi_range(0, 3), Color("#f2c230") if i % 2 == 0 else Color("#e07a1f"))
	)


## 이상 (20x32). 사용자 제공 공식 일러스트를 참고해 새로 그린 임시 픽셀 아트.
## 흐트러진 검은 머리, 흰 셔츠와 검붉은 넥타이, 검은 조끼, 어깨에 걸친 검은 코트(검붉은 안감·해진 밑단·소매 빨간 띠),
## 벨트, 검은 바지와 구두. 무기: 한 손에 단검 형태의 사인검(양날에 28수 별자리 각인, 한 손 그립), 다른 손에 책.
## (무기 설정은 사용자 제공 정보 기준.)
static func yi_sang() -> ImageTexture:
	return _make("yi_sang", 20, 32, func(img: Image) -> void:
		var coat := Color("#2e2e33")
		var coat_dk := Color("#222226")
		var coat_hi := Color("#45454c")
		var lining := Color("#4a1515")
		var black := Color("#18181c")
		var shirt := Color("#e8e6e0")
		var skin := Color("#e9dcd0")
		var hair := Color("#141418")
		var tie := Color("#7a1f1f")
		var silver := Color("#b8bcc4")
		# 구두 (흰 끈)
		_rect(img, 6, 30, 3, 2, Color("#101012"))
		_rect(img, 11, 30, 3, 2, Color("#101012"))
		_px(img, 7, 30, Color("#8a8a90"))
		_px(img, 12, 30, Color("#8a8a90"))
		# 바지
		_rect(img, 7, 20, 6, 10, black)
		_rect(img, 9, 24, 2, 6, Color(0, 0, 0, 0))
		# 어깨에 걸친 코트: 몸판 양쪽 자락
		_rect(img, 3, 11, 4, 17, coat)
		_rect(img, 13, 11, 4, 17, coat)
		_rect(img, 3, 11, 1, 17, coat_dk)
		_rect(img, 16, 11, 1, 17, coat_dk)
		_rect(img, 4, 12, 1, 14, coat_hi)
		# 안감 (검붉은색)
		_rect(img, 6, 13, 1, 14, lining)
		_rect(img, 13, 13, 1, 14, lining)
		# 해진 밑단
		for t: Vector2i in [Vector2i(3, 27), Vector2i(5, 27), Vector2i(14, 27), Vector2i(16, 27), Vector2i(4, 26), Vector2i(15, 26)]:
			_px(img, t.x, t.y, Color(0, 0, 0, 0))
		_px(img, 6, 27, lining)
		_px(img, 13, 27, lining)
		# 빈 소매 (어깨에서 늘어짐) + 빨간 띠
		_rect(img, 1, 12, 2, 12, coat)
		_rect(img, 17, 12, 2, 12, coat)
		_rect(img, 1, 21, 2, 1, Color("#c0302a"))
		_rect(img, 17, 21, 2, 1, Color("#c0302a"))
		# 어깨선, 옷깃 번호표
		_rect(img, 2, 11, 16, 1, coat_hi)
		_rect(img, 14, 12, 2, 1, Color("#c0302a"))
		# 셔츠 · 조끼 · 넥타이
		_rect(img, 7, 11, 6, 9, shirt)
		_rect(img, 7, 13, 2, 7, Color("#1c1c20"))
		_rect(img, 11, 13, 2, 7, Color("#1c1c20"))
		_rect(img, 9, 11, 2, 7, tie)
		# 벨트 + 버클
		_rect(img, 7, 19, 7, 1, Color("#0e0e10"))
		_px(img, 9, 19, silver)
		_px(img, 11, 19, silver)
		# 양손 (흰 소매 끝 + 손)
		_rect(img, 7, 17, 1, 1, shirt)
		_rect(img, 12, 17, 1, 1, shirt)
		_px(img, 7, 18, skin)
		_px(img, 13, 18, skin)
		# 왼손(화면 왼쪽): 책 — 짙은 표지, 흰 책장 단면, 금색 장식
		var cover := Color("#3a2a24")
		_rect(img, 3, 15, 4, 6, cover)
		_rect(img, 3, 15, 4, 1, Color("#4e3a30"))
		_rect(img, 6, 16, 1, 4, Color("#ddd6c4"))
		_px(img, 4, 17, Color("#c9a84a"))
		_px(img, 4, 18, Color("#c9a84a"))
		_px(img, 3, 20, Color("#241a16"))
		# 오른손(화면 오른쪽): 단검 형태의 사인검 — 한 손 그립, 짧은 가드, 양날 칼날에 별자리 점(금색)
		var blade := Color("#d6dae0")
		var blade_dk := Color("#9aa0a8")
		_rect(img, 13, 16, 1, 2, Color("#1a1a1e"))     # 손잡이 (손에 쥔 부분 위)
		_px(img, 13, 15, Color("#6a5a3a"))              # 폼멜
		_rect(img, 12, 19, 3, 1, Color("#8a7440"))      # 가드
		_rect(img, 12, 20, 3, 6, blade_dk)              # 양날 칼날
		_rect(img, 12, 20, 1, 5, blade)
		_rect(img, 14, 20, 1, 5, blade)
		_px(img, 13, 21, Color("#e0c050"))              # 28수 별자리 각인 (점으로 단순화)
		_px(img, 13, 23, Color("#e0c050"))
		_px(img, 13, 26, blade)                          # 칼끝
		# 목, 얼굴
		_rect(img, 9, 10, 2, 1, skin)
		_rect(img, 7, 4, 6, 6, skin)
		_px(img, 8, 7, Color("#3a3a40"))
		_px(img, 11, 7, Color("#3a3a40"))
		# 흐트러진 검은 머리 (앞머리가 눈썹을 덮음)
		_rect(img, 6, 1, 8, 4, hair)
		_rect(img, 6, 4, 1, 4, hair)
		_rect(img, 13, 4, 1, 3, hair)
		_rect(img, 7, 5, 2, 1, hair)
		_px(img, 10, 5, hair)
		_px(img, 12, 5, hair)
		_px(img, 7, 0, hair)
		_px(img, 10, 0, hair)
		_px(img, 12, 0, hair)
		_px(img, 5, 3, hair)
		_px(img, 14, 2, hair)
		_px(img, 8, 2, Color("#2a2a32"))
	)


## 파우스트 (26x32, 몸은 가운데 20칸 + 오른쪽 아래로 뻗은 대검). 사용자 제공 공식 일러스트를 참고해 새로 그린 임시 픽셀 아트.
## 짧은 은백색 머리, 갈색 골지 터틀넥, 검은 조끼, 어깨에 걸친 검은 코트(검붉은 안감·해진 밑단·소매 빨간 띠),
## 벨트와 사원증, 짙은 회색 바지, 검은 부츠, 비스듬히 든 대검.
static func faust() -> ImageTexture:
	return _make("faust", 26, 32, func(img: Image) -> void:
		var o := 3  # 몸 가로 오프셋 (가운데 정렬)
		var coat := Color("#2e2e33")
		var coat_dk := Color("#222226")
		var coat_hi := Color("#45454c")
		var lining := Color("#4a1515")
		var sweater := Color("#8a7060")
		var sweater_dk := Color("#6e5848")
		var skin := Color("#efe4da")
		var hair := Color("#e6e4e0")
		var hair_dk := Color("#b9b7b4")
		var pants := Color("#22262c")
		# 부츠
		_rect(img, o + 6, 30, 3, 2, Color("#101012"))
		_rect(img, o + 11, 30, 3, 2, Color("#101012"))
		# 바지
		_rect(img, o + 7, 20, 6, 10, pants)
		_rect(img, o + 9, 24, 2, 6, Color(0, 0, 0, 0))
		# 어깨에 걸친 코트
		_rect(img, o + 3, 11, 4, 17, coat)
		_rect(img, o + 13, 11, 4, 17, coat)
		_rect(img, o + 3, 11, 1, 17, coat_dk)
		_rect(img, o + 16, 11, 1, 17, coat_dk)
		_rect(img, o + 4, 12, 1, 14, coat_hi)
		_rect(img, o + 6, 13, 1, 14, lining)
		_rect(img, o + 13, 13, 1, 14, lining)
		for t: Vector2i in [Vector2i(3, 27), Vector2i(5, 27), Vector2i(14, 27), Vector2i(16, 27), Vector2i(4, 26), Vector2i(15, 26)]:
			_px(img, o + t.x, t.y, Color(0, 0, 0, 0))
		_rect(img, o + 1, 12, 2, 12, coat)
		_rect(img, o + 17, 12, 2, 12, coat)
		_rect(img, o + 1, 21, 2, 1, Color("#c0302a"))
		_rect(img, o + 17, 21, 2, 1, Color("#c0302a"))
		_rect(img, o + 2, 11, 16, 1, coat_hi)
		_rect(img, o + 14, 12, 2, 1, Color("#c0302a"))
		# 터틀넥 (골지 줄무늬) + 조끼
		_rect(img, o + 7, 11, 6, 9, sweater)
		for x in [o + 8, o + 10, o + 12]:
			_rect(img, x, 12, 1, 6, sweater_dk)
		_rect(img, o + 8, 10, 4, 1, sweater)  # 높은 목
		_rect(img, o + 7, 13, 1, 7, Color("#1c1c20"))
		_rect(img, o + 12, 13, 1, 7, Color("#1c1c20"))
		# 허리 앞으로 접은 팔 (갈색 소매) + 손
		_rect(img, o + 7, 17, 6, 1, sweater)
		_px(img, o + 7, 18, skin)
		# 벨트 + 사원증
		_rect(img, o + 7, 19, 6, 1, Color("#0e0e10"))
		_px(img, o + 9, 19, Color("#9a9aa0"))
		_rect(img, o + 11, 20, 2, 3, Color("#e8e6e0"))
		_rect(img, o + 11, 20, 2, 1, Color("#c0302a"))
		# 얼굴
		_rect(img, o + 7, 4, 6, 6, skin)
		_px(img, o + 8, 7, Color("#7d8fa0"))
		_px(img, o + 11, 7, Color("#7d8fa0"))
		# 짧은 은백색 단발 (옆머리가 턱선까지, 앞머리는 한쪽으로 넘김)
		_rect(img, o + 6, 1, 8, 3, hair)
		_rect(img, o + 7, 0, 6, 1, hair)
		_rect(img, o + 6, 4, 1, 5, hair)
		_rect(img, o + 13, 4, 1, 5, hair)
		_rect(img, o + 7, 4, 4, 1, hair)
		_px(img, o + 7, 5, hair)
		_px(img, o + 12, 4, hair)
		_px(img, o + 6, 2, hair_dk)
		_px(img, o + 13, 2, hair_dk)
		_px(img, o + 6, 7, hair_dk)
		_px(img, o + 13, 7, hair_dk)
		_px(img, o + 10, 1, hair_dk)
		_px(img, o + 11, 2, hair_dk)
		# 대검: 손잡이(왼쪽 위) → 칼날(오른쪽 아래)
		var hilt := Color("#5a5a62")
		var hilt_dk := Color("#141416")
		_rect(img, 2, 12, 3, 3, hilt_dk)               # 폼멜
		_px(img, 3, 13, hilt)
		for i in 4:
			_px(img, 4 + i, 14 + int(i * 0.9), hilt)    # 손잡이 (밝은 감은 줄)
			_px(img, 4 + i, 15 + int(i * 0.9), hilt_dk)
		_rect(img, 7, 16, 1, 4, hilt_dk)               # 가드
		_px(img, 6, 19, hilt_dk)
		_px(img, 8, 15, hilt_dk)
		_px(img, 7, 17, hilt)
		var from := Vector2(9, 19)
		var to := Vector2(25, 31)
		var steps := 16
		for i in range(1, steps + 1):
			var pnt := from.lerp(to, float(i) / steps)
			var x := int(round(pnt.x))
			var y := int(round(pnt.y))
			_px(img, x, y, Color("#c8ccd2"))
			_px(img, x - 1, y, Color("#eef0f3") if i < steps else Color("#c8ccd2"))
			if i < steps - 1:
				_px(img, x, y + 1, Color("#8a8f96"))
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


## 시계 얼굴 아이콘 (HUD 초상화용, 14x14). 빨간 테 + 노란 바늘 + 불꽃 한 점.
static func clock_icon() -> ImageTexture:
	return _make("clock_icon", 14, 14, func(img: Image) -> void:
		_disc(img, 7, 7.5, 6.2, Color("#a8231f"))
		_disc(img, 7, 7.5, 4.6, Color("#2a1414"))
		_rect(img, 7, 4, 1, 4, Color("#f2c230"))
		_px(img, 6, 6, Color("#f2c230"))
		_px(img, 5, 5, Color("#f2c230"))
		_px(img, 11, 1, Color("#f2c230"))
		_px(img, 12, 0, Color("#e07a1f"))
		_px(img, 10, 1, Color("#e07a1f"))
	)
