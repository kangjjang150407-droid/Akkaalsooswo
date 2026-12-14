class_name RewindVfx
extends FxNode
## 시계 되감기 연출 (절차적 그림, 게임 오리지널).
## - 단테 얼굴(시계) 위에 커진 시계판이 겹쳐지고 바늘이 거꾸로 빠르게 돌다가 멈춘다.
## - 단테 둘레에 큰 시계 눈금 고리가 거꾸로 돌며 퍼졌다 사라진다.
## 단테의 자식으로 붙어 함께 움직인다. 시계 머리 위치는 PlaceholderArt.dante 기준 (0, -23).

const HEAD := Vector2(0, -23)
const LIFE := 1.1


static func spawn(dante: Node2D) -> RewindVfx:
	var v := RewindVfx.new()
	v.life = LIFE
	v.z_index = 25
	dante.add_child(v)
	return v



## 바늘 각도: 처음엔 빠르게, 끝으로 갈수록 느려지며 거꾸로(반시계) 돈다.
func hand_angle(speedturns: float) -> float:
	var p := clampf(t / LIFE, 0.0, 1.0)
	var eased := 1.0 - pow(1.0 - p, 3.0)
	return -PI / 2 - TAU * speedturns * eased


func _draw_base() -> void:
	var p := clampf(t / LIFE, 0.0, 1.0)
	var fade := 1.0 - clampf((p - 0.7) / 0.3, 0.0, 1.0)
	var grow := clampf(p / 0.15, 0.0, 1.0)
	# 1) 바깥 큰 시계 고리: 눈금 12개가 거꾸로 돌며 퍼진다
	var ring := 26.0 + 24.0 * p
	var rot := -TAU * 0.6 * (1.0 - pow(1.0 - p, 2.0))
	var gold := Color(0.95, 0.76, 0.2, 0.7 * fade)
	draw_arc(HEAD + Vector2(0, 12), ring, 0, TAU, 64, Color(0.95, 0.76, 0.2, 0.35 * fade), 1.5, true)
	for i in 12:
		var a := rot + TAU * i / 12.0
		var d := Vector2.RIGHT.rotated(a)
		var l := 6.0 if i % 3 == 0 else 3.0
		draw_line(HEAD + Vector2(0, 12) + d * (ring - l), HEAD + Vector2(0, 12) + d * ring, gold, 2.0 if i % 3 == 0 else 1.0)
	# 2) 얼굴 시계판: 빨간 테 + 어두운 판 + 거꾸로 도는 노란 바늘 (실제 머리보다 살짝 크게 겹친다)
	var r := 5.6 + 2.4 * grow * fade
	draw_circle(HEAD, r + 1.0, Color(1.0, 0.85, 0.4, 0.35 * fade))  # 테 둘레 빛
	draw_circle(HEAD, r, Color("#a8231f"))
	draw_circle(HEAD, r - 1.5, Color("#2a1414"))
	for i in 12:
		var d := Vector2.RIGHT.rotated(TAU * i / 12.0)
		draw_line(HEAD + d * (r - 2.6), HEAD + d * (r - 1.7), Color(0.95, 0.76, 0.2, 0.8), 1.0)
	var hand := Color("#f2c230")
	draw_line(HEAD, HEAD + Vector2.RIGHT.rotated(hand_angle(6.0)) * (r - 1.8), hand, 1.2)  # 분침: 빨리
	draw_line(HEAD, HEAD + Vector2.RIGHT.rotated(hand_angle(1.5)) * (r - 3.0), hand, 1.6)  # 시침: 느리게
	draw_circle(HEAD, 1.0, Color("#b08a1a"))
	# 3) 바늘 끝에서 흩날리는 금빛 잔상 (거꾸로 감기는 궤적)
	for k in 6:
		var back := hand_angle(6.0) + 0.35 * (k + 1)
		var pt := HEAD + Vector2.RIGHT.rotated(back) * (r + 3.0 + k * 1.5)
		draw_circle(pt, 1.2, Color(1.0, 0.85, 0.35, (0.6 - k * 0.09) * fade))


## 발광: 시계 고리의 금빛 테와 눈금 빛, 바늘 끝 잔광, 얼굴 시계의 붉은 빛.
func draw_glow(ci: CanvasItem) -> void:
	var p := clampf(t / LIFE, 0.0, 1.0)
	var fade := 1.0 - clampf((p - 0.7) / 0.3, 0.0, 1.0)
	var c := HEAD + Vector2(0, 12)
	var ring := 26.0 + 24.0 * p
	Fx.ring(ci, c, ring, 5.0, Color(1.0, 0.78, 0.25, 0.5 * fade))
	var rot := -TAU * 0.6 * (1.0 - pow(1.0 - p, 2.0))
	for i in 12:
		if i % 3 == 0:
			Fx.glow(ci, c + Vector2.from_angle(rot + TAU * i / 12.0) * ring, 5.0, Color(1.0, 0.85, 0.35, 0.8 * fade))
	Fx.glow(ci, HEAD, 14.0, Color(1.0, 0.35, 0.2, 0.55 * fade))
	var r := 7.0
	for k in 8:
		var a0 := hand_angle(6.0) + 0.25 * k
		Fx.glow(ci, HEAD + Vector2.RIGHT.rotated(a0) * (r + 3.0 + k * 1.4), 3.5, Color(1.0, 0.85, 0.35, (0.8 - k * 0.09) * fade))
