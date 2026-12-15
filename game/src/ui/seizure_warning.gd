class_name SeizureWarning
extends Control
## 광과민성 발작 경고 (게임을 켤 때마다 맨 처음 보여 준다, 사용자 지정).
## 열려 있는 동안 게임은 일시정지. "확인" 버튼·클릭·확인 키(Enter/Space)로 닫는다.
## 문구는 일반적인 광과민성 발작 주의 문구를 이 게임에 맞게 쓴 것 (게임 오리지널 UI).

signal closed

static var auto_show := true  ## 테스트·스크린샷 스크립트는 false 로 둔다
const TITLE := "광과민성 발작 경고"
const BODY := "일부 사람은 번쩍이는 빛, 빠르게 바뀌는 화면, 강한 색 대비 같은 시각 자극을 보면 발작을 일으킬 수 있습니다. 발작이나 뇌전증을 겪은 적이 없는 사람도 그럴 수 있습니다.\n이 게임에는 번쩍이는 섬광, 화면 흔들림, 색이 뒤집히는 연출이 있습니다.\n플레이 중 어지러움, 시야 이상, 눈이나 얼굴의 경련, 팔다리 떨림, 방향 감각 상실, 혼란, 의식 저하가 느껴지면 즉시 플레이를 멈추고 의사와 상담하십시오."
const TIPS := "· 밝은 곳에서, 화면에서 떨어져 플레이하세요   · 피곤할 때는 피하고 자주 쉬세요"

var _ok: Button
var _t := 0.0  ## 열린 뒤 잠깐은 입력을 받지 않는다 (실수로 바로 넘기지 않게)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.94)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(500, 0)
	panel.add_theme_stylebox_override("panel", UiTheme.panel_style(Color(0.07, 0.05, 0.05, 0.98), Color("#c0392b")))
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)
	var title := Label.new()
	title.text = "⚠ " + TITLE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#ff6a5a"))
	title.add_theme_font_size_override("font_size", 18)
	vb.add_child(title)
	var body := Label.new()
	body.text = BODY
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(480, 0)
	vb.add_child(body)
	var tips := Label.new()
	tips.text = TIPS
	tips.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tips.add_theme_color_override("font_color", UiTheme.COL_DIM)
	vb.add_child(tips)
	_ok = Button.new()
	_ok.text = "확인했습니다"
	_ok.custom_minimum_size = Vector2(140, 26)
	_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ok.focus_mode = Control.FOCUS_NONE
	_ok.pressed.connect(dismiss)
	vb.add_child(_ok)


func open() -> void:
	get_parent().move_child(self, -1)  # HUD 의 다른 창보다 위에
	visible = true
	_t = 0.0
	get_tree().paused = true


func _process(delta: float) -> void:
	_t += delta


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _t < 0.6:
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		dismiss()


func dismiss() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	closed.emit()
