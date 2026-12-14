class_name Gfx
extends RefCounted
## 6단계 그래픽 옵션과 공용 연출 도우미: 2D 조명, 발광 섬광, 불꽃 입자(Sparks), 히트스톱.
## high=false(저사양)면 조명·파티클·히트스톱을 끈다. 설정은 GameAudio 의 settings.json 에 함께 저장.

static var high := true
const DIM := 0.86  ## 그래픽 높음일 때 화면 밝기 (빛이 돋보이게)
static var _light_tex: Texture2D


## 가운데가 밝고 가장자리로 사라지는 원형 빛 텍스처 (절차적).
static func light_texture() -> Texture2D:
	if _light_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.45))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 128
		t.height = 128
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		_light_tex = t
	return _light_tex


static func set_high(v: bool, tree: SceneTree = null) -> void:
	high = v
	GameAudio.save_settings()
	if tree:
		for n: Node in tree.get_nodes_in_group("gfx_light"):
			(n as Light2D).enabled = high
		tree.call_group("gfx_listener", "apply_gfx")


## 조명 하나 (그룹 gfx_light: 옵션을 바꾸면 한꺼번에 켜고 끈다).
static func make_light(col: Color, energy: float, scale_v: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = light_texture()
	l.color = col
	l.energy = energy
	l.texture_scale = scale_v
	l.enabled = high
	l.add_to_group("gfx_light")
	return l


## 잠깐 번쩍이고 사라지는 빛 (카드·E.G.O·보스 처치).
static func flash(parent: Node, pos: Vector2, col: Color, energy: float = 1.2, scale_v: float = 1.4, time: float = 0.25) -> void:
	if not high or parent == null:
		return
	var l := make_light(col, energy, scale_v * 0.6)  # 조명 범위가 넓을수록 비싸다 (7단계 성능 측정 반영)
	l.global_position = pos
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "energy", 0.0, time)
	tw.tween_callback(l.queue_free)
	# 가산 발광 섬광 (부드러운 빛 덩어리가 커지며 사라진다)
	var g := Sprite2D.new()
	g.texture = Fx.glow_tex()
	Fx.setup(g)
	g.modulate = Color(col, minf(1.0, 0.55 * energy))
	g.scale = Vector2.ONE * scale_v * 0.9
	g.z_index = 19
	g.global_position = pos
	parent.add_child(g)
	var gt := g.create_tween().set_parallel(true)
	gt.tween_property(g, "modulate:a", 0.0, time * 1.3)
	gt.tween_property(g, "scale", Vector2.ONE * scale_v * 1.5, time * 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	gt.chain().tween_callback(g.queue_free)


## 한 번 터지는 파편 (고퀄리티 발광 불꽃 입자, Sparks).
static func burst(parent: Node, pos: Vector2, col: Color, amount: int = 14, speed: float = 70.0, life: float = 0.45, size: float = 2.0) -> void:
	if not high or parent == null:
		return
	Sparks.burst(parent, pos, col, amount, speed * 0.5, speed * 1.4, life * 1.2, Vector2.ZERO, PI, size * 0.8, Vector2(0, 160), 3.0)


## 히트스톱: 아주 잠깐 시간을 늦춰 묵직한 타격감을 준다.
static func hit_stop(tree: SceneTree, time: float = 0.06, scale_v: float = 0.05) -> void:
	if not high or tree == null or Engine.time_scale < 1.0 or DisplayServer.get_name() == "headless":
		return
	Engine.time_scale = scale_v
	tree.create_timer(time, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


static var _dissolve_shader: Shader


## 픽셀 단위로 흩어지며 사라지는 셰이더 (적 처치). dissolve 0 → 1, 경계는 붉은 잿불색.
static func dissolve_material() -> ShaderMaterial:
	if _dissolve_shader == null:
		_dissolve_shader = Shader.new()
		_dissolve_shader.code = """
shader_type canvas_item;
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
uniform vec4 edge_color : source_color = vec4(1.0, 0.35, 0.15, 1.0);
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	// 위쪽부터 먼저 흩어지도록 높이를 조금 섞는다
	float n = hash(px) * 0.75 + (1.0 - UV.y) * 0.25;
	if (n < dissolve) { discard; }
	if (n < dissolve + 0.08 && dissolve > 0.0) { c.rgb = edge_color.rgb; }
	COLOR = c;
}
"""
	var m := ShaderMaterial.new()
	m.shader = _dissolve_shader
	return m


## 첫 처치·첫 파티클 때 셰이더 컴파일로 멈칫하지 않도록 시작할 때 한 번 그려 둔다 (7단계 성능).
static func prewarm(parent: Node) -> void:
	var s := Sprite2D.new()
	s.texture = light_texture()
	s.material = dissolve_material()
	s.modulate.a = 0.01
	s.scale = Vector2(0.01, 0.01)
	parent.add_child(s)
	Sparks.burst(parent, Vector2(-9999, -9999), Color.BLACK, 1, 1.0, 1.0, 0.05)  # 스스로 사라진다
	var sw := Sprite2D.new()  # 잔상·가산 재질 셰이더도 미리 컴파일
	sw.texture = Fx.glow_tex()
	sw.material = Fx.ghost_material()
	sw.scale = Vector2(0.01, 0.01)
	parent.add_child(sw)
	var ad := Sprite2D.new()
	ad.texture = Fx.glow_tex()
	Fx.setup(ad)
	ad.modulate.a = 0.01
	parent.add_child(ad)
	var l := make_light(Color.BLACK, 0.01, 0.01)
	parent.add_child(l)
	var tw := parent.create_tween()
	tw.tween_interval(0.2)
	tw.tween_callback(func() -> void:
		s.queue_free()
		sw.queue_free()
		ad.queue_free()
		l.queue_free())
