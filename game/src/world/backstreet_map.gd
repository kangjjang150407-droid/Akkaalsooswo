class_name BackstreetMap
extends Node2D
## 뒷골목 외곽 구역 맵 (2단계 프로토타입).
## 지형 파괴 없음. 벽과 상자는 고정 장애물이다.
## 4단계에서 거울 던전식 층·방 구조 생성기로 교체한다.

const TILE := 16
const W := 60
const H := 40

enum Cell { FLOOR, WALL, CRATE }

var grid: Array = []  # grid[y][x] = Cell
var spawn_cell := Vector2i(5, 20)
var tilemap: TileMapLayer
var _floor_cells: Array[Vector2i] = []


func build(seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_generate(rng)
	_build_tilemap()


func _generate(rng: RandomNumberGenerator) -> void:
	grid.clear()
	for y in H:
		var row: Array = []
		for x in W:
			var edge := x == 0 or y == 0 or x == W - 1 or y == H - 1
			row.append(Cell.WALL if edge else Cell.FLOOR)
		grid.append(row)
	# 건물 블록 (벽 덩어리)
	for i in 14:
		var bw := rng.randi_range(3, 8)
		var bh := rng.randi_range(2, 5)
		var bx := rng.randi_range(2, W - bw - 2)
		var by := rng.randi_range(2, H - bh - 2)
		if _near_spawn(bx, by, bw, bh):
			continue
		for y in range(by, by + bh):
			for x in range(bx, bx + bw):
				grid[y][x] = Cell.WALL
	# 흩어진 상자
	for i in 30:
		var x := rng.randi_range(2, W - 3)
		var y := rng.randi_range(2, H - 3)
		if grid[y][x] == Cell.FLOOR and not _near_spawn(x, y, 1, 1):
			grid[y][x] = Cell.CRATE
	# 시작 지점에서 닿지 않는 바닥은 벽으로 막는다 (적이 갇히지 않도록)
	var reach := _flood(spawn_cell)
	_floor_cells.clear()
	for y in H:
		for x in W:
			if grid[y][x] == Cell.FLOOR:
				if reach.has(Vector2i(x, y)):
					_floor_cells.append(Vector2i(x, y))
				else:
					grid[y][x] = Cell.WALL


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


func _build_tilemap() -> void:
	if tilemap:
		tilemap.queue_free()
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	var src := TileSetAtlasSource.new()
	src.texture = PlaceholderArt.tileset_texture()
	src.texture_region_size = Vector2i(TILE, TILE)
	var sid := ts.add_source(src)
	for i in 3:
		src.create_tile(Vector2i(i, 0))
	var half := TILE * 0.5
	var square := PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
	for i in [1, 2]:
		var td := src.get_tile_data(Vector2i(i, 0), 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, square)
	tilemap = TileMapLayer.new()
	tilemap.tile_set = ts
	add_child(tilemap)
	for y in H:
		for x in W:
			tilemap.set_cell(Vector2i(x, y), sid, Vector2i(int(grid[y][x]), 0))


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
func random_floor_position(rng: RandomNumberGenerator, origin: Vector2, min_dist: float) -> Vector2:
	for attempt in 200:
		var c: Vector2i = _floor_cells[rng.randi_range(0, _floor_cells.size() - 1)]
		var p := cell_to_world(c)
		if p.distance_to(origin) >= min_dist:
			return p
	return cell_to_world(_floor_cells[0])
