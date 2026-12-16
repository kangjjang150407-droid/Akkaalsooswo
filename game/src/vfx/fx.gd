class_name Fx
extends RefCounted
## 고퀄리티(비픽셀) VFX 공용 도구 (게임 오리지널).
## 화면은 640x360 논리 좌표지만 canvas_items 늘이기라 실제로는 창 해상도로 그려진다.
## 그래서 부드러운 텍스처(선형 필터) + 가산 혼합 + 꼭짓점 색 그라데이션으로 매끈한 발광 연출을 만든다.
## - glow: 둥근 빛 / streak: 길쭉한 빛줄기 / ribbon: 굵기·색이 변하는 띠(베기 궤적, 고리)
## - tri: 꼭짓점마다 색이 다른 삼각형 (불꽃 혀 등)

static var _add: CanvasItemMaterial
static var _ghost: ShaderMaterial
static var _glow: Texture2D
static var _streak: Texture2D


## 가산 혼합 재질 (겹칠수록 밝아지는 빛).
static func additive() -> CanvasItemMaterial:
	if _add == null:
		_add = CanvasItemMaterial.new()
		_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add


static func _radial(offsets: PackedFloat32Array, alphas: PackedFloat32Array) -> Texture2D:
	var g := Gradient.new()
	g.offsets = offsets
	var cols := PackedColorArray()
	for a in alphas:
		cols.append(Color(1, 1, 1, a))
	g.colors = cols
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 64
	t.height = 64
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


## 가운데가 밝고 가장자리로 부드럽게 사라지는 빛.
static func glow_tex() -> Texture2D:
	if _glow == null:
		_glow = _radial(PackedFloat32Array([0.0, 0.15, 0.4, 1.0]), PackedFloat32Array([1.0, 0.8, 0.25, 0.0]))
	return _glow


## 심이 단단한 빛 (길게 늘여 빛줄기로 쓴다).
static func streak_tex() -> Texture2D:
	if _streak == null:
		_streak = _radial(PackedFloat32Array([0.0, 0.3, 0.7, 1.0]), PackedFloat32Array([1.0, 0.85, 0.2, 0.0]))
	return _streak


## 노드를 부드러운(선형) 필터로. additive 면 가산 혼합.
static func setup(n: CanvasItem, additive_blend: bool = true) -> void:
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if additive_blend:
		n.material = additive()


static func glow(ci: CanvasItem, pos: Vector2, r: float, col: Color) -> void:
	if r <= 0.05 or col.a <= 0.003:
		return
	ci.draw_texture_rect(glow_tex(), Rect2(pos - Vector2(r, r), Vector2(r, r) * 2.0), false, col)


## a → b 빛줄기 (양 끝이 부드럽게 가늘어진다).
static func streak(ci: CanvasItem, a: Vector2, b: Vector2, width: float, col: Color) -> void:
	var d := b - a
	var l := d.length()
	if l < 0.05 or width <= 0.05 or col.a <= 0.003:
		return
	ci.draw_set_transform(a, d.angle(), Vector2.ONE)
	ci.draw_texture_rect(streak_tex(), Rect2(Vector2(0, -width * 0.5), Vector2(l, width)), false, col)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## 점들을 따라가는 띠. 점마다 굵기·색, 가장자리는 투명으로 번진다. 한 번의 삼각형 묶음으로 그린다.
## closed 면 pts 의 마지막 점이 첫 점과 같은 고리.
static func ribbon(ci: CanvasItem, pts: PackedVector2Array, widths: PackedFloat32Array, cols: PackedColorArray, closed: bool = false) -> void:
	var n := pts.size()
	if n < 2:
		return
	var verts := PackedVector2Array()
	var vc := PackedColorArray()
	var idx := PackedInt32Array()
	for i in n:
		var prev := pts[i - 1] if i > 0 else (pts[n - 2] if closed else pts[i])
		var next := pts[i + 1] if i < n - 1 else (pts[1] if closed else pts[i])
		var tg := next - prev
		var nrm := tg.normalized().orthogonal() if tg.length() > 0.0001 else Vector2.UP
		var w := widths[i] * 0.5
		var c := cols[i]
		var e := Color(c.r, c.g, c.b, 0.0)
		verts.append(pts[i] + nrm * w)
		verts.append(pts[i])
		verts.append(pts[i] - nrm * w)
		vc.append(e)
		vc.append(c)
		vc.append(e)
		if i > 0:
			var b := (i - 1) * 3
			var k := i * 3
			idx.append_array(PackedInt32Array([b, k, b + 1, k, k + 1, b + 1, b + 1, k + 1, b + 2, k + 1, k + 2, b + 2]))
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, verts, vc)


## 타원 고리 (squash 로 납작하게, rot 으로 기울임).
static func ring(ci: CanvasItem, center: Vector2, r: float, width: float, col: Color, squash: float = 1.0, rot: float = 0.0, segs: int = 56) -> void:
	if r <= 0.1 or col.a <= 0.003:
		return
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for i in segs + 1:
		var a := TAU * i / segs
		pts.append(center + Vector2(cos(a) * r, sin(a) * r * squash).rotated(rot))
		ws.append(width)
		cs.append(col)
	ribbon(ci, pts, ws, cs, true)


## 채운 타원 (바닥 웅덩이·그을음 등).
static func ellipse(ci: CanvasItem, center: Vector2, r: float, col: Color, squash: float = 1.0, segs: int = 32) -> void:
	if r <= 0.1 or col.a <= 0.003:
		return
	var pts := PackedVector2Array()
	for i in segs:
		var a := TAU * i / segs
		pts.append(center + Vector2(cos(a) * r, sin(a) * r * squash))
	ci.draw_colored_polygon(pts, col)


## 호를 따라가는 점들.
static func arc_points(center: Vector2, r: float, a0: float, a1: float, segs: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segs + 1:
		pts.append(center + Vector2.from_angle(lerpf(a0, a1, float(i) / segs)) * r)
	return pts


## 꼭짓점 색이 다른 삼각형 하나.
static func tri(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, ca: Color, cb: Color, cc: Color) -> void:
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), PackedInt32Array([0, 1, 2]), PackedVector2Array([a, b, c]), PackedColorArray([ca, cb, cc]))


static func ease_out(x: float, p: float = 3.0) -> float:
	return 1.0 - pow(1.0 - clampf(x, 0.0, 1.0), p)


## 잔상: 도트 실루엣(tex) 여러 겹을 가산 색으로 뒤에서 앞으로 겹쳐 흐리게 사라지게 한다.
static func ghosts(parent: Node, tex: Texture2D, at: Vector2, facing: Vector2, col: Color, count: int = 3, gap: float = 12.0) -> void:
	if tex == null or parent == null:
		return
	for i in count:
		var g := Sprite2D.new()
		g.texture = tex
		g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g.material = ghost_material()
		g.flip_h = facing.x < 0.0
		g.modulate = Color(col, col.a - i * 0.12)
		g.global_position = at - facing * (16.0 + i * gap) + Vector2(0, -4)
		g.z_index = 19
		parent.add_child(g)
		var tw := g.create_tween().set_parallel(true)
		tw.tween_property(g, "modulate:a", 0.0, 0.35 + i * 0.1)
		tw.tween_property(g, "global_position", g.global_position + facing * 10.0, 0.35)
		tw.chain().tween_callback(g.queue_free)


## 별 섬광 (가로·세로 긴 빛줄기 + 대각 짧은 빛줄기 + 가운데 빛).
static func star(ci: CanvasItem, pos: Vector2, size: float, col: Color) -> void:
	streak(ci, pos - Vector2(size, 0), pos + Vector2(size, 0), size * 0.12, col)
	streak(ci, pos - Vector2(0, size * 0.75), pos + Vector2(0, size * 0.75), size * 0.1, col)
	for d: Vector2 in [Vector2(1, 1), Vector2(1, -1)]:
		streak(ci, pos - d * size * 0.3, pos + d * size * 0.3, size * 0.06, Color(col, col.a * 0.7))
	glow(ci, pos, size * 0.35, Color(1, 1, 1, col.a))


## 각진 파편 (가늘고 뾰족한 마름모, 끝이 밝다).
static func shard(ci: CanvasItem, pos: Vector2, dir: Vector2, size: float, col: Color) -> void:
	var ax := dir * size
	var sd := ax.orthogonal() * 0.28
	var hot := Color(col.lerp(Color.WHITE, 0.35), col.a)
	tri(ci, pos - ax * 0.6, pos + sd, pos + ax, col, col, hot)
	tri(ci, pos - ax * 0.6, pos - sd, pos + ax, col, col, hot)


## 잔상용 재질: 불투명한 도트만 색으로 빛나게 (투명한 바탕은 아무것도 그리지 않는다).
static func ghost_material() -> ShaderMaterial:
	if _ghost == null:
		var sh := Shader.new()
		sh.code = """
shader_type canvas_item;
render_mode blend_add, unshaded;
void fragment() {
	float a = step(0.5, texture(TEXTURE, UV).a);
	COLOR = vec4(COLOR.rgb, COLOR.a * a);
}
"""
		_ghost = ShaderMaterial.new()
		_ghost.shader = sh
	return _ghost
