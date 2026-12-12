class_name SinnerArt
extends RefCounted
## 수감자(이상·파우스트) 임시 픽셀 아트와 공격 동작 프레임.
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

## 공격 동작 이름 (프레임 순서)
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
		sf.add_frame("strike", faust(pose) if key == "faust" else yi_sang(pose))
	_cache[ck] = sf
	return sf


## 캔버스 크기 (발이 원점에 오도록 offset 을 맞출 때 쓴다).
static func canvas_size(key: String) -> Vector2i:
	return Vector2i(FA_W, FA_H) if key == "faust" else Vector2i(YI_W, YI_H)
