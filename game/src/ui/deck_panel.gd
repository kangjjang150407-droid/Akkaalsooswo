class_name DeckPanel
extends Control
## 도상구축 창: 가진 카드로 덱을 짠다 (덱 20~30장, 한 카드 3장까지). 열려 있는 동안 게임은 일시정지.
## 버스 안 도상구축 책상에서 연다. 창 구성·규칙은 게임 오리지널.

signal closed

var player: Dante
var _title: Label
var _msg: Label
var _rows: VBoxContainer
var _row_labels := {}   ## id → [count Label, minus Button, plus Button]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	panel.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	_title = Label.new()
	_title.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	head.add_child(_btn("자동 채우기", 76, auto_fill))
	head.add_child(_btn("기본 덱", 56, reset_to_starter))
	head.add_child(_btn("닫기", 44, try_close))
	_msg = Label.new()
	_msg.add_theme_color_override("font_color", UiTheme.COL_DIM)
	vb.add_child(_msg)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(560, 250)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 2)
	scroll.add_child(_rows)
	for id: String in Cards.ORDER:
		_rows.add_child(_make_row(id))
	for id: String in Cards.IDENTITY_ORDER:  # 인격 카드: 얻은 것만 보인다
		var row := _make_row(id)
		row.name = id
		_rows.add_child(row)


func _btn(text_value: String, w: float, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text_value
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, 22)
	b.pressed.connect(cb)
	return b


func _make_row(id: String) -> Control:
	var d := Cards.get_def(id)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var sw := ColorRect.new()
	sw.color = Cards.color_of(id)
	sw.custom_minimum_size = Vector2(8, 30)
	row.add_child(sw)
	var face := TextureRect.new()  # 6단계 UI: 수감자 그림 (임시 픽셀 아트)
	face.texture = _portrait(str(d["sinner"]), id if Cards.is_identity(id) else "")
	face.custom_minimum_size = Vector2(26, 30)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(face)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.custom_minimum_size = Vector2(380, 0)
	var name_l := Label.new()
	name_l.text = "[빛 %d] %s%s · %s" % [int(d["cost"]), "★ " if Cards.is_identity(id) else "", Cards.sinner_of(id), Cards.name_of(id)]
	if Cards.is_identity(id):
		name_l.add_theme_color_override("font_color", Color("#f2d060"))
	info.add_child(name_l)
	var desc := Label.new()
	desc.text = str(d["desc"])
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # 긴 설명(인격 카드)은 줄을 바꿔 창이 넓어지지 않게
	desc.custom_minimum_size = Vector2(380, 0)
	name_l.clip_text = true
	name_l.custom_minimum_size = Vector2(380, 0)
	desc.add_theme_color_override("font_color", UiTheme.COL_DIM)
	info.add_child(desc)
	row.add_child(info)
	var minus := _btn("-", 26, func() -> void: change(id, -1))
	var count := Label.new()
	count.custom_minimum_size = Vector2(70, 0)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var plus := _btn("+", 26, func() -> void: change(id, 1))
	row.add_child(minus)
	row.add_child(count)
	row.add_child(plus)
	_row_labels[id] = [count, minus, plus, desc]
	return row


## 수감자 서 있는 그림을 빈 여백 없이 잘라 작은 초상으로 쓴다 (무기 포함 전신).
static func _portrait(key: String, identity := "") -> Texture2D:
	var tex := IdentityArt.pose_texture(identity, "idle") if identity != "" else SinnerArt.pose_texture(key, "idle")
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(tex.get_image().get_used_rect())
	return at


func bind(p: Dante) -> void:
	player = p


func open() -> void:
	visible = true
	_msg.text = "카드를 넣고 빼서 덱을 짭니다. 덱 %d~%d장, 같은 카드는 %d장까지." % [Cards.DECK_MIN, Cards.DECK_MAX, Cards.COPY_MAX]
	_refresh()


## 덱에 id 를 n 장(+1/-1) 넣거나 뺀다. 바뀌면 true.
func change(id: String, n: int) -> bool:
	var inv := player.inventory
	if n > 0:
		if not Cards.can_add(inv.deck, inv.cards_owned, id):
			_msg.text = "더 넣을 수 없습니다." if Cards.deck_size(inv.deck) < Cards.DECK_MAX else "덱이 가득 찼습니다 (%d장)." % Cards.DECK_MAX
			return false
		inv.deck[id] = int(inv.deck.get(id, 0)) + 1
	else:
		if int(inv.deck.get(id, 0)) <= 0:
			return false
		inv.deck[id] = int(inv.deck[id]) - 1
		if inv.deck[id] == 0:
			inv.deck.erase(id)
	_refresh()
	return true


func reset_to_starter() -> void:
	player.inventory.deck = Cards.starter_deck()
	_msg.text = "기본 덱(카드마다 2장)으로 되돌렸습니다."
	_refresh()


## 덱 자동 채우기 (사용자 요청): 가진 카드 중 등급이 높은 순서(3성 인격 → 2성 인격 → 기본 카드)로
## 카드마다 3장(가진 만큼)씩 넣어 덱 30장까지 채운다. 같은 등급 안에서는 카드 목록 순서. (순서 규칙은 게임 오리지널)
static func auto_deck(owned: Dictionary) -> Dictionary:
	var order: Array = []
	for stars: int in [3, 2]:
		for id: String in Cards.IDENTITY_ORDER:
			if MirrorShop.stars_of(id) == stars:
				order.append(id)
	order.append_array(Cards.ORDER)
	var deck := {}
	var n := 0
	for id: String in order:
		var k := mini(mini(Cards.COPY_MAX, int(owned.get(id, 0))), Cards.DECK_MAX - n)
		if k > 0:
			deck[id] = k
			n += k
		if n >= Cards.DECK_MAX:
			break
	return deck


func auto_fill() -> void:
	var inv := player.inventory
	inv.deck = auto_deck(inv.cards_owned)
	var n := Cards.deck_size(inv.deck)
	_msg.text = "등급이 높은 카드부터 덱을 채웠습니다 (%d장)." % n if n >= Cards.DECK_MIN else "가진 카드가 모자라 %d장만 넣었습니다." % n
	_refresh()


## 덱이 규칙에 맞을 때만 닫는다. 닫으면 손패를 새 덱으로 다시 뽑는다.
func try_close() -> bool:
	var err := Cards.validate(player.inventory.deck, player.inventory.cards_owned)
	if err != "":
		_msg.text = err
		return false
	player.reset_cards()
	closed.emit()
	return true


func _refresh() -> void:
	var inv := player.inventory
	var n := Cards.deck_size(inv.deck)
	_title.text = "도상구축 — 덱 %d장 (%d~%d)" % [n, Cards.DECK_MIN, Cards.DECK_MAX]
	_title.add_theme_color_override("font_color", UiTheme.COL_ACCENT if Cards.validate(inv.deck, inv.cards_owned) == "" else Color("#e07060"))
	for id: String in _row_labels:
		var arr: Array = _row_labels[id]
		if Cards.is_identity(id):
			(arr[0] as Label).get_parent().visible = int(inv.cards_owned.get(id, 0)) > 0
		(arr[0] as Label).text = "덱 %d / 소지 %d" % [int(inv.deck.get(id, 0)), int(inv.cards_owned.get(id, 0))]
		(arr[1] as Button).disabled = int(inv.deck.get(id, 0)) == 0
		(arr[2] as Button).disabled = not Cards.can_add(inv.deck, inv.cards_owned, id)
		(arr[3] as Label).text = str(Cards.effective_def(id, inv.deck)["desc"])  # 처단을 넣으면 자멸적 정화 설명이 바뀐다


func deck_text() -> String:
	return _title.text


func message() -> String:
	return _msg.text
