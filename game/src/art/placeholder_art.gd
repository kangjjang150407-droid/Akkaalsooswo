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


## 이상 기본자세 (36x32 캔버스). 실제 그림·공격 동작은 SinnerArt 참고.
static func yi_sang() -> ImageTexture:
	return SinnerArt.yi_sang("idle")


## 파우스트 기본자세 (68x50 캔버스, 츠바이헨더 포함). 실제 그림·공격 동작은 SinnerArt 참고.
static func faust() -> ImageTexture:
	return SinnerArt.faust("idle")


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


## 광기 아이콘: 검은 테두리의 붉은 장미 송이 + 소용돌이 꽃잎 선 + 아래 초록 꽃받침 (n×n, 절차적으로 그림)
static func _rose(img: Image, n: int) -> void:
	var k := n / 12.0
	var c := Vector2(6.4, 5.4) * k
	var r := 4.9 * k
	# 초록 꽃받침·줄기 (왼쪽 아래)
	for y in n:
		for x in n:
			var p := Vector2(x + 0.5, y + 0.5)
			var q := p - Vector2(4.2, 10.0) * k
			if q.length() < 1.9 * k and p.y > c.y + r * 0.55:
				_px(img, x, y, Color("#4aa83a") if q.y < 0.3 * k else Color("#2e7a2a"))
	# 송이: 검은 테두리 → 붉은 → 밝은 붉은 윗면
	for y in n:
		for x in n:
			var p := Vector2(x + 0.5, y + 0.5)
			var d := (p - c) / Vector2(1.0, 0.92)
			var wob := 1.0 + 0.08 * sin(atan2(d.y, d.x) * 5.0)
			var l := d.length() / wob
			if l < r:
				var col := Color("#e0402a")
				if l > r - 1.0 * k:
					col = Color("#1a0c0a")
				elif d.y < -r * 0.35:
					col = Color("#f2603e")
				_px(img, x, y, col)
	# 소용돌이 꽃잎 선 (검은)
	var a := 0.0
	while a < TAU * 1.6:
		var rr := (0.6 + a * 0.55) * k
		var p := c + Vector2(cos(a), sin(a) * 0.9) * rr + Vector2(0.3, -0.4) * k
		_px(img, int(p.x), int(p.y), Color("#1a0c0a"))
		a += 0.35 / maxf(1.0, rr)
	_px(img, int(c.x), int(c.y - 0.5 * k), Color("#1a0c0a"))


## HUD 광기 아이콘 (크게)
static func lunacy_icon(n: int = 16) -> ImageTexture:
	return _make("lunacy_%d" % n, n, n, func(img: Image) -> void: _rose(img, n))


## 아이템 아이콘 (12x12).
static func item_icon(id: String) -> ImageTexture:
	return _make("item_" + id, 12, 12, func(img: Image) -> void:
		match id:
			"ahn":  # 광기: 붉은 장미 (사용자 제공 아이콘을 참고해 새로 그림)
				_rose(img, 12)
			"k_ampoule_item":  # K사 앰플: 흰 병 + 굵은 검은 외곽선 + 연두 띠의 초록 K + 초록 액체 + 흰 뚜껑 (사용자 제공 그림 참고해 새로 그림)
				var ol := Color("#101010")
				_rect(img, 3, 0, 6, 12, ol)
				_rect(img, 4, 1, 4, 2, Color("#f4f4f0"))  # 뚜껑
				_rect(img, 3, 3, 6, 1, ol)
				_rect(img, 4, 4, 4, 7, Color("#e8ece8"))  # 흰 병
				_rect(img, 4, 8, 4, 3, Color("#3ac85a"))  # 초록 액체
				_rect(img, 4, 8, 4, 1, Color("#7af08a"))
				_rect(img, 4, 4, 4, 3, Color("#b8f040"))  # 연두 띠
				_px(img, 5, 4, Color("#1a8a2a")); _px(img, 5, 5, Color("#1a8a2a")); _px(img, 5, 6, Color("#1a8a2a"))  # K
				_px(img, 6, 5, Color("#1a8a2a")); _px(img, 7, 4, Color("#1a8a2a")); _px(img, 7, 6, Color("#1a8a2a"))
				_px(img, 4, 9, Color(1, 1, 1, 0.8))
			"moonstone_low":  # M사 하급 월광석: 매끈하게 금빛으로 빛나지만 흐린 기가 도는 원석
				_disc(img, 6, 6.5, 4.8, Color("#5a4a20"))
				_disc(img, 6, 6.5, 4.0, Color("#c8a040"))
				_disc(img, 5, 5.5, 2.4, Color("#e8c868"))
				_rect(img, 6, 7, 3, 2, Color("#9a8a70"))  # 흐린 얼룩
				_px(img, 3, 8, Color("#9a8a70")); _px(img, 8, 5, Color("#a89878"))
				_px(img, 4, 4, Color("#fff4c0"))
			"moonstone_high":  # M사 최고급 월광석: 더 밝게 빛나고 흐린 기가 드물다
				_disc(img, 6, 6.5, 5.2, Color("#fff0a0", 0.35))
				_disc(img, 6, 6.5, 4.6, Color("#7a6020"))
				_disc(img, 6, 6.5, 3.8, Color("#f0c850"))
				_disc(img, 5, 5.5, 2.4, Color("#fff0a0"))
				_px(img, 8, 8, Color("#c8b890"))
				_px(img, 4, 4, Color(1, 1, 1)); _px(img, 5, 4, Color("#fffbe0"))
				_px(img, 1, 2, Color("#fff4c0")); _px(img, 10, 10, Color("#fff4c0"))
			"h_pill":  # H사 고급 환: 붕대로 감싼 둥근 환
				_disc(img, 6, 6, 4.9, Color("#3a2a1a"))
				_disc(img, 6, 6, 4.1, Color("#8a5a2a"))
				for k in 3:  # 붕대 띠
					_rect(img, 2, 3 + k * 3, 9, 1, Color("#ece4d0"))
				_rect(img, 3, 4, 2, 1, Color("#ece4d0"))
				_px(img, 10, 4, Color("#ece4d0")); _px(img, 11, 5, Color("#d8ccb0"))
				_px(img, 4, 2, Color("#c88a4a"))
			"j_veil":  # J사 장막: 접힌 반투명 장막 천
				for x in range(1, 11):
					var wave := int(round(sin(x * 1.1) * 1.0))
					_rect(img, x, 2 + wave, 1, 8, Color("#8a9ab8", 0.55 + 0.25 * float(x % 2)))
				_rect(img, 1, 1, 10, 1, Color("#3a3a4a"))
				_px(img, 1, 0, Color("#c8b060")); _px(img, 10, 0, Color("#c8b060"))
				_px(img, 3, 5, Color("#dce4f4")); _px(img, 7, 6, Color("#dce4f4"))
			"n_can":  # N사 경험 통조림
				_rect(img, 2, 2, 8, 9, Color("#202020"))
				_rect(img, 3, 3, 6, 7, Color("#a8acb0"))
				_rect(img, 3, 5, 6, 3, Color("#c84a2a"))
				_px(img, 5, 6, Color("#f0e0b0")); _px(img, 6, 6, Color("#f0e0b0"))
				_rect(img, 3, 2, 6, 1, Color("#d8dce0"))
				_px(img, 4, 3, Color(1, 1, 1))
			"q_rune_atk":  # Q사 공격 강화 괴문자: 붉게 빛나는 뒤틀린 글자 판
				_rect(img, 1, 1, 10, 10, Color("#1a1014"))
				_rect(img, 2, 2, 8, 8, Color("#3a1a20"))
				for q: Vector2i in [Vector2i(3, 3), Vector2i(4, 4), Vector2i(5, 5), Vector2i(6, 4), Vector2i(7, 3), Vector2i(5, 6), Vector2i(5, 7), Vector2i(4, 8), Vector2i(6, 8), Vector2i(8, 6)]:
					_px(img, q.x, q.y, Color("#ff4a3a"))
				_px(img, 5, 5, Color("#ffd0a0"))
			"q_rune_def":  # Q사 방어 강화 괴문자: 푸르게 빛나는 뒤틀린 글자 판
				_rect(img, 1, 1, 10, 10, Color("#10141a"))
				_rect(img, 2, 2, 8, 8, Color("#1a2a3a"))
				for q: Vector2i in [Vector2i(3, 4), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 4), Vector2i(7, 5), Vector2i(5, 5), Vector2i(3, 6), Vector2i(4, 7), Vector2i(5, 8), Vector2i(6, 7), Vector2i(7, 6)]:
					_px(img, q.x, q.y, Color("#4ac8ff"))
				_px(img, 5, 5, Color("#d0f0ff"))
			"r_suit":  # R사 파워드 아머 슈트: 검은 전투복 + 붉은 띠 (R사 인격 복장 참고, 새로 그림)
				_rect(img, 3, 1, 6, 10, Color("#1a1a20"))
				_rect(img, 1, 2, 2, 6, Color("#24242c")); _rect(img, 9, 2, 2, 6, Color("#24242c"))
				_rect(img, 4, 2, 4, 3, Color("#3a3a46"))
				_rect(img, 3, 6, 6, 1, Color("#c82a2a"))
				_rect(img, 5, 1, 2, 1, Color("#0a0a0e"))
				_px(img, 4, 3, Color("#6a6a7a"))
			"s_brigandine":  # S사 두정갑: 천 위에 박힌 징
				_rect(img, 2, 1, 8, 10, Color("#4a2a1a"))
				_rect(img, 3, 2, 6, 8, Color("#7a3a22"))
				for y in [3, 5, 7, 9]:
					for x in [3, 5, 7]:
						_px(img, x + (1 if y % 4 == 1 else 0), y - 1, Color("#e0d0a0"))
				_rect(img, 5, 1, 2, 2, Color("#2a1a10"))
			"t_golden":  # T사 골든타임: 금빛 회중시계
				_disc(img, 6, 6.5, 5.0, Color("#6a4a10"))
				_disc(img, 6, 6.5, 4.2, Color("#f0c040"))
				_disc(img, 6, 6.5, 3.2, Color("#fff4d0"))
				_rect(img, 5, 0, 2, 2, Color("#f0c040"))
				_rect(img, 6, 4, 1, 3, Color("#2a1a08")); _rect(img, 6, 6, 2, 1, Color("#2a1a08"))
				_px(img, 4, 4, Color(1, 1, 1))
			"x_club":  # X사 합금 몽둥이: 빛나는 강철 몽둥이
				for k in 8:
					_px(img, 1 + k, 10 - k, Color("#5a6068"))
					_px(img, 2 + k, 10 - k, Color("#9aa4b0"))
				_disc(img, 9, 2.5, 2.6, Color("#c8e0f8"))
				_disc(img, 9, 2.5, 1.6, Color("#f4fbff"))
				_rect(img, 0, 10, 2, 2, Color("#3a2a1a"))
				_px(img, 11, 0, Color("#d8f0ff")); _px(img, 7, 0, Color("#a8d0f8"))
			"ebony_brooch":  # 흑단 브로치: 비스듬한 흰 톱니 테 + 검은 외곽선 + 보라 보석 + 아래 흰 고리 (사용자 제공 아이콘 참고해 새로 그림)
				var ol := Color("#121014")
				var wh := Color("#ece4d8")
				var pu := Color("#8a2aa0")
				for y in range(1, 10):
					for x in range(1, 11):
						if absf((x - 5.5) * 0.8 + (y - 5.0) * 0.6) < 4.6 and absf((y - 5.0) * 0.8 - (x - 5.5) * 0.6) < 3.6:
							_px(img, x, y, ol)
				for y in range(2, 9):
					for x in range(2, 10):
						if absf((x - 5.5) * 0.8 + (y - 5.0) * 0.6) < 3.7 and absf((y - 5.0) * 0.8 - (x - 5.5) * 0.6) < 2.7:
							_px(img, x, y, wh)
				for y in range(3, 8):
					for x in range(3, 9):
						if absf((x - 5.5) * 0.8 + (y - 5.0) * 0.6) < 2.6 and absf((y - 5.0) * 0.8 - (x - 5.5) * 0.6) < 1.7:
							_px(img, x, y, pu)
				_px(img, 6, 4, Color("#e8a8f0"))
				_px(img, 5, 6, Color("#4a1058"))
				_px(img, 0, 2, wh); _px(img, 11, 3, wh); _px(img, 10, 9, wh); _px(img, 1, 8, wh)
				_px(img, 3, 10, ol); _px(img, 4, 10, wh); _px(img, 4, 11, ol)
			"awe":  # 경외심: 검은 외곽선의 뾰족뾰족한 금빛 가시 가면, 붉은 눈 넷 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#100a06"), "G": Color("#d8a030"), "Y": Color("#f8d870"), "B": Color("#7a5418"), "R": Color("#e01818")}
				var mask := ["O   O  O   O", "GO OGOOGO OG", "OGOGYGGYGOGO", " OGYGBBGYGO ", "OGRGBGGBGRGO", "GYOGGOOGGOYG", "OGGRGBBGRGGO", " OYGGBBGGYO ", "  OGBOOBGO  ", " OG O  O GO ", " O        O ", "            "]
				for y in mask.size():
					var row: String = mask[y]
					for x in row.length():
						var ch := row[x]
						if pal.has(ch):
							_px(img, x, y, pal[ch])
			"bio_venom_vial":  # 생체 맹독 바이알: 검은 외곽선의 길쭉한 유리병, 초록 액체 속 어두운 초록 벌레들, 흰 유리 반사 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#101410"), "C": Color("#4a4a52"), "G": Color("#d8f0e0"), "L": Color("#6ae03a"), "M": Color("#3aa02a"), "W": Color("#1a3a10"), "H": Color("#f4fff0")}
				var vial := ["   OOOO   ", "   OCCO   ", "   OGGO   ", "  OGHGGO  ", "  OHGGGO  ", "  OHLLLO  ", "  OLMWLO  ", "  OWLMWO  ", "  OLWWMO  ", "  OMLWLO  ", "  OWMLWO  ", "   OOOO   "]
				for y in vial.size():
					var row: String = vial[y]
					for x in row.length():
						var ch := row[x]
						if pal.has(ch):
							_px(img, x + 1, y, pal[ch])
			"trapped_maggots":  # 갇힌 구더기: 검은 마름모 마개 + 노란 액체 병 + 둥글게 말린 검은 구더기 (사용자 제공 아이콘 참고해 새로 그림)
				var ol := Color("#121014")
				_px(img, 6, 0, Color("#5a5a66")); _px(img, 5, 1, ol); _px(img, 6, 1, Color("#3a3a46")); _px(img, 7, 1, ol)
				_rect(img, 5, 2, 3, 2, Color("#8a5a30"))
				_rect(img, 4, 2, 1, 2, ol); _rect(img, 8, 2, 1, 2, ol)
				_disc(img, 6, 7.5, 4.6, ol)
				_disc(img, 6, 7.5, 3.7, Color("#e8e0c8"))
				_rect(img, 3, 7, 7, 4, Color("#d8b828"))
				_rect(img, 3, 6, 7, 1, Color("#f0d860"))
				var gd := Color("#3a2a10")
				var gl := Color("#f4e8c0")
				for q: Vector2i in [Vector2i(4, 6), Vector2i(3, 7), Vector2i(3, 8), Vector2i(4, 9), Vector2i(5, 10), Vector2i(6, 10), Vector2i(7, 9), Vector2i(8, 8)]:
					_px(img, q.x, q.y, gd)
				for q: Vector2i in [Vector2i(5, 6), Vector2i(4, 7), Vector2i(4, 8), Vector2i(5, 9), Vector2i(6, 9), Vector2i(7, 8)]:
					_px(img, q.x, q.y, gl)
				_px(img, 6, 6, gd)
				_px(img, 3, 5, Color(1, 1, 1))
			"haunted_shoes":  # 귀신 들린 신발: 검은 외곽선의 분홍 메리제인 구두 두 짝 (발등 끈·어두운 신발 안쪽, 사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#121014"), "P": Color("#d0287a"), "H": Color("#f070b0"), "D": Color("#3a0a20")}
				var shoe := [" OOOO   ", "ODPDDO  ", "OHPPPPOO", "OPPPPPPO", " OOOOOOO"]
				for o: Vector2i in [Vector2i(0, 1), Vector2i(4, 6)]:
					for y in shoe.size():
						var row: String = shoe[y]
						for x in row.length():
							var ch := row[x]
							if pal.has(ch):
								_px(img, o.x + x, o.y + y, pal[ch])
			"frozen_cry":  # 얼어붙은 아우성: 검은 외곽선의 뾰족뾰족한 얼음 덩어리, 흰·하늘·푸른 결 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#101420"), "W": Color("#e8f6ff"), "L": Color("#8ad0f0"), "B": Color("#3a8ad0"), "N": Color("#1e4a8a")}
				var ice := ["     O      ", " O  OWO  O  ", " OOOWLWOOW O", "OWLWLBLWLWO ", " OLWBLWBLO  ", "OWBLNBLBLWO ", " OLBNLBNBLO ", "OWLNBNLNBLO ", " ONBLNBLNO  ", "  OBNOBNBO  ", "  O NO ONO  ", "     O   O  "]
				for y in ice.size():
					var row: String = ice[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
			"frost_trace":  # 서릿발 자국: 검은 외곽선의 울퉁불퉁한 검회색 돌, 밝은 회색 서리 결 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#0c0c10"), "D": Color("#2a2a30"), "G": Color("#4a4a52"), "L": Color("#b8b8c0"), "W": Color("#e0e0e8")}
				var rock := ["  OOOOO     ", " ODGDLGOOO  ", "OGDLWLDGDO  ", "ODGDLGDLGOO ", "OGLDGDLWLDO ", "ODWLDGDLDGO ", " OGDLGLDGLDO", " ODGDWLGDGO ", "  OLDGDLDGO ", "  OODGLDOO  ", "    OOOO    "]
				for y in rock.size():
					var row: String = rock[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y + 1, pal[row[x]])
			"order_made":  # 오더메이드: 위 손잡이 + 주황 뚜껑·청록 몸통의 가방, 흰 꼬리표, 오른쪽 붉은 줄 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#100c0c"), "B": Color("#6a4a2a"), "Y": Color("#e0a030"), "y": Color("#a86a18"), "T": Color("#2aa8a0"), "t": Color("#1a6a68"), "W": Color("#e8e4d8"), "R": Color("#b02828")}
				var bag := ["   OBBBBO   ", "   B    B   ", " OOOOOOOOO  ", " OYYYYYYYORR", " OYyWWyYYO  ", " OYYWWYYYORR", " OOOOOOOOO  ", " OTTTTTTTORR", " OTtTTTtTO  ", " OTTTTTTTORR", " OOOOOOOOO  "]
				for y in bag.size():
					var row: String = bag[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
			"nail_book":  # 못과 망치의 책: 검은 외곽선의 회색 책 표지에 엇갈린 망치·못, 왼쪽 붉은 책갈피 끈 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#100e10"), "G": Color("#8a8890"), "g": Color("#5a5860"), "L": Color("#c8c6cc"), "R": Color("#b01818"), "K": Color("#1c1a1e")}
				var book := ["OOOOOOOOOOO ", "ORGGGGGGGGOO", "ORGKGGGGKGOL", "ORGGKGGKGGOL", "ORgGGKKGGGOL", "ORGGGKKGGGOL", "ORGGKGGKGGOL", "ORgKGGGGKGOL", "ORGGGGGGGgOL", "ORGgGGgGGGOL", "OOOOOOOOOOOL", " LLLLLLLLLL "]
				for y in book.size():
					var row: String = book[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
				_rect(img, 3, 2, 2, 1, Color("#1c1a1e"))  # 망치 머리
				_rect(img, 8, 6, 1, 2, Color("#d8d8de"))  # 못 머리 빛
			"impurity":  # 불결함: 못이 여러 개 박힌 검회색 덩어리 + 둥근 고리 눈·이빨 줄 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#0c0c0e"), "D": Color("#2a2a2e"), "G": Color("#4a4a50"), "N": Color("#a8a8b0"), "W": Color("#e0e0e4")}
				var lump := ["      N  NN ", "     NO NO  ", "  OOOONOOO  ", " ODGDDNDGDO ", "NNDGGDDGDO  ", " ODDOWODGDO ", " OGDWOWDDGO ", " ODDOWODGDNN", " OGDDDDDDDO ", " OWOWOWOWO  ", "  ODDDDDO   ", "   OOOOO    "]
				for y in lump.size():
					var row: String = lump[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
			"completeness":  # 완전함: 갈색 양장 책, 표지에 원 안의 팔 벌린 사람 그림과 제목 줄, 오른쪽 아래 종이 단면 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#1a120c"), "B": Color("#7a5a3a"), "b": Color("#5a4028"), "C": Color("#a88a62"), "K": Color("#2a1c12"), "P": Color("#e8dcc0")}
				var book := ["OOOOOOOOOO  ", "ObCCCCCCCCO ", "ObCCKKKKCCOO", "ObCKCCKCKCOP", "ObCCKKKKCCOP", "ObCKCKKCKCOP", "ObCCKCCKCCOP", "ObCCCKKCCCOP", "ObCKKKKKKCOP", "ObCCCCCCCCOP", "OOOOOOOOOOOP", " PPPPPPPPPP "]
				for y in book.size():
					var row: String = book[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
			"broken_glasses":  # 깨진 안경: 검은 테의 둥근 안경 두 알, 회색 렌즈에 금 간 흰 선 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"O": Color("#1a1a1e"), "G": Color("#9a9aa4"), "W": Color("#f0f0f4"), "D": Color("#6a6a74")}
				var gl := ["            ", "O           ", " O          ", "  OOOO  OOOO", " OGWGGOOGGGO", " OWGWGO OGWO", " OGGWGO OWGO", " OGWDGO OGGO", "  OOOO  OOOO", "            ", "            ", "            "]
				for y in gl.size():
					var row: String = gl[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y + 1, pal[row[x]])
			"ginger_branch":  # 생강꽃 가지: 왼쪽 아래 검은 가지 끝에 노란 꽃송이 덩어리, 흩어진 노란 점 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"Y": Color("#f0c818"), "y": Color("#c89010"), "L": Color("#fff0a0"), "K": Color("#141010")}
				var fl := ["  Y   Y  Y  ", "    YYYYY Y ", " Y YLYyYYY  ", "  YYYLYYLYY ", "  YyYYYyYYY ", "Y YYLYYLYYY ", "  YYYyYYYyY ", "   YYYYKYY  ", "  KKYYKYY Y ", " KK  YY     ", "KK          ", "K           "]
				for y in fl.size():
					var row: String = fl[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
			"ginger_letter":  # 생강꽃, 안경 그리고 전해진 편지: 노란 생강꽃 덤불 위에 둥근 안경, 오른쪽 위로 펼친 회색 편지 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"Y": Color("#f0c818"), "y": Color("#b88a10"), "O": Color("#141214"), "G": Color("#8a8a92"), "P": Color("#c8c4b8"), "p": Color("#8a867a"), "K": Color("#2a2a30")}
				var art := ["     OOOOOO ", "    OPpPPPPO", "   OPPPpPPpO", "  OPpPPPPPO ", " OOOOOPPpPO ", "OGKO OGKOPO ", "OKGOOOKGOO  ", " OOYYYOOYY  ", " YYYyYYYyYY ", "YYyYYYYYYyY ", " YYYYyYYYY  ", "  YY YY Y   "]
				for y in art.size():
					var row: String = art[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
			"burning_fate":  # 불타는 운명: 주황 불꽃 고리에 둘러싸인 돌 원반, 안쪽 별 무늬와 웃는 얼굴 (사용자 제공 아이콘 참고해 새로 그림)
				var pal := {"F": Color("#ff8a2a"), "f": Color("#c84a10"), "S": Color("#6a625a"), "s": Color("#4a443e"), "L": Color("#9a928a"), "K": Color("#1a1614")}
				var art := ["   fFFFFf   ", "  FfssssfF  ", " FsSSLLSSsF ", "fsSLLSSLLSsf", "FsSLKLLKLSsF", "FsLLLLLLLLsF", "FsSLKKKKLSsF", "FsSSLKKLSSsF", "fsSLSLLSLSsf", " FsSSLLSSsF ", "  FfssssfF  ", "   fFFFFf   "]
				for y in art.size():
					var row: String = art[y]
					for x in row.length():
						if pal.has(row[x]):
							_px(img, x, y, pal[row[x]])
			_:
				_rect(img, 2, 2, 8, 8, Color("#7a7a90"))
	)


## E.G.O 기프트 아이콘 (12x12). 소망력은 피부 위 먹선 문신 모양, 나머지는 색 구슬.
static func gift_icon(id: String) -> ImageTexture:
	return _make("gift_" + id, 12, 12, func(img: Image) -> void:
		if id == "wishing_power":
			var ink := Color("#1c1a24")
			var red := Color("#b02a2a")
			_disc(img, 6, 6, 5.8, Color("#d9b79a"))
			# 가운데 마름모 + 양옆으로 휘는 덩굴 먹선
			for k in 3:
				_px(img, 6 - k, 3 + k, ink); _px(img, 6 + k, 3 + k, ink)
				_px(img, 6 - k, 8 - k + 1, ink); _px(img, 6 + k, 8 - k + 1, ink)
			_px(img, 6, 6, red); _px(img, 6, 5, red); _px(img, 5, 6, red); _px(img, 7, 6, red)
			_px(img, 1, 4, ink); _px(img, 2, 3, ink); _px(img, 1, 8, ink); _px(img, 2, 9, ink)
			_px(img, 10, 4, ink); _px(img, 9, 3, ink); _px(img, 10, 8, ink); _px(img, 9, 9, ink)
			_px(img, 6, 1, ink); _px(img, 6, 10, ink)
			return
		if id == "ash_coat":  # 잿빛 코트 (사용자 제공 그림 참고): 접어 놓은 검은 트렌치코트 — 넓은 옷깃, 허리띠·버클, 회색 단추 두 줄, 오른쪽 소매
			var ink := Color("#050506")
			var coat := Color("#1c1c20")
			var hi := Color("#3a3a42")
			var btn := Color("#b8bcc4")
			var rows := [".KKKK..KKKK.", "KcchKKKKhccK", "KccchKKhcccK", "KcbcchhccbcK",
				"KcccccKccccK", ".KccccKcccK.", ".KhhhbghhhK.", ".KccccKcccK.",
				"KcbcccKccbcK", "KcccccKccccK", "KcbcccKccbcK", "KKKKKKKKKKKK"]
			var pal := {"K": ink, "c": coat, "h": hi, "b": btn, "g": Color("#6a6e76")}
			for y in rows.size():  # 어깨 넓고 허리띠로 조인 실루엣, V자 옷깃, 단추 두 줄
				var row: String = rows[y]
				for x in row.length():
					if pal.has(row[x]):
						_px(img, x, y, pal[row[x]])
			return
		if _burn_gift_icon(img, id):
			return
		var cols := {"sharp_spring": "#c8a040", "thick_coat": "#5a4a3a", "bloodthirst": "#a01818",
			"quick_steps": "#50a0d0", "quick_hands": "#d08040", "rewound": "#8a6ac4", "spare_change": "#c9a227"}
		var c := Color(str(cols.get(id, "#7a7a90")))
		_disc(img, 6, 6, 5, c.darkened(0.4))
		_disc(img, 6, 6, 3.8, c)
		_px(img, 4, 4, c.lightened(0.5))
	)


## 화상 기프트 5종 아이콘 (12x12, 사용자 지정 기프트. 모양은 게임 오리지널)
static func _burn_gift_icon(img: Image, id: String) -> bool:
	var dark := Color("#2a0c0c")
	var fire := Color("#ff6a20")
	var hot := Color("#ffd060")
	match id:
		"eternal_bonfire":  # 장작 두 개 위로 솟는 불길
			for x in range(2, 10):
				_px(img, x, 10 - (x - 2) / 4, Color("#6a3a1a")); _px(img, x, 8 + (x - 2) / 4, Color("#4a2810"))
			for y in range(2, 9):
				var w := (y - 2) / 2
				for x in range(6 - w, 7 + w):
					_px(img, x, y, fire if absi(x - 6) == w else hot)
			_px(img, 6, 1, fire)
		"flame_shard":  # 비스듬히 깨진 불꽃 결정 조각 두 개
			for y in range(1, 11):
				var w := int(minf(y - 1, 10 - y) * 0.7)
				var cx := 4 + y / 3
				for x in range(cx - w, cx + w + 1):
					_px(img, x, y, fire if absi(x - cx) == w else (hot if x < cx else Color("#ff9a3a")))
			for y in range(6, 11):
				_px(img, 10, y, fire if y in [6, 10] else hot)
				_px(img, 9, y, fire if y > 7 else Color(0, 0, 0, 0))
		"ash_to_ash":  # 잿더미와 꺼지지 않은 불씨
			_disc(img, 6, 9, 4.2, Color("#5a5450"))
			_disc(img, 6, 9, 2.6, Color("#7a726a"))
			_px(img, 5, 8, fire); _px(img, 7, 9, hot); _px(img, 6, 7, fire)
			_px(img, 4, 4, Color("#9a928a")); _px(img, 8, 3, Color("#8a827a")); _px(img, 6, 2, Color("#aaa29a"))
		"hell_butterfly":  # 검붉은 날개에 불꽃 테를 두른 나비
			for side: int in [-1, 1]:
				_disc(img, 6 + side * 3, 4, 2.6, dark); _disc(img, 6 + side * 2, 8, 2.0, dark)
				_px(img, 6 + side * 4, 2, fire); _px(img, 6 + side * 5, 4, fire); _px(img, 6 + side * 3, 10, fire)
				_px(img, 6 + side * 3, 4, Color("#c02a1a"))
			for y in range(3, 10):
				_px(img, 6, y, hot)
		"karma_shard":  # 어두운 유리 조각 안에서 타오르는 업화
			for y in range(1, 11):
				var w := int(minf(y, 11 - y) * 0.75)
				for x in range(6 - w, 7 + w):
					_px(img, x, y, dark if absi(x - 6) == w else Color("#7a1810"))
			for y in range(4, 9):
				_px(img, 6, y, hot if y in [6, 7] else fire)
			_px(img, 5, 6, fire); _px(img, 7, 6, fire); _px(img, 5, 8, fire); _px(img, 7, 7, fire); _px(img, 4, 7, Color("#c03018")); _px(img, 8, 7, Color("#c03018"))
		"scorch_plume":  # 불붙은 깃털
			for y in range(1, 11):
				_px(img, 3 + y * 6 / 10, y, Color("#ffe0a0"))  # 깃대
				var w := mini(y, 11 - y) / 2 + 1
				for k in range(1, w + 1):
					_px(img, 3 + y * 6 / 10 + k, y - 1, fire if k == w else hot)
					_px(img, 3 + y * 6 / 10 - k, y + 1, Color("#c03018") if k == w else fire)
		"polarized":  # 한쪽은 밝고 한쪽은 어두운 렌즈 + 지나가는 빛줄기
			_disc(img, 6, 6, 4.6, Color("#3a2a20"))
			for y in range(1, 12):
				for x in range(1, 12):
					if Vector2(x - 6, y - 6).length() <= 4.2 and x + y < 12:
						_px(img, x, y, Color("#ffd890"))
			for i in 11:
				_px(img, i, 6 + (i - 5) / 3, fire)
		"glow_flower":  # 빛나는 꽃잎 다섯 장
			for k in 5:
				var a := TAU * k / 5.0 - PI / 2.0
				_disc(img, 6 + cos(a) * 3.2, 6 + sin(a) * 3.2, 1.8, Color("#ffcf6a"))
			_disc(img, 6, 6, 1.6, fire)
			_px(img, 6, 6, Color("#fff4c0"))
		_:
			return false
	return true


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
