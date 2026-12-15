class_name BloomDeathVfx
extends FxNode
## 개화 사망 연출 (사용자 지정: 개화 수치가 5 이상이면 사망, 동백꽃들로 뒤덮임). 게임 오리지널 구현:
##  0.00  몸(지금 그림의 불투명한 자리) 위로 발끝부터 머리까지 노란 동백꽃이 차례로 피어난다
##  ~0.8  꽃이 몸을 모두 덮는다 (그림은 꽃 밑에서 사라짐) — 검은 꽃술 선이 뻗는다
##  ~1.6  꽃잎이 하나둘 떨어지며 바래 사라진다
## 꽃 색은 사용자 제공 그림(동백)의 노랑·주황을 참고했다.

const PETAL := Color(1.0, 0.8, 0.12)
const PETAL_DK := Color(0.93, 0.6, 0.05)
const HEART := Color(0.45, 0.22, 0.05)
const STAMEN := Color(0.1, 0.08, 0.06)
const CELL := 4
var _flowers: Array = []  ## [위치, 피는 시각, 크기, 회전, 떨어질 시각, 낙하 속도]
var _tex: Texture2D
var _tex_off := Vector2.ZERO
var _flip := false
var covered := false  ## 그림이 꽃 밑으로 사라졌는가 (사망자 스프라이트를 숨길 시점)


static func spawn(parent: Node, at: Vector2, tex: Texture2D, offset: Vector2, flip: bool) -> BloomDeathVfx:
	var v := BloomDeathVfx.new()
	v.life = 2.4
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
		for y in range(0, h, CELL):
			for x in range(0, w, CELL):
				var c := img.get_pixel(mini(x + 2, w - 1), mini(y + 2, h - 1))
				if c.a < 0.3:
					continue
				var px := float(x) - w * 0.5 + CELL * 0.5
				if flip:
					px = -px
				v._add_flower(offset + Vector2(px, float(y) - h * 0.5 + CELL * 0.5), 1.0 - float(y) / h)
	if v._flowers.is_empty():  # 그림을 못 읽으면 사람 크기만큼
		for i in 24:
			v._add_flower(offset + Vector2(randf_range(-7, 7), randf_range(-14, 14)), randf())
	parent.add_child(v)
	return v


func _add_flower(pos: Vector2, up: float) -> void:
	# up: 0 = 발끝, 1 = 머리. 아래부터 피어 올라간다
	var bloom := up * 0.55 + randf_range(0.0, 0.15)
	var fall := 1.35 + randf_range(0.0, 0.7)
	_flowers.append([pos + Vector2(randf_range(-1.2, 1.2), randf_range(-1.2, 1.2)), bloom, randf_range(2.6, 3.8), randf() * TAU, fall, randf_range(18.0, 34.0)])


func _update(_delta: float) -> void:
	covered = t > 0.75


func _draw_base() -> void:
	# 꽃이 덮이기 전까지는 그림이 노랗게 물들며 남아 있다
	if _tex != null and t < 0.8:
		var a := 1.0 - clampf((t - 0.55) / 0.25, 0.0, 1.0)
		var sz := _tex.get_size()
		var r := Rect2(_tex_off - sz * 0.5, sz)
		if _flip:
			r = Rect2(_tex_off + Vector2(sz.x * 0.5, -sz.y * 0.5), Vector2(-sz.x, sz.y))
		draw_texture_rect(_tex, r, false, Color(1.0, 1.0, 1.0, a).lerp(Color(1.3, 1.1, 0.4, a), clampf(t / 0.6, 0.0, 1.0)))
	for f: Array in _flowers:
		var lt := t - float(f[1])
		if lt <= 0.0:
			continue
		var grow := clampf(lt / 0.22, 0.0, 1.0)
		var s := float(f[2]) * (0.3 + 0.7 * grow)
		var pos: Vector2 = f[0]
		var a := 1.0
		var ft := t - float(f[4])
		if ft > 0.0:  # 떨어지며 바랜다
			pos += Vector2(sin(ft * 6.0 + pos.x) * 3.0, float(f[5]) * ft)
			a = 1.0 - clampf(ft / 0.6, 0.0, 1.0)
			if a <= 0.0:
				continue
		_flower(pos, s, float(f[3]) + lt * 0.4, a, grow)


## 동백꽃 한 송이: 둥근 꽃잎 5장 + 진한 속 + 검은 꽃술 선
func _flower(c: Vector2, s: float, rot: float, a: float, open: float) -> void:
	for i in 5:
		var d := Vector2(s * 0.55 * open, 0).rotated(rot + i * TAU / 5.0)
		draw_circle(c + d, s * 0.55, Color(PETAL_DK if i % 2 == 0 else PETAL, a))
	draw_circle(c, s * 0.45, Color(PETAL, a))
	draw_circle(c, s * 0.2, Color(HEART, a))
	if open >= 1.0:
		for k in 2:
			var d := Vector2(s * 1.2, 0).rotated(rot * 1.7 + k * 2.4)
			draw_line(c + d * 0.4, c + d, Color(STAMEN, a * 0.85), 0.6)


func draw_glow(ci: CanvasItem) -> void:
	var g := clampf(t / 0.4, 0.0, 1.0) * (1.0 - clampf((t - 1.2) / 0.8, 0.0, 1.0))
	if g > 0.0:
		Fx.glow(ci, _tex_off, 26.0, Color(PETAL, 0.4 * g))
