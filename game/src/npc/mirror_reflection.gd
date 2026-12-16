class_name MirrorReflection
extends Node2D
## 거울 상점 거울에 단테가 비친다 (사용자 지정: "거울에 단테가 비치게"). 연출 방식은 게임 오리지널.
## 단테가 가까이 오면 지금 동작 그림을 좌우 반전해 거울면 안에 푸르스름하게 그린다.

const SHOW_DIST := 110.0
const SCALE := 0.75
var face := Rect2()   ## 거울면 (이 노드 기준 좌표)
var alpha := 0.0      ## 지금 비치는 정도 (테스트용)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var p := get_tree().get_first_node_in_group("player") as Dante
	alpha = 0.0
	if p == null:
		return
	var rel := p.global_position - global_position
	alpha = clampf(1.0 - (rel.length() - 40.0) / (SHOW_DIST - 40.0), 0.0, 1.0)
	if alpha <= 0.0:
		return
	var tex := p.frame_texture()
	if tex == null:
		return
	var used := Rect2(tex.get_image().get_used_rect())
	var size := used.size * SCALE
	# 단테가 옆으로 움직이면 거울 속 단테도 조금 따라 움직인다 (거울면 밖으로는 안 나감)
	var room := maxf(0.0, (face.size.x - size.x) / 2.0)
	var cx := face.get_center().x + clampf(rel.x * 0.05, -room, room)
	# 거울은 좌우가 뒤집힌다: 단테 그림을 반대로 뒤집어 그린다
	draw_set_transform(Vector2(cx, 0.0), 0.0, Vector2(1.0 if p.is_flipped() else -1.0, 1.0))
	draw_texture_rect_region(tex, Rect2(-size.x / 2.0, face.end.y - size.y - 1.0, size.x, size.y), used, Color(0.7, 0.9, 1.0, 0.8 * alpha))
	draw_set_transform(Vector2.ZERO)
	# 유리 반사광
	draw_line(Vector2(face.end.x - 5.0, face.position.y + 3.0), Vector2(face.position.x + 6.0, face.end.y - 4.0), Color(0.8, 0.95, 1.0, 0.18 * alpha), 1.0)
