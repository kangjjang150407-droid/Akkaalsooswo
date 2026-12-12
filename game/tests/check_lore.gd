extends SceneTree
## 로드맵 3단계 통과 기준 검사: 게임에서 쓰는 모든 콘텐츠가 출처·검증 등급 검사를 통과하는가.
## 실행: godot --headless --path game --script res://tests/check_lore.gd
## 막힌 항목(blockers)이 하나라도 있으면 종료 코드 1.


func _initialize() -> void:
	ItemDB.load_db()
	var r := LoreDB.check()
	print("== 세계관 출처·검증 등급 검사")
	for k: String in ["errors", "blockers", "warnings"]:
		print("-- %s: %d" % [k, (r[k] as Array).size()])
		for line: String in r[k]:
			print("   ", line)
	var passed: bool = (r["errors"] as Array).is_empty() and (r["blockers"] as Array).is_empty()
	print("== 3단계 기준: ", "통과" if passed else "미통과")
	quit(0 if passed else 1)
