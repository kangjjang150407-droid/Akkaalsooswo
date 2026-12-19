class_name Hud
extends Control
## 가로 화면 전용 HUD (설계서 4.1).
## 왼쪽: 플로팅 가상 조이스틱 / 오른쪽: 공격·회피·E.G.O 3칸·시계 되감기 / 상단: 상태 바 / 하단: 퀵슬롯.
## 터치는 _input 에서 직접 처리해 멀티터치(이동하면서 공격)를 지원한다.
## 상단 버튼과 팝업(가방·일시정지·게임 오버)은 일반 Button 을 쓴다.

signal restart_requested(from_start: bool)
signal stage_selected(index: int)  ## 관리자 권한: 일시정지 메뉴에서 스테이지 선택

const TOP_H := 30.0
const JOY_BASE_R := 34.0
const JOY_KNOB_R := 14.0
const SLOT := 24.0
const SLOT_GAP := 4.0
const QUICKSLOTS := 4
const CARD_W := 36.0
const CARD_H := 30.0

var player: Dante
var area_name := "뒷골목"
var stage_label := "1-1"
var _card_rects: Array[Rect2] = []
var _card_seen: Array = ["", "", ""]    ## 지난 프레임 손패 (새 카드·쓴 카드 연출용)
var _card_pop: Array = [0.0, 0.0, 0.0]  ## 새 카드가 들어올 때 튀어나오는 연출 남은 시간
var _card_used: Array = [0.0, 0.0, 0.0] ## 카드를 쓴 칸이 하얗게 번쩍이는 연출 남은 시간
var checkpoint_label := "1-1"
var enemies_left := 0

var _safe := Rect2()
var _lunacy_pop := 0.0   ## 광기를 얻었을 때 숫자가 튀는 시간
var _lunacy_gain := 0
var _buttons: Array = []  # [{id, center, r, label, enabled}]
var _qs_rects: Array[Rect2] = []
var _joy_zone := Rect2()
var _joy_touch := -1
var _joy_origin := Vector2.ZERO
var _joy_knob := Vector2.ZERO
var _touches := {}  # touch index -> target id
var _font: Font

var _bag_btn: Button
var _pause_btn: Button
var _toast: Label
var _toast_t := 0.0
var inventory_panel: InventoryPanel
var deck_panel: DeckPanel
var mirror_panel: MirrorShopPanel
var tutorial_panel: TutorialPanel
var seizure_warning: SeizureWarning
var _pause_panel: Control
var _over_panel: Control
var _over_stats: Label
var _clear_panel: Control
var _dialog: Control
var _dialog_options: Array = []
var _clear_stats: Label
var _code_panel: Control
var _code_edit: LineEdit
var _code_result: Label
var _stage_panel: Control
var _stage_btn: Button
var _admin_label: Label
var _menu: Control
var _menu_options: Array = []
var dungeon_mode := false  ## 거울 던전 안: 쓰러져도 게임 오버 화면 대신 main 이 버스로 돌려보낸다


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiTheme.theme()
	_font = UiTheme.font()

	_bag_btn = _make_button("가방", _toggle_inventory)
	_pause_btn = _make_button("일시정지", _toggle_pause)

	_toast = Label.new()
	_toast.label_settings = UiTheme.label_settings(11)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.modulate.a = 0.0
	add_child(_toast)

	inventory_panel = InventoryPanel.new()
	inventory_panel.visible = false
	inventory_panel.closed.connect(_close_inventory)
	add_child(inventory_panel)
	deck_panel = DeckPanel.new()
	deck_panel.visible = false
	deck_panel.closed.connect(close_deck)
	add_child(deck_panel)
	mirror_panel = MirrorShopPanel.new()
	mirror_panel.visible = false
	mirror_panel.closed.connect(close_mirror_shop)
	add_child(mirror_panel)

	_pause_panel = _make_modal("일시정지", [["계속", _toggle_pause], ["배경음악", toggle_music], ["효과음", toggle_sfx], ["그래픽", toggle_graphics], ["코드 입력", open_code_panel], ["스테이지 선택 (관리자)", open_stage_select], ["체크포인트에서 다시", _request_restart], ["처음부터 다시", _request_restart_from_start], ["튜토리얼", replay_tutorial]])
	_refresh_sound_buttons()
	_stage_btn = (_pause_panel.get_meta("box") as VBoxContainer).get_child(6) as Button
	_build_code_panel()
	tutorial_panel = TutorialPanel.new()
	tutorial_panel.visible = false
	tutorial_panel.closed.connect(_on_tutorial_closed)
	add_child(tutorial_panel)
	seizure_warning = SeizureWarning.new()  # 맨 위에 덮이도록 튜토리얼 뒤에 붙인다
	seizure_warning.visible = false
	add_child(seizure_warning)
	var ver := Label.new()
	ver.text = "버전 " + UpdateChecker.VERSION_NAME
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.add_theme_color_override("font_color", UiTheme.COL_DIM)
	(_pause_panel.get_meta("box") as VBoxContainer).add_child(ver)
	_over_panel = _make_modal("단테가 쓰러졌다", [["체크포인트에서 다시", _request_restart], ["처음부터 다시", _request_restart_from_start]])
	_over_stats = Label.new()
	_over_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_over_stats.add_theme_color_override("font_color", UiTheme.COL_DIM)
	(_over_panel.get_meta("box") as VBoxContainer).add_child(_over_stats)
	(_over_panel.get_meta("box") as VBoxContainer).move_child(_over_stats, 1)
	_clear_panel = _make_modal("스테이지 클리어", [["처음부터 다시", _request_restart_from_start]])
	_clear_stats = Label.new()
	_clear_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_clear_stats.add_theme_color_override("font_color", UiTheme.COL_DIM)
	(_clear_panel.get_meta("box") as VBoxContainer).add_child(_clear_stats)
	(_clear_panel.get_meta("box") as VBoxContainer).move_child(_clear_stats, 1)

	get_viewport().size_changed.connect(_layout)
	_layout()


func bind(p: Dante) -> void:
	player = p
	inventory_panel.bind(p)
	deck_panel.bind(p)
	mirror_panel.bind(p)
	p.item_picked.connect(func(id: String, n: int) -> void:
		if id == Inventory.CURRENCY:  # 광기는 코인처럼 화면 위 숫자가 튄다 (알림 창 대신)
			_lunacy_pop = 0.5
			_lunacy_gain = n
			return
		show_toast("%s ×%d 획득" % [ItemDB.display_name(id), n]))
	p.died.connect(_on_player_died)


func _make_button(text_value: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text_value
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(52, 22)
	b.pressed.connect(_click)
	b.pressed.connect(cb)
	add_child(b)
	return b


## 일시정지 메뉴의 소리 켬/끔 (설정은 user://settings.json 에 저장)
func toggle_music() -> void:
	GameAudio.set_music_on(not GameAudio.music_on)
	_refresh_sound_buttons()


func toggle_sfx() -> void:
	GameAudio.set_sfx_on(not GameAudio.sfx_on)
	_refresh_sound_buttons()


## 그래픽 높음/낮음: 낮음이면 2D 조명·파티클·히트스톱·피격 찌그러짐을 끈다 (저사양 기기용).
func toggle_graphics() -> void:
	Gfx.set_high(not Gfx.high, get_tree())
	_refresh_sound_buttons()


func graphics_button_text() -> String:
	return ((_pause_panel.get_meta("box") as VBoxContainer).get_child(4) as Button).text


func sound_button_texts() -> Array[String]:
	var box := _pause_panel.get_meta("box") as VBoxContainer
	return [(box.get_child(2) as Button).text, (box.get_child(3) as Button).text]


func _refresh_sound_buttons() -> void:
	var box := _pause_panel.get_meta("box") as VBoxContainer
	(box.get_child(2) as Button).text = "배경음악: " + ("켬" if GameAudio.music_on else "끔")
	(box.get_child(3) as Button).text = "효과음: " + ("켬" if GameAudio.sfx_on else "끔")
	(box.get_child(4) as Button).text = "그래픽: " + ("높음" if Gfx.high else "낮음 (조명·파티클 끔)")


# ---------------------------------------------------------------- 코드 입력 · 관리자 스테이지 선택
func _build_code_panel() -> void:
	_code_panel = _make_modal("코드 입력", [])
	var box := _code_panel.get_meta("box") as VBoxContainer
	_code_edit = LineEdit.new()
	_code_edit.placeholder_text = "코드"
	_code_edit.custom_minimum_size = Vector2(180, 26)
	_code_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_code_edit.text_submitted.connect(func(_t: String) -> void: submit_code())
	box.add_child(_code_edit)
	_code_result = Label.new()
	_code_result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_code_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_code_result.custom_minimum_size = Vector2(180, 0)
	_code_result.add_theme_color_override("font_color", UiTheme.COL_DIM)
	box.add_child(_code_result)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	for a: Array in [["확인", submit_code], ["닫기", close_code_panel]]:
		var b := Button.new()
		b.text = a[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(70, 24)
		b.pressed.connect(_click)
		b.pressed.connect(a[1])
		row.add_child(b)


func open_code_panel() -> void:
	_pause_panel.visible = false
	_code_edit.text = ""
	_code_result.text = ""
	_code_panel.visible = true
	_code_edit.grab_focus()  # 휴대폰에서는 키보드가 올라온다


func close_code_panel() -> void:
	_code_panel.visible = false
	_code_edit.release_focus()
	_pause_panel.visible = true
	_stage_btn.visible = Codes.is_admin()


## 입력한 코드를 쓰고 결과 문구를 돌려준다.
func submit_code(code := "") -> String:
	var msg := Codes.redeem(code if code != "" else _code_edit.text, player)
	_code_result.text = msg
	_stage_btn.visible = Codes.is_admin()
	return msg


## main 이 스테이지 목록을 넘겨준다: [[id, 지역 이름], ...]
## 관리자 스테이지 선택: 스테이지가 많아 큰 스테이지(1, 2, …)별로 한 줄씩 격자로 놓는다.
func set_stage_list(stages: Array) -> void:
	if _stage_panel:
		_stage_panel.queue_free()
	_stage_panel = _make_modal("스테이지 선택 (관리자)", [["취소", close_stage_select]])
	var box: VBoxContainer = _stage_panel.get_meta("box")
	var grid := GridContainer.new()
	grid.columns = 11  # 스테이지 4(21칸)까지 화면 안에 들어가게
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	box.add_child(grid)
	box.move_child(grid, 1)
	stage_buttons.clear()
	for i in stages.size():
		var b := Button.new()
		b.text = str(stages[i][0])
		b.tooltip_text = str(stages[i][1])
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(46, 24)
		b.pressed.connect(_click)
		b.pressed.connect(_pick_stage.bind(i))
		grid.add_child(b)
		stage_buttons.append(b)
		# 큰 스테이지가 바뀌면 줄을 바꾼다 (빈 칸으로 채움)
		var ch := str(stages[i][0]).get_slice("-", 0)
		var next_ch := str(stages[i + 1][0]).get_slice("-", 0) if i + 1 < stages.size() else ch
		if next_ch != ch:
			while grid.get_child_count() % grid.columns != 0:
				var gap := Control.new()
				gap.custom_minimum_size = Vector2(46, 24)
				grid.add_child(gap)


var stage_buttons: Array[Button] = []


func open_stage_select() -> void:
	if not Codes.is_admin() or _stage_panel == null:
		return
	_pause_panel.visible = false
	_stage_panel.visible = true


func close_stage_select() -> void:
	_stage_panel.visible = false
	_pause_panel.visible = true


func is_stage_select_open() -> bool:
	return _stage_panel != null and _stage_panel.visible


func is_code_panel_open() -> bool:
	return _code_panel.visible


func stage_button_visible() -> bool:
	return _stage_btn.visible


func _pick_stage(i: int) -> void:
	_stage_panel.visible = false
	_pause_panel.visible = false
	get_tree().paused = false
	stage_selected.emit(i)


func _click() -> void:
	GameAudio.play("click", 0.02)


func _make_modal(title: String, actions: Array) -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(200, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var t := Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	box.add_child(t)
	for a: Array in actions:
		var b := Button.new()
		b.text = a[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 26)
		b.pressed.connect(_click)
		b.pressed.connect(a[1])
		box.add_child(b)
	root.set_meta("box", box)
	add_child(root)
	return root


# ---------------------------------------------------------------- 배치

func _safe_rect() -> Rect2:
	var vp := get_viewport_rect().size
	var rect := Rect2(Vector2.ZERO, vp)
	if OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size())
		if win.x > 0 and win.y > 0:
			var s := vp / win
			var sa := DisplayServer.get_display_safe_area()
			var sr := Rect2(Vector2(sa.position) * s, Vector2(sa.size) * s)
			rect = rect.intersection(sr)
	return rect.grow(-6.0)


func _layout() -> void:
	_safe = _safe_rect()
	var br := _safe.end
	_buttons = [
		{"id": "attack", "center": br - Vector2(56, 58), "r": 26.0, "label": "공격", "enabled": true},
		{"id": "dodge", "center": br - Vector2(112, 26), "r": 16.0, "label": "회피", "enabled": true},
		{"id": "ego1", "center": br - Vector2(116, 80), "r": 15.0, "label": "", "enabled": true},
		{"id": "ego2", "center": br - Vector2(96, 118), "r": 15.0, "label": "", "enabled": true},
		{"id": "ego3", "center": br - Vector2(56, 128), "r": 15.0, "label": "", "enabled": true},
		{"id": "rewind", "center": br - Vector2(18, 108), "r": 17.0, "label": "되감기", "enabled": true},
		{"id": "veil", "center": br - Vector2(162, 52), "r": 14.0, "label": "장막", "enabled": true},  # J사 장막 장착 시에만
	]
	_qs_rects.clear()
	var total := QUICKSLOTS * SLOT + (QUICKSLOTS - 1) * SLOT_GAP
	var x0 := _safe.position.x + _safe.size.x * 0.5 - total * 0.5
	var y0 := br.y - SLOT
	for i in QUICKSLOTS:
		_qs_rects.append(Rect2(x0 + i * (SLOT + SLOT_GAP), y0, SLOT, SLOT))
	_card_rects.clear()
	var cx0 := x0 + total + 8.0
	for i in Cards.HAND:
		_card_rects.append(Rect2(cx0 + i * (CARD_W + 3.0), br.y - CARD_H, CARD_W, CARD_H))
	_joy_zone = Rect2(_safe.position + Vector2(0, TOP_H + 4), Vector2(_safe.size.x * 0.40, _safe.size.y - TOP_H - 4))
	# 상단 오른쪽 버튼
	_pause_btn.size = Vector2(60, 22)
	_pause_btn.position = Vector2(br.x - 60, _safe.position.y + 3)
	_bag_btn.size = Vector2(44, 22)
	_bag_btn.position = Vector2(br.x - 60 - 4 - 44, _safe.position.y + 3)
	_toast.size = Vector2(300, 16)
	_toast.position = Vector2(_safe.position.x + _safe.size.x * 0.5 - 150, _safe.position.y + TOP_H + 34)  # 보스 체력 바 아래
	queue_redraw()


# ---------------------------------------------------------------- 입력

func modal_open() -> bool:
	return _modal_open()


func _modal_open() -> bool:
	return inventory_panel.visible or deck_panel.visible or mirror_panel.visible or tutorial_panel.visible or _pause_panel.visible or _over_panel.visible or _clear_panel.visible or is_dialog_open() or _code_panel.visible or (_stage_panel != null and _stage_panel.visible) or is_menu_open()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory") and not _pause_panel.visible and not _over_panel.visible and not _clear_panel.visible:
		_toggle_inventory()
		get_viewport().set_input_as_handled()
		return
	if _modal_open() or player == null:
		return
	for i in QUICKSLOTS:
		if event.is_action_pressed("quickslot_%d" % (i + 1)):
			_use_quickslot(i)
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var target := _hit_test(st.position)
			if target == "":
				return
			_touches[st.index] = target
			_on_press(target, st.position, st.index)
			get_viewport().set_input_as_handled()
		elif _touches.has(st.index):
			var released: String = _touches[st.index]
			_touches.erase(st.index)
			if released == "joystick" and st.index == _joy_touch:
				_joy_release()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _joy_touch:
			_joy_knob = sd.position
			_update_joy()
			get_viewport().set_input_as_handled()


func _hit_test(pos: Vector2) -> String:
	if pos.y < _safe.position.y + TOP_H:
		return ""
	var best := ""
	var best_d := INF
	for b: Dictionary in _buttons:
		if not _button_shown(b):
			continue
		var d: float = pos.distance_to(b["center"])
		if d <= b["r"] + 6.0 and d < best_d:
			best = b["id"]
			best_d = d
	if best != "":
		return best
	for i in _qs_rects.size():
		if _qs_rects[i].grow(3.0).has_point(pos):
			return "qs%d" % i
	for i in _card_rects.size():
		if _card_rects[i].grow(2.0).has_point(pos):
			return "card%d" % i
	if _joy_zone.has_point(pos) and _joy_touch == -1:
		return "joystick"
	return ""


func _on_press(target: String, pos: Vector2, index: int) -> void:
	match target:
		"joystick":
			_joy_touch = index
			_joy_origin = pos
			_joy_knob = pos
			_update_joy()
		"attack":
			player.try_attack()
		"dodge":
			player.try_dodge()
		"ego1", "ego2", "ego3":
			var slot := int(target.substr(3)) - 1
			var eid := player.ego_in_slot(slot)
			if eid == "":
				show_toast("빈 E.G.O 칸: 가방에서 장착하세요")
			elif player.try_ego(slot) < 0 and player.ego_cooldown_ratio(slot) > 0.0:
				show_toast("%s 대기 중" % Ego.name_of(eid))
		"veil":
			if player.try_veil() < 0:
				show_toast("장막 대기 중 (%d초)" % ceili(player.veil_cd) if player.veil_cd > 0.0 else "지금은 장막을 쓸 수 없습니다")
		"rewind":
			if player.try_rewind() < 0:
				show_toast("시계 되감기를 모두 썼습니다" if player.rewind_charges <= 0 else "지금은 되감을 수 없습니다")
		_:
			if target.begins_with("card"):
				var ci := int(target.substr(4))
				if player.try_card(ci) < 0 and player.cards.hand[ci] != "" and not player.cards.can_play(ci):
					show_toast("빛이 부족합니다")
			elif target.begins_with("qs"):
				_use_quickslot(int(target.substr(2)))


func _update_joy() -> void:
	var d := _joy_knob - _joy_origin
	if d.length() > JOY_BASE_R:
		d = d.normalized() * JOY_BASE_R
		_joy_knob = _joy_origin + d
	var v := d / JOY_BASE_R
	player.external_move = v if v.length() > 0.18 else Vector2.ZERO
	queue_redraw()


func _joy_release() -> void:
	_joy_touch = -1
	player.external_move = Vector2.ZERO
	queue_redraw()


func _quickslot_ids() -> Array:
	if player == null:
		return []
	# 생존 아이템(K사 앰플)은 치명상 때 저절로 쓰이므로 빠른 칸에 두지 않는다
	return player.inventory.ids_of_type("consumable").filter(func(id: String) -> bool: return not ItemDB.get_item(id).get("revive", false)).slice(0, QUICKSLOTS)


## 조건부 버튼 (장막은 J사 장막을 장착하고 있을 때만 보인다)
func _button_shown(b: Dictionary) -> bool:
	if b["id"] == "veil":
		return player != null and Crafting.has_equipped(player.inventory, "j_veil")
	return true


func _use_quickslot(i: int) -> void:
	var ids := _quickslot_ids()
	if i >= ids.size():
		return
	var id: String = ids[i]
	if player.use_item(id):
		show_toast("%s 사용" % ItemDB.display_name(id))
	elif player.hp >= player.max_hp:
		show_toast("체력이 이미 가득 찼다")


# ---------------------------------------------------------------- 팝업

func _toggle_inventory() -> void:
	if inventory_panel.visible:
		_close_inventory()
	elif not _pause_panel.visible and not _over_panel.visible:
		_release_all_touches()
		inventory_panel.open()
		get_tree().paused = true


## 도상구축 창 열기/닫기.
func open_deck() -> void:
	_release_all_touches()
	deck_panel.open()
	get_tree().paused = true


func close_deck() -> void:
	deck_panel.visible = false
	get_tree().paused = false


## 버스 안 거울 상점 (광기로 인격·E.G.O 구매)
func open_mirror_shop() -> void:
	_release_all_touches()
	mirror_panel.open()
	get_tree().paused = true


func close_mirror_shop() -> void:
	mirror_panel.visible = false
	get_tree().paused = false


## 튜토리얼 (파우스트). pages 가 비어 있으면 아무것도 안 한다.
func open_tutorial(pages: Array) -> void:
	if pages.is_empty():
		return
	_release_all_touches()
	_pause_panel.visible = false
	tutorial_panel.open(pages)
	get_tree().paused = true


func replay_tutorial() -> void:
	open_tutorial(Tutorial.PAGES)


func _on_tutorial_closed() -> void:
	get_tree().paused = false


func is_tutorial_open() -> bool:
	return tutorial_panel.visible


func is_deck_open() -> bool:
	return deck_panel.visible


func _close_inventory() -> void:
	inventory_panel.visible = false
	get_tree().paused = false


func _toggle_pause() -> void:
	if _over_panel.visible or inventory_panel.visible or _clear_panel.visible or tutorial_panel.visible:
		return
	if _code_panel.visible or (_stage_panel != null and _stage_panel.visible):
		return
	_pause_panel.visible = not _pause_panel.visible
	_stage_btn.visible = Codes.is_admin()
	_release_all_touches()
	get_tree().paused = _pause_panel.visible


func _release_all_touches() -> void:
	_touches.clear()
	if player:
		_joy_release()


func _request_restart() -> void:
	get_tree().paused = false
	restart_requested.emit(false)


func _request_restart_from_start() -> void:
	get_tree().paused = false
	restart_requested.emit(true)


func _on_player_died() -> void:
	_release_all_touches()
	if dungeon_mode:
		return
	_over_stats.text = "도달: 스테이지 %s (%s)\n체크포인트: 스테이지 %s 시작 지점" % [stage_label, area_name, checkpoint_label]
	_over_panel.visible = true
	GameAudio.stop_music(0.4)
	GameAudio.play("game_over", 0.0)


func show_stage_clear(title: String, stats: String) -> void:
	_release_all_touches()
	((_clear_panel.get_meta("box") as VBoxContainer).get_child(0) as Label).text = title
	_clear_stats.text = stats
	_clear_panel.visible = true
	GameAudio.stop_music(0.6)
	GameAudio.play("stage_clear", 0.0)
	get_tree().paused = true


## 대화창: 화면 아래쪽에 이름과 대사, 선택지 버튼. 열려 있는 동안 일시정지.
## options: [[버튼 글자, Callable 또는 null(닫기만)], ...]
func show_dialog(speaker: String, line: String, options: Array) -> void:
	close_dialog()
	_release_all_touches()
	_dialog = Control.new()
	_dialog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dialog.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dialog)
	var panel := PanelContainer.new()
	var vp := get_viewport_rect().size
	panel.position = Vector2(vp.x * 0.5 - 200, vp.y - 118)
	panel.custom_minimum_size = Vector2(400, 96)
	_dialog.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var name_label := Label.new()
	name_label.text = speaker
	name_label.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	box.add_child(name_label)
	var text := Label.new()
	text.text = line
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(380, 0)
	box.add_child(text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	_dialog_options = options
	for i in options.size():
		var b := Button.new()
		b.text = options[i][0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(80, 24)
		b.pressed.connect(_click)
		b.pressed.connect(choose_dialog.bind(i))
		row.add_child(b)
	GameAudio.play("dialog", 0.0)
	get_tree().paused = true
	queue_redraw()


## 선택 메뉴 (제작대·던전 지도·상점·이벤트 등): 가운데 창, 제목·설명·세로 버튼 목록.
## options: [[글, Callable 또는 null, 켜짐(생략 시 true)], ...]. 고르면 창을 닫은 뒤 Callable 을 부른다.
func show_menu(title: String, body: String, options: Array) -> void:
	close_menu()
	close_dialog()
	_release_all_touches()
	_menu = Control.new()
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_menu)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(320, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)
	var t := Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	box.add_child(t)
	if body != "":
		var b := Label.new()
		b.text = body
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(300, 0)
		b.add_theme_color_override("font_color", UiTheme.COL_DIM)
		box.add_child(b)
	_menu_options = options
	var holder: Container = box
	if options.size() > 9:  # 항목이 많으면 (제작대 구매 등) 두 줄로 놓아 화면 밖으로 넘치지 않게
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 5)
		grid.add_theme_constant_override("v_separation", 4)
		box.add_child(grid)
		holder = grid
		panel.custom_minimum_size = Vector2(560, 0)
	for i in options.size():
		var o: Array = options[i]
		var btn := Button.new()
		btn.text = o[0]
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(275 if holder != box else 0, 22)
		btn.disabled = o.size() > 2 and not bool(o[2])
		btn.pressed.connect(_click)
		btn.pressed.connect(choose_menu.bind(i))
		holder.add_child(btn)
	_menu.set_meta("body", body)
	_menu.set_meta("title", title)
	get_tree().paused = true


## 거울 던전 전용 화면 (사용자 요청: 따로 된 화면). show_menu 와 같은 선택 함수(choose_menu 등)로 고른다.
## options: [글, Callable, 켜짐?, 설명?, 아이콘?, 작게?]
func show_screen(kind: String, title: String, body: String, options: Array, extra: Dictionary = {}) -> void:
	close_menu()
	close_dialog()
	_release_all_touches()
	var scr := DungeonScreen.new()
	scr.setup(kind, title, body, options, extra, choose_menu)
	_menu = scr
	_menu_options = options
	add_child(scr)
	get_tree().paused = true


func is_menu_open() -> bool:
	return _menu != null and is_instance_valid(_menu)


func menu_title() -> String:
	if not is_menu_open():
		return ""
	return str(_menu.get_meta("title", ""))


func menu_body() -> String:
	return str(_menu.get_meta("body", "")) if is_menu_open() else ""


## 메뉴 항목 글 목록 (테스트·확인용)
func menu_labels() -> Array:
	var out: Array = []
	for o: Array in _menu_options:
		out.append(o[0])
	return out


func choose_menu(i: int) -> void:
	if i < 0 or i >= _menu_options.size():
		return
	var opt: Array = _menu_options[i]
	if opt.size() > 2 and not bool(opt[2]):
		return
	close_menu()
	if opt.size() > 1 and opt[1] is Callable:
		(opt[1] as Callable).call()


## 메뉴 항목을 글로 찾아 고른다 (앞부분 일치).
func choose_menu_text(prefix: String) -> bool:
	for i in _menu_options.size():
		if str(_menu_options[i][0]).begins_with(prefix):
			choose_menu(i)
			return true
	return false


func close_menu() -> void:
	if is_menu_open():
		_menu.queue_free()
	_menu = null
	_menu_options = []
	get_tree().paused = false


func is_dialog_open() -> bool:
	return _dialog != null and is_instance_valid(_dialog)


func dialog_text() -> String:
	if not is_dialog_open():
		return ""
	var box := (_dialog.get_child(0) as PanelContainer).get_child(0)
	return "%s: %s" % [(box.get_child(0) as Label).text, (box.get_child(1) as Label).text]


func choose_dialog(i: int) -> void:
	var opt: Array = _dialog_options[i] if i < _dialog_options.size() else []
	close_dialog()
	if opt.size() > 1 and opt[1] is Callable:
		(opt[1] as Callable).call()


func close_dialog() -> void:
	if is_dialog_open():
		_dialog.queue_free()
	_dialog = null
	_dialog_options = []
	get_tree().paused = false
	queue_redraw()


func is_clear_shown() -> bool:
	return _clear_panel.visible


func show_toast(text_value: String) -> void:
	_toast.text = text_value
	_toast.modulate.a = 1.0
	_toast_t = 1.6


# ---------------------------------------------------------------- 그리기

func _process(delta: float) -> void:
	if _lunacy_pop > 0.0:
		_lunacy_pop = maxf(0.0, _lunacy_pop - delta)
		queue_redraw()
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t < 0.4:
			_toast.modulate.a = maxf(0.0, _toast_t / 0.4)
	if player:
		for i in Cards.HAND:
			_card_pop[i] = maxf(0.0, float(_card_pop[i]) - delta)
			_card_used[i] = maxf(0.0, float(_card_used[i]) - delta)
			var now: String = player.cards.hand[i]
			if now != _card_seen[i]:
				if now == "":
					_card_used[i] = 0.25
				else:
					_card_pop[i] = 0.18
				_card_seen[i] = now
	if player and not _modal_open():
		for t: String in _touches.values():
			if t == "attack":
				player.try_attack()  # 누르고 있으면 쿨다운마다 연속 공격
	queue_redraw()


func _draw() -> void:
	if player == null:
		return
	_draw_top_bar()
	_draw_boss_bars()
	_draw_gifts()
	_draw_lunacy()
	if is_dialog_open():  # 대화창(반투명) 뒤로 조작 버튼 글자가 비쳐 겹치지 않게: 대화 중에는 그리지 않는다
		return
	_draw_joystick()
	_draw_buttons()
	_draw_quickslots()
	_draw_cards()


func _text(pos: Vector2, s: String, col: Color = UiTheme.COL_TEXT, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	draw_string_outline(_font, pos, s, align, width, UiTheme.FONT_SIZE, 3, Color(0, 0, 0, 0.85))
	draw_string(_font, pos, s, align, width, UiTheme.FONT_SIZE, col)


func _bar(rect: Rect2, ratio: float, col: Color) -> void:
	draw_rect(rect, Color(0, 0, 0, 0.6))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ratio, 0.0, 1.0), rect.size.y)), col)
	draw_rect(rect, UiTheme.COL_LINE, false, 1.0)


func _draw_top_bar() -> void:
	var o := _safe.position
	draw_rect(Rect2(Vector2(0, 0), Vector2(get_viewport_rect().size.x, o.y + TOP_H)), Color(0, 0, 0, 0.45))
	draw_texture(PlaceholderArt.clock_icon(), o + Vector2(2, 8))
	# 체력
	_text(o + Vector2(20, 12), "체력", UiTheme.COL_DIM)
	_bar(Rect2(o + Vector2(52, 5), Vector2(90, 7)), float(player.hp) / player.max_hp, UiTheme.COL_HP)
	_text(o + Vector2(148, 12), "%d/%d" % [player.hp, player.max_hp])
	# 정신력 (가운데가 0)
	_text(o + Vector2(20, 26), "정신력", UiTheme.COL_DIM)
	var sp_rect := Rect2(o + Vector2(52, 19), Vector2(90, 7))
	draw_rect(sp_rect, Color(0, 0, 0, 0.6))
	var mid := sp_rect.position.x + sp_rect.size.x * 0.5
	var w := sp_rect.size.x * 0.5 * absf(player.sp) / float(Dante.SP_MAX)
	var sp_col := UiTheme.COL_SP if player.sp >= 0 else Color("#8a5ac4")
	if player.sp >= 0:
		draw_rect(Rect2(Vector2(mid, sp_rect.position.y), Vector2(w, sp_rect.size.y)), sp_col)
	else:
		draw_rect(Rect2(Vector2(mid - w, sp_rect.position.y), Vector2(w, sp_rect.size.y)), sp_col)
	draw_line(Vector2(mid, sp_rect.position.y - 1), Vector2(mid, sp_rect.end.y + 1), UiTheme.COL_TEXT, 1.0)
	draw_rect(sp_rect, UiTheme.COL_LINE, false, 1.0)
	_text(o + Vector2(148, 26), "%+d" % player.sp)
	# 흐트러짐 (정신력 막대 바로 아래 가는 막대): 가득 차면 잠시 행동 불가
	var st_rect := Rect2(o + Vector2(52, 28), Vector2(90, 2))
	draw_rect(st_rect, Color(0, 0, 0, 0.6))
	var st_col := Color("#f0d060") if not player.is_staggered() else Color(1, 0.95, 0.6, 0.5 + 0.5 * sin(Time.get_ticks_msec() / 60.0))
	draw_rect(Rect2(st_rect.position, Vector2(st_rect.size.x * (1.0 if player.is_staggered() else player.stagger_ratio()), 2)), st_col)
	# 상태 효과: 이름 위력/횟수 (예: 화상 2/3)
	_draw_status(o + Vector2(210, 12))
	# 오른쪽(상단 버튼 왼쪽): 구역·층·남은 적. 4:3 화면에서도 상태 효과와 겹치지 않게 오른쪽 정렬
	var rx := _bag_btn.position.x - 8.0
	var place := area_name if stage_label == "" else ("%s · %s" if stage_label.begins_with("던전") else "스테이지 %s · %s") % [stage_label, area_name]
	_text(Vector2(rx - 200, o.y + 12), place, UiTheme.COL_ACCENT, HORIZONTAL_ALIGNMENT_RIGHT, 200)
	if stage_label != "":
		_text(Vector2(rx - 160, o.y + 26), "남은 적 %d" % enemies_left, UiTheme.COL_DIM, HORIZONTAL_ALIGNMENT_RIGHT, 160)


## 거울 던전에서 가진 E.G.O 기프트 아이콘을 상단 바 아래 왼쪽에 한 줄로.
## 광기 (사용자 지정: 가방이 아니라 코인처럼 화면에 떠 있다). 장미 아이콘 + 단위 표시 (1·10·100·1k·10k)
func lunacy_text() -> String:
	return Inventory.short_num(player.inventory.count_of(Inventory.CURRENCY))


func _draw_lunacy() -> void:
	var right := _safe.end.x if _safe.size.x > 0.0 else get_viewport_rect().size.x
	var pos := Vector2(right - 58, _safe.position.y + TOP_H + 4)
	var bump := sin(_lunacy_pop / 0.5 * PI) * 2.0 if _lunacy_pop > 0.0 else 0.0
	draw_rect(Rect2(pos - Vector2(2, 1), Vector2(56, 18)), Color(0, 0, 0, 0.5))
	draw_texture_rect(PlaceholderArt.lunacy_icon(16), Rect2(pos + Vector2(0, -bump), Vector2(16, 16)), false)
	_text(pos + Vector2(19, 13 - bump), lunacy_text(), Color("#ff8a70") if _lunacy_pop > 0.0 else UiTheme.COL_TEXT)
	if _lunacy_pop > 0.0:
		var a := clampf(_lunacy_pop / 0.25, 0.0, 1.0)
		_text(pos + Vector2(19, 26 + (0.5 - _lunacy_pop) * -12.0), "+%s" % Inventory.short_num(_lunacy_gain), Color(1.0, 0.55, 0.45, a))


func _draw_gifts() -> void:
	if not dungeon_mode or player.gifts.is_empty():
		return
	var pos := _safe.position + Vector2(4, TOP_H + 4)
	for g: String in player.gifts:
		draw_rect(Rect2(pos - Vector2(1, 1), Vector2(14, 14)), Color(0, 0, 0, 0.55))
		draw_texture(PlaceholderArt.gift_icon(g), pos)
		pos.x += 16


func status_text() -> String:
	var parts: Array[String] = []
	for e: Array in status_entries():
		parts.append(e[0])
	return "  ".join(parts) if not parts.is_empty() else "상태 효과 없음"


## 상태 줄에 쓸 [글, 색] 목록: 화상·출혈·파열, 피해량 감소, 빙결 누적, 얼어붙음.
func status_entries() -> Array:
	var out: Array = []
	for k: String in Dante.STATUS_KINDS:
		if player.status.has(k):
			if k in Dante.POTENCY_ONLY:  # 녹색 유충·마비: 위력(수치)만
				out.append(["%s %d" % [Dante.STATUS_NAMES[k], player.status_potency(k)], Dante.STATUS_COLORS[k]])
			else:
				out.append(["%s %d/%d" % [Dante.STATUS_NAMES[k], player.status_potency(k), player.status_count(k)], Dante.STATUS_COLORS[k]])
	if player.karma > 0:  # 나는 비워내느니: 업보
		out.append(["업보 %d/%d" % [player.karma, Karma.DEATH], Karma.COLOR])
	if player.gaze > 0:  # 경멸의 나선: 시선 / 전부를 보는 시선
		out.append(["시선 %d/%d" % [player.gaze, Dante.GAZE_BURST], Dante.GAZE_COLOR])
	if player.all_seeing > 0:
		out.append(["전부를 보는 시선 %d (%.0f초)" % [player.all_seeing, Dante.ALL_SEEING_TICK - player.all_seeing_t], Dante.GAZE_COLOR])
	if player.awe_stacks > 0 and player.inventory.has_relic("awe"):
		out.append(["경외심 +%d%%" % player.awe_stacks, Dante.GAZE_COLOR])
	if player.charge_c > 0 or player.charge_p > 0:  # 충전 위력/횟수
		out.append(["충전 %d/%d" % [player.charge_p, player.charge_c], Color("#7ad8ff")])
	if player.field_c > 0:
		out.append(["충전 역장 %d (보호막 %d, %.0f초)" % [player.field_c, player.field_shield, player.field_t], Color("#7ab8ff")])
	if player.overheat_t > 0.0:
		out.append(["과열 %.1f초" % player.overheat_t, Color("#a8e0ff")])
	if player.poise_c > 0:
		out.append(["호흡 %d/%d" % [player.poise_p, player.poise_c], Color("#a8f0e0")])
	if player.interlock > 0:
		out.append(["맞물림 %d/%d" % [player.interlock, Dante.INTERLOCK_AT], Color("#f0b040")])
	if player.curse_tag > 0:
		out.append(["저주 부적 %d" % player.curse_tag, Color("#f0a03a")])
	if player.law_t > 0.0:
		out.append(["치안 수호 (%.0f초)" % ceilf(player.law_t), Color("#f0d060")])
	if player.hammer_guard_t > 0.0:
		out.append(["받는 피해 -%d%% (%.0f초)" % [int(round(player.hammer_guard * 100.0)), ceilf(player.hammer_guard_t)], Color("#d8c8b8")])
	if player.brig_stacks > 0 and Crafting.has_equipped(player.inventory, "s_brigandine"):
		out.append(["두정갑 가하는 피해 +%d%%" % player.brig_stacks, Color("#c8b090")])
	if player.pill_count > 0:
		out.append(["H사 고급 환 %d/6" % player.pill_count, Color("#e05040") if player.pill_count >= 5 else Color("#d8c8a0")])
	if player.veil_t > 0.0:
		out.append(["장막 은신 (%.0f초)" % ceilf(player.veil_t), Color("#b8c8e8")])
	for mk: String in player.marks:
		out.append(["%s %d" % [Dante.MARK_NAMES[mk], player.marks[mk]] + ("/%d" % Dante.SEED_DEATH if mk == "seed" else " (받는 피해 +%d%%)" % player.marks[mk]), Dante.MARK_COLORS[mk]])
	if player.bloom > 0:
		out.append(["개화 %d/%d" % [player.bloom, Dante.BLOOM_DEATH], BloomDeathVfx.PETAL])
	if int(player.inventory.deck.get("id_hl_dieci", 0)) > 0:
		out.append(["탐구한 지식 %d" % player.knowledge(), Color("#f0d060")])
	if player.k_amp > 0:
		out.append(["K사 앰플 %d/%d (회복 %d초)" % [player.k_amp, Dante.K_AMP_DEATH, ceili(Dante.K_AMP_TICK - player.k_amp_t)], Dante.K_AMP_COLOR])
	if player.ampoule > 0:
		out.append(["붕괴 앰플 %d/%d" % [player.ampoule, Dante.AMPOULE_BURST], Color("#6aff3a")])
	if player.slow_t > 0.0:
		out.append(["이동 속도 -%d%%" % int(round(player.slow_amt * 100.0)), Color("#5aff3a")])
	if player.damage_down > 0.0:
		out.append(["피해량 -%d%%" % int(round(player.damage_down * 100.0)), Color("#e8a040")])
	if player.fish_t > 0.0:  # 단수어 공격
		out.append(["피해량 -%d%% %.0f초" % [int(round(player.fish_down * 100.0)), ceilf(player.fish_t)], Color("#ff5a5a")])
	if player.chain_t > 0.0:
		out.append(["사슬 피해량 -%d%% %.0f초" % [int(round(player.chain_down * 100.0)), ceilf(player.chain_t)], Color("#c8a080")])
	if player.screw_t > 0.0:
		out.append(["나사빠진 일격 피해량·속도 +30%% 받는 피해 +300%% %.0f초" % ceilf(player.screw_t), Color("#e070e0")])
	if player.sack_t > 0.0:
		out.append(["시체자루 피해량 +%d%% %.0f초" % [int(round(player.sack_up * 100.0)), ceilf(player.sack_t)], Color("#ffb080")])
	if player.is_staggered():
		out.append(["흐트러짐 %.1f초" % player.stagger_t, Color("#f0d060")])
	if player.frozen_t > 0.0:
		out.append(["얼어붙음 %.1f초" % player.frozen_t, Color("#a8e0ff")])
	elif player.freeze_hits > 0:
		out.append(["빙결 %d/%d" % [player.freeze_hits, Dante.FREEZE_HITS], Color("#a8e0ff")])
	return out


func _draw_status(pos: Vector2) -> void:
	var entries := status_entries()
	if entries.is_empty():
		_text(pos, "상태 효과 없음", UiTheme.COL_DIM)
		return
	var x := pos.x
	for e: Array in entries:
		_text(Vector2(x, pos.y), e[0], e[1])
		x += _font.get_string_size(e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE).x + 10.0


## 보스·엘리트 체력 바: 화면 위 가운데에 이름과 위험 등급(HE·WAW).
func _draw_boss_bars() -> void:
	var bosses := get_tree().get_nodes_in_group("bosses")
	if bosses.is_empty():
		return
	var vw := get_viewport_rect().size.x
	var w := 150.0
	var gap := 12.0
	var n := mini(bosses.size(), 2)
	var x0 := vw * 0.5 - (w * n + gap * (n - 1)) * 0.5
	var y := _safe.position.y + TOP_H + 14.0
	for i in n:
		var b: Node = bosses[i]
		if not b.has_method("is_alive") or not b.is_alive():
			continue
		var x := x0 + i * (w + gap)
		var label: String = b.display_name + ("  [%s]" % b.risk if b.risk != "" else "")
		_text(Vector2(x, y), label, Color("#e8d0a0"), HORIZONTAL_ALIGNMENT_CENTER, w)
		_bar(Rect2(Vector2(x, y + 3), Vector2(w, 5)), float(b.hp) / maxf(1.0, b.max_hp), Color("#c83a3a"))
		if int(b.get("shield")) > 0:  # 보호막: 체력 막대 위에 하늘빛으로 겹쳐 그린다
			draw_rect(Rect2(Vector2(x, y + 3), Vector2(w * float(b.shield) / maxf(1.0, b.shield_max), 2)), Color("#8ad8ff"))
			_text(Vector2(x, y + 20), "보호막 %d" % b.shield, Color("#8ad8ff"), HORIZONTAL_ALIGNMENT_CENTER, w)
		# 흐트러짐 게이지: 차면 잠시 무방비
		if b.is_staggered():
			_bar(Rect2(Vector2(x, y + 9), Vector2(w, 2)), 1.0, Color("#f0d060"))
			_text(Vector2(x, y + 20), "흐트러짐!", Color("#f0d060"), HORIZONTAL_ALIGNMENT_CENTER, w)
		else:
			_bar(Rect2(Vector2(x, y + 9), Vector2(w, 2)), b.stagger_ratio(), Color("#d8c070"))


func _draw_joystick() -> void:
	if _joy_touch != -1:
		draw_circle(_joy_origin, JOY_BASE_R, Color(1, 1, 1, 0.10))
		draw_arc(_joy_origin, JOY_BASE_R, 0, TAU, 32, Color(1, 1, 1, 0.35), 1.5)
		draw_circle(_joy_knob, JOY_KNOB_R, Color(1, 1, 1, 0.45))
	else:
		var hint := Vector2(_safe.position.x + 62, _safe.end.y - 58)
		draw_arc(hint, JOY_BASE_R, 0, TAU, 32, Color(1, 1, 1, 0.12), 1.0)
		draw_circle(hint, JOY_KNOB_R, Color(1, 1, 1, 0.10))
		_text(hint + Vector2(-40, JOY_BASE_R + 14), "이동", Color(1, 1, 1, 0.35), HORIZONTAL_ALIGNMENT_CENTER, 80)


func _draw_buttons() -> void:
	var held := _touches.values()
	for b: Dictionary in _buttons:
		if not _button_shown(b):
			continue
		var c: Vector2 = b["center"]
		var r: float = b["r"]
		var enabled: bool = b["enabled"]
		var pressed := held.has(b["id"])
		var fill := Color(1, 1, 1, 0.22 if pressed else 0.12) if enabled else Color(0, 0, 0, 0.35)
		draw_circle(c, r, fill)
		draw_arc(c, r, 0, TAU, 32, Color(1, 1, 1, 0.55) if enabled else Color(1, 1, 1, 0.18), 1.5)
		var ratio := 0.0
		if b["id"] == "attack":
			ratio = player.attack_cooldown_ratio()
		elif b["id"] == "dodge":
			ratio = player.dodge_cooldown_ratio()
		elif str(b["id"]).begins_with("ego"):
			ratio = player.ego_cooldown_ratio(int(str(b["id"]).substr(3)) - 1)
		elif b["id"] == "veil":
			ratio = player.veil_cd / float(ItemDB.get_item("j_veil")["veil"][1])
			if player.is_veiled():  # 은신 중: 남은 시간 고리
				draw_arc(c, r + 2, -PI / 2, -PI / 2 + TAU * player.veil_t / float(ItemDB.get_item("j_veil")["veil"][0]), 24, Color("#b8c8e8"), 2.0)
		if ratio > 0.0:
			draw_arc(c, r - 3, -PI / 2, -PI / 2 + TAU * ratio, 24, Color(0, 0, 0, 0.6), 4.0)
		var col := UiTheme.COL_TEXT if enabled else Color(1, 1, 1, 0.3)
		var label: String = b["label"]
		if b["id"] == "attack":
			var npc := player.nearby_npc()
			if npc:
				label = npc.prompt
				col = Color("#ffd860")
		if str(b["id"]).begins_with("ego"):  # 장착한 E.G.O: 아이콘 + 이름 (1번 칸은 아래, 2번은 왼쪽, 3번은 위)
			var slot := int(str(b["id"]).substr(3)) - 1
			var eid := player.ego_in_slot(slot)
			label = Ego.name_of(eid) if eid != "" else "빈 칸"
			if eid == "":
				col = Color(1, 1, 1, 0.35)
			else:
				_draw_ego_icon(eid, c, r - 5, enabled and ratio == 0.0)
			match slot:
				0: _text(c + Vector2(-r - 30, r + 10), label, col, HORIZONTAL_ALIGNMENT_CENTER, r * 2 + 60)
				1: _text(c + Vector2(-r - 94, 4), label, col, HORIZONTAL_ALIGNMENT_RIGHT, 90)
				_: _text(c + Vector2(-60, -r - 4), label, col, HORIZONTAL_ALIGNMENT_CENTER, 120)
		elif b["id"] == "rewind":  # 시계 되감기: 시계 아이콘 + 남은 횟수
			var ok := enabled and player.rewind_charges > 0
			draw_circle(c, r - 5, Color("#a8231f") if ok else Color(0.4, 0.2, 0.2, 0.5))
			draw_circle(c, r - 7, Color("#2a1414"))
			var hc := Color("#f2c230") if ok else Color(0.6, 0.5, 0.3, 0.6)
			var spin := -Time.get_ticks_msec() / 400.0 if ok else -PI / 2
			draw_line(c, c + Vector2.RIGHT.rotated(spin) * (r - 9), hc, 1.2)
			draw_line(c, c + Vector2(0, -(r - 11)), hc, 1.5)
			draw_arc(c, r - 3, PI * 0.15, PI * 1.6, 16, hc, 1.0)  # 거꾸로 감는 화살표 고리
			draw_line(c + Vector2.RIGHT.rotated(PI * 0.15) * (r - 3), c + Vector2.RIGHT.rotated(PI * 0.15) * (r - 3) + Vector2(4, -1), hc, 1.0)
			# 남은 횟수 배지 (버튼 아래·옆은 공격·E.G.O 버튼과 겹쳐 글자 대신 숫자 배지)
			var bp := c + Vector2(-r + 2, -r + 2)
			draw_circle(bp, 6.0, Color("#f2c230") if ok else Color(0.3, 0.3, 0.32, 0.9))
			_text(bp + Vector2(-6, 4), str(player.rewind_charges), Color(0.1, 0.08, 0.06) if ok else UiTheme.COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER, 12)
		else:
			_text(c + Vector2(-r, 4), label, col, HORIZONTAL_ALIGNMENT_CENTER, r * 2)
		if not enabled:
			# 잠금 표시
			draw_rect(Rect2(c + Vector2(-3, -r + 3), Vector2(6, 4)), Color(1, 1, 1, 0.3))


## E.G.O id 에 맞는 버튼 아이콘
func _draw_ego_icon(id: String, c: Vector2, r: float, ready: bool) -> void:
	match id:
		"crow_eye_view": _draw_crow_icon(c, r, ready)
		"representation_emitter": _draw_emitter_icon(c, r, ready)
		"la_sangre_de_sancho": _draw_lance_icon(c, r, ready)
		"samra_yeomsang": _draw_flame_icon(c, r, ready)
		"chains_of_others": _draw_chain_icon(c, r, ready)
		"heohwangyeong": _draw_blade_icon(c, r, ready)
		"bodysack": _draw_sack_icon(c, r, ready)
		"snagharpoon": _draw_harpoon_icon(c, r, ready)
		"what_is_cast": _draw_axe_icon(c, r, ready)
		"branch_of_knowledge": _draw_branch_icon(c, r, ready)
		"to_pathos_mathos": _draw_pathos_icon(c, r, ready)
		"suddenly_one_day": _draw_arm_icon(c, r, ready)
		"fourth_match_flame": _draw_match_icon(c, r, ready)
		"fourth_match_flame_ryoshu": _draw_match_blade_icon(c, r, ready)
		"screwloose_wallop": _draw_screw_icon(c, r, ready)
		"rime_shank": _draw_rime_icon(c, r, ready)
		"ebony_stem": _draw_ebony_icon(c, r, ready)
		"legerdemain": _draw_leger_icon(c, r, ready)
		"contempt_awe": _draw_contempt_icon(c, r, ready)
		"sunshower": _draw_sunshower_icon(c, r, ready)
		"sunshower_outis": _draw_sunshower_spear_icon(c, r, ready)
		"fourth_match_flame_rodya": _draw_match_axe_icon(c, r, ready)
		"fluid_sac": _draw_sac_icon(c, r, ready)
		"pink_desire": _draw_pink_desire_icon(c, r, ready)
		"dimension_ripper": _draw_ripper_icon(c, r, ready)
		"soda": _draw_soda_icon(c, r, ready)


## 분홍욕망 버튼 아이콘: 한 점으로 모이는 분홍 실 여러 가닥 + 매듭 고리 + 붉은 실.
func _draw_pink_desire_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	for k in 6:
		var d := Vector2.RIGHT.rotated(k * TAU / 6.0 + 0.3)
		draw_line(c + d * r * 0.95, c, Color(1.0, 0.35, 0.8, a), 1.5)
	draw_arc(c, r * 0.32, 0.0, TAU, 14, Color(1.0, 0.75, 0.95, a), 1.5)
	draw_line(c + Vector2(-r * 0.8, -r * 0.5), c + Vector2(r * 0.8, r * 0.5), Color(1.0, 0.15, 0.25, a), 2.0)


## 차원찢개 버튼 아이콘: 보라 톱날 + 검은 틈과 분홍 테두리.
func _draw_ripper_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	var hole := PackedVector2Array()
	for i in 16:
		var ang := TAU * i / 16.0
		hole.append(c + Vector2(r * 0.25, r * 0.35) + Vector2(cos(ang) * r * 0.55, sin(ang) * r * 0.25))
	draw_colored_polygon(hole, Color(0.05, 0.0, 0.1, a))
	draw_polyline(hole + PackedVector2Array([hole[0]]), Color(1.0, 0.3, 0.9, a), 1.5)
	var p0 := c + Vector2(-r * 0.75, r * 0.55)
	var p1 := c + Vector2(r * 0.55, -r * 0.75)
	draw_line(p0, p1, Color(0.7, 0.4, 1.0, a), 3.0)
	for k in 5:
		var q := p0.lerp(p1, 0.2 + k * 0.17)
		draw_line(q, q + Vector2(-r * 0.15, -r * 0.15), Color(1.0, 0.7, 1.0, a), 1.5)


## 소다 버튼 아이콘: 무지개 거품 고리 + 분홍 거품 + 그물 무늬.
func _draw_soda_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	var cols := [Color(1.0, 0.3, 0.3), Color(1.0, 0.8, 0.2), Color(0.3, 1.0, 0.5), Color(0.3, 0.7, 1.0), Color(0.9, 0.4, 1.0)]
	for k in 5:
		var col: Color = cols[k]
		draw_arc(c, r * 0.8, k * TAU / 5.0, (k + 1) * TAU / 5.0, 6, Color(col, a), 2.0)
	for k in 3:
		draw_line(c + Vector2(-r * 0.5, -r * 0.3 + k * r * 0.3), c + Vector2(r * 0.5, -r * 0.3 + k * r * 0.3), Color(0.3, 0.55, 0.4, a), 1.0)
		draw_line(c + Vector2(-r * 0.3 + k * r * 0.3, -r * 0.5), c + Vector2(-r * 0.3 + k * r * 0.3, r * 0.5), Color(0.3, 0.55, 0.4, a), 1.0)
	draw_circle(c + Vector2(r * 0.3, -r * 0.35), r * 0.12, Color(1.0, 0.6, 0.9, a))
	draw_circle(c + Vector2(-r * 0.35, r * 0.3), r * 0.08, Color(1.0, 0.6, 0.9, a))


## 물주머니 버튼 아이콘: 반투명 붉은 콩팥 모양 주머니 + 속의 검은 형체 + 거품.
func _draw_sac_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	var pts := PackedVector2Array()
	for i in 20:
		var ang := TAU * i / 20.0
		var rr := r * (0.78 - 0.18 * maxf(0.0, cos(ang - PI)) * maxf(0.0, sin(ang + PI * 0.5)))
		pts.append(c + Vector2(cos(ang) * rr * 0.85, sin(ang) * rr))
	draw_colored_polygon(pts, Color(0.85, 0.12, 0.14, 0.75 * a))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(1.0, 0.45, 0.4, a), 1.5)
	draw_rect(Rect2(c + Vector2(-r * 0.15, -r * 0.35), Vector2(r * 0.3, r * 0.6)), Color(0.15, 0.02, 0.04, 0.8 * a))
	draw_circle(c + Vector2(r * 0.35, -r * 0.4), r * 0.1, Color(1.0, 0.6, 0.55, a))
	draw_circle(c + Vector2(-r * 0.4, r * 0.3), r * 0.07, Color(1.0, 0.6, 0.55, a))


## 4번째 성냥불 (로쟈) 버튼 아이콘: 불붙은 큰 도끼 + 주황 불꽃 호.
func _draw_match_axe_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_arc(c, r * 0.85, PI * 0.7, PI * 1.9, 16, Color(1.0, 0.55, 0.12, a), 2.5)
	draw_line(c + Vector2(-r * 0.55, r * 0.7), c + Vector2(r * 0.35, -r * 0.55), Color(0.35, 0.22, 0.12, a), 2.0)
	var head := PackedVector2Array([c + Vector2(r * 0.15, -r * 0.7), c + Vector2(r * 0.75, -r * 0.45), c + Vector2(r * 0.55, r * 0.05), c + Vector2(r * 0.25, -r * 0.25)])
	draw_colored_polygon(head, Color(0.75, 0.72, 0.7, a))
	draw_circle(c + Vector2(r * 0.6, -r * 0.6), r * 0.18, Color(1.0, 0.75, 0.2, a))


## 여우비 (오티스) 버튼 아이콘: 아래로 내리꽂히는 우산 창 + 바닥 청록 고리.
func _draw_sunshower_spear_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_arc(c + Vector2(0, r * 0.55), r * 0.7, 0.0, TAU, 18, Color(0.35, 0.95, 0.75, a), 1.5)
	draw_line(c + Vector2(r * 0.25, -r * 0.85), c + Vector2(0, r * 0.55), Color(0.85, 0.85, 0.8, a), 2.0)
	var tip := c + Vector2(0, r * 0.55)
	for k in 5:
		var ang := -PI * 0.5 + (k - 2) * 0.45
		draw_line(tip, tip + Vector2(cos(ang), sin(ang)) * r * 0.55, Color(0.15, 0.42, 0.36, a), 2.0)


## 여우비 버튼 아이콘: 찢어진 짙은 청록 우산 + 청록 빗줄기.
func _draw_sunshower_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	var pts := PackedVector2Array()
	for i in 9:
		var ang := PI + float(i) / 8.0 * PI
		var rr := r * (0.78 if i % 2 == 1 else 0.9)
		pts.append(c + Vector2(cos(ang) * rr, sin(ang) * rr * 0.7 - r * 0.05))
	draw_colored_polygon(pts, Color(0.15, 0.42, 0.36, a))
	draw_line(c + Vector2(0, -r * 0.05), c + Vector2(0, r * 0.75), Color(0.85, 0.85, 0.8, a), 1.5)
	draw_arc(c + Vector2(-r * 0.12, r * 0.75), r * 0.12, 0.0, PI, 6, Color(0.85, 0.85, 0.8, a), 1.5)
	for k in 3:
		var x := (k - 1) * r * 0.5
		draw_line(c + Vector2(x + r * 0.08, r * 0.15), c + Vector2(x, r * 0.55), Color(0.45, 1.0, 0.8, a), 1.0)


## 경멸, 경외 버튼 아이콘: 금빛 초승달 칼날 둘이 엇갈리고, 가운데 붉은 핏방울.
func _draw_contempt_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_arc(c, r * 0.8, PI * 0.15, PI * 1.15, 16, Color(1.0, 0.75, 0.2, a), 2.5)
	draw_arc(c, r * 0.55, PI * 1.2, PI * 2.1, 12, Color(1.0, 0.45, 0.15, a), 2.0)
	draw_line(c + Vector2(-r * 0.7, r * 0.6), c + Vector2(r * 0.7, -r * 0.6), Color(0.95, 0.9, 0.8, a), 1.5)
	draw_circle(c + Vector2(0, r * 0.05), r * 0.22, Color(0.85, 0.08, 0.1, a))


## 눈속임 버튼 아이콘: 갈색 나무껍질 팔 끝의 빛나는 노란 열매 + 금빛 호.
func _draw_leger_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_arc(c, r * 0.8, PI * 0.9, PI * 1.9, 14, Color(1.0, 0.85, 0.2, a), 1.5)
	draw_line(c + Vector2(-r * 0.8, r * 0.7), c + Vector2(r * 0.05, -r * 0.05), Color(0.4, 0.28, 0.16, a), 3.0)
	draw_line(c + Vector2(-r * 0.4, r * 0.35), c + Vector2(-r * 0.55, r * 0.1), Color(0.3, 0.2, 0.12, a), 1.0)
	draw_circle(c + Vector2(r * 0.25, -r * 0.25), r * 0.42, Color(0.95, 0.9, 0.2, a))
	draw_circle(c + Vector2(r * 0.12, -r * 0.38), r * 0.14, Color(1.0, 1.0, 0.75, a))


## 검은줄기 버튼 아이콘: 바닥에서 솟는 날카로운 검은 줄기 셋 (흰 날) + 녹색 잎.
func _draw_ebony_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	for i in 3:
		var bx := (i - 1) * r * 0.55
		var tip := c + Vector2(bx + r * 0.15, -r * (0.95 - 0.2 * absf(i - 1)))
		var b0 := c + Vector2(bx - r * 0.18, r * 0.8)
		var b1 := c + Vector2(bx + r * 0.12, r * 0.8)
		draw_colored_polygon(PackedVector2Array([b0, tip, b1]), Color(0.16, 0.12, 0.16, a))
		draw_line(b1, tip, Color(0.95, 0.85, 0.95, a), 1.0)
	draw_line(c + Vector2(-r, r * 0.8), c + Vector2(r, r * 0.8), Color(0.35, 0.3, 0.25, a), 1.5)
	draw_circle(c + Vector2(-r * 0.6, -r * 0.3), 1.8, Color(0.4, 0.8, 0.3, a))
	draw_circle(c + Vector2(r * 0.7, -r * 0.1), 1.5, Color(0.4, 0.8, 0.3, a))


## 얼음다리 버튼 아이콘: 비스듬한 자루 끝의 푸른 얼음 결정 덩이.
func _draw_rime_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_line(c + Vector2(-r * 0.75, r * 0.8), c + Vector2(r * 0.15, -r * 0.1), Color(0.45, 0.42, 0.45, a), 2.0)
	for i in 5:
		var ang := -PI * 0.25 + (i - 2) * 0.55
		var tip := c + Vector2(r * 0.25, -r * 0.2) + Vector2.from_angle(ang) * r * (0.55 + 0.15 * (i % 2))
		var side := Vector2.from_angle(ang + PI * 0.5) * r * 0.12
		draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.25, -r * 0.2) - side, c + Vector2(r * 0.25, -r * 0.2) + side, tip]), Color(0.45, 0.85, 1.0, a))
	draw_circle(c + Vector2(r * 0.25, -r * 0.2), r * 0.18, Color(0.85, 0.97, 1.0, a))


## 나사빠진 일격 버튼 아이콘: 붉은 큰 주먹(장갑) + 형광 물감 얼룩 + 나사.
func _draw_screw_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_circle(c + Vector2(-r * 0.5, -r * 0.45), 3.0, Color(0.3, 1.0, 0.3, a * 0.8))
	draw_circle(c + Vector2(r * 0.55, r * 0.5), 3.0, Color(1.0, 0.3, 0.9, a * 0.8))
	draw_circle(c + Vector2(r * 0.6, -r * 0.5), 2.2, Color(0.3, 0.95, 1.0, a * 0.8))
	draw_rect(Rect2(c + Vector2(-r * 0.5, -r * 0.3), Vector2(r * 0.9, r * 0.7)), Color(0.7, 0.12, 0.1, a))
	draw_rect(Rect2(c + Vector2(-r * 0.75, -r * 0.1), Vector2(r * 0.3, r * 0.35)), Color(0.55, 0.08, 0.08, a))
	for i in 3:
		draw_line(c + Vector2(-r * 0.3 + i * r * 0.25, -r * 0.3), c + Vector2(-r * 0.3 + i * r * 0.25, r * 0.05), Color(0.35, 0.05, 0.05, a), 1.0)
	draw_circle(c + Vector2(r * 0.1, r * 0.75), 2.0, Color(0.75, 0.75, 0.8, a))
	draw_line(c + Vector2(r * 0.1 - 1.5, r * 0.75), c + Vector2(r * 0.1 + 1.5, r * 0.75), Color(0.2, 0.2, 0.25, a), 1.0)


## 4번째 성냥불 (료슈) 버튼 아이콘: 비스듬한 붉은 칼 + 불꽃 고리 + 불티.
func _draw_match_blade_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_arc(c, r * 0.8, -PI * 0.2, PI * 1.3, 18, Color(1.0, 0.4, 0.1, a), 1.6)
	draw_line(c + Vector2(-r * 0.75, r * 0.75), c + Vector2(r * 0.7, -r * 0.7), Color(0.95, 0.9, 0.85, a), 2.0)
	draw_line(c + Vector2(-r * 0.75, r * 0.75), c + Vector2(-r * 0.35, r * 0.35), Color(0.75, 0.1, 0.1, a), 3.0)
	draw_line(c + Vector2(-r * 0.45, r * 0.2), c + Vector2(-r * 0.2, r * 0.45), Color(0.3, 0.3, 0.3, a), 1.5)
	draw_circle(c + Vector2(r * 0.55, r * 0.35), 1.6, Color(1.0, 0.6, 0.2, a))
	draw_circle(c + Vector2(-r * 0.3, -r * 0.55), 1.2, Color(1.0, 0.6, 0.2, a))


## 4번째 성냥불 버튼 아이콘: 성냥개비 + 끝의 큰 불꽃 + 불티.
func _draw_match_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_line(c + Vector2(-r * 0.6, r * 0.75), c + Vector2(r * 0.05, -r * 0.05), Color(0.85, 0.78, 0.6, a), 2.0)
	draw_circle(c + Vector2(r * 0.1, -r * 0.1), 2.2, Color(0.35, 0.1, 0.08, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.1, -r * 0.05), c + Vector2(-r * 0.25, -r * 0.4), c + Vector2(r * 0.1, -r * 0.95), c + Vector2(r * 0.55, -r * 0.35)]), Color(1.0, 0.45, 0.1, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.12, -r * 0.12), c + Vector2(-r * 0.05, -r * 0.35), c + Vector2(r * 0.12, -r * 0.65), c + Vector2(r * 0.32, -r * 0.33)]), Color(1.0, 0.85, 0.35, a))
	draw_circle(c + Vector2(r * 0.6, r * 0.2), 1.3, Color(1.0, 0.6, 0.2, a))
	draw_circle(c + Vector2(-r * 0.5, -r * 0.3), 1.0, Color(1.0, 0.6, 0.2, a))


## 어느날 갑자기 버튼 아이콘: 마디진 갈색 벌레 팔 + 붉은·녹색 얼룩.
func _draw_arm_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	var pts := [c + Vector2(-r * 0.8, r * 0.7), c + Vector2(-r * 0.3, r * 0.2), c + Vector2(r * 0.1, -r * 0.1), c + Vector2(r * 0.55, -r * 0.6)]
	for i in 3:
		draw_line(pts[i], pts[i + 1], Color(0.45, 0.3, 0.2, a), 3.5 - i * 0.6)
		draw_circle(pts[i + 1], 1.6, Color(0.3, 0.2, 0.14, a))
	draw_line(pts[3], pts[3] + Vector2(r * 0.35, -r * 0.05), Color(0.45, 0.3, 0.2, a), 1.2)
	draw_line(pts[3], pts[3] + Vector2(r * 0.1, -r * 0.35), Color(0.45, 0.3, 0.2, a), 1.2)
	draw_circle(c + Vector2(r * 0.45, r * 0.3), 2.0, Color(0.9, 0.2, 0.15, a))
	draw_circle(c + Vector2(r * 0.7, -r * 0.1), 1.5, Color(0.4, 0.85, 0.35, a))


## 토 파토스 마토스 버튼 아이콘: 수평으로 겨눈 검 + 칼끝의 금빛 세로 고리 + 주황 줄기.
func _draw_pathos_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_line(c + Vector2(-r, r * 0.15), c + Vector2(r * 0.2, r * 0.15), Color(0.55, 0.52, 0.55, a), 2.0)
	draw_line(c + Vector2(-r * 0.7, -r * 0.15), c + Vector2(-r * 0.7, r * 0.45), Color(0.35, 0.3, 0.3, a), 1.5)
	draw_line(c + Vector2(r * 0.2, r * 0.15), c + Vector2(r, r * 0.15), Color(1.0, 0.6, 0.15, a), 2.0)
	draw_arc(c + Vector2(r * 0.25, r * 0.15), r * 0.55, 0, TAU, 16, Color(1.0, 0.8, 0.2, a), 1.2)


## 지식나무의 가지 버튼 아이콘: 뒤틀린 나뭇가지 자루 + 검은 도끼날 + 녹색 잎.
func _draw_branch_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_polyline(PackedVector2Array([c + Vector2(-r * 0.7, r * 0.85), c + Vector2(-r * 0.3, r * 0.3), c + Vector2(-r * 0.35, -r * 0.1), c + Vector2(r * 0.1, -r * 0.6)]), Color(0.42, 0.3, 0.2, a), 2.0)
	draw_line(c + Vector2(-r * 0.7, r * 0.85), c + Vector2(-r * 0.95, r * 0.95), Color(0.42, 0.3, 0.2, a), 1.0)
	draw_line(c + Vector2(-r * 0.7, r * 0.85), c + Vector2(-r * 0.5, r), Color(0.42, 0.3, 0.2, a), 1.0)
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.05, -r * 0.55), c + Vector2(r * 0.85, -r * 0.9), c + Vector2(r * 0.7, -r * 0.1), c + Vector2(r * 0.15, -r * 0.3)]), Color(0.12, 0.1, 0.1, a))
	draw_circle(c + Vector2(r * 0.45, r * 0.3), 2.0, Color(0.45, 0.7, 0.35, a))
	draw_circle(c + Vector2(-r * 0.6, -r * 0.2), 1.6, Color(0.45, 0.7, 0.35, a))


## 던져지는 것 버튼 아이콘: 기울어진 얼음빛 도끼 + 도는 흰 고리.
func _draw_axe_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_arc(c, r * 0.9, -0.4, PI * 1.2, 14, Color(0.85, 0.95, 1.0, a * 0.8), 1.2)
	draw_line(c + Vector2(-r * 0.6, r * 0.7), c + Vector2(r * 0.4, -r * 0.5), Color(0.35, 0.3, 0.4, a), 2.0)
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.15, -r * 0.75), c + Vector2(r * 0.75, -r * 0.45), c + Vector2(r * 0.5, r * 0.05), c + Vector2(r * 0.2, -r * 0.2)]), Color(0.45, 0.65, 1.0, a))
	draw_circle(c + Vector2(r * 0.5, -r * 0.4), 1.5, Color(0.9, 0.97, 1.0, a))


## 작살박이 버튼 아이콘: 비스듬한 작살 + 갈고리 날 + 청록 물결.
func _draw_harpoon_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	var tip := c + Vector2(r * 0.85, -r * 0.85)
	draw_line(c + Vector2(-r * 0.9, r * 0.7), tip, Color(0.5, 0.4, 0.3, a), 2.0)
	draw_colored_polygon(PackedVector2Array([tip + Vector2(2, -2), tip + Vector2(-5, 1), tip + Vector2(-1, 5)]), Color(0.8, 0.85, 0.88, a))
	draw_line(tip + Vector2(-4, 3), tip + Vector2(-6, 7), Color(0.8, 0.85, 0.88, a), 1.2)
	for i in 3:
		var x := -r + i * r * 0.7
		draw_arc(c + Vector2(x + r * 0.35, r * 0.75), r * 0.35, PI, TAU, 6, Color(0.3, 0.85, 0.8, a), 1.2)


## 시체자루 버튼 아이콘: 철조망이 감긴 누런 자루 + 붉은 얼룩.
func _draw_sack_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_circle(c + Vector2(0, r * 0.2), r * 0.75, Color(0.45, 0.38, 0.2, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.25, -r * 0.45), c + Vector2(r * 0.25, -r * 0.45), c + Vector2(r * 0.12, -r), c + Vector2(-r * 0.12, -r)]), Color(0.38, 0.3, 0.16, a))
	for k in 3:
		var y := -r * 0.2 + k * r * 0.4
		draw_line(c + Vector2(-r * 0.75, y - 2), c + Vector2(r * 0.75, y + 2), Color(0.1, 0.08, 0.08, a), 1.0)
	draw_circle(c + Vector2(r * 0.35, r * 0.45), 2.0, Color(0.75, 0.1, 0.1, a))


## 허환경 버튼 아이콘: 기울어진 푸른 물빛 고리 + 붉은 천 자락 + 흰 종잇조각.
func _draw_blade_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	draw_set_transform(c, -0.25, Vector2(1.0, 0.5))
	draw_arc(Vector2.ZERO, r, -PI * 0.9, PI * 0.95, 20, Color(0.3, 0.6, 1.0, a), 3.0)
	draw_arc(Vector2.ZERO, r + 1.5, -PI * 0.9, PI * 0.95, 20, Color(0.9, 0.97, 1.0, a), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_polyline(PackedVector2Array([c + Vector2(-r * 0.5, -r * 0.1), c + Vector2(-r * 0.1, r * 0.15), c + Vector2(r * 0.3, -r * 0.05), c + Vector2(r * 0.6, r * 0.2)]), Color(0.75, 0.1, 0.1, a), 1.5)
	draw_rect(Rect2(c + Vector2(r * 0.2, -r * 0.75), Vector2(3, 3)), Color(0.97, 0.98, 1.0, a))
	draw_rect(Rect2(c + Vector2(-r * 0.6, -r * 0.55), Vector2(2.5, 2.5)), Color(0.97, 0.98, 1.0, a))


## 타인의 사슬 버튼 아이콘: 엇갈린 녹슨 사슬 두 줄 + 가운데 눈.
func _draw_chain_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	for k: float in [-1.0, 1.0]:
		for i in 5:
			var t := -1.0 + i * 0.5
			var p := c + Vector2(t * r, t * r * k * 0.8)
			draw_arc(p, 2.2, 0, TAU, 10, Color(0.7, 0.45, 0.28, a), 1.2)
	draw_circle(c, 2.4, Color(0.92, 0.9, 0.86, a))
	draw_circle(c, 1.1, Color(0.1, 0.1, 0.12, a))


## 삼라염상 버튼 아이콘: 촛불 같은 주황 불꽃 + 노란 속불.
func _draw_flame_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.95 if ready else 0.45
	var flick := sin(Time.get_ticks_msec() / 120.0) * 0.8 if ready else 0.0
	draw_colored_polygon(PackedVector2Array([c + Vector2(flick, -r), c + Vector2(r * 0.7, r * 0.1), c + Vector2(r * 0.45, r * 0.8), c + Vector2(-r * 0.45, r * 0.8), c + Vector2(-r * 0.7, r * 0.1)]), Color(1.0, 0.45, 0.12, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(flick * 0.5, -r * 0.35), c + Vector2(r * 0.35, r * 0.35), c + Vector2(0, r * 0.75), c + Vector2(-r * 0.35, r * 0.35)]), Color(1.0, 0.88, 0.35, a))


## 라 샹그레 데 산초 버튼 아이콘: 비스듬한 랜스와 붉은 핏방울.
func _draw_lance_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.9 if ready else 0.45
	draw_line(c + Vector2(-r, r * 0.8), c + Vector2(r * 0.8, -r), Color(0.85, 0.85, 0.9, a), 2.0)
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.8, -r), c + Vector2(r * 0.25, -r * 0.65), c + Vector2(r * 0.45, -r * 0.3)]), Color(0.9, 0.9, 0.95, a))
	draw_circle(c + Vector2(-r * 0.35, -r * 0.1), 2.5, Color(0.85, 0.1, 0.2, a))
	draw_circle(c + Vector2(r * 0.3, r * 0.45), 1.8, Color(0.85, 0.1, 0.2, a))


## 표상 방출기 버튼 아이콘: 기울어진 궤도 고리 두 겹과 가운데 금빛 점 (그림 속 도식 모양).
func _draw_emitter_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.9 if ready else 0.45
	for i in 2:
		var pts := PackedVector2Array()
		for s in 25:
			var t := TAU * s / 24.0
			pts.append(c + Vector2(cos(t) * r * (1.0 - i * 0.3), sin(t) * r * 0.38 * (1.0 - i * 0.3)).rotated(-0.35))
		draw_polyline(pts, Color(0.95, 0.9, 0.8, a), 1.0)
	draw_circle(c, 2.2, Color(1.0, 0.8, 0.35, a))
	draw_line(c + Vector2(-r * 0.2, -r * 0.9), c + Vector2(-r * 0.2, -r * 0.2), Color(0.95, 0.9, 0.8, 0.6 * a), 1.0)


## 오감도 버튼 아이콘: 잿빛 원 + 기울어진 철조망 고리 두 개 + 까마귀 날개 그림자.
func _draw_crow_icon(c: Vector2, r: float, ready: bool) -> void:
	var a := 0.9 if ready else 0.45
	draw_circle(c, r, Color(0.8, 0.8, 0.84, 0.35 * a))
	for i in 2:
		var pts := PackedVector2Array()
		for s in 25:
			var t := TAU * s / 24.0
			pts.append(c + Vector2(cos(t) * r, sin(t) * r * 0.4).rotated(0.6 + i * 1.6))
		draw_polyline(pts, Color(0.05, 0.05, 0.07, a), 1.0)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.7, -1), c + Vector2(r * 0.6, -r * 0.6), c + Vector2(r * 0.1, r * 0.3)]), Color(0.05, 0.05, 0.08, 0.6 * a))


## 도상구축 손패 3장 + 빛 게이지 (퀵슬롯 오른쪽).
func _draw_cards() -> void:
	if _card_rects.is_empty():
		return
	var h := player.cards
	var first := _card_rects[0]
	# 빛 게이지: 칸 5개
	for k in int(Cards.LIGHT_MAX):
		var r := Rect2(first.position + Vector2(k * 10.0, -9), Vector2(8, 5))
		var fillv := clampf(h.light - k, 0.0, 1.0)
		draw_rect(r, Color(0, 0, 0, 0.6))
		draw_rect(Rect2(r.position, Vector2(r.size.x * fillv, r.size.y)), Color("#f2d060") if fillv >= 1.0 else Color("#a08a40"))
		if h.light >= Cards.LIGHT_MAX:  # 빛이 가득 차면 은은하게 깜박인다
			draw_rect(r.grow(1.0), Color(1, 0.9, 0.5, 0.25 + 0.2 * sin(Time.get_ticks_msec() / 150.0)), false, 1.0)
	_text(first.position + Vector2(54, -3), "덱 %d" % h.pile_count(), UiTheme.COL_DIM)
	for i in _card_rects.size():
		var r := _card_rects[i]
		var id: String = h.hand[i]
		if id == "":
			draw_rect(r, Color(0, 0, 0, 0.4))
			draw_rect(r, UiTheme.COL_LINE, false, 1.0)
			if _card_used[i] > 0.0:  # 방금 쓴 칸: 하얀 잔상이 위로 날아가며 사라진다
				var k: float = _card_used[i] / 0.25
				draw_rect(Rect2(r.position + Vector2(0, -(1.0 - k) * 14.0), r.size), Color(1, 1, 1, 0.6 * k))
			continue
		if _card_pop[i] > 0.0:
			r = r.grow(3.0 * _card_pop[i] / 0.18)
		var ok := h.can_play(i)
		var col := Cards.color_of(id)
		draw_rect(r, col if ok else col.darkened(0.6))
		draw_rect(r, Color("#f2d060") if ok else UiTheme.COL_LINE, false, 1.0)
		var cost := int(Cards.get_def(id)["cost"])
		draw_circle(r.position + Vector2(7, 7), 5.5, Color(0, 0, 0, 0.7))
		_text(r.position + Vector2(2, 11), str(cost), Color("#f2d060"), HORIZONTAL_ALIGNMENT_CENTER, 10)
		var ident := Cards.is_identity(id)
		if ident:  # 인격 카드: 금빛 안쪽 테두리 + 별
			draw_rect(r.grow(-2.0), Color(1, 0.85, 0.5, 0.55 + 0.25 * sin(Time.get_ticks_msec() / 200.0)), false, 1.0)
		_text(r.position + Vector2(0, r.size.y - 4), Cards.short_of(id) + ("★" if ident else ""), UiTheme.COL_TEXT if ok else UiTheme.COL_DIM, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		_text(r.position + Vector2(r.size.x - 9, 11), "ZXC"[i], UiTheme.COL_DIM)


func _draw_quickslots() -> void:
	var ids := _quickslot_ids()
	for i in _qs_rects.size():
		var r := _qs_rects[i]
		draw_rect(r, Color(0, 0, 0, 0.5))
		draw_rect(r, UiTheme.COL_LINE, false, 1.0)
		if i < ids.size():
			var id: String = ids[i]
			draw_texture_rect(PlaceholderArt.item_icon(id), Rect2(r.position + Vector2(6, 4), Vector2(12, 12)), false)
			_text(r.position + Vector2(0, r.size.y - 1), str(player.inventory.count_of(id)), UiTheme.COL_TEXT, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 2)
		_text(r.position + Vector2(2, 9), str(i + 1), UiTheme.COL_DIM)
	var first := _qs_rects[0]
