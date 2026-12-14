class_name FaustPortrait
extends Control
## 튜토리얼 안내역 파우스트 초상화: 64x80 픽셀 그림(FaustArt)을 정수 배율로 키워 그린다 (사용자 지정: 픽셀 버전).
## 원본 이미지는 쓰지 않는다.

var blink := false
var mouth_open := 0.0  ## 0~1 말하는 입 모양 (픽셀 1~2칸)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(_d: float) -> void:
	# 가끔 눈을 깜박인다 (4초마다 0.12초)
	var b := Time.get_ticks_msec() % 4000 < 120
	if b != blink:
		blink = b
		queue_redraw()


func _set(property: StringName, _value: Variant) -> bool:
	if property == &"mouth_open":
		queue_redraw()
	return false


func _draw() -> void:
	var tex := FaustArt.portrait(blink)
	var k := maxf(1.0, floorf(minf(size.x / FaustArt.W, size.y / FaustArt.H)))
	var sz := Vector2(FaustArt.W, FaustArt.H) * k
	var o := ((size - sz) * 0.5).floor()
	o.y = size.y - sz.y  # 아래에 붙인다
	draw_texture_rect(tex, Rect2(o, sz), false)
	if mouth_open > 0.05 and not blink:
		var m := FaustArt.MOUTH
		draw_rect(Rect2(o + Vector2(m.x, m.y) * k, Vector2(3, 1 + int(mouth_open > 0.5)) * k), Color("#b8706c"))
