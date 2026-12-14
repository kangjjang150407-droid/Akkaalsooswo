class_name FaustArt
extends RefCounted
## 튜토리얼 안내역 파우스트의 상반신 초상화 (64x80 픽셀, 절차적 그림).
## 사용자 제공 일러스트의 특징을 참고해 새로 그렸다: 턱선 길이 은발 단발과 옆으로 넘긴 앞머리,
## 옅은 청회색 눈, 갈색 꽈배기 터틀넥, 어깨에 걸친 검은 코트와 붉은 표식, 벨트 달린 조끼, 가슴에 얹은 손.
## 원본 이미지는 게임에 넣지 않는다.

const W := 64
const H := 80

const HAIR := Color("#e9e9ef")
const HAIR_SH := Color("#c3c6d2")
const HAIR_DK := Color("#9ea2b2")
const HAIR_HI := Color("#ffffff")
const SKIN := Color("#f6e6de")
const SKIN_SH := Color("#e6cbc2")
const SKIN_DK := Color("#d2aea4")
const EYE := Color("#8fb2c6")
const EYE_DK := Color("#5a7a90")
const LASH := Color("#3a3442")
const BLUSH := Color("#f2bcbc")
const LIP := Color("#d99a96")
const MOUTH := Vector2i(31, 36)  ## 입 위치 (말할 때 FaustPortrait 가 덧그림)
const KNIT := Color("#8c705e")
const KNIT_SH := Color("#715847")
const KNIT_HI := Color("#a5887a")
const COAT := Color("#1d1d24")
const COAT_HI := Color("#3a3a46")
const COAT_MID := Color("#2a2a33")
const VEST := Color("#2c2d35")
const METAL := Color("#b8bcc6")
const RED := Color("#c23a32")

static var _tex: ImageTexture
static var _blink_tex: ImageTexture


static func portrait(blink := false) -> ImageTexture:
	if blink:
		if _blink_tex == null:
			_blink_tex = ImageTexture.create_from_image(_draw(true))
		return _blink_tex
	if _tex == null:
		_tex = ImageTexture.create_from_image(_draw(false))
	return _tex


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < W and y < H:
		img.set_pixel(x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			_px(img, xx, yy, c)


static func _poly(img: Image, pts: PackedVector2Array, c: Color) -> void:
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	for y in range(int(r.position.y), int(r.end.y) + 1):
		for x in range(int(r.position.x), int(r.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
				_px(img, x, y, c)


static func _ell(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var dx := (x + 0.5 - cx) / rx
			var dy := (y + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				_px(img, x, y, c)


static func _draw(blink: bool) -> Image:
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# ── 어깨에 걸친 검은 코트 (뒤판)
	_poly(img, PackedVector2Array([Vector2(4, 80), Vector2(6, 58), Vector2(12, 50), Vector2(22, 46), Vector2(42, 46), Vector2(52, 50), Vector2(58, 58), Vector2(60, 80)]), COAT)
	# 코트 어깨 하이라이트
	_poly(img, PackedVector2Array([Vector2(8, 58), Vector2(13, 51), Vector2(21, 48), Vector2(16, 54), Vector2(11, 62)]), COAT_HI)
	_poly(img, PackedVector2Array([Vector2(56, 58), Vector2(51, 51), Vector2(44, 48), Vector2(48, 54), Vector2(53, 62)]), COAT_MID)
	# 오른쪽 어깨 붉은 표식 두 개와 견장 줄
	_rect(img, 50, 55, 4, 2, RED)
	_rect(img, 52, 59, 3, 2, RED)
	_rect(img, 47, 52, 6, 1, COAT_HI)
	# 왼쪽 가슴 스티치 xxxx
	for i in 4:
		_px(img, 14 + i * 2, 62, COAT_HI)
		_px(img, 15 + i * 2, 63, COAT_HI)
	# ── 조끼와 벨트 (가운데)
	_poly(img, PackedVector2Array([Vector2(19, 80), Vector2(20, 60), Vector2(26, 54), Vector2(38, 54), Vector2(44, 60), Vector2(45, 80)]), VEST)
	_rect(img, 21, 71, 23, 2, Color("#1a1a20"))
	_rect(img, 30, 70, 4, 4, METAL)
	_rect(img, 31, 71, 2, 2, VEST)
	_rect(img, 22, 76, 22, 2, Color("#1a1a20"))
	_rect(img, 38, 75, 3, 4, METAL)
	_px(img, 40, 64, METAL)  # D링
	_px(img, 41, 65, METAL)
	_px(img, 40, 66, METAL)
	# ── 갈색 꽈배기 터틀넥 (목·가슴 V)
	_poly(img, PackedVector2Array([Vector2(25, 54), Vector2(39, 54), Vector2(35, 66), Vector2(32, 70), Vector2(29, 66)]), KNIT)
	_rect(img, 26, 42, 12, 10, KNIT)  # 목 칼라
	for x in range(26, 38, 2):
		_rect(img, x, 42, 1, 10, KNIT_SH)  # 골지 줄
	_rect(img, 26, 42, 12, 1, KNIT_HI)
	for y in range(56, 68, 3):  # 꽈배기 무늬
		_px(img, 31, y, KNIT_HI)
		_px(img, 32, y + 1, KNIT_HI)
		_px(img, 33, y, KNIT_HI)
	# ── 가슴에 얹은 손 (오른손이 왼팔을 감싸듯)
	_poly(img, PackedVector2Array([Vector2(26, 66), Vector2(36, 64), Vector2(41, 67), Vector2(38, 71), Vector2(28, 71)]), SKIN)
	for i in 3:
		_rect(img, 30 + i * 3, 66, 1, 4, SKIN_SH)  # 손가락 사이
	_rect(img, 26, 70, 12, 1, SKIN_DK)
	# ── 뒷머리 (단발, 턱선 아래까지)
	_poly(img, PackedVector2Array([Vector2(15, 42), Vector2(14, 24), Vector2(18, 10), Vector2(26, 4), Vector2(38, 4), Vector2(46, 10), Vector2(50, 24), Vector2(49, 42), Vector2(44, 44), Vector2(20, 44)]), HAIR_SH)
	# ── 얼굴
	_poly(img, PackedVector2Array([Vector2(21, 20), Vector2(43, 20), Vector2(43, 32), Vector2(40, 38), Vector2(34, 42), Vector2(30, 42), Vector2(24, 38), Vector2(21, 32)]), SKIN)
	_rect(img, 22, 33, 1, 4, SKIN_SH)
	_poly(img, PackedVector2Array([Vector2(28, 41), Vector2(36, 41), Vector2(34, 43), Vector2(30, 43)]), SKIN_SH)  # 턱 그림자
	_rect(img, 28, 42, 8, 2, SKIN_DK)  # 목 그림자 (칼라 위)
	# ── 앞머리: 오른쪽(화면 왼쪽)으로 넘긴 비대칭 뱅
	_poly(img, PackedVector2Array([Vector2(17, 22), Vector2(19, 10), Vector2(27, 5), Vector2(39, 5), Vector2(46, 11), Vector2(47, 22), Vector2(42, 16), Vector2(37, 24), Vector2(33, 17), Vector2(28, 25), Vector2(24, 19), Vector2(20, 27)]), HAIR)
	# 옆머리 가닥 (얼굴 양옆으로 길게)
	_poly(img, PackedVector2Array([Vector2(16, 22), Vector2(21, 20), Vector2(22, 34), Vector2(20, 42), Vector2(16, 40)]), HAIR)
	_poly(img, PackedVector2Array([Vector2(48, 22), Vector2(43, 20), Vector2(43, 34), Vector2(45, 41), Vector2(49, 39)]), HAIR)
	# 머리 결 그림자·하이라이트
	for p: Vector2i in [Vector2i(24, 10), Vector2i(25, 11), Vector2i(26, 12), Vector2i(34, 9), Vector2i(35, 10), Vector2i(36, 12), Vector2i(41, 12), Vector2i(42, 14), Vector2i(18, 30), Vector2i(18, 34), Vector2i(46, 30), Vector2i(46, 34)]:
		_px(img, p.x, p.y, HAIR_DK)
	for p: Vector2i in [Vector2i(29, 7), Vector2i(30, 7), Vector2i(31, 7), Vector2i(32, 8), Vector2i(22, 13), Vector2i(21, 15), Vector2i(44, 15)]:
		_px(img, p.x, p.y, HAIR_HI)
	_rect(img, 19, 36, 1, 5, HAIR_DK)
	_rect(img, 45, 36, 1, 4, HAIR_DK)
	# ── 눈: 살짝 내리깐 차분한 눈, 옅은 청회색
	for side in [0, 1]:
		var ex := 25 if side == 0 else 35
		if blink:
			_rect(img, ex, 28, 5, 1, LASH)
			_px(img, ex + (4 if side == 0 else 0), 29, LASH)
		else:
			_rect(img, ex, 26, 5, 1, LASH)               # 윗눈꺼풀 (두껍게)
			_px(img, ex - 1 if side == 0 else ex + 5, 27, LASH)  # 눈꼬리
			_rect(img, ex + 1, 27, 3, 3, EYE)            # 홍채
			_rect(img, ex + 2, 27, 2, 1, EYE_DK)         # 눈꺼풀 그림자
			_px(img, ex + 2, 28, Color("#2e3a46"))       # 동공
			_px(img, ex + 1, 28, HAIR_HI)                # 반짝임
			_rect(img, ex, 30, 5, 1, SKIN_SH)            # 아래 눈두덩
		_rect(img, ex, 24, 4, 1, HAIR_DK)  # 가는 눈썹 (앞머리 사이로)
	# 볼 홍조와 코·입
	_rect(img, 23, 31, 3, 1, BLUSH)
	_rect(img, 38, 31, 3, 1, BLUSH)
	_px(img, 32, 32, SKIN_DK)
	_rect(img, 31, 36, 3, 1, LIP)
	return img
