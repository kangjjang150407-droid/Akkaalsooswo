class_name InventoryPanel
extends Control
## 가방 팝업 (가로 2단 구조: 왼쪽 [아이템 | E.G.O] 탭 / 오른쪽 상세). 열려 있는 동안 게임은 일시정지한다.
## 모바일: E.G.O 가 늘어도 화면 밖으로 넘치지 않게 탭으로 나누고, 버튼을 손가락으로 누르기 좋게 크게 했다 (넘치면 스크롤).

signal closed

const COLS := 8
const SLOT_SIZE := 30
const EGO_BTN_H := 24     ## E.G.O 버튼 높이 (터치용)
const EGO_COLS := 3      ## E.G.O 버튼 열 수 (21개 → 7줄)
const EGO_ROWS_MAX := 10  ## 이 줄 수까지는 스크롤 없이 보인다 (30개). 더 늘면 스크롤
const TAB_H := 26

var player: Dante
var _grid: GridContainer
var _slot_buttons: Array[Button] = []
var _title: Label
var _icon: TextureRect
var _name: Label
var _meta: Label
var _desc: Label
var _use_btn: Button
var _selected := -1
var _ego_sel := ""        ## 선택한 E.G.O id (가방 칸 선택과 둘 중 하나)
var _ego_title: Label
var _ego_buttons := {}    ## E.G.O id → Button
var _tab := "items"       ## "items" / "ego"
var _tab_items: Button
var _tab_ego: Button
var _ego_scroll: ScrollContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	center.add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	panel.add_child(hb)

	# 왼쪽: 칸 그리드
	var left := VBoxContainer.new()
	hb.add_child(left)
	_title = Label.new()  # 탭 글자와 같은 내용 (탭에 표시)
	_title.visible = false
	left.add_child(_title)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 2)
	left.add_child(tabs)
	var tab_w := COLS * (SLOT_SIZE + 2) / 2 - 1
	_tab_items = Button.new()
	_tab_ego = Button.new()
	for tb: Button in [_tab_items, _tab_ego]:
		tb.focus_mode = Control.FOCUS_NONE
		tb.custom_minimum_size = Vector2(tab_w, TAB_H)
		tabs.add_child(tb)
	_tab_items.pressed.connect(func() -> void: set_tab("items"))
	_tab_ego.pressed.connect(func() -> void: set_tab("ego"))
	_grid = GridContainer.new()
	_grid.columns = COLS
	_grid.add_theme_constant_override("h_separation", 2)
	_grid.add_theme_constant_override("v_separation", 2)
	left.add_child(_grid)
	# E.G.O 장착 (최대 3개, 사용자 지정): 가진 E.G.O 목록에서 골라 장착·해제
	_ego_title = Label.new()  # 탭 글자와 같은 내용 (탭에 표시)
	_ego_title.visible = false
	left.add_child(_ego_title)
	_ego_scroll = ScrollContainer.new()
	_ego_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var rows := mini(EGO_ROWS_MAX, (Ego.SLOTS.size() + EGO_COLS - 1) / EGO_COLS)
	_ego_scroll.custom_minimum_size = Vector2(COLS * (SLOT_SIZE + 2) + 8, rows * (EGO_BTN_H + 2))
	_ego_scroll.visible = false
	left.add_child(_ego_scroll)
	var eg := GridContainer.new()
	eg.columns = EGO_COLS
	eg.add_theme_constant_override("h_separation", 2)
	eg.add_theme_constant_override("v_separation", 2)
	_ego_scroll.add_child(eg)
	for eid: String in Ego.SLOTS:
		var b := Button.new()
		b.name = "Ego_" + eid
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(COLS * (SLOT_SIZE + 2) / EGO_COLS - 2, EGO_BTN_H)
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 10)
		var eid2 := eid
		b.pressed.connect(func() -> void: _select_ego(eid2))
		eg.add_child(b)
		_ego_buttons[eid] = b

	# 오른쪽: 상세
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(170, 0)
	right.add_theme_constant_override("separation", 4)
	hb.add_child(right)
	var close := Button.new()
	close.text = "닫기"
	close.focus_mode = Control.FOCUS_NONE
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.custom_minimum_size = Vector2(52, 22)
	close.pressed.connect(func() -> void: closed.emit())
	right.add_child(close)
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(36, 36)
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	right.add_child(_icon)
	_name = Label.new()
	right.add_child(_name)
	_meta = Label.new()
	_meta.add_theme_color_override("font_color", UiTheme.COL_DIM)
	right.add_child(_meta)
	_desc = Label.new()
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.custom_minimum_size = Vector2(170, 40)
	right.add_child(_desc)
	_use_btn = Button.new()
	_use_btn.text = "사용"
	_use_btn.focus_mode = Control.FOCUS_NONE
	_use_btn.custom_minimum_size = Vector2(0, 24)
	_use_btn.pressed.connect(_use_selected)
	right.add_child(_use_btn)


func bind(p: Dante) -> void:
	player = p
	for c in _grid.get_children():
		c.queue_free()
	_slot_buttons.clear()
	for i in p.inventory.size:
		var b := Button.new()
		b.custom_minimum_size = Vector2(SLOT_SIZE, SLOT_SIZE)
		b.focus_mode = Control.FOCUS_NONE
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(3, 3)
		icon.size = Vector2(24, 24)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		b.add_child(icon)
		var count := Label.new()
		count.name = "Count"
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		count.label_settings = UiTheme.label_settings(11)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count.position = Vector2(0, 16)
		count.size = Vector2(SLOT_SIZE - 2, 12)
		b.add_child(count)
		var idx := i
		b.pressed.connect(func() -> void: _select(idx))
		_grid.add_child(b)
		_slot_buttons.append(b)
	p.inventory.changed.connect(_refresh)


func open() -> void:
	visible = true
	_refresh()


func _refresh() -> void:
	if player == null:
		return
	var inv := player.inventory
	_title.text = "가방 (%d/%d)" % [inv.used_slots(), inv.size]
	_ego_title.text = "E.G.O 장착 %d/%d" % [inv.ego_equipped_count(), Ego.EQUIP_MAX]
	_tab_items.text = _title.text
	_tab_ego.text = _ego_title.text
	_tab_items.modulate = Color(1.25, 1.15, 0.8) if _tab == "items" else Color(0.7, 0.7, 0.74)
	_tab_ego.modulate = Color(1.25, 1.15, 0.8) if _tab == "ego" else Color(0.7, 0.7, 0.74)
	_grid.visible = _tab == "items"
	_ego_scroll.visible = _tab == "ego"
	for eid: String in _ego_buttons:
		var eb: Button = _ego_buttons[eid]
		eb.visible = inv.owns_ego(eid)
		var slot := inv.ego_equipped.find(eid)
		eb.text = ("%d %s" % [slot + 1, Ego.label_of(eid)]) if slot >= 0 else Ego.label_of(eid)
		_fit_button_text(eb)
		eb.modulate = Color(1.3, 1.2, 0.8) if eid == _ego_sel else (Color(1.15, 1.0, 0.6) if slot >= 0 else Color(0.75, 0.75, 0.78))
	for i in _slot_buttons.size():
		var s: Variant = inv.slots[i]
		var b := _slot_buttons[i]
		var icon := b.get_node("Icon") as TextureRect
		var count := b.get_node("Count") as Label
		if s == null:
			icon.texture = null
			count.text = ""
		else:
			icon.texture = PlaceholderArt.item_icon(s["id"])
			count.text = Inventory.short_num(int(s["count"])) if int(s["count"]) > 1 else ""  # 저장에서 불러오면 실수(6.0)라 정수로
		b.modulate = Color(1.3, 1.2, 0.8) if i == _selected else Color(1, 1, 1)
	_show_detail()


func _select(i: int) -> void:
	_tab = "items"
	_selected = i
	_ego_sel = ""
	_refresh()


## 탭 바꾸기: "items" (가방 칸) / "ego" (E.G.O 장착). 바꾸면 선택을 풀어 상세를 비운다.
func set_tab(t: String) -> void:
	if t == _tab:
		return
	_tab = t
	_selected = -1
	_ego_sel = ""
	_refresh()


## E.G.O 버튼: 처음 누르면 선택(상세 보기), 선택된 것을 한 번 더 누르면 장착/해제 (모바일에서 손 덜 가게)
func _select_ego(id: String) -> void:
	if _tab == "ego" and _ego_sel == id and visible:
		player.inventory.toggle_ego(id)
		_refresh()
		return
	_tab = "ego"
	_ego_sel = id
	_selected = -1
	_refresh()


func _show_detail() -> void:
	if _ego_sel != "":
		var d := Ego.get_def(_ego_sel)
		var slot := player.inventory.ego_equipped.find(_ego_sel)
		_icon.texture = null
		_name.text = "E.G.O " + Ego.label_of(_ego_sel)
		_meta.text = "%s · 대기 %d초 · %s" % [Ego.SINNER_NAMES.get(str(d["sinner"]), ""), int(d["cooldown"]), ("%d번 칸 장착 중" % (slot + 1)) if slot >= 0 else "미장착"]
		_desc.text = Ego.desc_of(_ego_sel) + "\n\n장착은 최대 %d개 (이 버튼을 한 번 더 눌러도 장착·해제). 장착한 E.G.O 만 화면 버튼과 키(E·R·T)로 쓸 수 있습니다." % Ego.EQUIP_MAX
		_use_btn.text = "해제" if slot >= 0 else "장착"
		_use_btn.disabled = slot < 0 and player.inventory.ego_equipped_count() >= Ego.EQUIP_MAX
		return
	var s: Variant = null
	if _selected >= 0 and _selected < player.inventory.size:
		s = player.inventory.slots[_selected]
	if s == null:
		_icon.texture = null
		_name.text = "E.G.O 를 선택하세요" if _tab == "ego" else "칸을 선택하세요"
		_meta.text = ""
		_desc.text = ""
		_use_btn.disabled = true
		return
	var item := ItemDB.get_item(s["id"])
	_icon.texture = PlaceholderArt.item_icon(s["id"])
	_name.text = str(item.get("name", s["id"]))
	_meta.text = "%s · %d개" % [_type_name(str(item.get("type", ""))), player.inventory.count_of(s["id"])]
	_desc.text = str(item.get("description", ""))
	var is_eq: bool = item.get("type", "") == "equipment"
	if is_eq:
		var inst := {"id": s["id"], "rune": str(s.get("rune", "")), "dur": int(s.get("dur", int(item.get("durability", 0))))}
		_meta.text = "%s · %s" % ["무기" if str(item.get("slot", "")) == "weapon" else "방어구", Crafting.describe(inst)]
	_desc.text += "\n\n장착 중\n무기: %s\n방어구: %s" % [Crafting.describe(player.inventory.equipment["weapon"]), Crafting.describe(player.inventory.equipment["armor"])]
	_use_btn.text = "장착" if is_eq else "사용"
	_use_btn.disabled = (item.get("type", "") != "consumable" or item.get("revive", false)) and not is_eq  # K사 앰플은 자동으로 쓰인다


func _use_selected() -> void:
	if _ego_sel != "":
		player.inventory.toggle_ego(_ego_sel)
		_refresh()
		return
	if _selected < 0:
		return
	var s: Variant = player.inventory.slots[_selected]
	if s != null:
		if ItemDB.item_type(s["id"]) == "equipment":
			player.inventory.equip_from(_selected)
		else:
			player.use_item(s["id"])
	_refresh()


static func _type_name(t: String) -> String:
	match t:
		"currency": return "화폐"
		"material": return "재료"
		"consumable": return "소모품"
		"equipment": return "장비"
		"relic": return "획득 장비 (가방에 있으면 효과)"
		"rune": return "괴문자 (제작대에서 새김)"
	return t


## 버튼 글이 잘리지 않게: 한 줄로 들어가면 글자 크기만 줄이고 (10 → 최소 8), 안 들어가면 8 크기로 두 줄
static func _fit_button_text(b: Button) -> void:
	var f := UiTheme.font()
	var w := b.custom_minimum_size.x - 18.0  # 버튼 안쪽 여백 빼고
	var fs := 10
	while fs > 7 and f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	var two := f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if two else TextServer.AUTOWRAP_OFF
	b.clip_text = not two
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_constant_override("line_spacing", -2 if two else 0)
