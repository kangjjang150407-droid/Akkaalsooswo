class_name TreeDeathVfx
extends FxNode
## 씨앗 사망 연출 (사용자 지정: 씨앗 수치가 5 이상이면 사망, 나무들이 몸에 자라남). 게임 오리지널 구현:
##  0.00  몸(지금 그림)의 여러 곳에서 갈색 줄기가 돋아난다
##  ~0.9  줄기가 위·바깥으로 굽으며 자라 가지를 치고, 끝에 짙은 초록 잎이 달린다. 몸은 나무껍질 빛으로 굳는다
##  ~2.0  그대로 서 있다가 천천히 어두워지며 사라진다

const BARK := Color(0.36, 0.22, 0.12)
const BARK_LT := Color(0.52, 0.34, 0.18)
const LEAF := Color(0.24, 0.42, 0.16)
const LEAF_LT := Color(0.42, 0.62, 0.22)
var _trees: Array = []  ## [뿌리, 방향, 길이, 굽음, 시작 시각, 굵기]
var _tex: Texture2D
var _tex_off := Vector2.ZERO
var _flip := false


static func spawn(parent: Node, at: Vector2, tex: Texture2D, offset: Vector2, flip: bool) -> TreeDeathVfx:
	var v := TreeDeathVfx.new()
	v.life = 2.8
	v.global_position = at
	v.z_index = 20
	v._tex = tex
	v._tex_off = offset
	v._flip = flip
	var h := tex.get_size().y if tex != null else 30.0
	var w := tex.get_size().x if tex != null else 16.0
	var n := 7
	for i in n:
		var up := float(i) / (n - 1)  # 0 = 발, 1 = 머리
		var root := offset + Vector2(randf_range(-w * 0.18, w * 0.18), h * 0.35 - up * h * 0.7)
		var ang := -PI * 0.5 + randf_range(-1.1, 1.1) * (0.4 + up * 0.6)
		v._trees.append([root, Vector2.from_angle(ang), randf_range(10.0, 18.0) + up * 6.0, randf_range(-0.9, 0.9), (1.0 - up) * 0.25 + randf_range(0.0, 0.12), randf_range(1.4, 2.4)])
	parent.add_child(v)
	return v


func _draw_base() -> void:
	var fade := 1.0 - clampf((t - 2.1) / 0.7, 0.0, 1.0)
	if _tex != null:  # 몸이 나무껍질 빛으로 굳는다
		var sz := _tex.get_size()
		var r := Rect2(_tex_off - sz * 0.5, sz)
		if _flip:
			r = Rect2(_tex_off + Vector2(sz.x * 0.5, -sz.y * 0.5), Vector2(-sz.x, sz.y))
		var k := clampf(t / 0.8, 0.0, 1.0)
		draw_texture_rect(_tex, r, false, Color(1, 1, 1, fade).lerp(Color(0.62, 0.42, 0.26, fade), k))
	for tr: Array in _trees:
		var lt := t - float(tr[4])
		if lt <= 0.0:
			continue
		var g := clampf(lt / 0.7, 0.0, 1.0)
		g = 1.0 - (1.0 - g) * (1.0 - g)
		_branch(tr[0], tr[1], float(tr[2]) * g, float(tr[3]), float(tr[5]), g, fade, 2)


## 굽은 줄기 하나 + 가지 (깊이 depth 만큼) + 끝의 잎
func _branch(root: Vector2, dir: Vector2, length: float, bend: float, width: float, g: float, a: float, depth: int) -> void:
	if length < 1.0:
		return
	var prev := root
	var steps := 6
	var d := dir
	for i in steps:
		d = d.rotated(bend * 0.12)
		var q := prev + d * (length / steps)
		var wd := lerpf(width, width * 0.4, float(i) / steps)
		draw_line(prev, q, Color(BARK if i % 2 == 0 else BARK_LT, a), maxf(1.0, wd))
		if depth > 0 and i == 3 and g > 0.5:
			_branch(q, d.rotated(0.8 if bend < 0 else -0.8), length * 0.45 * (g - 0.5) * 2.0, -bend, wd * 0.7, g, a, depth - 1)
		prev = q
	if g > 0.6:  # 잎
		var s := (g - 0.6) / 0.4 * 2.6
		draw_circle(prev, s, Color(LEAF, a))
		draw_circle(prev + Vector2(-s * 0.6, -s * 0.4), s * 0.7, Color(LEAF_LT, a))
		draw_circle(prev + Vector2(s * 0.7, s * 0.1), s * 0.6, Color(LEAF, a))


func draw_glow(ci: CanvasItem) -> void:
	var g := clampf(t / 0.3, 0.0, 1.0) * (1.0 - clampf((t - 0.6) / 0.6, 0.0, 1.0))
	if g > 0.0:
		Fx.glow(ci, _tex_off, 22.0, Color(LEAF_LT, 0.35 * g))
