class_name BackstreetMap
extends Node2D
## 뒷골목 외곽 구역 맵 (2단계 프로토타입, 게임 오리지널 구역 배치).
## 지형 파괴 없음. 건물·소품·전봇대는 고정 장애물이다.
## 바닥은 타일맵, 건물·소품·전봇대는 World(y 정렬)에 넣어 캐릭터와 앞뒤가 맞게 그린다.
## 거울 던전(4단계)도 방마다 이 생성기로 새 구역을 만든다 (층·갈림길 구조는 MirrorDungeon).
## theme 로 스테이지 배경을 바꾼다: backstreet(뒷골목) / facility(D-02 지부) / split(왼쪽 흑단 숲 + 오른쪽 종말 폐허) / golden(거짓 사과 숲).
## 배치 규칙은 같고 바닥·장애물·소품 그림과 장식만 다르다.

const TILE := 16
const W := 60
const H := 40
const TOP_ROW := 3  ## 맨 위 줄 건물(거리를 따라 늘어선 판잣집) 깊이

enum Cell { FLOOR, WALL, CRATE }

const PROP_KINDS := ["trash", "trash", "trash", "dumpster", "cart", "tires", "planks", "crate", "crate", "hydrant"]

var grid: Array = []  # grid[y][x] = Cell
var spawn_cell := Vector2i(5, 20)
var theme := "backstreet"
var landmark := Rect2i()  ## golden: 거대한 황금 사과 자리
var tilemap: TileMapLayer
var buildings: Array = []  ## {rect: Rect2i, style: int, seed: int}
var props: Array = []  ## {cell: Vector2i, kind: String, variant: int}
var poles: Array = []  ## {cell: Vector2i, lamp: bool}
var puddles: Array = []  ## [center: Vector2, blobs: Array[[offset, rx, ry]]]
var _floor_cells: Array[Vector2i] = []
var _floor_tiles: Dictionary = {}  ## Vector2i → BackstreetArt.Tile
var _shadow_layer: Node2D


func _init() -> void:
	add_to_group("level_map")


## 맵 밖이나 벽 속에 들어간 좌표를 가장 가까운 바닥 칸 중심으로 돌려놓을 때 쓴다.
func nearest_floor_position(p: Vector2) -> Vector2:
	var best := spawn_position()
	var best_d := INF
	for c: Vector2i in _floor_cells:
		var d := cell_to_world(c).distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = cell_to_world(c)
	return best


func cell_at(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func build(seed_value: int, theme_name: String = "backstreet") -> void:
	theme = theme_name
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_generate(rng)
	_build_tilemap()
	_build_ground_decor()
	current = self
	_flow_goal = Vector2i(-9999, -9999)


# ───────────────────────── 길찾기 (게임 오리지널, 사용자 요청) ─────────────────────────
# 흐름장: 목표 칸(단테)에서 바닥 칸으로 너비 우선 탐색해 칸마다 '목표까지 걸음 수'를 적어 둔다.
# 목표가 다른 칸으로 옮겼을 때만 다시 계산하고, 모든 적이 같은 지도를 함께 쓴다.
# 8방향 (대각선은 양옆 두 칸이 모두 바닥일 때만: 벽 모서리를 깎지 않게).
static var current: BackstreetMap = null  ## 지금 쓰는 맵 (적이 길찾기에 쓴다)
var _flow := PackedInt32Array()
var _flow_goal := Vector2i(-9999, -9999)
const _DIRS8 := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
var flow_builds := 0  ## 테스트용: 흐름장을 다시 만든 횟수


func _ensure_flow(goal: Vector2i) -> void:
	if goal == _flow_goal and _flow.size() == W * H:
		return
	_flow_goal = goal
	flow_builds += 1
	_flow.resize(W * H)
	_flow.fill(-1)
	if not is_floor(goal):
		return
	var q: Array[Vector2i] = [goal]
	_flow[goal.y * W + goal.x] = 0
	var head := 0
	while head < q.size():
		var c: Vector2i = q[head]
		head += 1
		var dc := _flow[c.y * W + c.x]
		for d: Vector2i in _DIRS8:
			var n := c + d
			if not is_floor(n) or _flow[n.y * W + n.x] >= 0:
				continue
			if d.x != 0 and d.y != 0 and not (is_floor(Vector2i(c.x + d.x, c.y)) and is_floor(Vector2i(c.x, c.y + d.y))):
				continue
			_flow[n.y * W + n.x] = dc + 1
			q.append(n)


## from 에서 goal 쪽으로 벽을 돌아가는 다음 걸음의 지점 (월드 좌표). 길이 없으면 Vector2.INF.
func path_step(from: Vector2, goal: Vector2) -> Vector2:
	var gc := cell_at(goal)
	if not is_floor(gc):
		return Vector2.INF
	_ensure_flow(gc)
	var c := cell_at(from)
	if not is_floor(c):  # 벽에 살짝 걸친 경우: 가장 가까운 이웃 바닥 칸에서 시작
		var best_n := Vector2i(-1, -1)
		var best_v := 1 << 30
		for d: Vector2i in _DIRS8:
			var n := c + d
			if is_floor(n) and _flow[n.y * W + n.x] >= 0 and _flow[n.y * W + n.x] < best_v:
				best_v = _flow[n.y * W + n.x]
				best_n = n
		return cell_to_world(best_n) if best_n.x >= 0 else Vector2.INF
	var here := _flow[c.y * W + c.x]
	if here < 0:
		return Vector2.INF
	if here == 0:
		return goal
	var best := c
	var bv := here
	for d: Vector2i in _DIRS8:
		var n := c + d
		if not is_floor(n):
			continue
		if d.x != 0 and d.y != 0 and not (is_floor(Vector2i(c.x + d.x, c.y)) and is_floor(Vector2i(c.x, c.y + d.y))):
			continue
		var v := _flow[n.y * W + n.x]
		if v >= 0 and v < bv:
			bv = v
			best = n
	return cell_to_world(best)


## 두 점 사이가 바닥으로만 이어져 있나 (반지름 r 만큼 양옆도 확인). 길찾기를 쓸지 정할 때.
func clear_line(a: Vector2, b: Vector2, r: float = 0.0) -> bool:
	var d := b - a
	var n := maxi(1, int(d.length() / (TILE * 0.5)))
	var side := d.normalized().orthogonal() * r if d.length() > 0.01 else Vector2.ZERO
	for i in n + 1:
		var p := a + d * (float(i) / n)
		if not is_floor(cell_at(p)) or (r > 0.0 and (not is_floor(cell_at(p + side)) or not is_floor(cell_at(p - side)))):
			return false
	return true


# ───────────────────────── 생성 ─────────────────────────

## 칸이 속한 그림 테마. split 은 왼쪽 절반이 흑단 숲(forest), 오른쪽이 종말 폐허(ruins).
func theme_at(cx: int) -> String:
	if theme == "split":
		return "forest" if cx < W / 2 else "ruins"
	return theme


func _block_limit() -> int:
	match theme:
		"backstreet": return 20
		"facility": return 18
		"split": return 14
	if Stage2Art.has(theme):
		return Stage2Art.block_limit(theme)
	return 11


func _prop_kinds(cx: int) -> Array:
	var t := theme_at(cx)
	return PROP_KINDS if t == "backstreet" else StageArt.prop_kinds(t)

func _generate(rng: RandomNumberGenerator) -> void:
	grid.clear()
	buildings.clear()
	props.clear()
	poles.clear()
	puddles.clear()
	landmark = Rect2i()
	spawn_cell = Vector2i(5, 20)
	if theme == "bus":
		_generate_bus()
		return
	for y in H:
		var row: Array = []
		for x in W:
			var edge := x == 0 or y < TOP_ROW or x == W - 1 or y == H - 1
			row.append(Cell.WALL if edge else Cell.FLOOR)
		grid.append(row)
	# 맨 위: 거리를 따라 늘어선 건물들
	var x := 0
	while x < W:
		var bw := mini(rng.randi_range(4, 8), W - x)
		buildings.append({"rect": Rect2i(x, 0, bw, TOP_ROW), "style": rng.randi_range(0, 2), "seed": rng.randi()})
		x += bw
	# 구역 안의 판잣집 블록 (골목 폭 2칸 이상 확보)
	var placed: Array[Rect2i] = []
	landmark = Rect2i()
	if theme == "golden":  # 숲 한가운데 뿌리 위의 거대한 황금 사과
		landmark = Rect2i(Vector2i(W / 2 - StageArt.LANDMARK_CELLS.x / 2, H / 2 - 1), StageArt.LANDMARK_CELLS)
		placed.append(landmark)
		for yy in range(landmark.position.y, landmark.end.y):
			for xx in range(landmark.position.x, landmark.end.x):
				grid[yy][xx] = Cell.WALL
	for i in 120:
		if placed.size() >= _block_limit():
			break
		var bw := rng.randi_range(4, 8)
		var bh := rng.randi_range(2, 4)
		var r := Rect2i(rng.randi_range(2, W - bw - 2), rng.randi_range(TOP_ROW + 3, H - bh - 2), bw, bh)
		if _near_spawn(r.position.x, r.position.y, bw, bh):
			continue
		var ok := true
		for o: Rect2i in placed:
			if o.grow(2).intersects(r):  # 골목 폭 2칸
				ok = false
				break
		if not ok:
			continue
		placed.append(r)
		buildings.append({"rect": r, "style": rng.randi_range(0, 2), "seed": rng.randi()})
		for yy in range(r.position.y, r.end.y):
			for xx in range(r.position.x, r.end.x):
				grid[yy][xx] = Cell.WALL
	# 전봇대: 맨 위 거리를 따라 일정 간격 + 판잣집 모퉁이 근처
	var px := rng.randi_range(3, 6)
	while px < W - 2 and theme == "backstreet":
		_try_pole(Vector2i(px, TOP_ROW + 1), rng.randf() < 0.5)
		px += rng.randi_range(7, 10)
	for r: Rect2i in placed:
		if theme == "backstreet" and rng.randf() < 0.75:
			_try_pole(Vector2i(r.end.x if rng.randf() < 0.5 else r.position.x - 1, r.end.y), rng.randf() < 0.45)
	# 소품: 건물 앞이나 벽에 붙여 둔다 (쓰레기 더미, 쓰레기통, 수레, 타이어, 판자, 상자, 소화전)
	for b: Dictionary in buildings:
		var r: Rect2i = b["rect"]
		var n := rng.randi_range(1, 3)
		var hydrant_used := false
		for k in n:
			var kinds := _prop_kinds(r.position.x)
			var kind: String = kinds[rng.randi() % kinds.size()]
			if kind == "hydrant":
				if hydrant_used:
					kind = "trash"
				hydrant_used = true
			var c := Vector2i(rng.randi_range(r.position.x, r.end.x - 1), r.end.y)
			_try_prop(c, kind, rng.randi_range(0, 3))
	for i in 14 if theme == "backstreet" else 24:
		var c := Vector2i(rng.randi_range(2, W - 3), rng.randi_range(TOP_ROW + 1, H - 3))
		var kinds := _prop_kinds(c.x)
		_try_prop(c, kinds[rng.randi() % kinds.size()], rng.randi_range(0, 3))
	# 시작 지점에서 닿지 않는 바닥은 잔해로 막는다 (적이 갇히지 않도록)
	var reach := _flood(spawn_cell)
	_floor_cells.clear()
	_floor_tiles.clear()
	for y in H:
		for xx in W:
			if grid[y][xx] == Cell.FLOOR:
				if reach.has(Vector2i(xx, y)):
					_floor_cells.append(Vector2i(xx, y))
				else:
					grid[y][xx] = Cell.WALL
					_floor_tiles[Vector2i(xx, y)] = BackstreetArt.Tile.RUBBLE
	# 바닥 무늬: 대부분 아스팔트, 가끔 금·웅덩이·쓰레기·맨홀, 맨 위 거리에는 차선
	for c: Vector2i in _floor_cells:
		var t: int = [BackstreetArt.Tile.ASPHALT, BackstreetArt.Tile.ASPHALT_B, BackstreetArt.Tile.ASPHALT_C][rng.randi() % 3]
		var roll := rng.randf()
		var ov := Stage3Art.floor_override(theme, c, W, H, TOP_ROW) if Stage3Art.has(theme) else -1
		if ov >= 0:
			t = ov
		elif theme == "backstreet" and c.y == TOP_ROW + 2 and c.x % 4 < 2:
			t = BackstreetArt.Tile.ROAD_LINE
		elif roll < 0.05:
			t = BackstreetArt.Tile.CRACK
		elif roll < 0.085:
			t = BackstreetArt.Tile.DEBRIS
		elif roll < 0.089:
			t = BackstreetArt.Tile.MANHOLE
		_floor_tiles[c] = t
	# 물웅덩이: 크기·모양이 제각각인 타원 몇 개를 겹쳐 바닥 위에 그린다
	# backstreet: 빗물, facility: 초록 점액, split 오른쪽(종말 폐허): 붉은 웅덩이, 숲: 없음
	puddles.clear()
	for i in 26:
		var c: Vector2i = _floor_cells[rng.randi_range(0, _floor_cells.size() - 1)]
		if _puddle_kind(c.x) == "":
			continue
		var blobs: Array = []
		for k in rng.randi_range(2, 4):
			blobs.append([Vector2(rng.randf_range(-10, 10), rng.randf_range(-3, 3)), rng.randf_range(5, 12), rng.randf_range(2.5, 4.5)])
		puddles.append([cell_to_world(c), blobs])


## 메피스토펠레스(버스) 내부: 고정 배치. 뒷벽(창·손잡이), 붉은 좌석, 기둥, 운전석, 왼쪽 붉은 문.
const BUS_ROOM := Rect2i(8, 17, 44, 7)
const BUS_VERGILIUS := Vector2i(30, 21)
const BUS_CHARON := Vector2i(47, 20)
const BUS_WORKBENCH := Vector2i(24, 22)  ## 제작대 (4단계, 게임 오리지널 설정)
const BUS_DECK_DESK := Vector2i(18, 22)  ## 도상구축 책상 (게임 오리지널 설정)
const BUS_MIRROR_SHOP := Vector2i(36, 22)  ## 거울 상점 거울 (게임 오리지널 설정)


func _generate_bus() -> void:
	for y in H:
		var row: Array = []
		for x in W:
			row.append(Cell.FLOOR if BUS_ROOM.has_point(Vector2i(x, y)) else Cell.WALL)
		grid.append(row)
	buildings.append({"rect": Rect2i(BUS_ROOM.position.x, BUS_ROOM.position.y - 3, BUS_ROOM.size.x, 3), "style": 0, "seed": 4242})
	spawn_cell = Vector2i(12, 21)
	var y0 := BUS_ROOM.position.y
	for p: Array in [["red_door", 8], ["seat_long", 10], ["seat_long", 14], ["bus_pole", 18], ["seat", 21], ["seat", 23], ["seat_long", 26], ["bus_pole", 30], ["seat", 33], ["seat", 35], ["seat_long", 38], ["bus_pole", 42], ["console", 48]]:
		_force_prop(Vector2i(p[1], y0), p[0])
	_force_prop(Vector2i(20, 22), "bus_pole")
	_force_prop(Vector2i(40, 22), "bus_pole")
	_floor_cells.clear()
	_floor_tiles.clear()
	for y in H:
		for x in W:
			if grid[y][x] == Cell.FLOOR:
				_floor_cells.append(Vector2i(x, y))
				_floor_tiles[Vector2i(x, y)] = [BackstreetArt.Tile.ASPHALT, BackstreetArt.Tile.ASPHALT_B, BackstreetArt.Tile.ASPHALT_C][(x * 7 + y * 3) % 3]


func _force_prop(c: Vector2i, kind: String) -> void:
	for k in BackstreetArt.prop_cells(kind):
		grid[c.y][c.x + k] = Cell.CRATE
	props.append({"cell": c, "kind": kind, "variant": 0})


func _free_cell(c: Vector2i) -> bool:
	return c.x > 0 and c.y >= TOP_ROW and c.x < W - 1 and c.y < H - 1 and grid[c.y][c.x] == Cell.FLOOR and not _near_spawn(c.x, c.y, 1, 1)


func _try_pole(c: Vector2i, lamp: bool) -> void:
	if not _free_cell(c):
		return
	grid[c.y][c.x] = Cell.CRATE
	poles.append({"cell": c, "lamp": lamp})


func _try_prop(c: Vector2i, kind: String, variant: int) -> void:
	var cells := BackstreetArt.prop_cells(kind)
	for k in cells:
		if not _free_cell(c + Vector2i(k, 0)):
			return
	for k in cells:
		grid[c.y][c.x + k] = Cell.CRATE
	props.append({"cell": c, "kind": kind, "variant": variant})


func _near_spawn(x: int, y: int, w: int, h: int) -> bool:
	var r := Rect2i(spawn_cell - Vector2i(3, 3), Vector2i(7, 7))
	return r.intersects(Rect2i(x, y, w, h))


func _flood(start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var stack: Array[Vector2i] = [start]
	while not stack.is_empty():
		var c: Vector2i = stack.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if n.x < 0 or n.y < 0 or n.x >= W or n.y >= H:
				continue
			if seen.has(n) or grid[n.y][n.x] != Cell.FLOOR:
				continue
			seen[n] = true
			stack.append(n)
	return seen


# ───────────────────────── 그리기 ─────────────────────────

func _build_tilemap() -> void:
	if tilemap:
		tilemap.queue_free()
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	var src := TileSetAtlasSource.new()
	src.texture = _atlas()
	src.texture_region_size = Vector2i(TILE, TILE)
	var sid := ts.add_source(src)
	var n_themes := _atlas_themes().size()
	for i in BackstreetArt.TILE_COUNT * n_themes:
		src.create_tile(Vector2i(i, 0))
	var half := TILE * 0.5
	var square := PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
	for th in n_themes:
		for i in [BackstreetArt.Tile.RUBBLE, BackstreetArt.Tile.FENCE, BackstreetArt.Tile.ASPHALT_SOLID]:
			var td := src.get_tile_data(Vector2i(i + th * BackstreetArt.TILE_COUNT, 0), 0)
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, square)
	tilemap = TileMapLayer.new()
	tilemap.tile_set = ts
	add_child(tilemap)
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			var t: int
			match grid[y][x]:
				Cell.FLOOR:
					t = _floor_tiles.get(c, BackstreetArt.Tile.ASPHALT)
				Cell.CRATE:
					t = BackstreetArt.Tile.ASPHALT_SOLID
				_:
					# 건물 밑은 건물 그림이 덮는다. 바깥 테두리는 함석 담장, 막힌 바닥은 잔해.
					t = _floor_tiles.get(c, BackstreetArt.Tile.FENCE)
			tilemap.set_cell(c, sid, Vector2i(t + _tile_offset(x), 0))


func _puddle_kind(cx: int) -> String:
	match theme_at(cx):
		"backstreet": return "water"
		"facility": return "slime"
		"ruins": return "blood"
		"alley10": return "water"
	return ""


## 타일 아틀라스: split 은 두 테마를 이어 붙인다 (오른쪽 절반은 번호 + TILE_COUNT).
func _atlas_themes() -> Array:
	return ["forest", "ruins"] if theme == "split" else [theme]


func _atlas() -> Texture2D:
	var ts := _atlas_themes()
	if ts.size() == 1:
		return BackstreetArt.tileset() if theme == "backstreet" else StageArt.tileset(theme)
	var n := BackstreetArt.TILE_COUNT * TILE
	var img := Image.create(n * ts.size(), TILE, false, Image.FORMAT_RGBA8)
	for i in ts.size():
		var part := StageArt.tileset(ts[i]).get_image()
		part.convert(Image.FORMAT_RGBA8)
		img.blit_rect(part, Rect2i(0, 0, n, TILE), Vector2i(n * i, 0))
	return ImageTexture.create_from_image(img)


func _tile_offset(cx: int) -> int:
	return BackstreetArt.TILE_COUNT if theme == "split" and cx >= W / 2 else 0


## 바닥 위, 캐릭터 아래에 그리는 것: 건물·소품 그림자, 가로등과 창에서 떨어지는 빛.
func _build_ground_decor() -> void:
	if _shadow_layer:
		_shadow_layer.queue_free()
	_shadow_layer = Node2D.new()
	_shadow_layer.name = "GroundDecor"
	add_child(_shadow_layer)
	_shadow_layer.draw.connect(_draw_shadows)
	_shadow_layer.queue_redraw()
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for p: Dictionary in poles:
		if p["lamp"]:
			var g := Sprite2D.new()
			g.texture = BackstreetArt.glow()
			g.material = add_mat
			g.position = cell_to_world(p["cell"]) + Vector2(10, 4)
			g.scale = Vector2(2.6, 1.6)
			g.modulate = Color(0.9, 0.85, 0.6, 0.22)
			_shadow_layer.add_child(g)
			# 6단계 조명: 가로등마다 실제 2D 빛 (저사양 옵션이면 꺼짐)
			var l := Gfx.make_light(Color("#ffe2a0"), 0.75, 0.9)
			l.position = cell_to_world(p["cell"]) + Vector2(10, 0)
			_shadow_layer.add_child(l)
	# 버스: 창으로 들어온 햇빛이 바닥에 비스듬히 떨어진다
	if theme == "bus":
		for x in range(BUS_ROOM.position.x * TILE + 12, BUS_ROOM.end.x * TILE - 20, 56):
			var g := Sprite2D.new()
			g.texture = BackstreetArt.glow()
			g.material = add_mat
			g.position = Vector2(x + 18, (BUS_ROOM.position.y + 3) * TILE)
			g.scale = Vector2(1.4, 2.6)
			g.skew = 0.5
			g.modulate = Color(1.0, 0.82, 0.55, 0.30)
			_shadow_layer.add_child(g)
	# 테마 바닥 빛: 점액·버섯·핏빛이 은은하게 번진다
	if theme != "backstreet" and theme != "bus":
		for pd: Array in puddles:
			var kind := _puddle_kind(int((pd[0] as Vector2).x / TILE))
			if kind == "water":
				continue
			var g := Sprite2D.new()
			g.texture = BackstreetArt.glow()
			g.material = add_mat
			g.position = pd[0]
			g.scale = Vector2(1.6, 0.9)
			g.modulate = Color(StageArt.glow_color("facility" if kind == "slime" else "ruins"), 0.16)
			_shadow_layer.add_child(g)
		for c: Vector2i in _floor_tiles:
			if _floor_tiles[c] == BackstreetArt.Tile.MANHOLE and theme_at(c.x) != "facility":
				var g := Sprite2D.new()
				g.texture = BackstreetArt.glow()
				g.material = add_mat
				g.position = cell_to_world(c)
				g.scale = Vector2(1.2, 0.9)
				g.modulate = Color(StageArt.glow_color(theme_at(c.x)), 0.3)
				_shadow_layer.add_child(g)
		if landmark.size != Vector2i.ZERO:
			var g := Sprite2D.new()
			g.texture = BackstreetArt.glow()
			g.material = add_mat
			g.position = Vector2(landmark.get_center()) * TILE + Vector2(0, TILE)
			g.scale = Vector2(7.0, 4.0)
			g.modulate = Color(StageArt.glow_color("golden"), 0.22)
			_shadow_layer.add_child(g)


func _draw_shadows() -> void:
	# 물웅덩이 (테두리 어둡게 → 안쪽 하늘빛 → 반사 줄)
	for pd: Array in puddles:
		var pcol: Array
		match _puddle_kind(int((pd[0] as Vector2).x / TILE)):
			"slime": pcol = [Color("#1e3a1a"), Color("#3a6a2a"), Color("#8ad060")]
			"blood": pcol = [Color("#2a1010"), Color("#5a1612"), Color("#a83a30")]
			_: pcol = [Color("#2a2e33"), Color("#434e57"), Color("#62707a")]
		for pass_i in 2:
			for b: Array in pd[1]:
				var center: Vector2 = pd[0] + b[0]
				var rx: float = b[1] + (1.0 if pass_i == 0 else 0.0)
				var ry: float = b[2] + (1.0 if pass_i == 0 else 0.0)
				_shadow_layer.draw_set_transform(center, 0.0, Vector2(rx / ry, 1.0))
				_shadow_layer.draw_circle(Vector2.ZERO, ry, pcol[pass_i])
		_shadow_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var b0: Array = pd[1][0]
		var hp: Vector2 = pd[0] + b0[0] + Vector2(-b0[1] * 0.4, -1)
		_shadow_layer.draw_rect(Rect2(hp.x, hp.y, b0[1] * 0.6, 1), pcol[2])
	var sh := Color(0, 0, 0, 0.32)
	for b: Dictionary in buildings:
		var r: Rect2i = b["rect"]
		var y := float(r.end.y * TILE)
		_shadow_layer.draw_rect(Rect2(r.position.x * TILE, y, r.size.x * TILE, 4), sh)
		_shadow_layer.draw_rect(Rect2(r.position.x * TILE, y + 4, r.size.x * TILE, 3), Color(0, 0, 0, 0.14))
	for p: Dictionary in props:
		var c: Vector2i = p["cell"]
		var wpx := BackstreetArt.prop_cells(p["kind"]) * TILE
		_shadow_layer.draw_rect(Rect2(c.x * TILE + 1, c.y * TILE + 12, wpx - 2, 4), Color(0, 0, 0, 0.25))
	for p: Dictionary in poles:
		var c: Vector2i = p["cell"]
		_shadow_layer.draw_rect(Rect2(c.x * TILE + 4, c.y * TILE + 12, 9, 3), Color(0, 0, 0, 0.3))


## 건물·소품·전봇대를 y 정렬 World 에 넣는다. 전선은 wires 노드(캐릭터 위)에 넣는다.
func populate(world: Node2D, wires: WireOverlay) -> void:
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	if landmark.size != Vector2i.ZERO:
		var lt := StageArt.golden_landmark()
		var ls := Sprite2D.new()
		ls.name = "Landmark"
		ls.texture = lt
		ls.position = Vector2(landmark.get_center().x * TILE, landmark.end.y * TILE)
		ls.offset = Vector2(0, -lt.get_height() * 0.5)
		_add_deco(world, ls)
	for b: Dictionary in buildings:
		var r: Rect2i = b["rect"]
		var t := theme_at(r.position.x)
		var tex := BackstreetArt.building(r.size.x, r.size.y, b["style"], b["seed"]) if t == "backstreet" else StageArt.block(t, r.size.x, r.size.y, b["seed"])
		var s := Sprite2D.new()
		s.name = "Building"
		s.texture = tex
		s.position = Vector2(r.position.x * TILE + r.size.x * TILE * 0.5, r.end.y * TILE)
		s.offset = Vector2(0, -tex.get_height() * 0.5)
		_add_deco(world, s)
		var origin := Vector2(-tex.get_width() * 0.5, -tex.get_height())
		if t == "backstreet":  # 청록 창 불빛: 창 위에 은은한 빛
			var key := BackstreetArt.building_key(r.size.x, r.size.y, b["style"], b["seed"])
			for wr: Rect2i in BackstreetArt.building_windows(key):
				var g := Sprite2D.new()
				g.texture = BackstreetArt.glow()
				g.material = add_mat
				g.position = origin + Vector2(wr.get_center())
				g.scale = Vector2(0.9, 0.75)
				g.modulate = Color(BackstreetArt.GLOW_TEAL, 0.35)
				s.add_child(g)
		else:  # 경고등·둥근 창·나무 사이 빛
			for gl: Array in StageArt.block_glows(StageArt.block_key(t, r.size.x, r.size.y, b["seed"])):
				var g := Sprite2D.new()
				g.texture = BackstreetArt.glow()
				g.material = add_mat
				g.position = origin + (gl[0] as Vector2)
				g.scale = Vector2.ONE * float(gl[2])
				g.modulate = Color(gl[1] as Color, 0.45)
				s.add_child(g)
	for p: Dictionary in props:
		var c: Vector2i = p["cell"]
		var pt := theme_at(c.x)
		var tex := BackstreetArt.prop(p["kind"], p["variant"]) if pt == "backstreet" else StageArt.prop(pt, p["kind"], p["variant"])
		var s := Sprite2D.new()
		s.name = "Prop"
		s.texture = tex
		s.position = Vector2(c.x * TILE + BackstreetArt.prop_cells(p["kind"]) * TILE * 0.5, c.y * TILE + TILE - 1)
		s.offset = Vector2(0, -tex.get_height() * 0.5)
		_add_deco(world, s)
	var tops: Array[Vector2] = []
	for p: Dictionary in poles:
		var c: Vector2i = p["cell"]
		var tex := BackstreetArt.prop("pole_lamp" if p["lamp"] else "pole")
		var s := Sprite2D.new()
		s.name = "Pole"
		s.texture = tex
		s.position = Vector2(c.x * TILE + TILE * 0.5, c.y * TILE + TILE - 1)
		s.offset = Vector2(0, -tex.get_height() * 0.5)
		_add_deco(world, s)
		tops.append(s.position + Vector2(0, -tex.get_height() + 9))
	if wires:
		wires.set_poles(tops)


func _add_deco(world: Node2D, s: Node2D) -> void:
	s.add_to_group("map_deco")
	world.add_child(s)


func is_floor(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= W or cell.y >= H:
		return false
	return grid[cell.y][cell.x] == Cell.FLOOR


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell) * TILE + Vector2(TILE * 0.5, TILE * 0.5)


func spawn_position() -> Vector2:
	return cell_to_world(spawn_cell)


func pixel_size() -> Vector2:
	return Vector2(W * TILE, H * TILE)


func floor_count() -> int:
	return _floor_cells.size()


## 기준점에서 min_dist 이상 떨어진 무작위 바닥 위치.
## side: "" 아무 곳 / "left" 왼쪽 절반 / "right" 오른쪽 절반
func random_floor_position(rng: RandomNumberGenerator, origin: Vector2, min_dist: float, side: String = "") -> Vector2:
	for attempt in 300:
		var c: Vector2i = _floor_cells[rng.randi_range(0, _floor_cells.size() - 1)]
		if (side == "left" and c.x >= W / 2 - 2) or (side == "right" and c.x < W / 2 + 2):
			continue
		var p := cell_to_world(c)
		if p.distance_to(origin) >= min_dist:
			return p
	return cell_to_world(_floor_cells[0])
