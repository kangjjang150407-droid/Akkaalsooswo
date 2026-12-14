class_name SinnerArt
extends RefCounted
## 수감자(이상·파우스트·돈키호테·료슈·뫼르소·홍루) 임시 픽셀 아트와 공격 동작 프레임.
## 사용자 제공 공식 일러스트와 사용자 제공 설정을 참고해 코드로 새로 그렸다. 원작 이미지 추출 아님. 6단계에서 교체.
##
## 몸통은 20x32 임시 이미지에 그린 뒤, 무기가 휘둘러질 공간이 있는 큰 캔버스 가운데에 붙인다.
## 캔버스는 몸 중심 기준 좌우 대칭이라 flip_h 를 해도 몸 위치가 그대로다. 발은 캔버스 맨 아래.


## 이상 캔버스 (몸 오프셋 8 → 몸 중심 x=18)
const YI_W := 36
const YI_H := 32
const YI_OX := 8
const YI_OY := 0
## 파우스트 캔버스 (츠바이헨더를 머리 위로 들고 옆으로 휘두를 공간)
const FA_W := 68
const FA_H := 50
const FA_OX := 24
const FA_OY := 18

## 돈키호테 캔버스 (약 2m 주스팅 랜스: 세우면 머리 위로, 찌르면 앞으로 길게)
const DQ_W := 92
const DQ_H := 56
const DQ_OX := 36
const DQ_OY := 24

## 료슈 캔버스 (긴 대태도를 칼집째 머리 뒤로 들었다가 앞으로 휘두를 공간)
const RY_W := 92
const RY_H := 56
const RY_OX := 36
const RY_OY := 24

## 뫼르소 캔버스 (키가 커서 몸이 20x35, 주먹이 앞으로 뻗을 공간)
const ME_W := 48
const ME_H := 36
const ME_OX := 14
const ME_OY := 1

## 홍루 캔버스 (키보다 긴 언월도를 머리 위로 들고, 앞으로 크게 휘두를 공간)
const HL_W := 100
const HL_H := 64
const HL_OX := 40
const HL_OY := 28

## 공격 동작 이름 (프레임 순서)
## 히스클리프: 어깨에 멘 큰 야구방망이를 크게 휘두른다
const HC_W := 88
const HC_H := 58
const HC_OX := 34
const HC_OY := 25

## 이스마엘: 긴 자루 메이스 + 'HEARSE'가 새겨진 타원 방패
const IS_W := 88
const IS_H := 60
const IS_OX := 34
const IS_OY := 26

## 로쟈: 날에 'РАСКО́Л'이 새겨진 큰 도끼 프랑시스카
const RO_W := 88
const RO_H := 60
const RO_OX := 34
const RO_OY := 26

## 싱클레어: 날에 'VOGEL'이 새겨진 거대한 할버드
const SC_W := 108
const SC_H := 62
const SC_OX := 44
const SC_OY := 28

## 오티스: 칼날에 'ΟΥΤΙΣ'가 새겨진 군용 팔카타
const OU_W := 88
const OU_H := 60
const OU_OX := 34
const OU_OY := 26

## 그레고르: 오른팔이 톱니 칼날 같은 벌레 팔
const GR_W := 92
const GR_H := 60
const GR_OX := 36
const GR_OY := 26

const STRIKE_POSES := ["ready", "strike", "follow", "idle"]

static var _cache: Dictionary = {}


static func _cached(key: String, w: int, h: int, painter: Callable) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	painter.call(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _line(img: Image, a: Vector2, b: Vector2, c: Color) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in n + 1:
		var p := a.lerp(b, float(i) / maxf(1.0, n))
		PlaceholderArt._px(img, int(round(p.x)), int(round(p.y)), c)


static func _blend_body(img: Image, body: Image, ox: int, oy: int) -> void:
	img.blend_rect(body, Rect2i(0, 0, body.get_width(), body.get_height()), Vector2i(ox, oy))


# ───────────────────────── 이상 ─────────────────────────

## 이상 몸통 (20x32, 무기·손 제외). 흐트러진 검은 머리, 흰 셔츠와 검붉은 넥타이, 검은 조끼,
## 어깨에 걸친 검은 코트(검붉은 안감·해진 밑단·소매 빨간 띠), 벨트, 검은 바지와 구두.
static func _yi_sang_body() -> Image:
	var img := Image.create(20, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var coat := Color("#2e2e33")
	var coat_dk := Color("#222226")
	var coat_hi := Color("#45454c")
	var lining := Color("#4a1515")
	var black := Color("#18181c")
	var shirt := Color("#e8e6e0")
	var skin := Color("#e9dcd0")
	var hair := Color("#141418")
	var silver := Color("#b8bcc4")
	PlaceholderArt._rect(img, 6, 30, 3, 2, Color("#101012"))
	PlaceholderArt._rect(img, 11, 30, 3, 2, Color("#101012"))
	PlaceholderArt._px(img, 7, 30, Color("#8a8a90"))
	PlaceholderArt._px(img, 12, 30, Color("#8a8a90"))
	PlaceholderArt._rect(img, 7, 20, 6, 10, black)
	PlaceholderArt._rect(img, 9, 24, 2, 6, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 3, 11, 4, 17, coat)
	PlaceholderArt._rect(img, 13, 11, 4, 17, coat)
	PlaceholderArt._rect(img, 3, 11, 1, 17, coat_dk)
	PlaceholderArt._rect(img, 16, 11, 1, 17, coat_dk)
	PlaceholderArt._rect(img, 4, 12, 1, 14, coat_hi)
	PlaceholderArt._rect(img, 6, 13, 1, 14, lining)
	PlaceholderArt._rect(img, 13, 13, 1, 14, lining)
	for t: Vector2i in [Vector2i(3, 27), Vector2i(5, 27), Vector2i(14, 27), Vector2i(16, 27), Vector2i(4, 26), Vector2i(15, 26)]:
		PlaceholderArt._px(img, t.x, t.y, Color(0, 0, 0, 0))
	PlaceholderArt._px(img, 6, 27, lining)
	PlaceholderArt._px(img, 13, 27, lining)
	PlaceholderArt._rect(img, 1, 12, 2, 12, coat)
	PlaceholderArt._rect(img, 17, 12, 2, 12, coat)
	PlaceholderArt._rect(img, 1, 21, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 17, 21, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 2, 11, 16, 1, coat_hi)
	PlaceholderArt._rect(img, 14, 12, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 7, 11, 6, 9, shirt)
	PlaceholderArt._rect(img, 7, 13, 2, 7, Color("#1c1c20"))
	PlaceholderArt._rect(img, 11, 13, 2, 7, Color("#1c1c20"))
	PlaceholderArt._rect(img, 9, 11, 2, 7, Color("#7a1f1f"))
	PlaceholderArt._rect(img, 7, 19, 7, 1, Color("#0e0e10"))
	PlaceholderArt._px(img, 9, 19, silver)
	PlaceholderArt._px(img, 11, 19, silver)
	PlaceholderArt._rect(img, 9, 10, 2, 1, skin)
	PlaceholderArt._rect(img, 7, 4, 6, 6, skin)
	PlaceholderArt._px(img, 8, 7, Color("#3a3a40"))
	PlaceholderArt._px(img, 11, 7, Color("#3a3a40"))
	PlaceholderArt._rect(img, 6, 1, 8, 4, hair)
	PlaceholderArt._rect(img, 6, 4, 1, 4, hair)
	PlaceholderArt._rect(img, 13, 4, 1, 3, hair)
	PlaceholderArt._rect(img, 7, 5, 2, 1, hair)
	PlaceholderArt._px(img, 10, 5, hair)
	PlaceholderArt._px(img, 12, 5, hair)
	for h: Vector2i in [Vector2i(7, 0), Vector2i(10, 0), Vector2i(12, 0), Vector2i(5, 3), Vector2i(14, 2)]:
		PlaceholderArt._px(img, h.x, h.y, hair)
	PlaceholderArt._px(img, 8, 2, Color("#2a2a32"))
	return img


## 책 (닫힘/펼침). pos = 책 왼쪽 위.
static func _book(img: Image, pos: Vector2i, open: bool) -> void:
	var cover := Color("#3a2a24")
	var page := Color("#ddd6c4")
	if open:
		PlaceholderArt._rect(img, pos.x - 1, pos.y + 1, 7, 4, cover)
		PlaceholderArt._rect(img, pos.x, pos.y + 1, 2, 3, page)
		PlaceholderArt._rect(img, pos.x + 3, pos.y + 1, 2, 3, page)
		PlaceholderArt._px(img, pos.x + 2, pos.y + 2, Color("#241a16"))
		PlaceholderArt._px(img, pos.x + 1, pos.y + 2, Color("#9a9080"))
		PlaceholderArt._px(img, pos.x + 4, pos.y + 3, Color("#9a9080"))
	else:
		PlaceholderArt._rect(img, pos.x, pos.y, 4, 6, cover)
		PlaceholderArt._rect(img, pos.x, pos.y, 4, 1, Color("#4e3a30"))
		PlaceholderArt._rect(img, pos.x + 3, pos.y + 1, 1, 4, page)
		PlaceholderArt._px(img, pos.x + 1, pos.y + 2, Color("#c9a84a"))
		PlaceholderArt._px(img, pos.x + 1, pos.y + 3, Color("#c9a84a"))
		PlaceholderArt._px(img, pos.x, pos.y + 5, Color("#241a16"))


## 단검 형태의 사인검 (사용자 제공 설정): 한 손 그립, 짧은 가드, 양날 칼날에 28수 별자리 각인(금색 점으로 단순화).
## hand = 쥔 손 위치, dir = 칼끝 방향.
static func _sain_dagger(img: Image, hand: Vector2, dir: Vector2) -> void:
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var at := func(t: float, s: float) -> Vector2i:
		var p := hand + dir * t + perp * s
		return Vector2i(int(round(p.x)), int(round(p.y)))
	var c: Vector2i
	c = at.call(-2.0, 0.0)
	PlaceholderArt._px(img, c.x, c.y, Color("#6a5a3a"))  # 폼멜
	c = at.call(-1.0, 0.0)
	PlaceholderArt._px(img, c.x, c.y, Color("#1a1a1e"))  # 손잡이
	for s in [-1.0, 0.0, 1.0]:  # 가드
		c = at.call(1.0, s)
		PlaceholderArt._px(img, c.x, c.y, Color("#8a7440"))
	for t in range(2, 8):  # 양날 칼날
		for s in [-1.0, 1.0]:
			c = at.call(t, s * 0.8)
			PlaceholderArt._px(img, c.x, c.y, Color("#d6dae0"))
		c = at.call(t, 0.0)
		PlaceholderArt._px(img, c.x, c.y, Color("#e0c050") if t == 3 or t == 5 else Color("#9aa0a8"))
	c = at.call(8.0, 0.0)
	PlaceholderArt._px(img, c.x, c.y, Color("#eef0f3"))  # 칼끝
	c = at.call(0.0, 0.0)
	PlaceholderArt._px(img, c.x, c.y, Color("#e9dcd0"))  # 손


static func _sleeve_arm(img: Image, shoulder: Vector2, hand: Vector2, sleeve: Color) -> void:
	_line(img, shoulder, hand, sleeve)
	_line(img, shoulder + Vector2(0, 1), hand + Vector2(0, 1), sleeve.darkened(0.25))


## 이상 한 프레임. pose: idle / ready / strike / follow
static func yi_sang(pose: String = "idle") -> ImageTexture:
	return _cached("yi_" + pose, YI_W, YI_H, func(img: Image) -> void:
		var ox := YI_OX
		var oy := YI_OY
		_blend_body(img, _yi_sang_body(), ox, oy)
		var shirt := Color("#e8e6e0")
		var skin := Color("#e9dcd0")
		match pose:
			"ready":  # 단검을 어깨 위로 거꾸로 쥐고, 책을 가슴께로 든다
				_sleeve_arm(img, Vector2(ox + 12, oy + 13), Vector2(ox + 14, oy + 10), shirt)
				_sain_dagger(img, Vector2(ox + 14, oy + 10), Vector2(0.6, -1))
				_book(img, Vector2i(ox + 3, oy + 12), false)
				PlaceholderArt._px(img, ox + 7, oy + 15, skin)
			"strike":  # 팔을 쭉 뻗어 찌르기, 책이 펼쳐진다
				_sleeve_arm(img, Vector2(ox + 13, oy + 12), Vector2(ox + 19, oy + 13), shirt)
				_sain_dagger(img, Vector2(ox + 19, oy + 13), Vector2(1, 0))
				_book(img, Vector2i(ox + 1, oy + 13), true)
				PlaceholderArt._px(img, ox + 7, oy + 17, skin)
			"follow":  # 베어 내린 뒤
				_sleeve_arm(img, Vector2(ox + 13, oy + 12), Vector2(ox + 16, oy + 17), shirt)
				_sain_dagger(img, Vector2(ox + 16, oy + 17), Vector2(1, 1))
				_book(img, Vector2i(ox + 2, oy + 14), true)
				PlaceholderArt._px(img, ox + 7, oy + 18, skin)
			_:  # idle: 왼손 책, 오른손 단검(칼끝 아래)
				PlaceholderArt._rect(img, ox + 7, oy + 17, 1, 1, shirt)
				PlaceholderArt._rect(img, ox + 12, oy + 17, 1, 1, shirt)
				PlaceholderArt._px(img, ox + 7, oy + 18, skin)
				_book(img, Vector2i(ox + 3, oy + 15), false)
				_sain_dagger(img, Vector2(ox + 13, oy + 18), Vector2(0, 1))
	)


# ───────────────────────── 파우스트 ─────────────────────────

## 파우스트 몸통 (20x32, 무기·팔 제외). 짧은 은백색 단발, 갈색 골지 터틀넥, 검은 조끼,
## 어깨에 걸친 검은 코트(검붉은 안감·해진 밑단·소매 빨간 띠), 벨트와 사원증, 짙은 회색 바지, 검은 부츠.
static func _faust_body() -> Image:
	var img := Image.create(20, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var coat := Color("#2e2e33")
	var coat_dk := Color("#222226")
	var coat_hi := Color("#45454c")
	var lining := Color("#4a1515")
	var sweater := Color("#8a7060")
	var sweater_dk := Color("#6e5848")
	var skin := Color("#efe4da")
	var hair := Color("#e6e4e0")
	var hair_dk := Color("#b9b7b4")
	PlaceholderArt._rect(img, 6, 30, 3, 2, Color("#101012"))
	PlaceholderArt._rect(img, 11, 30, 3, 2, Color("#101012"))
	PlaceholderArt._rect(img, 7, 20, 6, 10, Color("#22262c"))
	PlaceholderArt._rect(img, 9, 24, 2, 6, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 3, 11, 4, 17, coat)
	PlaceholderArt._rect(img, 13, 11, 4, 17, coat)
	PlaceholderArt._rect(img, 3, 11, 1, 17, coat_dk)
	PlaceholderArt._rect(img, 16, 11, 1, 17, coat_dk)
	PlaceholderArt._rect(img, 4, 12, 1, 14, coat_hi)
	PlaceholderArt._rect(img, 6, 13, 1, 14, lining)
	PlaceholderArt._rect(img, 13, 13, 1, 14, lining)
	for t: Vector2i in [Vector2i(3, 27), Vector2i(5, 27), Vector2i(14, 27), Vector2i(16, 27), Vector2i(4, 26), Vector2i(15, 26)]:
		PlaceholderArt._px(img, t.x, t.y, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 1, 12, 2, 12, coat)
	PlaceholderArt._rect(img, 17, 12, 2, 12, coat)
	PlaceholderArt._rect(img, 1, 21, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 17, 21, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 2, 11, 16, 1, coat_hi)
	PlaceholderArt._rect(img, 14, 12, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 7, 11, 6, 9, sweater)
	for x in [8, 10, 12]:
		PlaceholderArt._rect(img, x, 12, 1, 6, sweater_dk)
	PlaceholderArt._rect(img, 8, 10, 4, 1, sweater)
	PlaceholderArt._rect(img, 7, 13, 1, 7, Color("#1c1c20"))
	PlaceholderArt._rect(img, 12, 13, 1, 7, Color("#1c1c20"))
	PlaceholderArt._rect(img, 7, 19, 6, 1, Color("#0e0e10"))
	PlaceholderArt._px(img, 9, 19, Color("#9a9aa0"))
	PlaceholderArt._rect(img, 11, 20, 2, 3, Color("#e8e6e0"))
	PlaceholderArt._rect(img, 11, 20, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 7, 4, 6, 6, skin)
	PlaceholderArt._px(img, 8, 7, Color("#7d8fa0"))
	PlaceholderArt._px(img, 11, 7, Color("#7d8fa0"))
	PlaceholderArt._rect(img, 6, 1, 8, 3, hair)
	PlaceholderArt._rect(img, 7, 0, 6, 1, hair)
	PlaceholderArt._rect(img, 6, 4, 1, 5, hair)
	PlaceholderArt._rect(img, 13, 4, 1, 5, hair)
	PlaceholderArt._rect(img, 7, 4, 4, 1, hair)
	PlaceholderArt._px(img, 7, 5, hair)
	PlaceholderArt._px(img, 12, 4, hair)
	for h: Vector2i in [Vector2i(6, 2), Vector2i(13, 2), Vector2i(6, 7), Vector2i(13, 7), Vector2i(10, 1), Vector2i(11, 2)]:
		PlaceholderArt._px(img, h.x, h.y, hair_dk)
	return img


## 츠바이헨더 (사용자 제공 설정): 파우스트 몸만 한 길이(약 30px), 해골이 박힌 가드,
## 칼날 가운데에 'WALPURGISNACHT' 각인. 픽셀이 작아 글자는 읽히지 않고 각인 무늬로만 표현한다.
## pommel = 손잡이 끝, dir = 칼끝 방향. 손 위치(그립 위 두 점)를 돌려준다.
static func _zweihander(img: Image, pommel: Vector2, dir: Vector2) -> Array[Vector2]:
	const LENGTH := 30.0
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, s: float, c: Color) -> void:
		var p := pommel + dir * t + perp * s
		PlaceholderArt._px(img, int(round(p.x)), int(round(p.y)), c)
	# 폼멜
	put.call(0.0, 0.0, Color("#8a8a92"))
	put.call(0.0, 1.0, Color("#3a3a40"))
	put.call(0.0, -1.0, Color("#3a3a40"))
	# 긴 손잡이 (가죽 감기)
	for t in range(1, 7):
		put.call(t, 0.0, Color("#3a2420") if t % 2 == 0 else Color("#24160f"))
	# 칼날 (폭 3, 양쪽 날 밝게, 가운데 홈 어둡게)
	var blade_start := 8.0
	var mid := blade_start + (LENGTH - blade_start) * 0.5
	var t := blade_start + 1.0
	while t <= LENGTH - 1.0:
		put.call(t, -1.0, Color("#eceff3"))
		put.call(t, -0.5, Color("#dfe3e8"))
		put.call(t, 0.5, Color("#c4c9d0"))
		put.call(t, 1.0, Color("#a9aeb6"))
		# 가운데 'WALPURGISNACHT' 각인: 글자 덩어리처럼 끊어지는 어두운 줄
		var engraved := absf(t - mid) <= 6.0 and int(t * 2.0) % 5 != 0
		put.call(t, 0.0, Color("#4a3e52") if engraved else Color("#cfd3d9"))
		t += 0.25
	put.call(LENGTH, 0.0, Color("#eceff3"))  # 칼끝
	put.call(LENGTH - 0.5, 0.0, Color("#d0d4da"))
	# 넓은 가드
	for s in range(-4, 5):
		put.call(7.0, s, Color("#6a6a72") if absi(s) < 4 else Color("#3a3a40"))
		put.call(7.5, s, Color("#4a4a52"))
	# 가드 가운데 박힌 해골 (3x3, 방향과 무관하게 바로 세움)
	var g := pommel + dir * 7.5
	var gx := int(round(g.x)) - 1
	var gy := int(round(g.y)) - 1
	var bone := Color("#e8e2d0")
	var hole := Color("#201818")
	PlaceholderArt._rect(img, gx, gy, 3, 3, bone)
	PlaceholderArt._px(img, gx, gy + 1, hole)
	PlaceholderArt._px(img, gx + 2, gy + 1, hole)
	PlaceholderArt._px(img, gx + 1, gy + 2, Color("#9a9484"))
	var hands: Array[Vector2] = [pommel + dir * 2.0, pommel + dir * 5.0]
	return hands


## 파우스트 한 프레임. pose: idle / ready(머리 위로 들기) / strike(옆으로 휘두르기) / follow(내려베기)
static func faust(pose: String = "idle") -> ImageTexture:
	return _cached("faust_" + pose, FA_W, FA_H, func(img: Image) -> void:
		var ox := FA_OX
		var oy := FA_OY
		var cx := ox + 10
		var sleeve := Color("#8a7060")
		var skin := Color("#efe4da")
		var pommel: Vector2
		var dir: Vector2
		match pose:
			"ready":
				pommel = Vector2(cx + 6, oy + 15)
				dir = Vector2(-0.3, -1)
			"strike":
				pommel = Vector2(cx + 2, oy + 14)
				dir = Vector2(1, 0.12)
			"follow":
				pommel = Vector2(cx + 1, oy + 15)
				dir = Vector2(1, 0.62)
			_:
				pommel = Vector2(cx - 9, oy + 11)
				dir = Vector2(1, 0.72)
		# 머리 위로 든 동작에서는 칼이 몸 뒤에 있도록 먼저 그린다
		if pose == "ready":
			var hands0 := _zweihander(img, pommel, dir)
			_blend_body(img, _faust_body(), ox, oy)
			_sleeve_arm(img, Vector2(cx - 3, oy + 12), hands0[0], sleeve)
			_sleeve_arm(img, Vector2(cx + 3, oy + 12), hands0[1], sleeve)
			for h: Vector2 in hands0:
				PlaceholderArt._px(img, int(round(h.x)), int(round(h.y)), skin)
			return
		_blend_body(img, _faust_body(), ox, oy)
		var hands := _zweihander(img, pommel, dir)
		_sleeve_arm(img, Vector2(cx - 3, oy + 12), hands[0], sleeve)
		_sleeve_arm(img, Vector2(cx + 3, oy + 12), hands[1], sleeve)
		for h: Vector2 in hands:
			PlaceholderArt._px(img, int(round(h.x)), int(round(h.y)), skin)
	)

# ───────────────────────── 돈키호테 ─────────────────────────

## 돈키호테 몸통 (20x32, 오른팔·랜스 제외). 사용자 제공 공식 일러스트 참고.
## 짧은 금발 단발, 흰 셔츠와 검붉은 넥타이, 여러 줄의 넓은 검은 코르셋 벨트,
## 소매를 꿴 검은 롱코트(검붉은 안감·해진 밑단·빨간 소매 띠·여러 패치), 주머니에 넣은 왼손, 짙은 회색 바지, 노란 끈 부츠.
static func _don_quixote_body() -> Image:
	var img := Image.create(20, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var coat := Color("#2f3035")
	var coat_dk := Color("#232328")
	var coat_hi := Color("#474850")
	var lining := Color("#4a1515")
	var shirt := Color("#ebe7dc")
	var skin := Color("#f0e2d4")
	var hair := Color("#f0c838")
	var hair_dk := Color("#d6aa2c")
	var pants := Color("#2c2e34")
	var boot := Color("#c9a032")
	var boot_dk := Color("#6e4c1e")
	# 노란 끈 부츠 (밑창 어둡게, 끈 X)
	PlaceholderArt._rect(img, 5, 29, 4, 3, boot)
	PlaceholderArt._rect(img, 11, 29, 4, 3, boot)
	PlaceholderArt._rect(img, 5, 31, 4, 1, boot_dk)
	PlaceholderArt._rect(img, 11, 31, 4, 1, boot_dk)
	PlaceholderArt._px(img, 6, 29, boot_dk)
	PlaceholderArt._px(img, 13, 29, boot_dk)
	# 바지 (주름선)
	PlaceholderArt._rect(img, 6, 20, 3, 9, pants)
	PlaceholderArt._rect(img, 11, 20, 3, 9, pants)
	PlaceholderArt._rect(img, 9, 20, 2, 3, pants)
	PlaceholderArt._rect(img, 7, 22, 1, 7, Color("#3a3d44"))
	PlaceholderArt._rect(img, 12, 22, 1, 7, Color("#3a3d44"))
	# 롱코트 양 자락 (열린 앞섶, 안감)
	PlaceholderArt._rect(img, 3, 11, 4, 18, coat)
	PlaceholderArt._rect(img, 13, 11, 4, 18, coat)
	PlaceholderArt._rect(img, 3, 11, 1, 18, coat_dk)
	PlaceholderArt._rect(img, 16, 11, 1, 18, coat_dk)
	PlaceholderArt._rect(img, 6, 13, 1, 16, lining)
	PlaceholderArt._rect(img, 13, 13, 1, 16, lining)
	for t: Vector2i in [Vector2i(3, 28), Vector2i(5, 28), Vector2i(14, 28), Vector2i(16, 28), Vector2i(4, 27), Vector2i(16, 27)]:
		PlaceholderArt._px(img, t.x, t.y, Color(0, 0, 0, 0))
	# 옷깃, 어깨
	PlaceholderArt._rect(img, 3, 11, 14, 1, coat_hi)
	PlaceholderArt._px(img, 6, 12, coat_hi)
	PlaceholderArt._px(img, 13, 12, coat_hi)
	# 코트의 패치·배지 (색 점으로 단순화)
	PlaceholderArt._px(img, 4, 14, Color("#c8c8c0"))
	PlaceholderArt._px(img, 5, 16, Color("#7ab0a0"))
	PlaceholderArt._px(img, 4, 21, Color("#d8d4c8"))
	PlaceholderArt._px(img, 15, 13, Color("#c0302a"))
	PlaceholderArt._px(img, 14, 19, Color("#9a6ad0"))
	PlaceholderArt._px(img, 14, 22, Color("#e07a30"))
	PlaceholderArt._px(img, 15, 25, Color("#d8c890"))
	# 왼팔: 소매를 꿴 채 주머니에 손을 넣음 (빨간 소매 띠)
	PlaceholderArt._rect(img, 1, 12, 2, 9, coat)
	PlaceholderArt._rect(img, 1, 12, 1, 9, coat_dk)
	PlaceholderArt._rect(img, 1, 19, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 3, 20, 2, 2, coat)
	# 셔츠, 넥타이
	PlaceholderArt._rect(img, 7, 11, 6, 7, shirt)
	PlaceholderArt._rect(img, 9, 11, 2, 6, Color("#6e1c1c"))
	PlaceholderArt._px(img, 11, 13, Color("#c9a032"))  # 가슴 배지
	# 넓은 코르셋 벨트 (여러 줄 스트랩 + 버클)
	PlaceholderArt._rect(img, 7, 17, 6, 4, Color("#16161a"))
	PlaceholderArt._rect(img, 7, 18, 6, 1, Color("#3a3a40"))
	PlaceholderArt._rect(img, 7, 20, 6, 1, Color("#3a3a40"))
	PlaceholderArt._px(img, 8, 17, Color("#9a9aa0"))
	PlaceholderArt._px(img, 11, 19, Color("#9a9aa0"))
	# 목, 얼굴 (호박색 눈)
	PlaceholderArt._rect(img, 9, 10, 2, 1, skin)
	PlaceholderArt._rect(img, 7, 4, 6, 6, skin)
	PlaceholderArt._px(img, 8, 7, Color("#c8862a"))
	PlaceholderArt._px(img, 11, 7, Color("#c8862a"))
	# 금발 단발: 앞머리가 이마를 덮고 옆머리가 턱까지
	PlaceholderArt._rect(img, 6, 1, 8, 4, hair)
	PlaceholderArt._rect(img, 7, 0, 6, 1, hair)
	PlaceholderArt._rect(img, 6, 4, 1, 6, hair)
	PlaceholderArt._rect(img, 13, 4, 1, 6, hair)
	PlaceholderArt._rect(img, 7, 5, 2, 1, hair)
	PlaceholderArt._px(img, 10, 5, hair)
	PlaceholderArt._px(img, 12, 5, hair)
	PlaceholderArt._px(img, 5, 6, hair)
	PlaceholderArt._px(img, 14, 7, hair)
	for h: Vector2i in [Vector2i(6, 8), Vector2i(13, 8), Vector2i(8, 4), Vector2i(11, 4)]:
		PlaceholderArt._px(img, h.x, h.y, hair_dk)
	return img


## 주스팅 랜스 (사용자 제공 설정): 길이 약 2m(몸의 1.4배 ≈ 44px), 검은 자루와 손 보호 고리,
## 거대한 원뿔형 날, 날 아랫부분에 'SUEÑO IMPOSIBLE' 각인. 픽셀이 작아 글자는 읽히지 않고 밝은 각인 무늬로만 표현한다.
## hand = 쥔 손, dir = 날 끝 방향.
static func _jousting_lance(img: Image, hand: Vector2, dir: Vector2) -> void:
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, s: float, c: Color) -> void:
		var p := hand + dir * t + perp * s
		PlaceholderArt._px(img, int(round(p.x)), int(round(p.y)), c)
	var shaft := Color("#45474e")
	var metal := Color("#3c3f46")
	var metal_hi := Color("#7a8089")
	var metal_dk := Color("#25272c")
	# 자루 끝 뾰족한 물미
	put.call(-13.0, 0.0, Color("#4a4c52"))
	put.call(-12.0, 0.0, metal_dk)
	put.call(-11.0, 0.0, Color("#4a4c52"))
	var t := -10.5
	while t <= 7.0:  # 긴 자루
		put.call(t, 0.0, shaft)
		t += 0.5
	# 손 보호 고리 (자루 옆으로 튀어나온 사각 고리)
	for k in range(1, 7):
		put.call(k, 2.0, metal)
	put.call(1.0, 1.0, metal)
	put.call(6.0, 1.0, metal)
	# 날 밑동 깃
	for s in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		put.call(7.5, s, metal_dk)
		put.call(8.0, s, metal)
	# 원뿔형 날 (밑에서 끝으로 가늘어짐)
	const BASE := 8.5
	const TIP := 33.0
	t = BASE
	while t <= TIP:
		var k := (t - BASE) / (TIP - BASE)
		var half := lerpf(3.6, 0.0, pow(k, 0.85))
		var s := -half
		while s <= half:
			var c := metal_hi if s < -half + 0.8 else (metal_dk if s > half - 0.6 else metal)
			put.call(t, s, c)
			s += 0.5
		# 날 아랫부분의 'SUEÑO IMPOSIBLE' 각인: 밝은 글자 무늬
		if t >= BASE + 2.0 and t <= BASE + 9.0 and int(t * 2.0) % 4 != 0:
			put.call(t, 0.5, Color("#b4b8be"))
		t += 0.25
	put.call(0.0, 0.0, Color("#f0e2d4"))  # 손


## 돈키호테 한 프레임. pose: idle(랜스를 세워 듦) / ready(수평으로 당김) / strike(앞으로 찌르기) / follow(찌른 뒤 거둠)
static func don_quixote(pose: String = "idle") -> ImageTexture:
	return _cached("dq_" + pose, DQ_W, DQ_H, func(img: Image) -> void:
		var ox := DQ_OX
		var oy := DQ_OY
		var cx := ox + 10
		var coat := Color("#2f3035")
		var hand: Vector2
		var dir: Vector2
		var lean := 0
		# 찌르기: 랜스를 수평으로 옆구리에 끼고 뒤로 당겼다가 → 앞으로 쭉 내지르고 → 조금 거둔다
		match pose:
			"ready":
				hand = Vector2(cx + 2, oy + 16)
				dir = Vector2(1, 0.0)
				lean = -1
			"strike":
				hand = Vector2(cx + 12, oy + 15)
				dir = Vector2(1, 0.0)
				lean = 2
			"follow":
				hand = Vector2(cx + 9, oy + 15)
				dir = Vector2(1, 0.0)
				lean = 1
			_:
				hand = Vector2(cx + 7, oy + 18)
				dir = Vector2(0, -1)
		var body := _don_quixote_body()
		if lean != 0:  # 상체를 뒤로 젖히거나(준비) 앞으로 내민다(찌르기)
			var top := body.get_region(Rect2i(0, 0, 20, 12))
			body.fill_rect(Rect2i(0, 0, 20, 12), Color(0, 0, 0, 0))
			body.blend_rect(top, Rect2i(0, 0, 20, 12), Vector2i(lean, 0))
		_blend_body(img, body, ox, oy)
		_jousting_lance(img, hand, dir)
		# 오른팔: 소매(빨간 띠)로 랜스를 쥔다
		var shoulder := Vector2(cx + 6, oy + 12)
		_sleeve_arm(img, shoulder, hand - Vector2(1, 0), coat)
		var cuff := shoulder.lerp(hand, 0.8)
		PlaceholderArt._px(img, int(round(cuff.x)), int(round(cuff.y)), Color("#c0302a"))
		PlaceholderArt._px(img, int(round(hand.x)), int(round(hand.y)), Color("#f0e2d4"))
	)


# ───────────────────────── 료슈 ─────────────────────────

## 료슈 몸통 (20x32, 오른팔·대태도 제외). 사용자 제공 공식 일러스트 참고.
## 일자 앞머리의 검은 단발, 붉은 눈, 담배를 문 손, 몸에 맞는 흰 셔츠(조끼형 재단선)와 가슴 하네스,
## 어깨에 걸친 검은 코트(붉은 안감·빨간 소매 띠·사원증), 검은 바지와 구두.
static func _ryoshu_body() -> Image:
	var img := Image.create(20, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var coat := Color("#2b2c31")
	var coat_dk := Color("#202024")
	var coat_hi := Color("#44454c")
	var lining := Color("#6a1212")
	var shirt := Color("#ecebe6")
	var shirt_dk := Color("#c4c4bf")
	var skin := Color("#efe0d4")
	var hair := Color("#121216")
	var pants := Color("#1d1d22")
	# 구두
	PlaceholderArt._rect(img, 6, 30, 3, 2, Color("#0e0e10"))
	PlaceholderArt._rect(img, 11, 30, 3, 2, Color("#0e0e10"))
	PlaceholderArt._px(img, 7, 30, Color("#5a5a60"))
	PlaceholderArt._px(img, 12, 30, Color("#5a5a60"))
	# 긴 바지
	PlaceholderArt._rect(img, 7, 19, 6, 11, pants)
	PlaceholderArt._rect(img, 9, 23, 2, 7, Color(0, 0, 0, 0))
	PlaceholderArt._px(img, 8, 25, Color("#2c2c32"))
	PlaceholderArt._px(img, 11, 25, Color("#2c2c32"))
	# 어깨에 걸친 코트 (붉은 안감이 넓게 보임)
	PlaceholderArt._rect(img, 3, 11, 4, 15, coat)
	PlaceholderArt._rect(img, 13, 11, 4, 15, coat)
	PlaceholderArt._rect(img, 3, 11, 1, 15, coat_dk)
	PlaceholderArt._rect(img, 16, 11, 1, 15, coat_dk)
	PlaceholderArt._rect(img, 5, 13, 2, 13, lining)
	PlaceholderArt._rect(img, 13, 13, 1, 12, lining)
	for t: Vector2i in [Vector2i(3, 25), Vector2i(16, 25)]:
		PlaceholderArt._px(img, t.x, t.y, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 2, 11, 16, 1, coat_hi)
	# 빈 소매 (빨간 띠)
	PlaceholderArt._rect(img, 1, 12, 2, 11, coat)
	PlaceholderArt._rect(img, 17, 12, 2, 11, coat)
	PlaceholderArt._rect(img, 1, 20, 2, 1, Color("#c0302a"))
	PlaceholderArt._rect(img, 17, 20, 2, 1, Color("#c0302a"))
	# 사원증 (코트 앞자락)
	PlaceholderArt._rect(img, 3, 15, 2, 3, Color("#e8e6e0"))
	PlaceholderArt._px(img, 3, 15, Color("#c0302a"))
	PlaceholderArt._px(img, 4, 15, Color("#c0302a"))
	PlaceholderArt._px(img, 3, 16, Color("#8a7a6a"))
	# 흰 셔츠 (조끼형 재단선, 단추) + 가슴 하네스
	PlaceholderArt._rect(img, 7, 11, 6, 9, shirt)
	PlaceholderArt._rect(img, 8, 14, 1, 5, shirt_dk)
	PlaceholderArt._rect(img, 11, 14, 1, 5, shirt_dk)
	PlaceholderArt._px(img, 10, 15, Color("#9a9a96"))
	PlaceholderArt._px(img, 10, 17, Color("#9a9a96"))
	PlaceholderArt._rect(img, 7, 13, 6, 1, Color("#1a1a1e"))
	PlaceholderArt._rect(img, 11, 11, 1, 2, Color("#1a1a1e"))
	PlaceholderArt._rect(img, 7, 19, 6, 1, Color("#141418"))
	# 목, 얼굴 (붉은 눈)
	PlaceholderArt._rect(img, 9, 10, 2, 1, skin)
	PlaceholderArt._rect(img, 7, 4, 6, 6, skin)
	PlaceholderArt._px(img, 8, 6, Color("#b81e1e"))
	PlaceholderArt._px(img, 11, 6, Color("#b81e1e"))
	# 검은 단발: 일자 앞머리, 턱선에서 일자로 자른 옆머리
	PlaceholderArt._rect(img, 6, 1, 8, 4, hair)
	PlaceholderArt._rect(img, 7, 0, 6, 1, hair)
	PlaceholderArt._rect(img, 7, 5, 6, 1, hair)
	PlaceholderArt._rect(img, 6, 4, 1, 6, hair)
	PlaceholderArt._rect(img, 13, 4, 1, 6, hair)
	PlaceholderArt._px(img, 9, 1, Color("#2a2a32"))
	PlaceholderArt._px(img, 10, 2, Color("#2a2a32"))
	# 왼손(화면 왼쪽): 흰 소매를 올려 입가에 담배
	SinnerArt._line(img, Vector2(7, 12), Vector2(7, 10), shirt)
	PlaceholderArt._px(img, 8, 9, skin)
	PlaceholderArt._px(img, 9, 9, Color("#f4f4f0"))
	PlaceholderArt._px(img, 10, 9, Color("#ff8a3a"))
	return img


## 대태도 (사용자 제공 설정): 매우 긴 칼을 칼집째 휘두른다. 칼집에 '無我夢中 阿鼻叫喚 支離滅裂' 문자가 새겨져 있고
## 칼집 자체가 날카롭고 튼튼하다. 픽셀이 작아 글자는 읽히지 않고 흰 문자 무늬로만 표현한다.
## 일러스트 기준: 파란 손잡이(마름모 무늬), 둥근 코등이, 검은 칼집, 칼집 끝쪽 빨간 감개, 손잡이 끝의 빨간 끈.
## hand = 쥔 손, dir = 칼집 끝 방향.
static func _odachi(img: Image, hand: Vector2, dir: Vector2) -> void:
	const LENGTH := 36.0
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, s: float, c: Color) -> void:
		# 살짝 휜 칼 (가운데가 1px 정도 휜다)
		var bend := 0.0035 * maxf(0.0, t - 2.0) * maxf(0.0, LENGTH - t)
		var p := hand + dir * t + perp * (s - bend)
		PlaceholderArt._px(img, int(round(p.x)), int(round(p.y)), c)
	# 손잡이 끝 쇠붙이 + 빨간 끈
	put.call(-7.0, 0.0, Color("#c8c8cc"))
	var end := hand - dir * 7.0
	for k in range(1, 4):
		PlaceholderArt._px(img, int(round(end.x)) + (k % 2), int(round(end.y)) + k, Color("#c02424"))
	# 파란 손잡이, 흰 마름모 무늬
	for t in range(-6, 1):
		put.call(t, 0.0, Color("#e8e8f0") if t % 2 == 0 else Color("#2a4a8a"))
		put.call(t, 0.6, Color("#1e3466"))
	# 둥근 코등이 (금속)
	for s in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		put.call(1.0, s, Color("#c8b880") if absf(s) < 2.0 else Color("#7a7050"))
	# 검은 칼집 (폭 2) + 문자 각인 + 끝쪽 빨간 감개
	var t := 2.0
	while t <= LENGTH:
		var red := t >= LENGTH - 11.0 and t <= LENGTH - 1.0
		var wrap_dark := red and int(t * 2.0) % 3 == 0
		# 폭 3: 밝은 테두리 / 검은 몸통 / 어두운 그늘 (어두운 바닥에서도 보이게)
		put.call(t, -1.0, Color("#e04a3a") if red else Color("#7c7c86"))
		put.call(t, 0.0, Color("#9a1c1c") if wrap_dark else (Color("#c02a24") if red else Color("#16161a")))
		put.call(t, 1.0, Color("#701414") if red else Color("#0a0a0c"))
		# 칼집 앞쪽의 흰 문자 (네 글자씩 끊어 세 묶음)
		if t >= 5.0 and t <= 20.0 and int(t * 2.0) % 3 != 0 and int(t) % 6 != 5:
			put.call(t, 0.0, Color("#e0e0e0"))
		t += 0.25
	put.call(LENGTH + 0.5, 0.0, Color("#202024"))  # 칼집 끝 (코지리)
	put.call(0.0, 0.0, Color("#efe0d4"))  # 손


## 료슈 한 프레임. pose: idle(칼집째 비스듬히 내려 듦) / ready(어깨 뒤로 젖힘) / strike(앞으로 휘두름) / follow(휘두른 뒤)
static func ryoshu(pose: String = "idle") -> ImageTexture:
	return _cached("ry_" + pose, RY_W, RY_H, func(img: Image) -> void:
		var ox := RY_OX
		var oy := RY_OY
		var cx := ox + 10
		var hand: Vector2
		var dir: Vector2
		var behind := false
		match pose:
			"ready":
				hand = Vector2(cx + 5, oy + 11)
				dir = Vector2(-0.55, -1)
				behind = true
			"strike":
				hand = Vector2(cx + 8, oy + 15)
				dir = Vector2(1, -0.08)
			"follow":
				hand = Vector2(cx + 6, oy + 17)
				dir = Vector2(1, 0.75)
			_:
				hand = Vector2(cx + 7, oy + 18)
				dir = Vector2(-1, 0.5)
				behind = true
		if behind:  # 칼이 몸 뒤로 지나간다
			_odachi(img, hand, dir)
			_blend_body(img, _ryoshu_body(), ox, oy)
		else:
			_blend_body(img, _ryoshu_body(), ox, oy)
			_odachi(img, hand, dir)
		# 오른팔: 흰 셔츠 소매로 손잡이를 쥔다
		_sleeve_arm(img, Vector2(cx + 3, oy + 12), hand - dir.normalized(), Color("#ecebe6"))
		PlaceholderArt._px(img, int(round(hand.x)), int(round(hand.y)), Color("#efe0d4"))
	)


# ───────────────────────── 뫼르소 ─────────────────────────

## 뫼르소 몸통 (20x35, 두 팔 제외). 사용자 제공 공식 일러스트 참고.
## 큰 키, 뒤로 넘긴 검은 머리, 무표정한 얼굴, 흰 셔츠와 빨간 넥타이, 스티치가 있는 검은 조끼와 가슴 주머니·D링,
## 사원증, 구릿빛 버클 벨트, 긴 검은 바지, 검은 구두.
static func _meursault_body() -> Image:
	var img := Image.create(20, 35, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var vest := Color("#24262b")
	var vest_hi := Color("#363940")
	var shirt := Color("#e8e2d2")
	var skin := Color("#d2a682")
	var hair := Color("#141418")
	var pants := Color("#1e2024")
	# 구두
	PlaceholderArt._rect(img, 6, 33, 3, 2, Color("#0e0e10"))
	PlaceholderArt._rect(img, 11, 33, 3, 2, Color("#0e0e10"))
	PlaceholderArt._px(img, 7, 33, Color("#55555a"))
	PlaceholderArt._px(img, 12, 33, Color("#55555a"))
	# 긴 바지 (주름선)
	PlaceholderArt._rect(img, 7, 20, 6, 13, pants)
	PlaceholderArt._rect(img, 9, 24, 2, 9, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 8, 22, 1, 11, Color("#2c2f34"))
	PlaceholderArt._rect(img, 11, 22, 1, 11, Color("#2c2f34"))
	# 조끼 (넓은 어깨)
	PlaceholderArt._rect(img, 5, 11, 10, 9, vest)
	PlaceholderArt._rect(img, 5, 11, 10, 1, vest_hi)
	# 셔츠 V넥 + 빨간 넥타이
	PlaceholderArt._rect(img, 8, 11, 4, 2, shirt)
	PlaceholderArt._rect(img, 9, 13, 2, 2, shirt)
	PlaceholderArt._rect(img, 9, 11, 2, 7, Color("#8a1e1e"))
	PlaceholderArt._px(img, 9, 11, Color("#a82626"))
	# 조끼 스티치(화면 왼쪽 가슴), 주머니·D링(오른쪽), 단추
	for k in 3:
		PlaceholderArt._px(img, 6 + k, 12 + (k % 2), Color("#9a9a96"))
	PlaceholderArt._rect(img, 12, 12, 2, 2, Color("#16171a"))
	PlaceholderArt._px(img, 13, 15, Color("#a8a8a4"))
	PlaceholderArt._px(img, 10, 18, Color("#3e4148"))
	# 사원증
	PlaceholderArt._rect(img, 6, 14, 2, 3, Color("#e8e6e0"))
	PlaceholderArt._px(img, 6, 14, Color("#c0302a"))
	PlaceholderArt._px(img, 7, 14, Color("#c0302a"))
	# 벨트 + 구릿빛 버클
	PlaceholderArt._rect(img, 6, 19, 8, 2, Color("#121214"))
	PlaceholderArt._rect(img, 9, 19, 3, 2, Color("#b07a4a"))
	PlaceholderArt._px(img, 10, 19, Color("#121214"))
	# 목, 얼굴 (가는 눈, 짙은 눈썹, 무표정)
	PlaceholderArt._rect(img, 9, 9, 2, 2, skin.darkened(0.08))
	PlaceholderArt._rect(img, 7, 3, 6, 6, skin)
	PlaceholderArt._rect(img, 7, 5, 2, 1, Color("#1e1a18"))
	PlaceholderArt._rect(img, 11, 5, 2, 1, Color("#1e1a18"))
	PlaceholderArt._px(img, 8, 6, Color("#3a302a"))
	PlaceholderArt._px(img, 11, 6, Color("#3a302a"))
	PlaceholderArt._rect(img, 9, 8, 2, 1, skin.darkened(0.15))
	# 뒤로 넘긴 검은 머리 (이마가 드러남, 옆은 짧게)
	PlaceholderArt._rect(img, 8, 0, 4, 1, hair)
	PlaceholderArt._rect(img, 7, 1, 6, 2, hair)
	PlaceholderArt._rect(img, 6, 2, 1, 3, hair)
	PlaceholderArt._rect(img, 13, 2, 1, 3, hair)
	PlaceholderArt._px(img, 7, 3, hair)
	PlaceholderArt._px(img, 12, 3, hair)
	PlaceholderArt._rect(img, 8, 1, 3, 1, Color("#2c2c34"))  # 넘긴 머리결
	PlaceholderArt._px(img, 11, 2, Color("#2c2c34"))
	return img


## 건틀릿 (사용자 제공 설정): 양손에 끼며 아랫부분(팔꿈치 쪽 띠)에 'SOLEIL' 각인.
## 픽셀이 작아 글자는 읽히지 않고 띠 위의 밝은 각인 점으로만 표현한다. elbow → fist 로 그린다.
static func _gauntlet(img: Image, elbow: Vector2, fist: Vector2) -> void:
	var dir := (fist - elbow).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var n := int(ceil(elbow.distance_to(fist)))
	for i in n + 1:
		var p := elbow.lerp(fist, float(i) / maxf(1.0, n))
		for sv in [-1.0, 0.0, 1.0]:
			var q: Vector2 = p + perp * sv
			var c := Color("#6e5c50") if sv < 0.0 else (Color("#1a1716") if sv > 0.0 else Color("#33302d"))
			if i % 3 == 2 and sv == 0.0:
				c = Color("#1e1b1a")  # 마디
			PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), c)
	# 팔꿈치 쪽 띠 + 'SOLEIL' 각인 점
	for sv in [-1.0, 0.0, 1.0]:
		var q: Vector2 = elbow + perp * sv
		PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), Color("#8a7666"))
	var e1 := elbow + dir * 1.0
	PlaceholderArt._px(img, int(round(e1.x)), int(round(e1.y)), Color("#d8c8b0"))
	# 주먹 (3x3, 손가락 마디 밝게)
	var fx := int(round(fist.x))
	var fy := int(round(fist.y))
	PlaceholderArt._rect(img, fx - 1, fy - 1, 3, 3, Color("#2a2725"))
	PlaceholderArt._px(img, fx + (1 if dir.x >= 0.0 else -1), fy - 1, Color("#9a8676"))
	PlaceholderArt._px(img, fx + (1 if dir.x >= 0.0 else -1), fy, Color("#7a6858"))


## 셔츠 소매(어깨 → 팔꿈치) + 건틀릿(팔꿈치 → 주먹)
static func _meursault_arm(img: Image, shoulder: Vector2, elbow: Vector2, fist: Vector2) -> void:
	_sleeve_arm(img, shoulder, elbow, Color("#e8e2d2"))
	_gauntlet(img, elbow, fist)


## 뫼르소 한 프레임. pose: idle(한 주먹을 가슴께에) / ready(가드) / strike(앞손 스트레이트) / follow(뒷손 펀치)
static func meursault(pose: String = "idle") -> ImageTexture:
	return _cached("me_" + pose, ME_W, ME_H, func(img: Image) -> void:
		var ox := ME_OX
		var oy := ME_OY
		var cx := ox + 10
		var body := _meursault_body()
		var ls := Vector2(cx - 5, oy + 12)  # 화면 왼쪽 어깨 (뒷손)
		var rs := Vector2(cx + 4, oy + 12)  # 화면 오른쪽 어깨 (앞손)
		match pose:
			"ready":
				_blend_body(img, body, ox, oy)
				_meursault_arm(img, ls, Vector2(cx - 5, oy + 17), Vector2(cx - 2, oy + 12))
				_meursault_arm(img, rs, Vector2(cx + 6, oy + 17), Vector2(cx + 4, oy + 14))
			"strike":
				_blend_body(img, body, ox + 1, oy)
				_meursault_arm(img, ls + Vector2(1, 0), Vector2(cx - 4, oy + 17), Vector2(cx - 1, oy + 13))
				_meursault_arm(img, rs + Vector2(1, 0), Vector2(cx + 9, oy + 13), Vector2(cx + 15, oy + 13))
			"follow":
				_blend_body(img, body, ox + 1, oy)
				_meursault_arm(img, rs + Vector2(1, 0), Vector2(cx + 7, oy + 18), Vector2(cx + 6, oy + 15))
				_meursault_arm(img, ls + Vector2(1, 0), Vector2(cx + 3, oy + 14), Vector2(cx + 12, oy + 14))
			_:
				_blend_body(img, body, ox, oy)
				_meursault_arm(img, ls, Vector2(cx - 5, oy + 18), Vector2(cx - 2, oy + 15))
				_meursault_arm(img, rs, Vector2(cx + 6, oy + 17), Vector2(cx + 6, oy + 22))
	)


# ───────────────────────── 홍루 ─────────────────────────

## 홍루 몸통 (20x33, 무기를 쥐는 팔 제외). 사용자 제공 공식 일러스트 참고.
## 높이 묶은 긴 흑발(허리까지), 눈을 감고 웃는 얼굴, 흰 셔츠와 빨간 넥타이, 검은 조끼와 은색 버클 벨트,
## 소매를 꿴 검은 롱코트(붉은 안감·은색 테두리·빨간 소매 띠·배지), 검은 바지와 부츠.
## left_arm: 화면 오른쪽 팔(주머니 쪽)을 몸에 함께 그릴지.
static func _hong_lu_body(left_arm: bool) -> Image:
	var img := Image.create(20, 33, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var coat := Color("#2d2e33")
	var coat_dk := Color("#1f2024")
	var trim := Color("#6a6e75")
	var lining := Color("#5a1212")
	var shirt := Color("#ecebe6")
	var skin := Color("#f0e2d6")
	var hair := Color("#1d1b28")
	var hair_hi := Color("#36324c")
	# 허리까지 내려오는 뒷머리 (몸 뒤)
	PlaceholderArt._rect(img, 5, 4, 10, 8, hair)
	PlaceholderArt._rect(img, 13, 8, 3, 13, hair)
	PlaceholderArt._px(img, 15, 21, hair)
	PlaceholderArt._rect(img, 14, 10, 1, 9, hair_hi)
	# 부츠
	PlaceholderArt._rect(img, 6, 31, 3, 2, Color("#0e0e10"))
	PlaceholderArt._rect(img, 11, 31, 3, 2, Color("#0e0e10"))
	PlaceholderArt._px(img, 7, 31, Color("#4a4a50"))
	PlaceholderArt._px(img, 12, 31, Color("#4a4a50"))
	# 바지
	PlaceholderArt._rect(img, 7, 21, 6, 10, Color("#1c1d21"))
	PlaceholderArt._rect(img, 9, 25, 2, 6, Color(0, 0, 0, 0))
	# 롱코트 (붉은 안감, 은색 앞섶 테두리)
	PlaceholderArt._rect(img, 3, 11, 4, 19, coat)
	PlaceholderArt._rect(img, 13, 11, 4, 19, coat)
	PlaceholderArt._rect(img, 3, 11, 1, 19, coat_dk)
	PlaceholderArt._rect(img, 16, 11, 1, 19, coat_dk)
	PlaceholderArt._rect(img, 6, 12, 1, 18, trim)
	PlaceholderArt._rect(img, 13, 12, 1, 18, trim)
	PlaceholderArt._rect(img, 7, 21, 1, 9, lining)
	PlaceholderArt._rect(img, 12, 21, 1, 9, lining)
	for t: Vector2i in [Vector2i(3, 29), Vector2i(16, 29)]:
		PlaceholderArt._px(img, t.x, t.y, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 3, 11, 14, 1, Color("#45464c"))
	PlaceholderArt._px(img, 5, 13, Color("#c0302a"))   # 배지
	PlaceholderArt._rect(img, 14, 13, 2, 1, Color("#d8d8d8"))  # 번호표
	PlaceholderArt._px(img, 14, 13, Color("#c0302a"))
	if left_arm:  # 주머니 쪽으로 내린 팔 (빨간 소매 띠)
		PlaceholderArt._rect(img, 17, 12, 2, 10, coat)
		PlaceholderArt._rect(img, 18, 12, 1, 10, coat_dk)
		PlaceholderArt._rect(img, 17, 20, 2, 1, Color("#c0302a"))
	# 셔츠·넥타이·조끼·벨트
	PlaceholderArt._rect(img, 7, 11, 6, 3, shirt)
	PlaceholderArt._rect(img, 7, 14, 6, 6, Color("#18181c"))
	PlaceholderArt._rect(img, 9, 11, 2, 7, Color("#9a2020"))
	PlaceholderArt._rect(img, 7, 19, 6, 1, Color("#0c0c0e"))
	PlaceholderArt._px(img, 9, 19, Color("#b8bcc4"))
	PlaceholderArt._px(img, 11, 19, Color("#8a8e94"))
	# 얼굴: 눈을 감고 웃는 표정
	PlaceholderArt._rect(img, 9, 10, 2, 1, skin)
	PlaceholderArt._rect(img, 7, 4, 6, 6, skin)
	PlaceholderArt._px(img, 8, 6, Color("#4a3a44"))
	PlaceholderArt._px(img, 11, 6, Color("#4a3a44"))
	PlaceholderArt._px(img, 7, 6, Color("#8a7070"))
	PlaceholderArt._px(img, 12, 6, Color("#8a7070"))
	PlaceholderArt._px(img, 10, 8, Color("#c49a90"))
	# 앞머리 + 옆머리 + 정수리에 높이 묶은 포니테일
	PlaceholderArt._rect(img, 6, 1, 8, 4, hair)
	PlaceholderArt._rect(img, 7, 5, 1, 2, hair)
	PlaceholderArt._rect(img, 9, 5, 1, 1, hair)
	PlaceholderArt._rect(img, 12, 5, 1, 2, hair)
	PlaceholderArt._rect(img, 6, 4, 1, 7, hair)
	PlaceholderArt._rect(img, 13, 4, 1, 6, hair)
	PlaceholderArt._rect(img, 9, 0, 3, 1, hair)
	PlaceholderArt._px(img, 10, 1, Color("#b8bcc4"))  # 머리끈
	PlaceholderArt._px(img, 8, 2, hair_hi)
	PlaceholderArt._px(img, 11, 3, hair_hi)
	return img


## 언월도 (사용자 제공 설정): 홍루의 키보다 긴 장병기. 자루에 붉은 천이 감겨 있고,
## 날 끝 부분에 '太虛幻境' 각인. 픽셀이 작아 글자는 읽히지 않고 날 끝 쪽 밝은 각인 무늬로만 표현한다.
## 일러스트 기준: 끝 장식, 은색 마름모 이음쇠, 늘어진 붉은 끈, 등이 톱니진 넓고 휜 검은 날.
## hand = 쥔 손(자루 중간), dir = 날 끝 방향, edge = 날(칼날 쪽)이 dir 의 왼쪽(-1)/오른쪽(+1) 중 어디인지.
static func _guandao(img: Image, hand: Vector2, dir: Vector2, edge: float) -> void:
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x) * edge
	var put := func(t: float, sv: float, c: Color) -> void:
		var p := hand + dir * t + perp * sv
		PlaceholderArt._px(img, int(round(p.x)), int(round(p.y)), c)
	# 자루 끝 장식
	put.call(-16.0, 0.0, Color("#8a8e94"))
	for sv in [-1.0, 1.0]:
		put.call(-15.0, sv, Color("#3a3c42"))
	# 붉은 천을 감은 자루
	var t := -15.0
	while t <= 17.0:
		var wrap_c := Color("#9a2222") if int(t * 2.0) % 3 != 0 else Color("#5a1212")
		put.call(t, 0.0, wrap_c)
		t += 0.5
	# 은색 마름모 이음쇠 (자루 양쪽 끝)
	for c0 in [-12.0, 17.5]:
		put.call(c0 - 1.0, 0.0, Color("#c8ccd2"))
		put.call(c0 + 1.0, 0.0, Color("#c8ccd2"))
		put.call(c0, 1.0, Color("#c8ccd2"))
		put.call(c0, -1.0, Color("#c8ccd2"))
		put.call(c0, 0.0, Color("#1a1a1e"))
	# 늘어진 붉은 끈 (화면 아래로 흔들리며)
	var tie := hand + dir * -11.0
	for k in range(1, 8):
		PlaceholderArt._px(img, int(round(tie.x)) + (1 if k % 3 == 1 else 0), int(round(tie.y)) + k, Color("#a82424"))
		if k < 6:
			PlaceholderArt._px(img, int(round(tie.x)) + 2 + (k % 2), int(round(tie.y)) + k, Color("#7a1818"))
	# 넓고 휜 검은 날: 등(-) 쪽은 톱니, 날(+) 쪽은 밝게 빛남
	const B0 := 19.0
	const B1 := 34.0
	t = B0
	while t <= B1:
		var k := (t - B0) / (B1 - B0)
		var width := 1.2 + 3.2 * sin(PI * minf(k * 1.15, 1.0))
		var bend := 2.2 * k * k  # 끝으로 갈수록 날 쪽으로 휘어 올라감
		var sv := -1.0
		while sv <= width:
			# 몸통은 어두운 금속이지만 바닥보다 밝게, 등 쪽은 더 어둡게, 날은 하얗게 빛남
			var c := Color("#50535b") if sv > width * 0.35 else Color("#3a3c43")
			if sv >= width - 0.9:
				c = Color("#eef0f4")
			elif sv <= -0.6:
				c = Color("#141518") if int(t * 2.0) % 2 == 0 else Color(0, 0, 0, 0)
			if c.a > 0.0:
				put.call(t, sv - bend, c)
			sv += 0.5
		# 날 끝 쪽 '太虛幻境' 각인
		if k > 0.62 and k < 0.92 and int(t * 2.0) % 3 != 0:
			put.call(t, width * 0.4 - bend, Color("#1c1d22"))
		t += 0.25
	# 등 쪽 갈고리 홈
	put.call(B0 + 6.0, -1.0, Color(0, 0, 0, 0))
	put.call(B1 + 0.5, -2.6, Color("#e8eaee"))  # 휘어 올라간 날 끝


## 홍루 한 프레임. pose: idle(한 손으로 날을 아래로 늘어뜨림) / ready(머리 위로 젖힘) / strike(앞으로 크게 휘두름) / follow(휘두른 뒤 아래로)
static func hong_lu(pose: String = "idle") -> ImageTexture:
	return _cached("hl_" + pose, HL_W, HL_H, func(img: Image) -> void:
		var ox := HL_OX
		var oy := HL_OY
		var cx := ox + 10
		var coat := Color("#2d2e33")
		var skin := Color("#f0e2d6")
		if pose == "idle":
			var hand := Vector2(cx - 7, oy + 20)
			_guandao(img, hand, Vector2(-0.9, 0.45), -1.0)
			_blend_body(img, _hong_lu_body(true), ox, oy)
			_sleeve_arm(img, Vector2(cx - 6, oy + 12), hand, coat)
			PlaceholderArt._px(img, int(hand.x) + 1, int(hand.y) - 1, Color("#c0302a"))
			PlaceholderArt._px(img, int(hand.x), int(hand.y), skin)
			return
		var hand1: Vector2
		var dir: Vector2
		var edge := 1.0
		match pose:
			"ready":
				hand1 = Vector2(cx + 3, oy + 12)
				dir = Vector2(-0.55, -1)
				edge = -1.0
			"strike":
				hand1 = Vector2(cx + 7, oy + 15)
				dir = Vector2(1, 0.1)
			_:
				hand1 = Vector2(cx + 5, oy + 17)
				dir = Vector2(0.85, 0.55)
		var hand2 := hand1 - dir.normalized() * 5.0
		if pose == "ready":  # 머리 위로 젖힐 때는 날이 몸 뒤로
			_guandao(img, hand1, dir, edge)
			_blend_body(img, _hong_lu_body(false), ox, oy)
		else:
			_blend_body(img, _hong_lu_body(false), ox, oy)
			_guandao(img, hand1, dir, edge)
		_sleeve_arm(img, Vector2(cx - 5, oy + 12), hand2, coat)
		_sleeve_arm(img, Vector2(cx + 5, oy + 12), hand1, coat)
		for h: Vector2 in [hand1, hand2]:
			PlaceholderArt._px(img, int(round(h.x)), int(round(h.y)), skin)
	)


# ───────────────────────── 히스클리프 ─────────────────────────

## 히스클리프 몸통 (20x33, 오른팔 제외). 사용자 제공 공식 일러스트 참고.
## 큰 키와 긴 다리, 흐트러진 갈색 머리, 구릿빛 피부, 소매를 걷은 흰 셔츠, 검은 가죽 하네스(멜빵),
## 느슨하게 맨 빨간 넥타이, 사원증, 은색 고리가 달린 검은 벨트, 긴 검은 바지, 갈색 구두. 왼손은 주머니에.
static func _heathcliff_body() -> Image:
	var img := Image.create(20, 33, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var shirt := Color("#e8e4d8")
	var shirt_dk := Color("#c2beb2")
	var skin := Color("#a8705a")
	var skin_dk := Color("#86543f")
	var hair := Color("#4a2e1e")
	var hair_hi := Color("#6a4630")
	var pants := Color("#1e2228")
	var strap := Color("#141416")
	# 구두
	PlaceholderArt._rect(img, 5, 31, 4, 2, Color("#2e2018"))
	PlaceholderArt._rect(img, 11, 31, 4, 2, Color("#2e2018"))
	PlaceholderArt._px(img, 5, 31, Color("#4a3426"))
	PlaceholderArt._px(img, 14, 31, Color("#4a3426"))
	# 긴 검은 바지 (다리 길게)
	PlaceholderArt._rect(img, 6, 18, 8, 13, pants)
	PlaceholderArt._rect(img, 9, 22, 2, 9, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 7, 20, 1, 10, Color("#2c3440"))
	PlaceholderArt._rect(img, 12, 20, 1, 10, Color("#2c3440"))
	# 검은 벨트 + 은색 고리
	PlaceholderArt._rect(img, 6, 17, 8, 1, strap)
	for bx in [6, 9, 12]:
		PlaceholderArt._px(img, bx, 17, Color("#c8ccd0"))
	# 흰 셔츠 (몸통)
	PlaceholderArt._rect(img, 5, 10, 10, 7, shirt)
	PlaceholderArt._rect(img, 5, 10, 1, 7, shirt_dk)
	PlaceholderArt._rect(img, 8, 12, 1, 5, shirt_dk)
	# 하네스: 양쪽 멜빵 + 가슴 가로띠
	PlaceholderArt._rect(img, 6, 10, 1, 7, strap)
	PlaceholderArt._rect(img, 13, 10, 1, 7, strap)
	PlaceholderArt._rect(img, 6, 13, 8, 1, strap)
	PlaceholderArt._px(img, 6, 13, Color("#a8acb0"))
	PlaceholderArt._px(img, 13, 13, Color("#a8acb0"))
	# 느슨한 빨간 넥타이
	PlaceholderArt._rect(img, 10, 10, 1, 2, Color("#9a1c1c"))
	PlaceholderArt._rect(img, 10, 12, 2, 4, Color("#8a1818"))
	PlaceholderArt._px(img, 11, 16, Color("#8a1818"))
	# 사원증
	PlaceholderArt._rect(img, 7, 14, 2, 3, Color("#e8e6e0"))
	PlaceholderArt._px(img, 7, 14, Color("#e0602a"))
	PlaceholderArt._px(img, 8, 14, Color("#e0602a"))
	PlaceholderArt._px(img, 7, 15, Color("#8a6a5a"))
	# 왼팔(화면 왼쪽): 걷은 소매, 손은 바지 주머니에
	PlaceholderArt._rect(img, 3, 10, 2, 4, shirt)
	PlaceholderArt._rect(img, 3, 14, 2, 3, skin)
	PlaceholderArt._px(img, 3, 15, skin_dk)
	PlaceholderArt._rect(img, 4, 17, 2, 1, skin_dk)
	# 목, 얼굴 (찌푸린 눈매)
	PlaceholderArt._rect(img, 9, 9, 2, 1, skin)
	PlaceholderArt._rect(img, 7, 3, 6, 6, skin)
	PlaceholderArt._rect(img, 7, 8, 6, 1, skin_dk)
	PlaceholderArt._rect(img, 8, 5, 1, 1, Color("#2a1a12"))
	PlaceholderArt._rect(img, 11, 5, 1, 1, Color("#2a1a12"))
	PlaceholderArt._rect(img, 8, 4, 1, 1, hair)
	PlaceholderArt._rect(img, 11, 4, 1, 1, hair)
	PlaceholderArt._rect(img, 9, 7, 2, 1, skin_dk)
	# 흐트러진 갈색 머리
	PlaceholderArt._rect(img, 6, 0, 8, 3, hair)
	PlaceholderArt._rect(img, 6, 3, 1, 4, hair)
	PlaceholderArt._rect(img, 13, 2, 1, 4, hair)
	PlaceholderArt._px(img, 5, 1, hair)
	PlaceholderArt._px(img, 14, 1, hair)
	PlaceholderArt._px(img, 9, 3, hair)
	PlaceholderArt._px(img, 12, 3, hair)
	PlaceholderArt._px(img, 8, 0, hair_hi)
	PlaceholderArt._px(img, 11, 1, hair_hi)
	return img


## 큰 금속 야구방망이 (사용자 제공 설정): 평범한 금속 배트에 'REVENGE'가 새겨져 있다.
## 스테이지 6 이후 VENGE 를 갈아내고 'REmember'로 새로 새긴 배트는 engraving="REmember" (아직 쓰지 않음).
## 픽셀이 작아 글자는 읽히지 않고 긁어 새긴 흰 문자 무늬로 표현한다. hand = 쥔 손, dir = 배트 끝 방향.
static func _bat(img: Image, hand: Vector2, dir: Vector2, engraving: String = "REVENGE") -> void:
	const LENGTH := 32.0
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, sv: float, c: Color) -> void:
		var q := hand + dir * t + perp * sv
		PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), c)
	# 손잡이 끝 노브
	for sv in [-1.0, 0.0, 1.0]:
		put.call(-4.0, sv, Color("#2a2a2e"))
	# 손잡이 (가늘고 감긴 그립)
	for t in range(-3, 6):
		put.call(t, 0.0, Color("#3a3a40") if t % 2 == 0 else Color("#24242a"))
	# 몸통: 끝으로 갈수록 굵어진다 (검은 금속 + 위쪽 밝은 반사 + 긁힌 자국)
	var letters := engraving.length()
	var t := 6.0
	while t <= LENGTH:
		var k := (t - 6.0) / (LENGTH - 6.0)
		var half := lerpf(0.6, 2.0, minf(1.0, k * 1.6))
		var sv := -half
		while sv <= half + 0.01:
			var c := Color("#1c1c20")
			if sv <= -half + 0.5:
				c = Color("#8a8e96")  # 반사
			elif sv >= half - 0.5:
				c = Color("#0c0c0e")
			put.call(t, sv, c)
			sv += 0.5
		# 새긴 글자: 배트 굵은 부분에 글자 수만큼 흰 획
		if k > 0.35 and k < 0.92:
			var slot := int((k - 0.35) / 0.57 * letters * 2.0)
			if slot % 2 == 0:
				put.call(t, 0.0, Color("#e8e8e4"))
				if int(t * 4.0) % 3 == 0:
					put.call(t, -0.8, Color("#c8c8c4"))
		t += 0.25
	put.call(LENGTH + 0.5, 0.0, Color("#3a3a40"))
	put.call(0.0, 0.0, Color("#a8705a"))  # 손


## 히스클리프 한 프레임. pose: idle(배트를 어깨에 멤) / ready(높이 치켜듦) / strike(앞으로 크게 휘두름) / follow(휘두른 뒤)
static func heathcliff(pose: String = "idle") -> ImageTexture:
	return _cached("hc_" + pose, HC_W, HC_H, func(img: Image) -> void:
		var ox := HC_OX
		var oy := HC_OY
		var cx := ox + 10
		var hand: Vector2
		var dir: Vector2
		var behind := false
		match pose:
			"ready":
				hand = Vector2(cx + 3, oy + 6)
				dir = Vector2(-0.7, -1)
				behind = true
			"strike":
				hand = Vector2(cx + 8, oy + 13)
				dir = Vector2(1, -0.12)
			"follow":
				hand = Vector2(cx + 6, oy + 16)
				dir = Vector2(0.75, 0.9)
			_:
				hand = Vector2(cx + 5, oy + 7)
				dir = Vector2(-1, -0.32)
				behind = true
		if behind:  # 어깨 뒤로 넘긴 배트는 머리·몸 뒤로 지나간다
			_bat(img, hand, dir)
			_blend_body(img, _heathcliff_body(), ox, oy)
		else:
			_blend_body(img, _heathcliff_body(), ox, oy)
			_bat(img, hand, dir)
		# 오른팔: 걷은 흰 소매 + 구릿빛 팔뚝으로 배트를 쥔다
		var shoulder := Vector2(cx + 4, oy + 11)
		var elbow := shoulder.lerp(hand, 0.45)
		_line(img, shoulder, elbow, Color("#e8e4d8"))
		_line(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), Color("#c2beb2"))
		_line(img, elbow, hand, Color("#a8705a"))
		_line(img, elbow + Vector2(0, 1), hand + Vector2(0, 1), Color("#86543f"))
		PlaceholderArt._px(img, int(round(hand.x)), int(round(hand.y)), Color("#a8705a"))
	)


# ───────────────── 이스마엘 (사용자 제공 일러스트·설정) ─────────────────
## 무릎까지 내려오는 긴 주황 곱슬머리, 땋은 머리띠와 흰 리본, 노란 눈, 주근깨,
## 검은 정장 + 흰 셔츠 + 빨간 넥타이, 굵은 검은 벨트, 갈색 부츠.
static func _ishmael_body() -> Image:
	var img := Image.create(24, 34, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var hair := Color("#e0601e")
	var hair_hi := Color("#f2873a")
	var hair_dk := Color("#a83c16")
	var suit := Color("#22242a")
	var suit_hi := Color("#3c4048")
	var skin := Color("#f0d6c2")
	var skin_dk := Color("#d8b8a2")
	# 등 뒤로 넓게 퍼진 긴 머리 (몸 뒤, 무릎 높이까지 물결친다)
	for y in range(2, 28):
		var spread := 3 + int(min(y, 18) / 3.0)
		var wave := int(round(sin(y * 0.9) * 1.2))
		for x in range(12 - spread - 3 + wave, 12 + spread + 3 + wave):
			var c := hair
			if (x + y) % 5 == 0:
				c = hair_hi
			elif (x * 2 + y) % 7 == 0 or y > 24:
				c = hair_dk
			PlaceholderArt._px(img, x, y, c)
	# 갈색 부츠
	PlaceholderArt._rect(img, 7, 31, 4, 3, Color("#4a2e20"))
	PlaceholderArt._rect(img, 13, 31, 4, 3, Color("#4a2e20"))
	PlaceholderArt._px(img, 8, 32, Color("#c8c0b0"))
	PlaceholderArt._px(img, 14, 32, Color("#c8c0b0"))
	# 검은 정장 바지 (가운데 주름선)
	PlaceholderArt._rect(img, 8, 20, 8, 11, suit)
	PlaceholderArt._rect(img, 11, 23, 2, 8, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 9, 21, 1, 9, suit_hi)
	PlaceholderArt._rect(img, 14, 21, 1, 9, suit_hi)
	# 굵은 검은 벨트 + 은색 버클
	PlaceholderArt._rect(img, 7, 18, 10, 2, Color("#121214"))
	PlaceholderArt._rect(img, 11, 18, 2, 2, Color("#b8bcc2"))
	PlaceholderArt._px(img, 11, 18, Color("#121214"))
	# 재킷 (아래 단이 해진 검은 정장)
	PlaceholderArt._rect(img, 7, 10, 10, 8, suit)
	PlaceholderArt._rect(img, 7, 10, 1, 9, suit_hi)
	PlaceholderArt._rect(img, 16, 10, 1, 9, Color("#18191d"))
	PlaceholderArt._px(img, 7, 20, suit)
	PlaceholderArt._px(img, 16, 20, suit)
	PlaceholderArt._px(img, 9, 19, suit)
	# 흰 셔츠 깃 + 빨간 넥타이
	PlaceholderArt._rect(img, 10, 10, 4, 3, Color("#ecece6"))
	PlaceholderArt._rect(img, 11, 10, 2, 1, Color("#9a1c1c"))
	PlaceholderArt._rect(img, 11, 11, 2, 5, Color("#8a1818"))
	PlaceholderArt._px(img, 10, 13, suit)
	PlaceholderArt._px(img, 13, 13, suit)
	# 사원증 (빨간 머리띠 표찰) + 소매 끝 빨간 줄
	PlaceholderArt._rect(img, 8, 12, 2, 3, Color("#e8e6e0"))
	PlaceholderArt._px(img, 8, 12, Color("#c82020"))
	PlaceholderArt._px(img, 9, 12, Color("#c82020"))
	PlaceholderArt._px(img, 15, 11, Color("#e8e8e8"))  # 가슴의 번호 표식
	PlaceholderArt._rect(img, 5, 10, 2, 7, suit)  # 왼팔 (방패를 든 팔, 방패에 가려진다)
	PlaceholderArt._px(img, 5, 16, Color("#c02a2a"))
	PlaceholderArt._px(img, 6, 16, Color("#c02a2a"))
	# 목, 얼굴: 노란 눈, 주근깨, 무표정
	PlaceholderArt._rect(img, 11, 9, 2, 1, skin_dk)
	PlaceholderArt._rect(img, 9, 3, 6, 6, skin)
	PlaceholderArt._rect(img, 9, 8, 6, 1, skin_dk)
	PlaceholderArt._px(img, 10, 5, Color("#c8a830"))
	PlaceholderArt._px(img, 13, 5, Color("#c8a830"))
	PlaceholderArt._px(img, 10, 4, Color("#7a3a18"))
	PlaceholderArt._px(img, 13, 4, Color("#7a3a18"))
	PlaceholderArt._px(img, 10, 6, Color("#d89a78"))
	PlaceholderArt._px(img, 13, 6, Color("#d89a78"))
	PlaceholderArt._px(img, 11, 7, skin_dk)
	PlaceholderArt._px(img, 12, 7, skin_dk)
	# 앞머리와 정수리
	PlaceholderArt._rect(img, 8, 0, 8, 3, hair)
	PlaceholderArt._rect(img, 8, 3, 1, 6, hair)
	PlaceholderArt._rect(img, 15, 3, 1, 6, hair)
	PlaceholderArt._px(img, 9, 3, hair)
	PlaceholderArt._px(img, 14, 3, hair_dk)
	PlaceholderArt._px(img, 11, 0, hair_hi)
	PlaceholderArt._px(img, 13, 1, hair_hi)
	# 땋은 머리띠 + 흰 리본
	for x in range(8, 16):
		PlaceholderArt._px(img, x, 1, Color("#9a6a34") if x % 2 == 0 else Color("#6e4824"))
	PlaceholderArt._rect(img, 15, 2, 2, 2, Color("#f4f4f0"))
	PlaceholderArt._px(img, 16, 4, Color("#f4f4f0"))
	return img


## 'HEARSE'(영구차)가 새겨진 타원 방패 (사용자 제공 설정).
## 검은 판에 은색 테두리와 세로 골, 가운데에 새긴 글자를 흰 획 여섯 개로 표현한다.
static func _shield(img: Image, center: Vector2i) -> void:
	const RX := 5.0
	const RY := 10.0
	for y in range(-10, 11):
		for x in range(-5, 6):
			var d := (x * x) / (RX * RX) + (y * y) / (RY * RY)
			if d > 1.0:
				continue
			var c := Color("#16161a")
			if d > 0.72:
				c = Color("#a8acb2") if (x + y) % 3 != 0 else Color("#e0e2e6")
			elif x % 2 == 0:
				c = Color("#5a5e66") if y % 4 != 0 else Color("#8c9098")
			PlaceholderArt._px(img, center.x + x, center.y + y, c)
	# 새긴 글자 HEARSE: 방패 한가운데 세로로 여섯 획
	for i in 6:
		PlaceholderArt._px(img, center.x + (1 if i % 2 == 0 else -1) * 0, center.y - 5 + i * 2, Color("#f0f0ec"))
		PlaceholderArt._px(img, center.x + 1, center.y - 5 + i * 2, Color("#d0d0cc"))


## 긴 자루 메이스: 검은 자루 끝에 은빛 날(플랜지)이 달린 마름모꼴 머리.
static func _mace(img: Image, hand: Vector2, dir: Vector2) -> void:
	const LENGTH := 30.0
	const HEAD := 22.0
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, sv: float, c: Color) -> void:
		var q := hand + dir * t + perp * sv
		PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), c)
	var t := -4.0
	while t <= HEAD:
		put.call(t, 0.0, Color("#3a3a42") if int(t) % 3 else Color("#5a5a64"))
		put.call(t, 0.6, Color("#1a1a1e"))
		t += 0.5
	put.call(-4.5, 0.0, Color("#8a8e96"))
	# 머리: 가운데가 가장 넓은 마름모, 은빛 날과 검은 홈이 번갈아
	t = HEAD
	while t <= LENGTH:
		var k := (t - HEAD) / (LENGTH - HEAD)
		var half := 4.2 * (1.0 - absf(k - 0.45) / 0.55)
		var sv := -half
		while sv <= half + 0.01:
			var c := Color("#16161a")
			if absf(sv) > half - 0.6:
				c = Color("#c8ccd2")
			elif int(round(sv * 2.0)) % 2 == 0:
				c = Color("#6a6e76")
			put.call(t, sv, c)
			sv += 0.5
		put.call(t, 0.0, Color("#e8eaee") if k < 0.6 else Color("#2a2a30"))
		t += 0.33
	put.call(LENGTH + 0.6, 0.0, Color("#a0a4aa"))


## 이스마엘 한 프레임. pose: idle(메이스를 아래로 늘어뜨림) / ready(머리 위로 치켜듦)
## / strike(앞으로 내리찍음) / follow(바닥까지 찍은 뒤)
static func ishmael(pose: String = "idle") -> ImageTexture:
	return _cached("is_" + pose, IS_W, IS_H, func(img: Image) -> void:
		var ox := IS_OX
		var oy := IS_OY
		var cx := ox + 12
		var hand: Vector2
		var dir: Vector2
		var behind := false
		match pose:
			"ready":
				hand = Vector2(cx + 3, oy + 5)
				dir = Vector2(-0.45, -1)
				behind = true
			"strike":
				hand = Vector2(cx + 8, oy + 10)
				dir = Vector2(1, -0.25)
			"follow":
				hand = Vector2(cx + 7, oy + 14)
				dir = Vector2(1, 0.42)
			_:
				hand = Vector2(cx + 6, oy + 16)
				dir = Vector2(0.9, 0.5)
		if behind:
			_mace(img, hand, dir)
			_blend_body(img, _ishmael_body(), ox, oy)
		else:
			_blend_body(img, _ishmael_body(), ox, oy)
		# 왼손의 방패: 몸 앞(화면 왼쪽)에서 든다
		_shield(img, Vector2i(ox + 5, oy + 17))
		if not behind:
			_mace(img, hand, dir)
		# 오른팔: 검은 소매 + 빨간 소매 줄, 흰 손
		var shoulder := Vector2(cx + 4, oy + 11)
		var elbow := shoulder.lerp(hand, 0.5)
		_line(img, shoulder, elbow, Color("#22242a"))
		_line(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), Color("#3c4048"))
		_line(img, elbow, hand, Color("#22242a"))
		PlaceholderArt._px(img, int(round(hand.x)), int(round(hand.y)), Color("#f0d6c2"))
	)


# ───────────────── 로쟈 (사용자 제공 일러스트·설정) ─────────────────
## 허리까지 내려오는 긴 갈색 웨이브 머리, 파란 눈, 초커, 깃을 연 흰 셔츠,
## 발목까지 오는 검은 롱코트(붉은 안감, 해진 밑단), 굵은 벨트, 검은 부츠. 왼손은 머리 뒤로 올린다.
static func _rodya_body() -> Image:
	var img := Image.create(24, 34, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var hair := Color("#8a6236")
	var hair_hi := Color("#b08450")
	var hair_dk := Color("#5e3e20")
	var coat := Color("#1e2024")
	var coat_hi := Color("#383c44")
	var skin := Color("#f2dccc")
	var skin_dk := Color("#dcbcaa")
	# 등 뒤의 긴 머리 (허리 아래까지)
	for y in range(2, 22):
		var spread := 2 + int(min(y, 12) / 3.0)
		var wave := int(round(sin(y * 0.8) * 1.0))
		for x in range(12 - spread - 3 + wave, 12 + spread + 3 + wave):
			var c := hair
			if (x + y) % 4 == 0:
				c = hair_hi
			elif (x * 3 + y) % 7 == 0 or y > 19:
				c = hair_dk
			PlaceholderArt._px(img, x, y, c)
	# 검은 부츠
	PlaceholderArt._rect(img, 8, 31, 4, 3, Color("#141416"))
	PlaceholderArt._rect(img, 13, 31, 4, 3, Color("#141416"))
	PlaceholderArt._px(img, 9, 31, Color("#5a5a60"))
	# 검은 바지
	PlaceholderArt._rect(img, 9, 20, 6, 11, Color("#18191c"))
	PlaceholderArt._rect(img, 11, 23, 2, 8, Color(0, 0, 0, 0))
	# 롱코트: 양옆으로 벌어진 자락이 발목까지, 안쪽은 붉은 안감
	PlaceholderArt._rect(img, 6, 10, 12, 10, coat)
	PlaceholderArt._rect(img, 5, 18, 4, 12, coat)
	PlaceholderArt._rect(img, 15, 18, 4, 12, coat)
	PlaceholderArt._rect(img, 8, 20, 1, 9, Color("#5a1418"))
	PlaceholderArt._rect(img, 15, 20, 1, 9, Color("#5a1418"))
	PlaceholderArt._rect(img, 6, 11, 1, 18, coat_hi)
	PlaceholderArt._rect(img, 17, 12, 1, 17, Color("#141518"))
	# 해진 밑단 (구멍)
	for hx in [5, 7, 16, 18]:
		PlaceholderArt._px(img, hx, 29, Color(0, 0, 0, 0))
	PlaceholderArt._px(img, 6, 28, Color(0, 0, 0, 0))
	PlaceholderArt._px(img, 17, 27, Color(0, 0, 0, 0))
	# 앞섶의 단추
	PlaceholderArt._px(img, 7, 22, Color("#4a4e56"))
	PlaceholderArt._px(img, 7, 25, Color("#4a4e56"))
	# 굵은 벨트 + 은색 버클
	PlaceholderArt._rect(img, 7, 16, 10, 2, Color("#0e0e10"))
	PlaceholderArt._rect(img, 10, 16, 2, 2, Color("#c0c4ca"))
	PlaceholderArt._px(img, 15, 16, Color("#9a9ea6"))
	# 깃을 연 흰 셔츠 + 빨간 줄 표식
	PlaceholderArt._rect(img, 10, 10, 4, 5, Color("#ecebe4"))
	PlaceholderArt._rect(img, 11, 12, 2, 3, skin_dk)
	PlaceholderArt._px(img, 9, 10, Color("#d8d6ce"))
	PlaceholderArt._px(img, 14, 10, Color("#d8d6ce"))
	PlaceholderArt._px(img, 15, 13, Color("#c02a2a"))
	PlaceholderArt._px(img, 15, 14, Color("#c02a2a"))
	# 사원증
	PlaceholderArt._rect(img, 15, 18, 2, 3, Color("#e8e6e0"))
	PlaceholderArt._px(img, 15, 18, Color("#e0602a"))
	# 목(초커), 얼굴: 파란 눈, 눈물점, 옅은 입술
	PlaceholderArt._rect(img, 11, 9, 2, 1, Color("#141416"))
	PlaceholderArt._rect(img, 9, 3, 6, 6, skin)
	PlaceholderArt._rect(img, 9, 8, 6, 1, skin_dk)
	PlaceholderArt._px(img, 10, 5, Color("#4a70b0"))
	PlaceholderArt._px(img, 13, 5, Color("#4a70b0"))
	PlaceholderArt._px(img, 10, 4, Color("#3a2a1e"))
	PlaceholderArt._px(img, 13, 4, Color("#3a2a1e"))
	PlaceholderArt._px(img, 14, 6, Color("#5a3a2a"))
	PlaceholderArt._px(img, 11, 7, Color("#c88a80"))
	PlaceholderArt._px(img, 12, 7, Color("#c88a80"))
	# 가르마 탄 앞머리
	PlaceholderArt._rect(img, 8, 0, 8, 3, hair)
	PlaceholderArt._rect(img, 8, 3, 1, 7, hair)
	PlaceholderArt._rect(img, 15, 3, 1, 7, hair)
	PlaceholderArt._px(img, 9, 3, hair)
	PlaceholderArt._px(img, 10, 0, hair_hi)
	PlaceholderArt._px(img, 13, 1, hair_hi)
	PlaceholderArt._px(img, 12, 0, hair_dk)
	# 왼팔: 검은 소매(빨간 줄)를 머리 뒤로 올린다
	PlaceholderArt._rect(img, 5, 6, 2, 6, coat)
	PlaceholderArt._rect(img, 6, 3, 2, 3, coat)
	PlaceholderArt._px(img, 5, 7, Color("#c02a2a"))
	PlaceholderArt._px(img, 6, 7, Color("#c02a2a"))
	PlaceholderArt._rect(img, 7, 2, 2, 2, skin)
	return img


## 큰 도끼 프랑시스카 (사용자 제공 설정): 살짝 휜 검은 자루 끝에 초승달 모양 은빛 날,
## 날에는 'РАСКО́Л'이 새겨져 있다. 작은 픽셀이라 글자는 날 위의 검은 획 여섯 개로 표현한다.
## hand = 쥔 손, dir = 자루 끝 방향. 날은 dir 의 오른쪽(perp 쪽)으로 난다.
static func _francisca(img: Image, hand: Vector2, dir: Vector2) -> void:
	const LENGTH := 22.0
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, sv: float, c: Color) -> void:
		var q := hand + dir * t + perp * sv
		PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), c)
	# 자루: 끝으로 갈수록 날 반대쪽으로 살짝 휜다, 감긴 그립
	var t := -5.0
	while t <= LENGTH + 1.0:
		var bend := -0.0025 * (t + 5.0) * (t + 5.0) * 0.6
		var c := Color("#2a2a30") if t > 4.0 else (Color("#5a5a62") if int(t * 2.0) % 2 == 0 else Color("#3a3a40"))
		put.call(t, bend, c)
		put.call(t, bend - 0.6, Color("#141418"))
		t += 0.4
	# 초승달 날: 자루 끝 부근에서 perp 쪽으로 넓게 퍼진다
	const C := LENGTH - 2.0
	t = C - 6.5
	while t <= C + 6.5:
		var u := (t - C) / 6.5
		var reach := 2.0 + 6.0 * (1.0 - u * u)   # 가운데가 가장 깊다
		var root := 0.5 + 2.5 * absf(u) * absf(u) # 양 끝은 날이 얇고 가늘게 휜다
		var sv := root
		while sv <= reach:
			var col := Color("#a8acb2")
			if sv > reach - 1.0:
				col = Color("#eceef0")  # 벼린 날 끝
			elif int(round(t * 1.7 + sv * 2.3)) % 4 == 0:
				col = Color("#6a6e76")  # 얼룩
			put.call(t, sv, col)
			sv += 0.4
		t += 0.3
	# 날 위의 새긴 글자 РАСКО́Л (검은 획 여섯 개)
	for i in 6:
		put.call(C - 3.5 + i * 1.4, 3.6, Color("#1a1a1e"))
		put.call(C - 3.5 + i * 1.4, 4.2, Color("#2a2a30"))
	# 날과 자루를 잇는 검은 목
	for k in [-1.5, -0.5, 0.5, 1.5]:
		put.call(C + k, 0.5, Color("#1e1e22"))
		put.call(C + k, 1.2, Color("#1e1e22"))


## 로쟈 한 프레임. pose: idle(도끼를 낮게 듦) / ready(어깨 너머로 치켜듦)
## / strike(앞으로 내리침) / follow(내리친 뒤)
static func rodya(pose: String = "idle") -> ImageTexture:
	return _cached("ro_" + pose, RO_W, RO_H, func(img: Image) -> void:
		var ox := RO_OX
		var oy := RO_OY
		var cx := ox + 12
		var hand: Vector2
		var dir: Vector2
		var behind := false
		match pose:
			"ready":
				hand = Vector2(cx + 3, oy + 6)
				dir = Vector2(-0.5, -1)
				behind = true
			"strike":
				hand = Vector2(cx + 8, oy + 11)
				dir = Vector2(1, -0.15)
			"follow":
				hand = Vector2(cx + 7, oy + 15)
				dir = Vector2(1, 0.55)
			_:
				hand = Vector2(cx + 6, oy + 17)
				dir = Vector2(1, 0.3)
		if behind:
			_francisca(img, hand, dir)
			_blend_body(img, _rodya_body(), ox, oy)
		else:
			_blend_body(img, _rodya_body(), ox, oy)
			_francisca(img, hand, dir)
		# 오른팔: 검은 코트 소매(빨간 줄), 흰 손
		var shoulder := Vector2(cx + 5, oy + 11)
		var elbow := shoulder.lerp(hand, 0.5)
		_line(img, shoulder, elbow, Color("#1e2024"))
		_line(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), Color("#383c44"))
		_line(img, elbow, hand, Color("#1e2024"))
		var cuff := elbow.lerp(hand, 0.7)
		PlaceholderArt._px(img, int(round(cuff.x)), int(round(cuff.y)), Color("#c02a2a"))
		PlaceholderArt._px(img, int(round(hand.x)), int(round(hand.y)), Color("#f2dccc"))
	)


# ───────────────── 싱클레어 (사용자 제공 일러스트·설정) ─────────────────
## 짧은 금발, 노란 눈, 흰 셔츠 + 빨간 넥타이 + 멜빵, 정강이까지 오는 검은 코트(붉은 안감),
## 검은 장갑, 검은 바지와 구두.
static func _sinclair_body() -> Image:
	var img := Image.create(22, 34, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var hair := Color("#d8b048")
	var hair_hi := Color("#f0d070")
	var hair_dk := Color("#a88030")
	var coat := Color("#202226")
	var coat_hi := Color("#3a3e46")
	var skin := Color("#f0dcc8")
	var skin_dk := Color("#d8bea8")
	# 검은 구두
	PlaceholderArt._rect(img, 6, 31, 4, 3, Color("#121214"))
	PlaceholderArt._rect(img, 12, 31, 4, 3, Color("#121214"))
	PlaceholderArt._px(img, 7, 31, Color("#4a4a50"))
	PlaceholderArt._px(img, 13, 31, Color("#4a4a50"))
	# 검은 바지 (주름선)
	PlaceholderArt._rect(img, 7, 19, 8, 12, Color("#26282e"))
	PlaceholderArt._rect(img, 10, 22, 2, 9, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 8, 21, 1, 9, Color("#3a3e46"))
	PlaceholderArt._rect(img, 13, 21, 1, 9, Color("#3a3e46"))
	# 코트: 앞이 열려 붉은 안감이 보이고, 정강이까지 뾰족한 자락
	PlaceholderArt._rect(img, 4, 10, 3, 18, coat)
	PlaceholderArt._rect(img, 15, 10, 3, 18, coat)
	PlaceholderArt._rect(img, 6, 17, 1, 10, Color("#5a1418"))
	PlaceholderArt._rect(img, 15, 17, 1, 10, Color("#5a1418"))
	PlaceholderArt._rect(img, 4, 10, 1, 17, coat_hi)
	PlaceholderArt._px(img, 4, 28, coat)
	PlaceholderArt._px(img, 17, 28, coat)
	PlaceholderArt._px(img, 17, 29, coat)
	# 흰 셔츠 + 검은 멜빵 + 빨간 넥타이
	PlaceholderArt._rect(img, 7, 10, 8, 8, Color("#ecebe4"))
	PlaceholderArt._rect(img, 7, 10, 1, 8, Color("#cccac2"))
	PlaceholderArt._rect(img, 8, 11, 1, 7, Color("#18181a"))
	PlaceholderArt._rect(img, 13, 11, 1, 7, Color("#18181a"))
	PlaceholderArt._rect(img, 10, 10, 2, 1, Color("#9a1c1c"))
	PlaceholderArt._rect(img, 10, 11, 2, 6, Color("#8a1818"))
	PlaceholderArt._px(img, 10, 17, Color("#8a1818"))
	# 벨트 + 은색 고리
	PlaceholderArt._rect(img, 7, 18, 8, 1, Color("#101012"))
	for bx in [8, 11, 13]:
		PlaceholderArt._px(img, bx, 18, Color("#b8bcc2"))
	# 사원증
	PlaceholderArt._rect(img, 12, 12, 2, 3, Color("#e8e6e0"))
	PlaceholderArt._px(img, 12, 12, Color("#c82020"))
	PlaceholderArt._px(img, 13, 12, Color("#c82020"))
	# 왼팔: 코트 소매(빨간 줄) + 검은 장갑, 아래로 내린다
	PlaceholderArt._rect(img, 2, 11, 2, 8, coat)
	PlaceholderArt._px(img, 2, 17, Color("#c02a2a"))
	PlaceholderArt._px(img, 3, 17, Color("#c02a2a"))
	PlaceholderArt._rect(img, 2, 19, 2, 2, Color("#16161a"))
	# 목, 얼굴: 노란 눈, 무표정
	PlaceholderArt._rect(img, 10, 9, 2, 1, skin_dk)
	PlaceholderArt._rect(img, 8, 3, 6, 6, skin)
	PlaceholderArt._rect(img, 8, 8, 6, 1, skin_dk)
	PlaceholderArt._px(img, 9, 5, Color("#c8a028"))
	PlaceholderArt._px(img, 12, 5, Color("#c8a028"))
	PlaceholderArt._px(img, 9, 4, Color("#7a5a20"))
	PlaceholderArt._px(img, 12, 4, Color("#7a5a20"))
	PlaceholderArt._px(img, 10, 7, skin_dk)
	# 짧은 금발 (귀 아래까지, 앞머리가 눈썹을 덮는다)
	PlaceholderArt._rect(img, 7, 0, 8, 3, hair)
	PlaceholderArt._rect(img, 7, 3, 1, 5, hair)
	PlaceholderArt._rect(img, 14, 3, 1, 5, hair)
	PlaceholderArt._px(img, 6, 2, hair_dk)
	PlaceholderArt._px(img, 15, 2, hair_dk)
	PlaceholderArt._px(img, 6, 6, hair_dk)
	PlaceholderArt._px(img, 15, 7, hair_dk)
	PlaceholderArt._px(img, 8, 3, hair)
	PlaceholderArt._px(img, 11, 3, hair)
	PlaceholderArt._px(img, 13, 3, hair_dk)
	PlaceholderArt._px(img, 9, 0, hair_hi)
	PlaceholderArt._px(img, 12, 1, hair_hi)
	return img


## 거대한 할버드 (사용자 제공 설정): 아주 긴 검은 자루, 끝에 창날, 한쪽에 초승달 도끼날,
## 반대쪽에 갈고리 가시. 도끼날에 'VOGEL'이 새겨져 있다 (검은 획 다섯 개로 표현).
## hand = 쥔 손, dir = 창끝 방향. 도끼날은 perp 쪽으로 난다.
static func _halberd(img: Image, hand: Vector2, dir: Vector2) -> void:
	const SHAFT := 30.0
	const TAIL := -12.0
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, sv: float, c: Color) -> void:
		var q := hand + dir * t + perp * sv
		PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), c)
	# 자루 (중간중간 은빛 마디)
	var t := TAIL
	while t <= SHAFT:
		var c := Color("#2c2c32")
		if absf(fmod(t, 9.0)) < 0.5:
			c = Color("#8a8e96")
		put.call(t, 0.0, c)
		put.call(t, 0.6, Color("#141418"))
		t += 0.4
	# 자루 끝 물미 (작은 뾰족 끝)
	put.call(TAIL - 0.6, 0.0, Color("#6a6e76"))
	put.call(TAIL - 1.4, 0.0, Color("#3a3a40"))
	# 맨 끝 창날: 길고 가는 마름모
	t = SHAFT
	while t <= SHAFT + 8.0:
		var k := (t - SHAFT) / 8.0
		var half := 1.6 * (1.0 - absf(k - 0.3) / 0.7)
		var sv := -half
		while sv <= half + 0.01:
			put.call(t, sv, Color("#c8ccd2") if sv < 0.0 else Color("#5a5e66"))
			sv += 0.4
		put.call(t, 0.0, Color("#1e1e22"))
		t += 0.3
	# 도끼날 반대쪽 갈고리 가시
	for i in 5:
		put.call(SHAFT - 5.0 + i * 0.3, -1.0 - i * 0.9, Color("#3a3a42") if i < 4 else Color("#a8acb2"))
	# 초승달 도끼날 (자루 쪽 목은 좁고, 날 끝은 넓게 휜다)
	const C := SHAFT - 5.0
	t = C - 6.0
	while t <= C + 5.0:
		var u := (t - C) / 6.0 if t < C else (t - C) / 5.0
		var reach := 3.0 + 6.0 * (1.0 - u * u)
		var root := 0.6 + 3.0 * maxf(0.0, absf(u) - 0.35)
		var sv := root
		while sv <= reach:
			var col := Color("#3a3a42") if int(round(t * 0.9 + sv)) % 3 else Color("#4c5058")
			if sv > reach - 0.9:
				col = Color("#eceef0")  # 벼린 날
			elif sv > reach - 2.0:
				col = Color("#a8acb2") if int(round(t * 1.3)) % 3 else Color("#6a6e76")
			put.call(t, sv, col)
			sv += 0.4
		t += 0.3
	# 날 위의 새긴 글자 VOGEL
	for i in 5:
		put.call(C - 3.0 + i * 1.5, 4.0, Color("#d8dade"))
	# 날과 자루를 잇는 목
	for k in [-1.0, 0.0, 1.0]:
		put.call(C + k, 0.8, Color("#5a5e66"))


## 싱클레어 한 프레임. pose: idle(할버드를 비스듬히 낮게 든다) / ready(머리 위로 치켜듦)
## / strike(앞으로 크게 내리벤다) / follow(벤 뒤)
static func sinclair(pose: String = "idle") -> ImageTexture:
	return _cached("sc_" + pose, SC_W, SC_H, func(img: Image) -> void:
		var ox := SC_OX
		var oy := SC_OY
		var cx := ox + 11
		var hand: Vector2
		var dir: Vector2
		var behind := false
		match pose:
			"ready":
				hand = Vector2(cx + 3, oy + 6)
				dir = Vector2(-0.55, -1)
				behind = true
			"strike":
				hand = Vector2(cx + 8, oy + 12)
				dir = Vector2(1, -0.1)
			"follow":
				hand = Vector2(cx + 7, oy + 15)
				dir = Vector2(1, 0.4)
			_:
				hand = Vector2(cx + 6, oy + 15)
				dir = Vector2(1, -0.35)
		if behind:
			_halberd(img, hand, dir)
			_blend_body(img, _sinclair_body(), ox, oy)
		else:
			_blend_body(img, _sinclair_body(), ox, oy)
			_halberd(img, hand, dir)
		# 오른팔: 코트 소매(빨간 줄) + 검은 장갑
		var shoulder := Vector2(cx + 5, oy + 11)
		var elbow := shoulder.lerp(hand, 0.5)
		_line(img, shoulder, elbow, Color("#202226"))
		_line(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), Color("#3a3e46"))
		_line(img, elbow, hand, Color("#202226"))
		var cuff := elbow.lerp(hand, 0.7)
		PlaceholderArt._px(img, int(round(cuff.x)), int(round(cuff.y)), Color("#c02a2a"))
		PlaceholderArt._px(img, int(round(hand.x)), int(round(hand.y)), Color("#16161a"))
	)


# ───────────────── 오티스 (사용자 제공 일러스트·설정) ─────────────────
## 짧은 짙은 갈색 머리, 호박색 눈, 갈색 피부, 귀걸이, 허리까지 오는 짧은 검은 재킷(빨간 줄),
## 흰 셔츠 + 빨간 넥타이, 은색 버클 벨트, 허리에 찬 가죽 칼집, 통 넓은 검은 바지, 끈 묶은 군화.
static func _outis_body() -> Image:
	var img := Image.create(22, 34, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var hair := Color("#4a2e1e")
	var hair_hi := Color("#6e4a32")
	var jacket := Color("#26282e")
	var jacket_hi := Color("#40444c")
	var skin := Color("#9a6646")
	var skin_dk := Color("#7a4e34")
	# 끈 묶은 군화 (정강이까지)
	PlaceholderArt._rect(img, 5, 27, 5, 7, Color("#1c1816"))
	PlaceholderArt._rect(img, 12, 27, 5, 7, Color("#1c1816"))
	for ly in [28, 30, 32]:
		PlaceholderArt._px(img, 7, ly, Color("#8a8278"))
		PlaceholderArt._px(img, 14, ly, Color("#8a8278"))
	PlaceholderArt._rect(img, 4, 33, 2, 1, Color("#1c1816"))
	# 통 넓은 검은 바지 (주름선)
	PlaceholderArt._rect(img, 5, 18, 12, 10, Color("#22242a"))
	PlaceholderArt._rect(img, 10, 21, 2, 6, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 7, 19, 1, 8, Color("#383c44"))
	PlaceholderArt._rect(img, 14, 19, 1, 8, Color("#383c44"))
	# 은색 버클 벨트
	PlaceholderArt._rect(img, 5, 17, 12, 2, Color("#101012"))
	PlaceholderArt._rect(img, 7, 17, 2, 2, Color("#c0c4ca"))
	PlaceholderArt._px(img, 12, 17, Color("#9a9ea6"))
	# 허리에 찬 가죽 칼집 (비스듬히, 갈색 끈)
	for i in 8:
		PlaceholderArt._px(img, 16 + int(i / 4.0), 18 + i, Color("#3a2a20"))
		PlaceholderArt._px(img, 17 + int(i / 4.0), 18 + i, Color("#2a1e16"))
	PlaceholderArt._px(img, 16, 20, Color("#a8acb2"))
	PlaceholderArt._px(img, 17, 23, Color("#a8acb2"))
	# 짧은 재킷 (허리까지) + 흰 셔츠 + 빨간 넥타이
	PlaceholderArt._rect(img, 5, 10, 12, 7, jacket)
	PlaceholderArt._rect(img, 5, 10, 1, 7, jacket_hi)
	PlaceholderArt._rect(img, 9, 10, 4, 4, Color("#ecebe4"))
	PlaceholderArt._rect(img, 10, 10, 2, 1, Color("#9a1c1c"))
	PlaceholderArt._rect(img, 10, 11, 2, 5, Color("#8a1818"))
	PlaceholderArt._px(img, 8, 10, jacket_hi)
	PlaceholderArt._px(img, 13, 10, jacket_hi)
	PlaceholderArt._rect(img, 6, 16, 3, 1, Color("#c02a2a"))  # 재킷 밑단 빨간 줄
	PlaceholderArt._rect(img, 13, 16, 3, 1, Color("#c02a2a"))
	PlaceholderArt._px(img, 14, 11, Color("#e8e8e8"))  # 가슴 번호 표식
	PlaceholderArt._px(img, 15, 11, Color("#c02a2a"))
	# 왼팔: 재킷 소매(빨간 줄) + 갈색 손
	PlaceholderArt._rect(img, 3, 11, 2, 7, jacket)
	PlaceholderArt._px(img, 3, 16, Color("#c02a2a"))
	PlaceholderArt._px(img, 4, 16, Color("#c02a2a"))
	PlaceholderArt._rect(img, 3, 18, 2, 2, skin)
	# 목, 얼굴: 호박색 눈, 귀걸이
	PlaceholderArt._rect(img, 10, 9, 2, 1, skin_dk)
	PlaceholderArt._rect(img, 8, 3, 6, 6, skin)
	PlaceholderArt._rect(img, 8, 8, 6, 1, skin_dk)
	PlaceholderArt._px(img, 9, 5, Color("#e0a040"))
	PlaceholderArt._px(img, 12, 5, Color("#e0a040"))
	PlaceholderArt._px(img, 9, 4, Color("#2a1a12"))
	PlaceholderArt._px(img, 12, 4, Color("#2a1a12"))
	PlaceholderArt._px(img, 10, 7, skin_dk)
	PlaceholderArt._px(img, 14, 6, Color("#e0b040"))  # 귀걸이
	# 짧은 머리 (귀를 덮는 단발, 흐트러진 앞머리)
	PlaceholderArt._rect(img, 7, 0, 8, 3, hair)
	PlaceholderArt._rect(img, 7, 3, 1, 5, hair)
	PlaceholderArt._rect(img, 14, 3, 1, 3, hair)
	PlaceholderArt._px(img, 6, 2, hair)
	PlaceholderArt._px(img, 6, 5, hair)
	PlaceholderArt._px(img, 8, 3, hair)
	PlaceholderArt._px(img, 10, 3, hair)
	PlaceholderArt._px(img, 13, 3, hair)
	PlaceholderArt._px(img, 9, 0, hair_hi)
	PlaceholderArt._px(img, 12, 1, hair_hi)
	return img


## 팔카타 (사용자 제공 설정: 군용 장비): 앞으로 굽은 외날 칼. 칼끝 쪽이 넓고 무겁다.
## 손잡이 끝은 새 부리처럼 뒤로 휜다. 칼날에 'ΟΥΤΙΣ'가 새겨져 있다 (등 쪽 검은 획 다섯 개).
## hand = 쥔 손, dir = 칼끝 방향. 날은 perp 쪽.
static func _falcata(img: Image, hand: Vector2, dir: Vector2) -> void:
	const LENGTH := 19.0
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, sv: float, c: Color) -> void:
		var q := hand + dir * t + perp * sv
		PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), c)
	# 손잡이 + 뒤로 휜 부리 모양 끝
	for t in range(-3, 1):
		put.call(t, 0.0, Color("#3a2a20"))
	put.call(-4.0, 0.0, Color("#a8acb2"))
	put.call(-4.5, 1.0, Color("#a8acb2"))
	put.call(-3.6, 1.6, Color("#c8ccd2"))
	put.call(0.6, -1.0, Color("#8a8e96"))  # 작은 코등이
	put.call(0.6, 1.0, Color("#8a8e96"))
	# 칼날: 처음엔 안쪽으로 오목, 칼끝 쪽에서 넓어졌다가 뾰족하게
	var t := 1.0
	while t <= LENGTH:
		var k := (t - 1.0) / (LENGTH - 1.0)
		var bend := -0.8 * sin(k * PI) + 1.2 * k * k  # 앞으로 굽는다
		var width := 0.8 + 2.2 * sin(minf(1.0, k * 1.25) * PI * 0.5) * (1.0 - maxf(0.0, (k - 0.8) / 0.2))
		var sv := -0.5
		while sv <= width:
			var c := Color("#b8bcc2")
			if sv < 0.0:
				c = Color("#4a4e56")  # 등
			elif sv > width - 0.7:
				c = Color("#f0f2f4")  # 벼린 날
			elif int(round(t * 1.1 + sv)) % 4 == 0:
				c = Color("#8a8e96")
			put.call(t, bend + sv, c)
			sv += 0.4
		t += 0.3
	# 새긴 글자 ΟΥΤΙΣ: 날 등 가까이 검은 획 다섯 개
	for i in 5:
		var tt := 6.0 + i * 1.6
		var kk := (tt - 1.0) / (LENGTH - 1.0)
		put.call(tt, -0.8 * sin(kk * PI) + 1.2 * kk * kk + 0.6, Color("#1a1a1e"))


## 오티스 한 프레임. pose: idle(칼을 낮게 내림) / ready(어깨 위로 치켜듦)
## / strike(앞으로 크게 벰) / follow(벤 뒤)
static func outis(pose: String = "idle") -> ImageTexture:
	return _cached("ou_" + pose, OU_W, OU_H, func(img: Image) -> void:
		var ox := OU_OX
		var oy := OU_OY
		var cx := ox + 11
		var hand: Vector2
		var dir: Vector2
		var behind := false
		match pose:
			"ready":
				hand = Vector2(cx + 4, oy + 6)
				dir = Vector2(-0.6, -1)
				behind = true
			"strike":
				hand = Vector2(cx + 9, oy + 12)
				dir = Vector2(1, -0.2)
			"follow":
				hand = Vector2(cx + 7, oy + 15)
				dir = Vector2(0.9, 0.6)
			_:
				hand = Vector2(cx + 6, oy + 17)
				dir = Vector2(0.55, 0.8)
		if behind:
			_falcata(img, hand, dir)
			_blend_body(img, _outis_body(), ox, oy)
		else:
			_blend_body(img, _outis_body(), ox, oy)
			_falcata(img, hand, dir)
		# 오른팔: 재킷 소매(빨간 줄) + 갈색 손
		var shoulder := Vector2(cx + 5, oy + 11)
		var elbow := shoulder.lerp(hand, 0.5)
		_line(img, shoulder, elbow, Color("#26282e"))
		_line(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), Color("#40444c"))
		_line(img, elbow, hand, Color("#26282e"))
		var cuff := elbow.lerp(hand, 0.75)
		PlaceholderArt._px(img, int(round(cuff.x)), int(round(cuff.y)), Color("#c02a2a"))
		PlaceholderArt._px(img, int(round(hand.x)), int(round(hand.y)), Color("#9a6646"))
	)


# ───────────────── 그레고르 (사용자 제공 일러스트·설정) ─────────────────
## 하나로 묶은 긴 갈색 머리, 안경, 수염, 담배, 소매를 걷은 흰 셔츠 + 빨간 넥타이 + 검은 조끼,
## 왼쪽 어깨에 걸친 검은 코트(붉은 안감), 검은 바지와 구두. 오른팔은 벌레 팔이다.
static func _gregor_body() -> Image:
	var img := Image.create(22, 34, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var hair := Color("#4e2e1c")
	var hair_hi := Color("#704632")
	var vest := Color("#22242a")
	var skin := Color("#e2c0a4")
	var skin_dk := Color("#c49c80")
	# 어깨에 걸친 코트: 왼쪽 어깨에서 무릎 아래까지 늘어진다 (몸 뒤)
	PlaceholderArt._rect(img, 1, 9, 5, 19, Color("#1c1e22"))
	PlaceholderArt._rect(img, 4, 11, 2, 16, Color("#4a1216"))
	PlaceholderArt._rect(img, 1, 9, 1, 18, Color("#363a42"))
	PlaceholderArt._px(img, 2, 22, Color("#c02a2a"))
	PlaceholderArt._px(img, 3, 22, Color("#c02a2a"))
	PlaceholderArt._px(img, 1, 27, Color(0, 0, 0, 0))
	PlaceholderArt._px(img, 3, 27, Color(0, 0, 0, 0))
	# 구두, 바지
	PlaceholderArt._rect(img, 6, 31, 4, 3, Color("#1a1614"))
	PlaceholderArt._rect(img, 12, 31, 4, 3, Color("#1a1614"))
	PlaceholderArt._rect(img, 7, 19, 8, 12, Color("#24262c"))
	PlaceholderArt._rect(img, 10, 22, 2, 9, Color(0, 0, 0, 0))
	PlaceholderArt._rect(img, 8, 21, 1, 9, Color("#383c44"))
	PlaceholderArt._rect(img, 13, 21, 1, 9, Color("#383c44"))
	# 벨트
	PlaceholderArt._rect(img, 6, 18, 10, 1, Color("#101012"))
	for bx in [8, 11, 14]:
		PlaceholderArt._px(img, bx, 18, Color("#b8bcc2"))
	# 흰 셔츠 + 검은 조끼 + 빨간 넥타이
	PlaceholderArt._rect(img, 6, 10, 10, 8, Color("#ecebe4"))
	PlaceholderArt._rect(img, 6, 11, 3, 7, vest)
	PlaceholderArt._rect(img, 13, 11, 3, 7, vest)
	PlaceholderArt._rect(img, 6, 15, 10, 3, vest)
	PlaceholderArt._px(img, 11, 16, Color("#4a4e56"))
	PlaceholderArt._rect(img, 10, 10, 2, 1, Color("#9a1c1c"))
	PlaceholderArt._rect(img, 10, 11, 2, 4, Color("#8a1818"))
	for ly in [11, 13]:  # 조끼의 X자 바느질
		PlaceholderArt._px(img, 7, ly, Color("#a8acb2"))
	# 사원증
	PlaceholderArt._rect(img, 7, 13, 2, 2, Color("#e8e6e0"))
	PlaceholderArt._px(img, 7, 13, Color("#c82020"))
	# 왼팔: 걷은 흰 소매, 손은 어깨 위에서 코트를 잡는다
	PlaceholderArt._rect(img, 4, 8, 2, 4, Color("#ecebe4"))
	PlaceholderArt._rect(img, 4, 7, 2, 1, skin)
	PlaceholderArt._px(img, 5, 6, skin_dk)
	# 목, 얼굴: 안경, 수염, 입에 문 담배
	PlaceholderArt._rect(img, 10, 9, 2, 1, skin_dk)
	PlaceholderArt._rect(img, 8, 3, 6, 6, skin)
	PlaceholderArt._rect(img, 8, 4, 6, 1, Color("#2a2a2e"))  # 안경테
	PlaceholderArt._px(img, 9, 5, Color("#7a4a2a"))
	PlaceholderArt._px(img, 12, 5, Color("#7a4a2a"))
	PlaceholderArt._px(img, 10, 4, skin)
	PlaceholderArt._px(img, 11, 4, Color("#2a2a2e"))
	PlaceholderArt._rect(img, 9, 7, 4, 2, Color("#a88a74"))  # 수염
	PlaceholderArt._px(img, 13, 7, Color("#f0f0ec"))  # 담배
	PlaceholderArt._px(img, 14, 7, Color("#f0f0ec"))
	PlaceholderArt._px(img, 15, 7, Color("#e06a2a"))
	# 넘긴 긴 머리 + 뒤로 묶은 꽁지
	PlaceholderArt._rect(img, 7, 0, 8, 3, hair)
	PlaceholderArt._rect(img, 7, 3, 1, 4, hair)
	PlaceholderArt._rect(img, 14, 2, 1, 3, hair)
	PlaceholderArt._px(img, 8, 3, hair)
	PlaceholderArt._px(img, 9, 1, hair_hi)
	PlaceholderArt._px(img, 12, 0, hair_hi)
	PlaceholderArt._rect(img, 5, 3, 2, 2, hair)
	PlaceholderArt._rect(img, 4, 5, 2, 4, hair)
	PlaceholderArt._px(img, 4, 9, hair)
	return img


## 벌레 팔 (사용자 제공: 벌레 팔을 휘두르듯 공격): 걷은 소매 아래가 갈색 마디 껍질로 바뀌고,
## 손목 너머로 휘어진 톱니 칼날 같은 다리가 길게 뻗는다. 바깥쪽(perp)에 가시가 줄지어 있다.
static func _bug_arm(img: Image, shoulder: Vector2, hand: Vector2, dir: Vector2) -> void:
	const LENGTH := 24.0
	var shell := Color("#6a3a22")
	var shell_hi := Color("#9a6040")
	var shell_dk := Color("#3a1e12")
	var elbow := shoulder.lerp(hand, 0.4)
	# 걷은 흰 소매 (위팔)
	_line(img, shoulder, elbow, Color("#ecebe4"))
	_line(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), Color("#cccac2"))
	# 마디진 껍질 팔뚝 (굵게)
	var fd := (hand - elbow).normalized()
	var fp := Vector2(-fd.y, fd.x)
	var n := int(elbow.distance_to(hand) * 2.0) + 1
	for i in n + 1:
		var q := elbow.lerp(hand, float(i) / n)
		for sv in [-1.0, 0.0, 1.0]:
			var c := shell
			if sv < 0.0:
				c = shell_hi
			elif sv > 0.0:
				c = shell_dk
			if i % 4 == 0:
				c = shell_dk  # 마디
			var r: Vector2 = q + fp * sv
			PlaceholderArt._px(img, int(round(r.x)), int(round(r.y)), c)
	# 칼날 같은 벌레 다리: 처음엔 굵고 끝으로 갈수록 가늘게 휘어진다
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, sv: float, c: Color) -> void:
		var q := hand + dir * t + perp * sv
		PlaceholderArt._px(img, int(round(q.x)), int(round(q.y)), c)
	var t := 0.0
	while t <= LENGTH:
		var k := t / LENGTH
		var bend := -2.5 * k * k  # 안쪽으로 휜다
		var half := lerpf(2.2, 0.3, k)
		var sv := -half
		while sv <= half + 0.01:
			var c := shell
			if sv < -half + 0.6:
				c = shell_hi
			elif sv > half - 0.6:
				c = shell_dk
			if int(t) % 5 == 0:
				c = shell_dk.lerp(shell, 0.4)  # 마디
			put.call(t, bend + sv, c)
			sv += 0.4
		# 바깥쪽 톱니 가시
		if int(t * 2.0) % 5 == 0 and t > 2.0:
			put.call(t, bend + half + 0.8, shell_dk)
			put.call(t + 0.6, bend + half + 1.5, Color("#2a140c"))
		t += 0.3
	put.call(LENGTH + 0.5, -2.5, Color("#2a140c"))
	# 손목의 갈고리 발톱
	put.call(1.0, -2.6, shell_dk)
	put.call(2.0, -3.2, Color("#2a140c"))


## 그레고르 한 프레임. pose: idle(벌레 팔을 늘어뜨림) / ready(뒤로 크게 젖힘)
## / strike(앞으로 휘둘러 벰) / follow(휘두른 뒤)
static func gregor(pose: String = "idle") -> ImageTexture:
	return _cached("gr_" + pose, GR_W, GR_H, func(img: Image) -> void:
		var ox := GR_OX
		var oy := GR_OY
		var cx := ox + 11
		var shoulder := Vector2(cx + 5, oy + 11)
		var hand: Vector2
		var dir: Vector2
		var behind := false
		match pose:
			"ready":
				hand = Vector2(cx + 2, oy + 4)
				dir = Vector2(-0.5, -1)
				behind = true
			"strike":
				hand = Vector2(cx + 11, oy + 11)
				dir = Vector2(1, -0.2)
			"follow":
				hand = Vector2(cx + 9, oy + 15)
				dir = Vector2(0.9, 0.55)
			_:
				hand = Vector2(cx + 7, oy + 18)
				dir = Vector2(0.75, 0.6)
		if behind:
			_bug_arm(img, shoulder, hand, dir)
			_blend_body(img, _gregor_body(), ox, oy)
		else:
			_blend_body(img, _gregor_body(), ox, oy)
			_bug_arm(img, shoulder, hand, dir)
	)


## 수감자 공격 동작 SpriteFrames ("strike": 준비 → 공격 → 마무리 → 기본자세).
static func strike_frames(key: String) -> SpriteFrames:
	var ck := "frames_" + key
	if _cache.has(ck):
		return _cache[ck]
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("strike")
	sf.set_animation_loop("strike", false)
	sf.set_animation_speed("strike", 16.0)
	for pose: String in STRIKE_POSES:
		sf.add_frame("strike", pose_texture(key, pose))
	_cache[ck] = sf
	return sf


## 카드 스킬 동작 SpriteFrames (CharFrames.SKILL_SEQ: 낮게 파고드는 찌르기 / 크게 휘두르기 / 연타).
static func skill_frames(key: String) -> SpriteFrames:
	return CharFrames.skill_frames("skill_" + key, str(CharFrames.SKILL_MOTION.get(key, "thrust")), func(pose: String) -> Texture2D: return pose_texture(key, pose))


## 캔버스 크기 (발이 원점에 오도록 offset 을 맞출 때 쓴다).
static func canvas_size(key: String) -> Vector2i:
	match key:
		"faust":
			return Vector2i(FA_W, FA_H)
		"don_quixote":
			return Vector2i(DQ_W, DQ_H)
		"ryoshu":
			return Vector2i(RY_W, RY_H)
		"meursault":
			return Vector2i(ME_W, ME_H)
		"hong_lu":
			return Vector2i(HL_W, HL_H)
		"heathcliff":
			return Vector2i(HC_W, HC_H)
		"ishmael":
			return Vector2i(IS_W, IS_H)
		"rodya":
			return Vector2i(RO_W, RO_H)
		"sinclair":
			return Vector2i(SC_W, SC_H)
		"outis":
			return Vector2i(OU_W, OU_H)
		"gregor":
			return Vector2i(GR_W, GR_H)
	return Vector2i(YI_W, YI_H)


static func pose_texture(key: String, pose: String) -> ImageTexture:
	match key:
		"faust":
			return faust(pose)
		"don_quixote":
			return don_quixote(pose)
		"ryoshu":
			return ryoshu(pose)
		"meursault":
			return meursault(pose)
		"hong_lu":
			return hong_lu(pose)
		"heathcliff":
			return heathcliff(pose)
		"ishmael":
			return ishmael(pose)
		"rodya":
			return rodya(pose)
		"sinclair":
			return sinclair(pose)
		"outis":
			return outis(pose)
		"gregor":
			return gregor(pose)
	return yi_sang(pose)
