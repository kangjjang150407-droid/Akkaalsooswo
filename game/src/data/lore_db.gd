class_name LoreDB
extends RefCounted
## 세계관 데이터베이스(src/data/lore.json)와 출처·검증 등급 검사 (로드맵 3단계 통과 기준).
## 게임 화면에는 등급을 표시하지 않는다. 검사는 테스트(run_tests)에서 돈다.

const PATH := "res://src/data/lore.json"
const GRADES := ["확인", "검증 필요", "게임 오리지널"]
const SOURCE_TYPES := ["원작", "사용자 제공", "게임 오리지널", "설계 문서"]
const CATEGORIES := ["regions", "factions", "enemies", "abnormalities", "characters", "mechanics"]

static var _data: Dictionary = {}


static func load_db() -> bool:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	_data = data if typeof(data) == TYPE_DICTIONARY else {}
	return not _data.is_empty()


static func entry(category: String, id: String) -> Dictionary:
	if _data.is_empty():
		load_db()
	for e: Dictionary in _data.get(category, []):
		if e.get("id", "") == id:
			return e
	return {}


## 게임이 실제로 쓰는 콘텐츠 id 목록 (category → ids).
static func used_content() -> Dictionary:
	var enemies: Array = []
	var abnormalities: Array = []
	for k: String in EnemyDB.DEFS:
		if EnemyDB.DEFS[k].get("faction", "") == "abnormality":
			abnormalities.append(k)
		else:
			enemies.append(k)
	var regions: Array = []
	for st: Dictionary in preload("res://src/core/main.gd").STAGES + preload("res://src/core/main.gd").LIBRARY:
		for r: String in st["regions"]:
			if not regions.has(r):
				regions.append(r)
	return {
		"enemies": enemies,
		"abnormalities": abnormalities,
		"characters": ["dante"] + Dante.SUMMONS + ["vergilius", "charon"],
		"regions": regions + ["mephistopheles"],
		"mechanics": ["stage_1", "stage_2", "stage_3", "stage2_abilities", "sp_damage", "admin_items", "crafting", "mirror_dungeon", "ego_gifts", "stagger", "ego_crow_eye_view", "ego_representation_emitter", "ego_la_sangre_de_sancho", "ego_samra_yeomsang", "ego_chains_of_others", "ego_heohwangyeong", "ego_bodysack", "ego_snagharpoon", "ego_what_is_cast", "ego_branch_of_knowledge", "ego_to_pathos_mathos", "ego_suddenly_one_day", "sinner_card_skill_vfx", "ego_fourth_match_flame", "ego_fourth_match_flame_ryoshu", "ego_screwloose_wallop", "ego_rime_shank", "ego_ebony_stem", "ego_legerdemain", "ego_sunshower", "ego_sunshower_outis", "ego_fourth_match_flame_rodya", "ego_fluid_sac", "ego_pink_desire", "ego_dimension_ripper", "ego_soda", "mirror_shop", "currency_lunacy", "id_ro_rose", "id_ys_camellia", "id_me_rose", "id_dq_south", "id_dq_w", "id_is_lccb", "id_ro_lccb", "id_is_slosh", "id_is_reindeer", "id_is_south", "id_is_rio", "id_ys_seven", "id_ys_w", "id_fa_seven", "id_fa_w", "id_fa_zwei", "id_hl_kcorp", "id_hl_kurokumo", "id_hl_liu", "id_hl_w", "id_hl_dieci", "ebony_brooch", "trapped_maggots", "bio_venom_vial", "green_larva", "gaze", "awe", "hardship", "burn_gifts", "burn_gifts_2", "haunted_shoes", "frozen_cry", "frost_trace", "order_made", "nail_book", "impurity", "completeness", "broken_glasses", "ginger_branch", "ginger_letter", "burning_fate", "summon_afterimage", "abnormality_no_sp", "library_preview", "ego_equip_slots", "clock_rewind", "tutorial", "identity_cards", "enemy_sp_status", "player_stagger", "icon_building", "balance_values", "checkpoint", "bus_hub", "status_effects", "status_realtime", "ego_system", "redeem_codes"],
	}


## 검사 결과: errors(데이터 형식 오류), blockers(게임에서 쓰는데 통과 못 함), warnings(통과지만 기록 보강 필요)
static func check() -> Dictionary:
	var errors: Array = []
	var blockers: Array = []
	var warnings: Array = []
	if not load_db():
		return {"errors": ["lore.json 을 읽지 못함"], "blockers": [], "warnings": []}
	# 1) 형식: 모든 항목에 id·이름·등급·출처
	for cat: String in CATEGORIES:
		for e: Dictionary in _data.get(cat, []):
			var tag := "%s/%s" % [cat, e.get("id", "?")]
			if str(e.get("id", "")) == "" or str(e.get("name", "")) == "":
				errors.append(tag + ": id·이름 없음")
			if not GRADES.has(e.get("grade", "")):
				errors.append(tag + ": 등급 없음/잘못됨")
			var sources: Array = e.get("sources", [])
			if sources.is_empty():
				errors.append(tag + ": 출처 없음")
			for s: Dictionary in sources:
				if not SOURCE_TYPES.has(s.get("type", "")):
					errors.append(tag + ": 출처 유형 잘못됨")
			if e.get("grade", "") == "확인":
				var ok := false
				for s: Dictionary in sources:
					ok = ok or s.get("type", "") in ["원작", "사용자 제공"]
				if not ok:
					errors.append(tag + ": '확인' 인데 원작·사용자 제공 출처가 없음")
				var has_chapter := false
				for s: Dictionary in sources:
					has_chapter = has_chapter or str(s.get("chapter", "")) != ""
				if not has_chapter:
					warnings.append(tag + ": 작품·챕터 기록 없음")
			for f: String in e.get("fields", {}):
				var fd: Dictionary = e["fields"][f]
				if not GRADES.has(fd.get("grade", "")) or str(fd.get("source", "")) == "":
					errors.append("%s.%s: 필드 등급·출처 없음" % [tag, f])
	# 2) 게임에서 쓰는 것은 모두 DB 에 있고 '검증 필요' 가 아니어야 한다
	var used := used_content()
	for cat: String in used:
		for id: String in used[cat]:
			var e := entry(cat, id)
			if e.is_empty():
				blockers.append("%s/%s: 데이터베이스에 없음" % [cat, id])
				continue
			if e.get("grade", "") == "검증 필요":
				blockers.append("%s/%s: 검증 필요" % [cat, id])
			for f: String in e.get("fields", {}):
				if e["fields"][f].get("grade", "") == "검증 필요":
					blockers.append("%s/%s.%s: 검증 필요" % [cat, id, f])
	# 이름이 게임 데이터와 같아야 한다 (적)
	for k: String in EnemyDB.DEFS:
		var cat := "abnormalities" if EnemyDB.DEFS[k].get("faction", "") == "abnormality" else "enemies"
		var e := entry(cat, k)
		if not e.is_empty() and e.get("name", "") != EnemyDB.DEFS[k]["name"]:
			errors.append("%s/%s: 이름 불일치 (%s ≠ %s)" % [cat, k, e["name"], EnemyDB.DEFS[k]["name"]])
	# 3) 아이템: items.json 의 lore_status
	for id: String in ItemDB._items:
		var st := str(ItemDB.get_item(id).get("lore_status", ""))
		if st == "needs_check":
			blockers.append("items/%s(%s): 검증 필요" % [id, ItemDB.display_name(id)])
		elif st == "confirmed" and str(ItemDB.get_item(id).get("lore_source", "")) == "":
			errors.append("items/%s: '확인' 인데 출처(lore_source)가 없음" % id)
		elif st not in ["original", "confirmed"]:
			errors.append("items/%s: lore_status 없음" % id)
	return {"errors": errors, "blockers": blockers, "warnings": warnings}
