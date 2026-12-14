extends SceneTree
## 적 그림 미리보기: 자세별 프레임을 한 장에 늘어놓아 저장한다 (게임에 넣기 전 확인용).
## 실행 예: godot --headless --script res://tests/art_preview.gd -- out.png k_extract1 k_extract2

const POSES := ["rest0", "rest1", "walk1", "raised", "swing", "swung", "hurt"]
const SCALE := 6


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0]
	var keys := args.slice(1)
	var w := EnemyArt3.W
	var h := EnemyArt3.H
	var sheet := Image.create(w * POSES.size() * SCALE, h * keys.size() * SCALE, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#5a5e66"))
	for r in keys.size():
		for c in POSES.size():
			var img := EnemyArt._paint(w, h, EnemyArt3.painter(keys[r]), POSES[c])
			if POSES[c] == "hurt":
				CharFrames._lean(img, [[0, h / 2, -2]], w)
			img.resize(w * SCALE, h * SCALE, Image.INTERPOLATE_NEAREST)
			sheet.blend_rect(img, Rect2i(0, 0, w * SCALE, h * SCALE), Vector2i(c * w * SCALE, r * h * SCALE))
	sheet.save_png(out)
	print("saved ", out)
	quit()
