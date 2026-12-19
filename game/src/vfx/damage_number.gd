class_name DamageNumber
extends Label
## 떠오르며 사라지는 피해 숫자.


## 지금 떠 있는 글 (겹침 방지용). 사라지면 목록에서 뺀다.
static var _live: Array = []
const STACK_DX := 30.0  ## 이 거리 안에서
const STACK_DY := 11.0  ## 이 높이만큼 겹치면 위로 민다
const STACK_MAX := 8


static func spawn(parent: Node, pos: Vector2, text_value: String, tint: Color) -> DamageNumber:
	var d := DamageNumber.new()
	d.text = text_value
	d.label_settings = UiTheme.label_settings(11, tint)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.size = Vector2(40, 14)
	d.position = pos - Vector2(20, 24)
	# 같은 자리에 글이 여러 개 뜨면 (상태·피해량 감소 글 등) 위로 한 줄씩 밀어 겹치지 않게
	_live = _live.filter(func(o: Variant) -> bool: return is_instance_valid(o) and not (o as Node).is_queued_for_deletion())
	for i in STACK_MAX:
		var hit := false
		for o: Variant in _live:
			var other := o as DamageNumber
			var half_w := (_text_w(other) + _text_w(d)) * 0.5  # 글 너비를 생각해 가로로 겹치는지
			if other.get_parent() == parent and absf(other.position.x - d.position.x) < maxf(STACK_DX, half_w) and absf(other.position.y - d.position.y) < STACK_DY:
				hit = true
				break
		if not hit:
			break
		d.position.y -= STACK_DY
	_live.append(d)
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


static func _text_w(l: Label) -> float:
	return UiTheme.font().get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
