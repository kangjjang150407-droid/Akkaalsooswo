class_name LibraryDeathVfx
extends FxNode
## 도서관 사망 연출 (사용자 지정: 노란 빛 조각들로 변해 사망). 게임 오리지널 구현:
##  0.00  몸 전체가 노랗게 빛나며 하얗게 번쩍인다
##  0.10  몸(지금 그림의 픽셀)이 작은 네모 빛 조각들로 갈라져, 아래쪽부터 차례로 흩어지며 위로 떠오른다
##  ~1.4  조각은 돌며 작아지고, 노랑 → 옅은 금빛으로 바래며 사라진다

const YELLOW := Color(1.0, 0.86, 0.25)
const PALE := Color(1.0, 0.97, 0.75)
const CELL := 3        ## 조각 한 변 (픽셀)
var _bits: Array = []  ## [시작 위치, 속도, 지연, 크기, 회전 속도, 원래 색]
var _tex: Texture2D
var _tex_off := Vector2.ZERO
var _flip := false
var _h := 30.0


## at: 발 위치, tex: 사라지는 순간의 그림 (없으면 사각 덩이로 대신), offset: 그림 중심의 위치(발 기준)
static func spawn(parent: Node, at: Vector2, tex: Texture2D, offset: Vector2, flip: bool) -> LibraryDeathVfx:
	var v := LibraryDeathVfx.new()
	v.life = 1.6
	v.global_position = at
	v.z_index = 20
	v._tex = tex
	v._tex_off = offset
	v._flip = flip
	var img: Image = tex.get_image() if tex != null else null
	if img != null and img.is_compressed():
		img = null
	if img != null:
		var w := img.get_width()
		var h := img.get_height()
		v._h = float(h)
		for y in range(0, h, CELL):
			for x in range(0, w, CELL):
				var c := img.get_pixel(mini(x + 1, w - 1), mini(y + 1, h - 1))
				if c.a < 0.3:
					continue
				var px := float(x) - w * 0.5 + CELL * 0.5
				if flip:
					px = -px
				var pos := offset + Vector2(px, float(y) - h * 0.5 + CELL * 0.5)
				v._add_bit(pos, c, 1.0 - float(y) / h)
	if v._bits.is_empty():  # 그림을 못 읽으면 몸 크기만큼의 빛 덩이
		for i in 40:
			v._add_bit(offset + Vector2(randf_range(-7, 7), randf_range(-14, 14)), YELLOW, randf())
	parent.add_child(v)
	Gfx.flash(parent, at + offset, YELLOW, 1.2, 1.2, 0.4)
	return v


func _add_bit(pos: Vector2, col: Color, low: float) -> void:
	# 아래쪽(low 큼)부터 먼저 흩어진다
	var delay := 0.08 + (1.0 - low) * 0.35 + randf_range(0.0, 0.12)
	var vel := Vector2(randf_range(-18, 18) + pos.x * 0.6, randf_range(-55, -25))
	_bits.append([pos, vel, delay, randf_range(1.6, 2.8), randf_range(-6.0, 6.0), col])


func _draw_base() -> void:
	# 처음 잠깐: 그림이 노랗게 빛나는 실루엣으로 남아 있다가 조각으로 갈라진다
	if _tex != null and t < 0.3:
		var a := 1.0 - clampf((t - 0.12) / 0.18, 0.0, 1.0)
		var sz := _tex.get_size()
		var r := Rect2(_tex_off - sz * 0.5, sz)
		if _flip:
			r = Rect2(_tex_off + Vector2(sz.x * 0.5, -sz.y * 0.5), Vector2(-sz.x, sz.y))
		draw_texture_rect(_tex, r, false, Color(1.6, 1.4, 0.6, a))


func draw_glow(ci: CanvasItem) -> void:
	var g := 1.0 - clampf(t / 0.5, 0.0, 1.0)
	if g > 0.0:
		Fx.glow(ci, _tex_off, 10.0 + _h * 0.6, Color(YELLOW, 0.7 * g))
	for b: Array in _bits:
		var lt := t - float(b[2])
		var pos: Vector2 = b[0]
		var sz: float = b[3]
		if lt <= 0.0:
			if t > 0.1:  # 아직 흩어지기 전: 제자리에서 노랗게 빛난다
				Fx.glow(ci, pos, sz * 1.2, Color(YELLOW, 0.8))
			continue
		var life_b := 1.0
		var p := clampf(lt / life_b, 0.0, 1.0)
		if p >= 1.0:
			continue
		var vel: Vector2 = b[1]
		var q := pos + vel * lt + Vector2(sin(lt * 5.0 + pos.x) * 3.0, 0)
		var s := sz * (1.0 - p * 0.7)
		var col := (b[5] as Color).lerp(YELLOW, minf(1.0, lt * 6.0)).lerp(PALE, p)
		var rot := float(b[4]) * lt
		var d := Vector2(s, 0).rotated(rot)
		var e := Vector2(0, s).rotated(rot)
		Fx.tri(ci, q - d - e, q + d - e, q + d + e, Color(col, 1.0 - p), Color(col, 1.0 - p), Color(col, 1.0 - p))
		Fx.tri(ci, q - d - e, q + d + e, q - d + e, Color(col, 1.0 - p), Color(col, 1.0 - p), Color(col, 1.0 - p))
		Fx.glow(ci, q, s * 2.2, Color(YELLOW, 0.5 * (1.0 - p)))
