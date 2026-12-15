extends SceneTree
## 인격 카드 그림 미리보기 (개발용): 포즈 4종을 가로로 이어 붙여 4배로 저장한다.
## 실행 예: godot --headless --script res://tests/identity_preview.gd -- out.png id_ry_chef id_gr_souschef


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	var ids := args.slice(1)
	var rows: Array = []
	var w := 0
	for id: String in ids:
		var row: Array = []
		for pose: String in IdentityArt.POSES:
			row.append(IdentityArt.pose_texture(id, pose).get_image())
		rows.append(row)
		w = maxi(w, (row[0] as Image).get_width() * row.size())
	var h := 0
	for row: Array in rows:
		h += (row[0] as Image).get_height()
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color("#4a4e58"))
	var y := 0
	for row: Array in rows:
		var x := 0
		for im: Image in row:
			img.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x, y))
			x += im.get_width()
		y += (row[0] as Image).get_height()
	img.resize(w * 4, h * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(out)
	print("saved ", out)
	quit()
