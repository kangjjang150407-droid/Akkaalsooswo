class_name IdentityArt
extends RefCounted
## 인격 카드용 수감자 그림: 기본 수감자 픽셀 그림(SinnerArt)의 옷 색을 바꾸고 작은 장신구를 덧그린다.
## 옷 색·장신구는 사용자가 준 인격 일러스트를 참고해 코드로 그린 것 (원본 이미지는 쓰지 않음, 임시 픽셀 아트).
##   콩콩이파 두목 홍루: 하늘색 꽃무늬 셔츠, 검은 바지, 긴 뒷머리
##   마리아치 보스 싱클레어: 검은 셔츠, 붉은 스카프, 밀짚 솜브레로, 마라카스
##   G사 일등대리 그레고르: 청회색 G사 제복, 가죽 끈, 등의 날개
##   G사 부장 오티스: 보랏빛 장교 코트, 굵은 벨트와 은색 버클, 뿔
##   살아남은 로보토미 직원 파우스트: 남색 재킷에 붉은 테두리, 밝은 안감, 붉게 빛나는 칼날

const LOOKS := {
	"id_hl_kkk": {"main": "#4f9fd6", "inner": "#7cc0ea", "accent": "#e8506a", "legs": "#1a1a20"},
	"id_si_mariachi": {"main": "#26262c", "inner": "#303038", "accent": "#d83030", "legs": "#3c4a42"},
	"id_gr_gcorp": {"main": "#3c4454", "inner": "#50586a", "accent": "#2a2e36", "legs": "#2c303a"},
	"id_ou_gcorp": {"main": "#5a4b68", "inner": "#6a5a7a", "accent": "#4a3c58", "legs": "#3a3246"},
	"id_fa_lobotomy": {"main": "#1e2846", "inner": "#c8ccd6", "accent": "#e04070", "legs": "#1a2034"},
}

static var _cache := {}


static func pose_texture(id: String, pose: String) -> ImageTexture:
	var ck := id + ":" + pose
	if _cache.has(ck):
		return _cache[ck]
	var key := str(Cards.get_def(id).get("sinner", "yi_sang"))
	var img := SinnerArt.pose_texture(key, pose).get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	if LOOKS.has(id):
		dress(img, id)
	var tex := ImageTexture.create_from_image(img)
	_cache[ck] = tex
	return tex


static func strike_frames(id: String) -> SpriteFrames:
	var ck := id + ":frames"
	if _cache.has(ck):
		return _cache[ck]
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("strike")
	sf.set_animation_loop("strike", false)
	sf.set_animation_speed("strike", 16.0)
	for pose: String in SinnerArt.STRIKE_POSES:
		sf.add_frame("strike", pose_texture(id, pose))
	_cache[ck] = sf
	return sf


## 몸통이 있는 상자: 불투명 픽셀이 많은 세로줄(무기는 가늘어서 빠진다)의 범위.
static func body_box(img: Image) -> Rect2i:
	var w := img.get_width()
	var h := img.get_height()
	var counts: Array[int] = []
	var best := 0
	for x in w:
		var n := 0
		for y in h:
			if img.get_pixel(x, y).a > 0.5:
				n += 1
		counts.append(n)
		best = maxi(best, n)
	var x0 := -1
	var x1 := -1
	for x in w:
		if counts[x] >= best * 0.55:
			if x0 < 0:
				x0 = x
			x1 = x
	var top := h
	var bottom := 0
	for x in range(x0, x1 + 1):
		for y in h:
			if img.get_pixel(x, y).a > 0.5:
				top = mini(top, y)
				bottom = maxi(bottom, y)
	return Rect2i(x0, top, x1 - x0 + 1, bottom - top + 1)


static func _shade(target: Color, v: float) -> Color:
	# 원래 밝기(어두운 정장 0.07~0.3)를 새 색의 밝기 변화로 옮긴다
	var k := clampf(0.7 + (v - 0.17) * 2.2, 0.45, 1.35)
	return Color(minf(1.0, target.r * k), minf(1.0, target.g * k), minf(1.0, target.b * k), 1.0)


static func dress(img: Image, id: String) -> void:
	var look: Dictionary = LOOKS[id]
	var box := body_box(img)
	if box.size.x <= 0:
		return
	var head_end := box.position.y + int(box.size.y * 0.32)
	var waist := box.position.y + int(box.size.y * 0.66)
	var main := Color(str(look["main"]))
	var inner := Color(str(look["inner"]))
	var accent := Color(str(look["accent"]))
	var legs := Color(str(look["legs"]))
	var src := img.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			var c := src.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var inside := x >= box.position.x - 1 and x <= box.end.x and y >= head_end and y <= box.end.y
			if not inside:
				if id == "id_fa_lobotomy" and y >= head_end - 2 and c.s < 0.18 and c.v > 0.42:  # 칼날이 붉게 빛난다
					img.set_pixel(x, y, Color("#ff4a5a").lerp(Color("#ffb0b8"), clampf((c.v - 0.7) * 2.5, 0.0, 1.0)))
				continue
			var dark := c.v < 0.36 and c.s < 0.4
			var light := c.v > 0.75 and c.s < 0.15
			var red := c.s > 0.5 and (c.h < 0.05 or c.h > 0.95) and c.v > 0.3
			if y > waist:
				if dark:
					img.set_pixel(x, y, _shade(legs, c.v))
				continue
			if dark:
				img.set_pixel(x, y, _shade(main, c.v))
			elif light:
				img.set_pixel(x, y, inner)
			elif red:
				img.set_pixel(x, y, accent)
	var cx := box.position.x + box.size.x / 2
	match id:
		"id_hl_kkk":
			# 꽃무늬: 몸통 위 흩어진 흰 꽃잎·분홍 꽃·초록 잎
			for y in range(head_end, waist + 1):
				for x in range(box.position.x, box.end.x):
					if src.get_pixel(x, y).a < 0.5 or src.get_pixel(x, y).v > 0.6:
						continue
					var hsh := (x * 7 + y * 13) % 11
					if hsh == 0:
						img.set_pixel(x, y, Color("#f4f0e8"))
					elif hsh == 5:
						img.set_pixel(x, y, Color("#e8506a"))
					elif (x * 3 + y * 5) % 17 == 0:
						img.set_pixel(x, y, Color("#4a9a5a"))
			# 긴 뒷머리 (포니테일)
			for i in 9:
				_px(img, box.position.x - 1 - i / 4, box.position.y + 3 + i, Color("#1d1b28"))
				_px(img, box.position.x - i / 4, box.position.y + 3 + i, Color("#2d2a3a"))
		"id_si_mariachi":
			# 솜브레로: 넓은 밀짚 챙 + 높은 머리 + 검은 띠
			var brim_y := box.position.y + 2
			for x in range(box.position.x - 5, box.end.x + 5):
				_px(img, x, brim_y, Color("#d8a848"))
				_px(img, x, brim_y + 1, Color("#a87a28") if (x % 3 == 0) else Color("#c8963a"))
			for y in range(brim_y - 4, brim_y):
				for x in range(cx - 3, cx + 4):
					_px(img, x, y, Color("#d8a848") if y > brim_y - 2 or (x + y) % 2 == 0 else Color("#e8bc58"))
			for x in range(cx - 3, cx + 4):
				_px(img, x, brim_y - 1, Color("#3a2414"))
			# 마라카스 두 개 (허리 양옆)
			for side: int in [-1, 1]:
				var mx := (box.position.x - 2) if side < 0 else (box.end.x + 1)
				for dy in 3:
					for dx in 3:
						_px(img, mx + dx - 1, waist - 4 + dy, Color("#c8382a") if dy != 1 else Color("#f0c040"))
		"id_gr_gcorp":
			# 등의 반투명 날개 (뒤쪽 빈 칸에만): 위가 넓고 아래로 가늘어지는 잠자리 날개, 붉은 시맥
			var wx := box.position.x
			var wy := box.position.y + int(box.size.y * 0.28)
			for i in 15:
				var span := int(round(11.0 * sin(PI * (i + 1) / 16.0) * (1.0 - i / 30.0)))
				for j in span:
					var p := Vector2i(wx - 1 - j - i / 4, wy + i)
					if _empty(img, p):
						var vein := j == span - 1 or (j + i / 3) % 5 == 0
						img.set_pixel(p.x, p.y, Color(0.8, 0.42, 0.5, 0.95) if vein else Color(0.96, 0.88, 0.9, 0.7))
			# 가죽 끈 (사선)
			for i in range(0, waist - head_end):
				_px_if_body(img, src, box.position.x + 1 + i * box.size.x / maxi(1, waist - head_end), head_end + i, Color("#6a4a30"))
			# 핏자국
			for p: Vector2i in [Vector2i(cx + 2, head_end + 2), Vector2i(cx - 3, head_end + 5), Vector2i(cx + 1, waist - 2)]:
				_px_if_body(img, src, p.x, p.y, Color("#8a1a1a"))
		"id_ou_gcorp":
			# 굵은 벨트 + 은색 버클
			for x in range(box.position.x, box.end.x):
				_px_if_body(img, src, x, waist - 1, Color("#18161c"))
			_px(img, cx, waist - 1, Color("#d0d4dc"))
			_px(img, cx - 1, waist - 1, Color("#d0d4dc"))
			# 머리 위 뿔 (갈래진 나뭇가지 모양)
			for side: int in [-1, 1]:
				var bx := cx + side * 3
				for i in 6:
					_px(img, bx + side * (i / 2), box.position.y - 1 - i, Color("#5a3a28"))
				_px(img, bx + side * 3, box.position.y - 6, Color("#6a4632"))
				_px(img, bx + side * 4, box.position.y - 7, Color("#6a4632"))
				_px(img, bx, box.position.y - 4, Color("#6a4632"))
				_px(img, bx - side, box.position.y - 5, Color("#6a4632"))
			# 등 뒤로 늘어진 망토
			for y in range(head_end, waist + 4):
				var p := Vector2i(box.position.x - 1 - (y - head_end) / 5, y)
				if _empty(img, p):
					img.set_pixel(p.x, p.y, Color("#3a3044"))
		"id_fa_lobotomy":
			# 재킷 가장자리 붉은 테두리 + 허리 하늘색 벨트
			for y in range(head_end, waist + 1):
				var first := -1
				var last := -1
				for x in range(box.position.x - 1, box.end.x + 1):
					if src.get_pixel(x, y).a > 0.5:
						if first < 0:
							first = x
						last = x
				if first >= 0:
					img.set_pixel(first, y, Color("#c0305a"))
					img.set_pixel(last, y, Color("#c0305a"))
			for x in range(box.position.x, box.end.x):
				_px_if_body(img, src, x, waist + 1, Color("#6a90c8"))


static func _empty(img: Image, p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height() and img.get_pixel(p.x, p.y).a < 0.5


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _px_if_body(img: Image, src: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and src.get_pixel(x, y).a > 0.5:
		img.set_pixel(x, y, c)
