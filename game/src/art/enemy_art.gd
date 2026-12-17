class_name EnemyArt
extends RefCounted
## 스테이지 1 적 임시 픽셀 아트와 애니메이션 프레임 (코드로 그림, 원작 이미지 추출 아님).
## 사용자 제공 공식 일러스트를 참고했다. 6단계에서 교체.
##
## 모든 적은 같은 애니메이션 이름을 쓴다: idle / walk / windup / attack / hurt
## 캔버스는 몸 중심 기준 좌우 대칭, 발이 맨 아래 줄. 오른쪽을 보는 그림이다.

const CLEAR := Color(0, 0, 0, 0)

static var _cache: Dictionary = {}


static func _r(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w > 0 and h > 0:
		img.fill_rect(Rect2i(x, y, w, h), c)


static func _p(img: Image, x: int, y: int, c: Color) -> void:
	PlaceholderArt._px(img, x, y, c)


static func _ln(img: Image, a: Vector2, b: Vector2, c: Color, width: int = 1) -> void:
	SinnerArt._line(img, a, b, c)
	if width >= 2:
		SinnerArt._line(img, a + Vector2(1, 0), b + Vector2(1, 0), c)


static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			if Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length() <= 1.0:
				_p(img, x, y, c)


static func _new_img(w: int, h: int) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	return img


## 캔버스 크기
static func size_of(key: String) -> Vector2i:
	var sf := frames(key)
	return Vector2i(sf.get_frame_texture("idle", 0).get_size())


## 적 그림 키 → SpriteFrames
static func frames(key: String) -> SpriteFrames:
	if _cache.has(key):
		return _cache[key]
	var sf: SpriteFrames
	match key:
		"backstreet_rat":
			sf = _humanoid(40, 30, _rat, 22, Rect2i(14, 22, 5, 8), Rect2i(20, 22, 6, 8), 13)
		"head_rat":
			sf = _humanoid(46, 35, _head_rat, 25, Rect2i(16, 25, 6, 10), Rect2i(24, 25, 6, 10), 15)
		"g_remnant":
			sf = _humanoid(46, 36, _g_remnant.bind(false), 24, Rect2i(17, 24, 5, 12), Rect2i(23, 24, 6, 12), 14)
		"g_remnant_keen":
			sf = _humanoid(46, 36, _g_remnant.bind(true), 24, Rect2i(17, 24, 5, 12), Rect2i(23, 24, 6, 12), 14)
		"g_manager_old":
			sf = _humanoid(44, 46, _g_manager, 32, Rect2i(16, 38, 5, 8), Rect2i(23, 38, 5, 8), 21)
		"ebony_apple":
			sf = _custom(54, 50, _ebony_apple, {"idle": ["rest0", "rest1"], "walk": ["rest0", "rest1"], "windup": ["raised"], "attack": ["swing", "swing"], "hurt": ["hurt"]})
		"doom_calendar":
			sf = _custom(40, 50, _doom_calendar, {"idle": ["rest0", "rest1"], "walk": ["rest0", "rest1"], "windup": ["rest0"], "attack": ["rest0", "rest0"], "hurt": ["hurt"]})
		"doom_clay":
			sf = _humanoid(32, 30, _doom_clay, 22, Rect2i(9, 22, 5, 8), Rect2i(16, 22, 6, 8), 15)
		"golden_apple":
			sf = _humanoid(28, 26, _golden_apple, 19, Rect2i(3, 19, 10, 7), Rect2i(15, 19, 10, 7), 11)
		"false_apple":
			sf = _humanoid(48, 26, _false_apple, 19, Rect2i(3, 19, 14, 7), Rect2i(31, 19, 13, 7), 12)
		_:
			sf = EnemyArt3.frames_for(key) if EnemyArt3.has(key) else EnemyArt2.frames_for(key)  # 스테이지 3 / 2 적
			if sf == null:
				sf = _humanoid(40, 30, _rat, 22, Rect2i(14, 22, 5, 8), Rect2i(20, 22, 6, 8), 13)
	_cache[key] = sf
	return sf


# ───────────────────────── 프레임 생성 ─────────────────────────

static func _paint(w: int, h: int, painter: Callable, pose: String) -> Image:
	var img := _new_img(w, h)
	painter.call(img, pose)
	return img


## 사람형: 무기 자세 4개(rest/raised/swing/swung)를 그리면 나머지는 부위를 옮겨 만든다.
static func _humanoid(w: int, h: int, painter: Callable, legs_y: int, leg_l: Rect2i, leg_r: Rect2i, head_rows: int) -> SpriteFrames:
	var sf := CharFrames._new_frames()
	var idle: Array = []
	for k in 2:
		var img := _paint(w, h, painter, "rest")
		if k == 1:
			CharFrames._shift(img, Rect2i(0, 0, w, head_rows), 0, 1)
		idle.append(CharFrames._tex(img))
	CharFrames._add(sf, "idle", 3.0, true, idle)
	var walk: Array = []
	for k in 4:
		var img := _paint(w, h, painter, "rest")
		match k:
			0: CharFrames._shift(img, leg_l, 0, -1)
			2: CharFrames._shift(img, leg_r, 0, -1)
			_: CharFrames._shift(img, Rect2i(0, 0, w, legs_y), 0, 1)
		walk.append(CharFrames._tex(img))
	CharFrames._add(sf, "walk", 8.0, true, walk)
	var wind := _paint(w, h, painter, "raised")
	CharFrames._lean(wind, [[0, head_rows, -1]], w)
	CharFrames._add(sf, "windup", 1.0, false, [CharFrames._tex(wind)])
	var a0 := _paint(w, h, painter, "swing")
	CharFrames._lean(a0, [[0, head_rows, 1]], w)
	var a1 := _paint(w, h, painter, "swung")
	CharFrames._lean(a1, [[0, head_rows, 1]], w)
	CharFrames._add(sf, "attack", 12.0, false, [CharFrames._tex(a0), CharFrames._tex(a1)])
	var hurt := _paint(w, h, painter, "rest")
	CharFrames._lean(hurt, [[0, head_rows, -2], [head_rows + 1, legs_y - 1, -1]], w)
	CharFrames._add(sf, "hurt", 1.0, false, [CharFrames._tex(hurt)])
	return sf


## 사람형이 아닌 적: 애니메이션마다 자세 이름 목록을 받아 그린다.
static func _custom(w: int, h: int, painter: Callable, anims: Dictionary) -> SpriteFrames:
	var sf := CharFrames._new_frames()
	var fps := {"idle": 3.0, "walk": 4.0, "windup": 1.0, "attack": 8.0, "hurt": 1.0, "dash": 1.0, "charge": 1.0, "slam": 1.0}
	for a: String in anims:
		var texs: Array = []
		for pose: String in anims[a]:
			var img := _paint(w, h, painter, pose)
			if pose == "hurt":
				CharFrames._lean(img, [[0, h / 2, -2]], w)
			texs.append(CharFrames._tex(img))
		CharFrames._add(sf, a, fps[a], a == "idle" or a == "walk", texs)
	return sf


## 무기를 든 팔: 어깨 → 손 소매, 손.
static func _arm(img: Image, shoulder: Vector2, hand: Vector2, sleeve: Color, skin: Color) -> void:
	_ln(img, shoulder, hand, sleeve)
	_ln(img, shoulder + Vector2(0, 1), hand + Vector2(0, 1), sleeve.darkened(0.2))
	_p(img, int(round(hand.x)), int(round(hand.y)), skin)


static func _pose_hand(pose: String, rest: Array, raised: Array, swing: Array, swung: Array) -> Array:
	match pose:
		"raised": return raised
		"swing": return swing
		"swung": return swung
	return rest


# ───────────────────────── 뒷골목 쥐 ─────────────────────────

## 뒷골목 쥐: 검은 후드, 회색 머리, 푸른 복면, 검붉은 패널의 검은 재킷, 찢어진 회색 바지.
## 무기: 끝에 유리 조각을 감은 막대. (사용자 제공 일러스트 참고)
static func _rat(img: Image, pose: String) -> void:
	var ox := 12
	var oy := 6
	var skin := Color("#c8b098")
	var jacket := Color("#1c1c20")
	_r(img, ox + 3, oy + 22, 3, 2, Color("#141416"))
	_r(img, ox + 9, oy + 22, 3, 2, Color("#141416"))
	_r(img, ox + 4, oy + 16, 3, 6, Color("#5a5c60"))
	_r(img, ox + 9, oy + 16, 3, 6, Color("#55575b"))
	_p(img, ox + 5, oy + 19, Color("#2a2a2e"))
	_r(img, ox + 10, oy + 18, 1, 2, Color("#2a2a2e"))
	_r(img, ox + 2, oy + 8, 12, 8, jacket)
	_r(img, ox + 3, oy + 10, 2, 5, Color("#6a1e1e"))
	_r(img, ox + 11, oy + 10, 2, 5, Color("#6a1e1e"))
	_r(img, ox + 7, oy + 10, 2, 4, Color("#b8b8b8"))
	_r(img, ox + 3, oy + 0, 10, 8, Color("#222226"))
	_p(img, ox + 3, oy + 0, CLEAR)
	_p(img, ox + 12, oy + 0, CLEAR)
	_r(img, ox + 5, oy + 2, 6, 4, skin)
	_r(img, ox + 5, oy + 1, 6, 1, Color("#8a8a8a"))
	_p(img, ox + 6, oy + 3, Color("#1a1a1a"))
	_p(img, ox + 9, oy + 3, Color("#1a1a1a"))
	_r(img, ox + 4, oy + 5, 8, 3, Color("#2e3a54"))
	_r(img, ox + 5, oy + 7, 6, 1, Color("#26304a"))
	_r(img, ox + 1, oy + 9, 2, 7, jacket)
	_p(img, ox + 1, oy + 16, skin)
	var h: Array = _pose_hand(pose, [Vector2(13, 15), Vector2(0.9, 0.45)], [Vector2(11, 7), Vector2(-0.45, -1)], [Vector2(15, 11), Vector2(1, -0.05)], [Vector2(14, 15), Vector2(0.75, 0.75)])
	var hand: Vector2 = h[0] + Vector2(ox, oy)
	var dir: Vector2 = (h[1] as Vector2).normalized()
	_arm(img, Vector2(ox + 12, oy + 9), hand, jacket, skin)
	var perp := Vector2(-dir.y, dir.x)
	for t in range(-2, 9):
		var q := hand + dir * t
		_p(img, int(round(q.x)), int(round(q.y)), Color("#4a4a50"))
	for t in range(7, 14):
		for s in range(-2, 3):
			var v := (t * 7 + s * 3) % 5
			if v == 4 or (absi(s) == 2 and t % 2 == 0):
				continue
			var q := hand + dir * t + perp * s
			_p(img, int(round(q.x)), int(round(q.y)), [Color("#d8dce0"), Color("#9aa0a8"), Color("#6a7078"), Color("#c0c4c8")][v])
	_p(img, int(round(hand.x)), int(round(hand.y)), skin)


# ───────────────────────── 대가리 쥐 ─────────────────────────

## 대가리 쥐: 검붉은 두건 복면, 어깨 가시가 달린 검은 가죽 재킷, 회색 셔츠, 헐렁한 검은 바지와 부츠.
## 무기: 가시 박힌 굵은 몽둥이. (사용자 제공 일러스트 참고)
static func _head_rat(img: Image, pose: String) -> void:
	var ox := 14
	var oy := 8
	var skin := Color("#6a3a30")
	var jacket := Color("#1e1e22")
	_r(img, ox + 3, oy + 24, 4, 3, Color("#18181c"))
	_r(img, ox + 11, oy + 24, 4, 3, Color("#18181c"))
	_r(img, ox + 3, oy + 24, 4, 1, Color("#2a2a30"))
	_r(img, ox + 11, oy + 24, 4, 1, Color("#2a2a30"))
	_r(img, ox + 3, oy + 17, 5, 7, Color("#26282c"))
	_r(img, ox + 10, oy + 17, 5, 7, Color("#232529"))
	_r(img, ox + 4, oy + 20, 1, 3, Color("#18191c"))
	_r(img, ox + 13, oy + 20, 1, 3, Color("#18191c"))
	_r(img, ox + 4, oy + 16, 10, 1, Color("#121214"))
	_r(img, ox + 2, oy + 8, 14, 8, jacket)
	_r(img, ox + 7, oy + 9, 4, 7, Color("#3a3c40"))
	_r(img, ox + 8, oy + 9, 1, 6, Color("#6a6c70"))
	for sp: Vector2i in [Vector2i(2, 7), Vector2i(1, 8), Vector2i(15, 7), Vector2i(16, 8), Vector2i(3, 6), Vector2i(14, 6), Vector2i(0, 9), Vector2i(17, 9)]:
		_p(img, ox + sp.x, oy + sp.y, Color("#8a8e94"))
	_r(img, ox + 4, oy + 0, 10, 8, Color("#5a2626"))
	_p(img, ox + 4, oy + 0, CLEAR)
	_p(img, ox + 13, oy + 0, CLEAR)
	_r(img, ox + 4, oy + 6, 10, 2, Color("#4a1e1e"))
	_r(img, ox + 6, oy + 3, 2, 1, Color("#0e0e10"))
	_r(img, ox + 10, oy + 3, 2, 1, Color("#0e0e10"))
	_r(img, ox + 0, oy + 9, 2, 7, jacket)
	_r(img, ox + 0, oy + 14, 2, 1, Color("#8a8e94"))
	_r(img, ox + 0, oy + 16, 2, 1, skin)
	var h: Array = _pose_hand(pose, [Vector2(16, 16), Vector2(0.95, 0.35)], [Vector2(13, 7), Vector2(-0.4, -1)], [Vector2(18, 12), Vector2(1, 0)], [Vector2(17, 16), Vector2(0.7, 0.75)])
	var hand: Vector2 = h[0] + Vector2(ox, oy)
	var dir: Vector2 = (h[1] as Vector2).normalized()
	_arm(img, Vector2(ox + 15, oy + 9), hand, jacket, skin)
	var perp := Vector2(-dir.y, dir.x)
	for t in range(-2, 5):
		var q := hand + dir * t
		_p(img, int(round(q.x)), int(round(q.y)), Color("#2a2a2e"))
	for t in range(4, 16):
		for s in [-1, 0, 1]:
			var q: Vector2 = hand + dir * t + perp * s
			_p(img, int(round(q.x)), int(round(q.y)), Color("#3a3c42") if s == -1 else Color("#24262a"))
	for t in [6, 9, 12, 15]:
		for s in [-2.5, 2.5]:
			var q: Vector2 = hand + dir * t + perp * s
			_p(img, int(round(q.x)), int(round(q.y)), Color("#a8acb2"))
	_p(img, int(round(hand.x)), int(round(hand.y)), skin)


# ───────────────────────── G사 패잔병 ─────────────────────────

## 벌레 팔: 팔꿈치에서 붉은 마디 갑각이 뻗어 끝이 갈고리로 휜다.
static func _bug_arm(img: Image, elbow: Vector2, tip: Vector2) -> void:
	var dir := (tip - elbow).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var n := int(ceil(elbow.distance_to(tip)))
	for i in n + 1:
		var q := elbow.lerp(tip, float(i) / maxf(1.0, n))
		var c := Color("#7a2a1e") if (i / 2) % 2 == 0 else Color("#5a1e16")
		_p(img, int(round(q.x)), int(round(q.y)), c)
		if i < n * 0.7:
			var q2 := q + perp
			_p(img, int(round(q2.x)), int(round(q2.y)), Color("#3a1410"))
		if i % 4 == 2 and i < n - 2:  # 바깥쪽 가시
			var q3 := q - perp * 2.0
			_p(img, int(round(q3.x)), int(round(q3.y)), Color("#9a3a2a"))
	# 끝 갈고리 + 갈라진 발톱
	for k in range(1, 4):
		var q := tip + perp * k * 0.9 - dir * (k - 1) * 0.6
		_p(img, int(round(q.x)), int(round(q.y)), Color("#3a1410"))
	var f := tip - perp * 1.5 + dir * 0.5
	_p(img, int(round(f.x)), int(round(f.y)), Color("#5a1e16"))


## G사 패잔병(keen=false): 긴 검은 머리, 푸른 재킷, 피 묻은 흰 셔츠, 갈색 목도리.
## 예리한 G사 패잔병(keen=true): 짧은 머리와 수염, 회색 재킷, 빨간 목도리, 짙은 티셔츠.
## 두 팔 모두 벌레 팔. (사용자 제공 일러스트 참고)
static func _g_remnant(img: Image, pose: String, keen: bool) -> void:
	var ox := 14
	var oy := 6
	var jacket := Color("#6a6a68") if keen else Color("#3e5468")
	var jacket_dk := jacket.darkened(0.2)
	var skin := Color("#c8a890") if keen else Color("#d8c8bc")
	_r(img, ox + 4, oy + 28, 3, 2, Color("#3a3632"))
	_r(img, ox + 11, oy + 28, 3, 2, Color("#3a3632"))
	var pants := Color("#3a3e46") if keen else Color("#2e2c2a")
	_r(img, ox + 4, oy + 18, 4, 10, pants)
	_r(img, ox + 10, oy + 18, 4, 10, pants.darkened(0.1))
	_p(img, ox + 5, oy + 24, Color("#5a1a14"))
	_p(img, ox + 12, oy + 21, Color("#5a1a14"))
	_r(img, ox + 6, oy + 9, 6, 9, Color("#2a2422") if keen else Color("#d8d4cc"))
	_r(img, ox + 8, oy + 14, 2, 2, Color("#7a1e18"))
	_r(img, ox + 3, oy + 9, 3, 10, jacket)
	_r(img, ox + 12, oy + 9, 3, 10, jacket_dk)
	var scarf := Color("#a82020") if keen else Color("#8a6a3a")
	_r(img, ox + 6, oy + 8, 6, 2, scarf)
	_r(img, ox + 11, oy + 9, 1, 5, scarf)
	_r(img, ox + 6, oy + 2, 6, 6, skin)
	_p(img, ox + 7, oy + 4, Color("#3a2a2a"))
	_p(img, ox + 10, oy + 4, Color("#3a2a2a"))
	if keen:
		_r(img, ox + 6, oy + 0, 6, 2, Color("#2a2420"))
		_p(img, ox + 5, oy + 1, Color("#2a2420"))
		_r(img, ox + 6, oy + 6, 6, 2, Color("#3a2e28"))
	else:
		_r(img, ox + 5, oy + 0, 8, 3, Color("#1a1a1e"))
		_r(img, ox + 5, oy + 2, 1, 9, Color("#1a1a1e"))
		_r(img, ox + 12, oy + 2, 1, 9, Color("#1a1a1e"))
		_r(img, ox + 4, oy + 3, 1, 8, Color("#1a1a1e"))
		_p(img, ox + 6, oy + 7, Color("#a87060"))
	# 뒤쪽 벌레 팔 (늘어뜨림)
	_ln(img, Vector2(ox + 3, oy + 10), Vector2(ox + 2, oy + 16), jacket)
	_bug_arm(img, Vector2(ox + 2, oy + 16), Vector2(ox + 1, oy + 27))
	var h: Array = _pose_hand(pose, [Vector2(16, 16), Vector2(17, 27)], [Vector2(15, 8), Vector2(10, -4)], [Vector2(18, 12), Vector2(31, 11)], [Vector2(17, 15), Vector2(27, 25)])
	var elbow: Vector2 = h[0] + Vector2(ox, oy)
	var tip: Vector2 = h[1] + Vector2(ox, oy)
	_ln(img, Vector2(ox + 15, oy + 10), elbow, jacket)
	_bug_arm(img, elbow, tip)


# ───────────────────────── 노쇠한 G사 부장 ─────────────────────────

## 노쇠한 G사 부장: 큰 뿔이 달린 벌레 머리, 피 묻은 남색 코트, 남색 제복과 벨트, 끈 달린 긴 부츠.
## 공격: 팔을 앞으로 뻗고 소리를 질러 충격파를 낸다. (사용자 제공 일러스트·설정 참고)
static func _g_manager(img: Image, pose: String) -> void:
	var ox := 12
	var oy := 12
	var coat := Color("#2c3e52")
	var coat_dk := Color("#22303f")
	var skin := Color("#b89a88")
	var blood := Color("#5a1a1a")
	for bx in [5, 11]:
		_r(img, ox + bx, oy + 26, 4, 8, Color("#1e2630"))
		for ly in [27, 29, 31]:
			_p(img, ox + bx + 1 + (ly % 2), oy + ly, Color("#8a8e94"))
	_r(img, ox + 5, oy + 20, 4, 6, Color("#222830"))
	_r(img, ox + 11, oy + 20, 4, 6, Color("#222830"))
	_r(img, ox + 2, oy + 10, 5, 22, coat)
	_r(img, ox + 13, oy + 10, 5, 22, coat_dk)
	_r(img, ox + 2, oy + 10, 1, 22, coat_dk)
	_r(img, ox + 2, oy + 21, 4, 1, coat_dk.darkened(0.2))
	_r(img, ox + 14, oy + 21, 4, 1, coat_dk.darkened(0.2))
	for b: Vector2i in [Vector2i(3, 14), Vector2i(4, 25), Vector2i(15, 17), Vector2i(16, 28), Vector2i(8, 16)]:
		_p(img, ox + b.x, oy + b.y, blood)
	_r(img, ox + 7, oy + 10, 6, 10, Color("#26323f"))
	_r(img, ox + 7, oy + 12, 2, 1, coat_dk)
	_r(img, ox + 11, oy + 12, 2, 1, coat_dk)
	_r(img, ox + 15, oy + 12, 2, 2, Color("#c8ccd0"))
	_r(img, ox + 7, oy + 19, 6, 1, Color("#121214"))
	_r(img, ox + 9, oy + 19, 2, 1, Color("#8a8e94"))
	_r(img, ox + 6, oy + 18, 2, 2, skin)
	# 벌레 머리 (마디진 갈색 갑각)
	_r(img, ox + 6, oy + 3, 8, 7, Color("#6a3a24"))
	for ry in [4, 6]:
		_r(img, ox + 6, oy + ry, 8, 1, Color("#4a2416"))
	_r(img, ox + 6, oy + 9, 8, 1, Color("#7a1a14"))
	var screaming := pose != "rest"
	if screaming:  # 입을 크게 벌림
		_r(img, ox + 7, oy + 7, 6, 2, Color("#2a0a08"))
		for tx in range(7, 13, 2):
			_p(img, ox + tx, oy + 7, Color("#e8e0d0"))
			_p(img, ox + tx + 1, oy + 8, Color("#e8e0d0"))
	else:
		_r(img, ox + 8, oy + 8, 4, 1, Color("#e8e0d0"))
		_p(img, ox + 9, oy + 8, Color("#1a0e0a"))
	# 큰 뿔 두 개 (안쪽에 가시)
	for side in [-1, 1]:
		var base := Vector2(ox + 10 + side * 3, oy + 4)
		var top := Vector2(ox + 10 + side * 8, oy - 9)
		var mid := base.lerp(top, 0.5) + Vector2(side * 2.5, 0)
		_ln(img, base, mid, Color("#5a3220"), 2)
		_ln(img, mid, top, Color("#4a2818"))
		_p(img, int(top.x - side), int(top.y + 1), Color("#3a1e12"))
		for k in [0.35, 0.6, 0.8]:
			var q := base.lerp(top, k) + Vector2(side * 2.5 * sin(k * PI), 0) - Vector2(side * 2, 0)
			_p(img, int(q.x), int(q.y), Color("#3a1e12"))
	if screaming:  # 앞으로 뻗은 팔
		_arm(img, Vector2(ox + 16, oy + 11), Vector2(ox + 25, oy + 10), coat, skin)
		_p(img, ox + 26, oy + 9, skin)
		_p(img, ox + 26, oy + 11, skin)
	else:
		_r(img, ox + 12, oy + 18, 2, 2, skin)


# ───────────────────────── 흑단여왕의 사과 ─────────────────────────

## 흑단여왕의 사과(WAW): 해골 머리, 검은 가시 깃 장식, 보라 보석, 보라 드레스와 금테 검은 망토,
## 뒤틀린 나뭇가지 팔, 바닥으로 퍼지는 뿌리. (사용자 제공 일러스트 참고)
static func _ebony_apple(img: Image, pose: String) -> void:
	var cx := 27
	var sway := 1 if pose == "rest1" else 0
	# 망토 (금테)
	for y in range(15, 48):
		var k := float(y - 15) / 33.0
		var half := int(lerpf(8, 25, k)) + (sway if y > 40 else 0)
		_r(img, cx - half, y, half * 2, 1, Color("#141218"))
		_p(img, cx - half, y, Color("#b8a050"))
		_p(img, cx + half - 1, y, Color("#b8a050"))
		if y > 20:
			_p(img, cx - half + 1, y, Color("#2a1a36"))
	# 보라 드레스
	for y in range(18, 48):
		var k := float(y - 18) / 30.0
		var half := int(lerpf(5, 11, k))
		_r(img, cx - half, y, half * 2, 1, Color("#6a2a9a"))
		for fx in [-half + 2, 0, half - 3]:
			_p(img, cx + fx, y, Color("#8a44c0"))
	_ln(img, Vector2(cx, 22), Vector2(cx, 34), Color("#c8c0b0"))
	_p(img, cx - 1, 35, Color("#c8c0b0"))
	_p(img, cx + 1, 35, Color("#c8c0b0"))
	# 뿌리
	for rx in [-22, -14, -6, 6, 14, 22]:
		_ln(img, Vector2(cx + rx * 0.5, 46), Vector2(cx + rx, 49), Color("#a8a49a"))
	# 검은 가시 깃 장식 (머리 뒤)
	for k in 13:
		var ang := deg_to_rad(-170.0 + k * 13.0)
		var tip := Vector2(cx, 11) + Vector2.RIGHT.rotated(ang) * (10.0 + (k % 3) * 3.0)
		_ln(img, Vector2(cx, 11), tip, Color("#18161a") if k % 2 == 0 else Color("#5a5a48"))
	# 해골 머리
	_r(img, cx - 4, 4, 8, 8, Color("#e8e2d0"))
	_p(img, cx - 4, 4, CLEAR)
	_p(img, cx + 3, 4, CLEAR)
	_r(img, cx - 3, 7, 2, 2, Color("#1a1a1e"))
	_r(img, cx + 1, 7, 2, 2, Color("#1a1a1e"))
	_p(img, cx, 9, Color("#3a3a3e"))
	for tx in range(-2, 2):
		_p(img, cx + tx, 11, Color("#1a1a1e") if tx % 2 == 0 else Color("#e8e2d0"))
	# 보라 보석
	_r(img, cx - 1, 13, 3, 2, Color("#b04ad0"))
	_p(img, cx - 1, 13, Color("#f0d0ff"))
	# 나뭇가지 팔
	var wood := Color("#c8c4b8")
	var arms: Array
	match pose:
		"raised":
			arms = [[Vector2(cx - 7, 16), Vector2(cx - 18, 4)], [Vector2(cx + 7, 16), Vector2(cx + 18, 4)]]
		"swing":
			arms = [[Vector2(cx - 7, 16), Vector2(cx - 16, 10)], [Vector2(cx + 7, 16), Vector2(cx + 26, 17)]]
		_:
			arms = [[Vector2(cx - 7, 16), Vector2(cx - 19, 21)], [Vector2(cx + 7, 16), Vector2(cx + 19, 21)]]
	for a: Array in arms:
		var s: Vector2 = a[0]
		var e: Vector2 = a[1]
		_ln(img, s, e, wood)
		_ln(img, s + Vector2(0, 1), e + Vector2(0, 1), Color("#6a665c"))
		var d := (e - s).normalized()
		var pp := Vector2(-d.y, d.x)
		for f in [-1.0, 0.0, 1.0]:
			_ln(img, e, e + d * 3.0 + pp * f * 2.5, wood)


# ───────────────────────── 종말 달력 ─────────────────────────

## 종말 달력(HE): 피 얼룩진 돌 원반(바깥 고리에 새긴 칸, 안쪽 별 무늬와 웃는 얼굴), 아래로 흘러내린 붉은 천과 검은 뿌리.
## 스스로 공격하지 않는다. (사용자 제공 일러스트·설정 참고)
static func _doom_calendar(img: Image, pose: String) -> void:
	var cx := 20
	var bob := 1 if pose == "rest1" else 0
	# 붉은 천 + 검은 뿌리
	for y in range(28, 50):
		var k := float(y - 28) / 21.0
		var half := int(lerpf(5, 18, k * k))
		_r(img, cx - half, y, half * 2, 1, Color("#8a1414"))
		for fx in range(-half + 1, half, 3):
			_p(img, cx + fx, y, Color("#5a0a0a"))
	for t in [-19, -14, 14, 19]:
		_ln(img, Vector2(cx + t * 0.6, 44), Vector2(cx + t, 49), Color("#141012"))
	# 돌 원반
	var cy := 16.0 + bob
	_ellipse(img, cx, cy, 14, 15, Color("#4a403c"))
	_ellipse(img, cx, cy, 10.5, 11.5, Color("#2a2220"))
	_ellipse(img, cx, cy, 9.5, 10.5, Color("#a89c8c"))
	for k in 12:  # 바깥 고리 칸 나눔
		var a := deg_to_rad(k * 30.0)
		var p0 := Vector2(cx, cy) + Vector2(cos(a) * 11.5, sin(a) * 12.5)
		var p1 := Vector2(cx, cy) + Vector2(cos(a) * 14.0, sin(a) * 15.0)
		_ln(img, p0, p1, Color("#2a2220"))
	for k in 8:  # 별 무늬
		var a := deg_to_rad(k * 45.0)
		_ln(img, Vector2(cx, cy) + Vector2(cos(a), sin(a)) * 4.5, Vector2(cx, cy) + Vector2(cos(a) * 9.0, sin(a) * 10.0), Color("#6a6058"))
	for st: Vector2i in [Vector2i(-11, -6), Vector2i(9, 8), Vector2i(-6, 12), Vector2i(12, -3), Vector2i(3, -13), Vector2i(-4, 4)]:
		_r(img, cx + st.x, int(cy) + st.y, 2, 1, Color("#8a1a1a"))
	# 가운데 얼굴: 둥근 눈 두 개, 이빨 드러낸 웃음
	_ellipse(img, cx, cy + 1, 4.5, 4.5, Color("#c8bca8"))
	_ellipse(img, cx - 2, cy, 1.4, 1.4, Color("#1a1210"))
	_ellipse(img, cx + 2, cy, 1.4, 1.4, Color("#1a1210"))
	_p(img, cx - 2, int(cy), Color("#c8bca8"))
	_p(img, cx, int(cy) - 4, Color("#1a1210"))
	for tx in range(-3, 4):
		_p(img, cx + tx, int(cy) + 3, Color("#f0ece0") if tx % 2 == 0 else Color("#1a1210"))


# ───────────────────────── 종말 토우 ─────────────────────────

## 종말 토우: 웃는 얼굴의 큰 돌 가면을 힘줄 같은 붉은 몸이 짊어진 모습. 팔을 휘둘러 공격한다. (사용자 제공 일러스트 참고)
static func _doom_clay(img: Image, pose: String) -> void:
	var sinew := Color("#8a1a1a")
	var sinew_dk := Color("#5a0a0a")
	# 다리, 몸통, 뒤 팔
	_ln(img, Vector2(14, 22), Vector2(11, 29), sinew, 2)
	_ln(img, Vector2(17, 22), Vector2(19, 29), sinew, 2)
	_ln(img, Vector2(14, 16), Vector2(16, 22), sinew, 2)
	_ln(img, Vector2(15, 17), Vector2(17, 22), sinew_dk)
	_ln(img, Vector2(13, 16), Vector2(10, 24), sinew)
	# 돌 가면 머리
	_ellipse(img, 13, 9, 8, 8, Color("#4a4a46"))
	_r(img, 6, 4, 14, 1, Color("#3a3a36"))
	_r(img, 6, 6, 3, 2, Color("#6a6a64"))
	_r(img, 9, 8, 2, 2, Color("#1a1a1a"))
	_r(img, 15, 8, 2, 2, Color("#1a1a1a"))
	_p(img, 13, 11, Color("#2a2a28"))
	for tx in range(10, 17):
		_p(img, tx, 13, Color("#e0dcd0") if tx % 2 == 0 else Color("#1a1a1a"))
	_r(img, 17, 3, 3, 1, Color("#2a2a28"))
	# 앞 팔
	var h: Array = _pose_hand(pose, [Vector2(19, 25), Vector2.ZERO], [Vector2(20, 6), Vector2.ZERO], [Vector2(28, 15), Vector2.ZERO], [Vector2(25, 24), Vector2.ZERO])
	var hand: Vector2 = h[0]
	_ln(img, Vector2(17, 16), hand, sinew, 2)
	_p(img, int(hand.x) + 1, int(hand.y) + 1, sinew_dk)
	_p(img, int(hand.x) + 2, int(hand.y), sinew_dk)


# ───────────────────────── 황금빛의 사과 / 거짓 사과 ─────────────────────────

## 황금빛의 사과(HE): 뿌리 다리로 걸어다니는 황금빛 사과. (사용자 제공 일러스트 참고)
static func _golden_apple(img: Image, pose: String) -> void:
	var cx := 14.0
	var cy := 12.0
	for lx in [6, 10, 18, 22]:
		_ln(img, Vector2(cx + (lx - 14) * 0.6, 18), Vector2(lx, 25), Color("#4a3020"), 2)
		_p(img, lx - 1, 25, Color("#3a2418"))
	_ellipse(img, cx, cy, 10, 9, Color("#e0b020"))
	_ellipse(img, cx + 2, cy + 2, 7, 6, Color("#c89818"))
	_ellipse(img, cx - 1, cy - 1, 6, 5, Color("#e8c030"))
	for y in range(int(cy - 7), int(cy + 8)):
		var x0 := int(cx - sqrt(maxf(0.0, 1.0 - pow((y - cy) / 9.0, 2))) * 10.0)
		_p(img, x0, y, Color("#5a4010"))
		_p(img, x0 + 1, y, Color("#8a6a14"))
	_r(img, 10, 6, 4, 2, Color("#f8e888"))
	_r(img, 16, 8, 2, 1, Color("#f8e888"))
	_p(img, 14, 3, Color("#8a6a14"))
	_ln(img, Vector2(14, 3), Vector2(15, 1), Color("#3a2a1a"))
	_p(img, 16, 0, Color("#3a2a1a"))


## 거짓 사과: 황금빛의 사과 속에서 드러난, 구더기가 들끓는 속살의 기어다니는 몸. 등에 붉은 사과가 붙어 있다. (사용자 제공 일러스트·설정 참고)
static func _false_apple(img: Image, pose: String) -> void:
	var flesh := Color("#8a7a60")
	# 다리
	for l: Array in [[Vector2(10, 16), Vector2(5, 25)], [Vector2(14, 18), Vector2(15, 25)], [Vector2(32, 17), Vector2(34, 25)], [Vector2(36, 17), Vector2(40, 25)]]:
		_ln(img, l[0], l[1], Color("#7a6a50"), 2)
		_p(img, int((l[1] as Vector2).x) + 1, 25, Color("#4a3e30"))
	# 몸 (비늘 같은 질감)
	_ellipse(img, 22, 14, 16, 6, flesh)
	for k in 40:
		var x := 8 + (k * 7) % 30
		var y := 10 + (k * 5) % 8
		_p(img, x, y, Color("#6a5a44") if k % 2 == 0 else Color("#a8987a"))
	# 머리 (오른쪽) — 이빨 드러낸 입
	_ellipse(img, 39, 15, 6, 5, Color("#6a5a46"))
	_r(img, 40, 14, 5, 4, Color("#1a1210"))
	for tx in range(40, 45, 2):
		_p(img, tx, 14, Color("#e8e0d0"))
		_p(img, tx + 1, 17, Color("#e8e0d0"))
	_p(img, 37, 12, Color("#c03020"))
	# 등에 붙은 붉은 사과
	_ellipse(img, 18, 11, 7, 6.5, Color("#a01818"))
	_ellipse(img, 19, 12, 5, 4.5, Color("#801010"))
	_r(img, 14, 7, 3, 2, Color("#e8a090"))
	_ln(img, Vector2(18, 5), Vector2(19, 2), Color("#3a2a1a"))
	_p(img, 20, 1, Color("#3a2a1a"))
	# 구더기
	for m: Vector2i in [Vector2i(26, 12), Vector2i(10, 13), Vector2i(30, 16)]:
		_r(img, m.x, m.y, 2, 1, Color("#e8e0c8"))
