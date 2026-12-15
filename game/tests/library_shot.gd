extends SceneTree
## 도서관 창 확인용 스크린샷 (개발용). 실행: xvfb-run godot --script res://tests/library_shot.gd -- out.png


func _init() -> void:
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	await process_frame
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20:
		await process_frame
	main.open_library()
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
