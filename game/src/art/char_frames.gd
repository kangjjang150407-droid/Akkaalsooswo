class_name CharFrames
extends RefCounted
## 캐릭터 애니메이션 프레임(SpriteFrames) 생성기. 임시 에셋.
## 기본 그림(PlaceholderArt)을 복사해 부위를 1px씩 옮기는 방식으로 걷기·숨쉬기·회피·피격 프레임을 만든다.
## 6단계에서 실제 스프라이트 시트(SpriteFrames .tres)로 바꿔 끼울 수 있게 애니메이션 이름을 고정해 둔다.
##
## 단테: idle(4) walk(4) command(2) dodge(2) hurt(1)
## 불량배: idle(2) walk(4) windup(1) attack(2) hurt(1)

const CLEAR := Color(0, 0, 0, 0)

static var _cache: Dictionary = {}


## 사각형 영역을 (dx, dy) 만큼 옮긴다. 빈 자리는 투명.
static func _shift(img: Image, rect: Rect2i, dx: int, dy: int) -> void:
	var region := img.get_region(rect)
	img.fill_rect(rect, CLEAR)
	img.blend_rect(region, Rect2i(Vector2i.ZERO, rect.size), rect.position + Vector2i(dx, dy))


## 위로 갈수록 앞(오른쪽, +)으로 기울인다. 줄 단위 시어(shear).
static func _lean(img: Image, rows: Array, w: int) -> void:
	for r: Array in rows:  # [y0, y1, dx]
		_shift(img, Rect2i(0, r[0], w, r[1] - r[0] + 1), r[2], 0)


static func _tex(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)


static func _new_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	return sf


static func _add(sf: SpriteFrames, anim: String, fps: float, loop: bool, frames: Array) -> void:
	sf.add_animation(anim)
	sf.set_animation_speed(anim, fps)
	sf.set_animation_loop(anim, loop)
	for f: Texture2D in frames:
		sf.add_frame(anim, f)


# ───────────────────────── 단테 (20x32) ─────────────────────────

const D_W := 20
const D_HEAD := Rect2i(0, 0, 20, 15)
const D_UPPER := Rect2i(0, 0, 20, 22)
const D_LEG_L := Rect2i(4, 22, 6, 10)
const D_LEG_R := Rect2i(10, 22, 6, 10)
const D_SLEEVE_L := Rect2i(2, 16, 2, 8)
const D_SLEEVE_R := Rect2i(16, 16, 2, 8)


static func _dante_base(flame: int) -> Image:
	return PlaceholderArt.dante(flame % 2).get_image().duplicate() as Image


## 단테가 수감자를 부르며 팔을 앞으로 뻗는 자세. stage 0 = 반쯤, 1 = 끝까지.
static func _dante_point(img: Image, stage: int) -> void:
	var coat := Color("#8e2a24")
	var trim := Color("#e0b020")
	img.fill_rect(D_SLEEVE_R, CLEAR)
	if stage == 0:
		PlaceholderArt._rect(img, 16, 16, 2, 5, coat)
		PlaceholderArt._px(img, 18, 19, coat)
		PlaceholderArt._px(img, 18, 20, trim)
		PlaceholderArt._px(img, 19, 20, Color("#1a1a1a"))
	else:
		PlaceholderArt._rect(img, 15, 16, 4, 2, coat)
		PlaceholderArt._rect(img, 18, 16, 1, 2, trim)
		PlaceholderArt._rect(img, 19, 16, 1, 2, Color("#1a1a1a"))
		PlaceholderArt._px(img, 16, 18, Color("#6b1d19"))


static func dante() -> SpriteFrames:
	if _cache.has("dante"):
		return _cache["dante"]
	var sf := _new_frames()
	# 숨쉬기: 시계 머리가 1px 내려갔다 올라온다. 불꽃은 프레임마다 흔들림.
	var idle: Array = []
	for k in 4:
		var img := _dante_base(k)
		if k >= 2:
			_shift(img, D_HEAD, 0, 1)
		idle.append(_tex(img))
	_add(sf, "idle", 6.0, true, idle)
	# 걷기: 왼발 들기 → 몸 내려옴 → 오른발 들기 → 몸 내려옴. 팔(소매)은 반대로 흔든다.
	var walk: Array = []
	for k in 4:
		var img := _dante_base(k)
		match k:
			0:
				_shift(img, D_LEG_L, 0, -1)
				_shift(img, D_SLEEVE_R, 0, 1)
			2:
				_shift(img, D_LEG_R, 0, -1)
				_shift(img, D_SLEEVE_L, 0, 1)
			_:
				_shift(img, D_UPPER, 0, 1)
		walk.append(_tex(img))
	_add(sf, "walk", 10.0, true, walk)
	# 지휘(기본 공격 시): 팔을 앞으로 뻗어 수감자를 부른다
	var cmd: Array = []
	for k in 2:
		var img := _dante_base(k)
		_dante_point(img, k)
		cmd.append(_tex(img))
	_add(sf, "command", 14.0, false, cmd)
	# 회피: 앞으로 크게 기울인 돌진 자세
	var dodge: Array = []
	for k in 2:
		var img := _dante_base(k)
		_lean(img, [[0, 9, 3], [10, 17, 2], [18, 24, 1]], D_W)
		_shift(img, D_LEG_L, 0, -1)
		dodge.append(_tex(img))
	_add(sf, "dodge", 12.0, true, dodge)
	# 피격: 머리가 뒤로 젖혀진다
	var hurt := _dante_base(0)
	_lean(hurt, [[0, 14, -2], [15, 21, -1]], D_W)
	_add(sf, "hurt", 1.0, false, [_tex(hurt)])
	_cache["dante"] = sf
	return sf


# ───────────────────────── 뒷골목 불량배 (24x24, 몸 16칸 가운데) ─────────────────────────

const T_W := 24
const T_OX := 4


static func _thug_base(with_pipe: bool) -> Image:
	var img := Image.create(T_W, 24, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	var body := PlaceholderArt.thug().get_image()
	img.blend_rect(body, Rect2i(0, 0, 16, 24), Vector2i(T_OX, 0))
	if not with_pipe:
		img.fill_rect(Rect2i(T_OX + 13, 8, 1, 11), CLEAR)
	return img


static func _pipe(img: Image, a: Vector2, b: Vector2) -> void:
	SinnerArt._line(img, a, b, Color("#8a8f96"))
	PlaceholderArt._px(img, int(a.x), int(a.y), Color("#d8b48c"))  # 쥔 손


static func thug() -> SpriteFrames:
	if _cache.has("thug"):
		return _cache["thug"]
	var sf := _new_frames()
	var head := Rect2i(0, 0, T_W, 10)
	var leg_l := Rect2i(T_OX + 4, 19, 4, 5)
	var leg_r := Rect2i(T_OX + 8, 19, 4, 5)
	var upper := Rect2i(0, 0, T_W, 19)
	var idle: Array = []
	for k in 2:
		var img := _thug_base(true)
		if k == 1:
			_shift(img, head, 0, 1)
		idle.append(_tex(img))
	_add(sf, "idle", 3.0, true, idle)
	var walk: Array = []
	for k in 4:
		var img := _thug_base(true)
		match k:
			0: _shift(img, leg_l, 0, -1)
			2: _shift(img, leg_r, 0, -1)
			_: _shift(img, upper, 0, 1)
		walk.append(_tex(img))
	_add(sf, "walk", 8.0, true, walk)
	# 공격 예고: 쇠파이프를 머리 위로 치켜든다
	var windup := _thug_base(false)
	_lean(windup, [[0, 9, -1]], T_W)
	_pipe(windup, Vector2(T_OX + 12, 9), Vector2(T_OX + 17, 1))
	_add(sf, "windup", 1.0, false, [_tex(windup)])
	# 공격: 앞으로 내리친다 (2프레임)
	var atk: Array = []
	var a0 := _thug_base(false)
	_lean(a0, [[0, 9, 1]], T_W)
	_pipe(a0, Vector2(T_OX + 12, 12), Vector2(T_OX + 19, 9))
	atk.append(_tex(a0))
	var a1 := _thug_base(false)
	_lean(a1, [[0, 9, 1]], T_W)
	_pipe(a1, Vector2(T_OX + 12, 14), Vector2(T_OX + 19, 17))
	atk.append(_tex(a1))
	_add(sf, "attack", 12.0, false, atk)
	var hurt := _thug_base(true)
	_lean(hurt, [[0, 9, -2], [10, 15, -1]], T_W)
	_add(sf, "hurt", 1.0, false, [_tex(hurt)])
	_cache["thug"] = sf
	return sf
