class_name Codes
extends RefCounted
## 쿠폰 코드 (사용자 지정). 일시정지 메뉴의 '코드 입력'에서 쓴다.
##   I♡ICB  → 광기 100 (한 번만)
##   MYCOCO → 관리자 권한: 스테이지를 깨지 않고도 일시정지 메뉴에서 골라 넘어갈 수 있다.
##            모든 아이템을 한 칸씩 가득 채워 준다 (버스·스테이지 시작 때마다 다시 채움).
## 사용 기록·관리자 권한은 user://codes.json 에 저장되어 '처음부터 다시'를 해도 유지된다.

const PATH := "user://codes.json"
const AHN_CODE := "I♡ICB"
const ADMIN_CODE := "MYCOCO"
const AHN_AMOUNT := 100

static var redeemed: Array = []
static var admin := false
static var _loaded := false


static func load_file() -> void:
	_loaded = true
	redeemed = []
	admin = false
	if not FileAccess.file_exists(PATH):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		redeemed = (d as Dictionary).get("redeemed", [])
		admin = bool((d as Dictionary).get("admin", false))


static func _save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"redeemed": redeemed, "admin": admin}))


static func is_admin() -> bool:
	if not _loaded:
		load_file()
	return admin


## 대소문자·앞뒤 공백 무시. 하트는 ♡ ♥ 둘 다 받는다.
static func normalize(code: String) -> String:
	return code.strip_edges().replace(" ", "").to_upper().replace("♥", "♡").replace("❤", "♡")


## 코드를 쓴다. 결과 문구를 돌려준다.
static func redeem(code: String, player: Dante) -> String:
	if not _loaded:
		load_file()
	var c := normalize(code)
	match c:
		AHN_CODE:
			if c in redeemed:
				return "이미 사용한 코드입니다."
			var left := player.inventory.add("ahn", AHN_AMOUNT)
			if left >= AHN_AMOUNT:
				return "가방이 가득 차서 받을 수 없습니다."
			redeemed.append(c)
			_save()
			# 쓰러져도 잃지 않게 체크포인트 가방에도 반영한다
			if Checkpoint.has():
				Checkpoint.save(Checkpoint.stage_index, player.inventory)
			return "광기 %d을(를) 받았습니다." % (AHN_AMOUNT - left)
		ADMIN_CODE:
			if admin:
				return "이미 관리자 권한이 있습니다."
			admin = true
			if not c in redeemed:
				redeemed.append(c)
			_save()
			fill_items(player.inventory)
			if Checkpoint.has():
				Checkpoint.save(Checkpoint.stage_index, player.inventory)
			return "관리자 권한이 부여되었습니다.\n모든 아이템·E.G.O·인격 카드를 받았고, 일시정지 메뉴에서 스테이지를 골라 넘어갈 수 있습니다."
		"":
			return "코드를 입력하세요."
	return "없는 코드입니다."


## 관리자: 아이템 DB 의 모든 아이템을 최대 묶음 수(한 칸)까지 채우고, E.G.O 전부·인격 카드 전부(최대 장수)를 준다 (사용자 지정).
## 관리자가 아니면 아무것도 안 한다. 덱 구성은 건드리지 않는다.
static func fill_items(inv: Inventory) -> void:
	if not is_admin():
		return
	var ids := ItemDB.all_ids()
	ids.sort()
	for id: String in ids:
		var want := ItemDB.max_stack(id) - inv.count_of(id)
		if want > 0:
			inv.add(id, want)
	for eid: String in Ego.SLOTS:
		inv.grant_ego(eid)
	for cid: String in Cards.IDENTITY_ORDER:
		inv.cards_owned[cid] = maxi(int(inv.cards_owned.get(cid, 0)), Cards.COPY_MAX)


## 테스트용: 사용 기록과 권한을 지운다.
static func reset() -> void:
	redeemed = []
	admin = false
	_loaded = true
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
