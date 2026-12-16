class_name NpcArt
extends RefCounted
## NPC·버스 임시 픽셀 아트 (코드로 그림, 원작 이미지 추출 아님). 사용자 제공 공식 일러스트 참고.
## 베르길리우스, 카론, 메피스토펠레스(버스) 외관.

const CLEAR := Color(0, 0, 0, 0)


static func _r(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w > 0 and h > 0:
		img.fill_rect(Rect2i(x, y, w, h), c)


static func _p(img: Image, x: int, y: int, c: Color) -> void:
	PlaceholderArt._px(img, x, y, c)


static func _ln(img: Image, a: Vector2, b: Vector2, c: Color) -> void:
	SinnerArt._line(img, a, b, c)


static func frames(key: String) -> SpriteFrames:
	var sf := CharFrames._new_frames()
	var texs: Array = []
	for k in 2:
		var img: Image
		match key:
			"charon":
				img = _charon(k)
			_:
				img = _vergilius(k)
		texs.append(CharFrames._tex(img))
	CharFrames._add(sf, "idle", 2.0, true, texs)
	return sf


## 베르길리우스 (24x40): 큰 키, 흐트러진 검은 머리, 창백한 피부와 붉은 눈, 한쪽 귀걸이,
## 짙은 줄무늬 정장 재킷과 검은 셔츠·조끼, 가슴 배지, 은색 버클, 긴 바지, 검은 구두. 왼손은 주머니에.
static func _vergilius(frame: int) -> Image:
	var img := Image.create(24, 40, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	var ox := 2
	var suit := Color("#2e302c")
	var stripe := Color("#46483f")
	var shirt := Color("#161816")
	var skin := Color("#d8d4cc")
	var hair := Color("#1a1c1c")
	var pants := Color("#262622")
	# 구두
	_r(img, ox + 5, 38, 4, 2, Color("#0e0e0e"))
	_r(img, ox + 11, 38, 4, 2, Color("#0e0e0e"))
	# 긴 바지
	_r(img, ox + 6, 22, 8, 16, pants)
	_r(img, ox + 9, 26, 2, 12, CLEAR)
	_r(img, ox + 7, 24, 1, 13, Color("#34342e"))
	_r(img, ox + 12, 24, 1, 13, Color("#34342e"))
	# 재킷 (줄무늬)
	_r(img, ox + 4, 11, 12, 13, suit)
	for x in range(ox + 4, ox + 16, 2):
		_r(img, x, 11, 1, 13, stripe)
	# 안쪽 검은 셔츠·조끼, 은색 버클
	_r(img, ox + 8, 11, 4, 11, shirt)
	_r(img, ox + 8, 21, 4, 1, Color("#3a3a36"))
	_p(img, ox + 10, 21, Color("#c8ccc8"))
	_p(img, ox + 9, 11, skin)
	_p(img, ox + 10, 12, skin)
	# 가슴 배지
	_r(img, ox + 13, 13, 2, 2, Color("#a8aca8"))
	_p(img, ox + 13, 13, Color("#2a2a26"))
	# 소매: 왼팔(화면 왼쪽) 주머니에, 오른팔 늘어뜨림
	_r(img, ox + 2, 12, 2, 10, suit)
	_r(img, ox + 2, 12, 1, 10, stripe)
	_r(img, ox + 16, 12, 2, 11, suit)
	_r(img, ox + 17, 12, 1, 11, stripe)
	_r(img, ox + 16, 23, 2, 3, skin)
	# 목, 얼굴
	_r(img, ox + 9, 10, 2, 1, skin)
	_r(img, ox + 7, 4, 6, 6, skin)
	_p(img, ox + 8, 6, Color("#8a1a1a"))
	_p(img, ox + 11, 6, Color("#8a1a1a"))
	_r(img, ox + 9, 8, 2, 1, Color("#b8b4ac"))
	# 흐트러진 검은 머리 (이마를 덮는 앞머리)
	_r(img, ox + 6, 1, 8, 4, hair)
	_r(img, ox + 7, 0, 6, 1, hair)
	_r(img, ox + 6, 5, 1, 4, hair)
	_r(img, ox + 13, 5, 1, 4, hair)
	_r(img, ox + 8, 5, 3, 1, hair)
	_p(img, ox + 9, 2, Color("#2e3230"))
	# 귀걸이
	_p(img, ox + 6, 9, Color("#c8ccc8"))
	_p(img, ox + 6, 10, Color("#c8ccc8"))
	if frame == 1:
		CharFrames._shift(img, Rect2i(0, 0, 24, 11), 0, 1)
	return img


## 카론 (28x40): 바닥까지 내려오는 흰 긴 두 갈래 머리, 꽃 십자 문양의 높은 녹색 모자,
## 흰 메안더 테두리와 흰 꽃 문양 밑단의 짙은 녹색 긴 옷, 허리 벨트, 검은 장갑, 부츠, 큰 노(검은 자루와 넓은 날).
static func _charon(frame: int) -> Image:
	var img := Image.create(28, 40, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	var cx := 14
	var robe := Color("#2e3e34")
	var robe_dk := Color("#22302a")
	var trim := Color("#c8ccc4")
	var hair := Color("#d8dad4")
	var hair_dk := Color("#a8aaa4")
	var skin := Color("#e8e6e0")
	# 큰 노: 검은 자루가 오른쪽 위로, 넓은 날이 왼쪽 아래로 (몸 뒤)
	_ln(img, Vector2(cx - 9, 34), Vector2(cx + 12, 3), Color("#141614"))
	_ln(img, Vector2(cx - 8, 34), Vector2(cx + 13, 3), Color("#1e221e"))
	for k in 9:
		_r(img, cx - 13 + int(k * 0.3), 30 + k, 5, 1, Color("#18201c") if k % 3 else Color("#26302a"))
	# 바닥까지 내려오는 흰 머리 (몸 양옆)
	for side in [-1, 1]:
		var x: int = cx + side * 7
		for y in range(6, 39):
			var sway := int(round(sin(y * 0.18 + frame) * 0.6))
			_p(img, x + sway, y, hair)
			_p(img, x + sway + side, y, hair_dk if y % 4 == 0 else hair)
	# 부츠
	_r(img, cx - 3, 37, 2, 3, Color("#1a1e1a"))
	_r(img, cx + 1, 37, 2, 3, Color("#1a1e1a"))
	# 긴 옷 (밑으로 퍼짐) + 흰 테두리 + 밑단 꽃 문양
	for y in range(13, 37):
		var k := float(y - 13) / 23.0
		var half := int(lerpf(4, 8, k))
		_r(img, cx - half, y, half * 2, 1, robe)
		_p(img, cx - half, y, robe_dk)
	_r(img, cx - 1, 16, 1, 20, trim)
	_r(img, cx - 8, 36, 16, 1, trim)
	for fx in [-6, -2, 3, 6]:
		_p(img, cx + fx, 34, trim)
		_p(img, cx + fx, 35, Color("#e8ece4"))
	# 허리 벨트
	_r(img, cx - 4, 18, 8, 2, Color("#141614"))
	_p(img, cx, 18, Color("#a8aca4"))
	# 소매와 검은 장갑
	_r(img, cx - 6, 13, 2, 8, robe)
	_r(img, cx + 4, 13, 2, 9, robe)
	_r(img, cx + 4, 22, 2, 2, Color("#141614"))
	_p(img, cx - 6, 21, Color("#141614"))
	# 높은 깃 (꽃 문양)
	_r(img, cx - 3, 10, 6, 3, robe_dk)
	_p(img, cx - 2, 11, trim)
	_p(img, cx + 1, 11, trim)
	# 얼굴 (가지런한 흰 앞머리, 반쯤 감은 눈)
	_r(img, cx - 3, 5, 6, 5, skin)
	_r(img, cx - 3, 4, 6, 2, hair)
	_r(img, cx - 4, 4, 1, 6, hair)
	_r(img, cx + 3, 4, 1, 6, hair)
	_p(img, cx - 2, 7, Color("#6a6e6a"))
	_p(img, cx + 1, 7, Color("#6a6e6a"))
	# 높은 녹색 모자 + 꽃 십자 문양
	_r(img, cx - 3, 0, 6, 4, Color("#2e3e34"))
	_r(img, cx - 3, 3, 6, 1, trim)
	_p(img, cx, 1, trim)
	_p(img, cx - 1, 2, trim)
	_p(img, cx + 1, 2, trim)
	if frame == 1:
		CharFrames._shift(img, Rect2i(cx - 5, 0, 10, 13), 0, 1)
	return img


## 메피스토펠레스 (버스) 외관 (112x48): 검은 차체와 붉은 장식, 앞쪽 굴뚝, 큰 창 여러 개, 가운데 노란 'LIMBUS COMPANY' 간판,
## 붉은 앞 범퍼, 바퀴. 오른쪽을 본다. 글자는 작아 읽히지 않고 노란 빛 무늬로 표현한다.
static func bus() -> ImageTexture:
	return PlaceholderArt._make("npc_bus", 112, 48, func(img: Image) -> void:
		var body := Color("#1c1a1c")
		var body_lt := Color("#2e2a2c")
		var red := Color("#8a1818")
		var red_lt := Color("#c02a22")
		# 차체
		_r(img, 4, 10, 104, 30, body)
		_r(img, 4, 10, 104, 1, body_lt)
		_r(img, 20, 6, 86, 5, body)
		_r(img, 20, 6, 86, 1, body_lt)
		# 굴뚝 (앞쪽 = 왼쪽, 그림 기준)
		_r(img, 10, 0, 6, 10, body)
		_r(img, 9, 0, 8, 2, body_lt)
		# 붉은 띠 장식
		_r(img, 26, 14, 80, 2, red)
		_r(img, 26, 14, 80, 1, red_lt)
		_r(img, 4, 32, 104, 2, red)
		# 창 (밝은 회청색)
		for k in 6:
			var x := 48 + k * 9
			_r(img, x, 17, 6, 9, Color("#0e0e10"))
			_r(img, x + 1, 18, 4, 7, Color("#8ea0b0"))
			_r(img, x + 1, 18, 1, 7, Color("#c8d8e4"))
		# 앞문과 앞 창
		_r(img, 30, 17, 8, 15, Color("#141214"))
		_r(img, 31, 18, 2, 12, Color("#5a6a78"))
		_r(img, 35, 18, 2, 12, Color("#5a6a78"))
		_r(img, 12, 16, 4, 8, Color("#5a6a78"))
		# 노란 간판 'LIMBUS COMPANY'
		_r(img, 48, 27, 52, 6, Color("#3a2a10"))
		for x in range(50, 98):
			if x % 3 != 0:
				_p(img, x, 28, Color("#f0c040"))
				_p(img, x, 30, Color("#e8a030") if x % 4 != 0 else Color("#3a2a10"))
				_p(img, x, 31, Color("#d88a20") if x % 5 != 0 else Color("#3a2a10"))
		# 앞 범퍼 (붉은 격자) + 앞등
		for k in 6:
			_r(img, 4 + k * 3, 34, 2, 6, red if k % 2 == 0 else Color("#5a1010"))
		_r(img, 4, 26, 3, 2, Color("#f0a040"))
		_r(img, 104, 26, 3, 2, Color("#f0a040"))
		# 바퀴
		for wx in [26, 90]:
			PlaceholderArt._disc(img, wx, 41, 6.5, Color("#0c0c0e"))
			PlaceholderArt._disc(img, wx, 41, 2.5, Color("#3a3a3e"))
	)


## 버스 안 제작대 (게임 오리지널 설정): 나무 작업대, 바이스, 망치·집게, 고철 조각, 작은 등.
## 도상구축 책상 (게임 오리지널): 작은 탁자 위 펼친 책과 카드 묶음.
static func deck_desk() -> ImageTexture:
	return PlaceholderArt._make("npc_deck_desk", 26, 22, func(img: Image) -> void:
		_r(img, 1, 10, 24, 3, Color("#5a3a24"))
		_r(img, 1, 10, 24, 1, Color("#7a5234"))
		_r(img, 3, 13, 2, 9, Color("#3a2414"))
		_r(img, 21, 13, 2, 9, Color("#3a2414"))
		_r(img, 4, 6, 7, 4, Color("#e8e0cc"))   # 펼친 책
		_r(img, 11, 6, 1, 4, Color("#8a7a5a"))
		_r(img, 12, 6, 7, 4, Color("#ddd4bc"))
		_r(img, 5, 7, 5, 1, Color("#8a8070"))
		_r(img, 13, 8, 5, 1, Color("#8a8070"))
		_r(img, 19, 4, 5, 6, Color("#8a2a2a"))  # 카드 묶음
		_r(img, 20, 3, 5, 6, Color("#c9a227"))
		_r(img, 21, 4, 3, 4, Color("#4a5a78"))
	)


## 거울 상점 거울 (게임 오리지널): 어두운 나무틀 전신 거울, 푸른 거울면, 위에 붉은 장미 장식.
## 단테가 다가가면 MirrorReflection 이 거울면(MIRROR_FACE) 안에 단테를 비춘다.
const MIRROR_FACE := Rect2i(5, 6, 16, 28)
static func mirror_shop() -> ImageTexture:
	return PlaceholderArt._make("npc_mirror_shop", 26, 40, func(img: Image) -> void:
		_r(img, 2, 3, 22, 34, Color("#2a1a14"))   # 틀
		_r(img, 3, 4, 20, 32, Color("#5a3a24"))
		_r(img, 4, 5, 18, 30, Color("#3a2416"))
		_r(img, 5, 6, 16, 28, Color("#16303a"))   # 거울면
		_r(img, 6, 7, 14, 26, Color("#1f4450"))
		for i in 5:  # 옅은 대각선 반사
			_r(img, 15 + i % 2, 9 + i * 2, 1, 2, Color("#5f9aa6"))
		_r(img, 1, 36, 24, 2, Color("#2a1a14"))   # 받침
		_r(img, 3, 38, 3, 2, Color("#1a100c"))
		_r(img, 20, 38, 3, 2, Color("#1a100c"))
		_r(img, 11, 0, 4, 4, Color("#a01828"))    # 장미 장식
		_r(img, 12, 1, 2, 2, Color("#e04050"))
		_r(img, 9, 3, 2, 1, Color("#2a6a2a"))
		_r(img, 15, 3, 2, 1, Color("#2a6a2a"))
	)


static func workbench() -> ImageTexture:
	return PlaceholderArt._make("npc_workbench", 30, 24, func(img: Image) -> void:
		_r(img, 1, 10, 28, 4, Color("#6a4428"))
		_r(img, 1, 10, 28, 1, Color("#8a5a34"))
		_r(img, 2, 14, 3, 10, Color("#4a2e1a"))
		_r(img, 25, 14, 3, 10, Color("#4a2e1a"))
		_r(img, 5, 19, 20, 2, Color("#4a2e1a"))
		_r(img, 3, 6, 5, 4, Color("#5a5e64"))   # 바이스
		_r(img, 4, 4, 1, 2, Color("#8a8e94"))
		_ln(img, Vector2(11, 9), Vector2(17, 6), Color("#7a5a34"))  # 망치
		_r(img, 16, 4, 3, 3, Color("#8a8e94"))
		_r(img, 20, 8, 4, 2, Color("#8a8f96"))  # 고철
		_r(img, 21, 7, 2, 1, Color("#a9aeb5"))
		_r(img, 26, 2, 1, 8, Color("#2a2a2e"))  # 등
		_r(img, 25, 1, 3, 2, Color("#f0c070"))
	)
