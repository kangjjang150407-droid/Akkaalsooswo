class_name DamageNumber
extends Label
## 떠오르며 사라지는 피해 숫자.


static func spawn(parent: Node, pos: Vector2, text_value: String, tint: Color) -> DamageNumber:
	var d := DamageNumber.new()
	d.text = text_value
	d.label_settings = UiTheme.label_settings(11, tint)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.size = Vector2(40, 14)
	d.position = pos - Vector2(20, 24)
	d.z_index = 30
	parent.add_child(d)
	# 6단계 UI: 튀어나오듯 커졌다가 제 크기로 (숫자 피해만)
	d.pivot_offset = d.size * 0.5
	if text_value.is_valid_int():
		d.scale = Vector2(1.5, 1.5)
		d.create_tween().tween_property(d, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tw := d.create_tween()
	tw.set_parallel(true)
	tw.tween_property(d, "position:y", d.position.y - 14, 0.5).set_ease(Tween.EASE_OUT)
	tw.tween_property(d, "modulate:a", 0.0, 0.5).set_delay(0.2)
	tw.chain().tween_callback(d.queue_free)
	return d
