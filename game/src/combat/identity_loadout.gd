class_name IdentityLoadout
extends RefCounted
## 새 공격 방식 (사용자 지정, 아직 넣지 마 — ENABLED 가 false 인 동안 게임은 예전 방식 그대로):
##  - 인격 하나를 골라 그 인격의 카드로만 공격한다. 도상구축은 덱 짜기 대신 인격 선택.
##  - 지금 카드 = 그 인격의 스킬 3 (사용자 지정). 평타 없음 (사용자 지정).
##  - 고를 수 있는 인격: 12 수감자의 기본 인격 + 얻은 인격 (사용자 지정).
## 게임 오리지널 (임시, 사용자가 정해 주면 바꿈):
##  - 스킬 1·2 는 스킬 3 을 바탕으로 자동으로 만든 약한 기술 (이름 '스킬 1'·'스킬 2')
##      스킬 1: 빛 1, 한 번 때림 (스킬 3 총 피해의 45%), 상태 효과 없음
##      스킬 2: 빛 = 스킬 3 과 같거나 1 적게, 스킬 3 보다 한 대 적게 (배율 85%), 상태 효과 위력 절반
##      방패 막기(이스마엘 기본)처럼 공격이 아닌 스킬 3 이면 스킬 1·2 는 앞쪽 부채꼴 베기
##  - 손패 덱: 스킬 1 ×6, 스킬 2 ×4, 스킬 3 ×2

const ENABLED := false
const SKILL_COUNTS := [6, 4, 2]
const SEP := "@s"
## 스킬 2 에서 빼는(옮기지 않는) 특수 효과 키
const S2_DROP := ["lucky_chance", "lucky_bonus", "machine_bonus", "sp_negative_bonus", "sp_positive_bonus", "bleed_bonus", "zealot", "zealot_bonus",
	"alt", "alt_with", "alt_desc", "alt_remove", "self_charge", "self_status", "self_guard", "sp_cost", "kill_heal", "lifesteal", "tremor_burst", "stagger_extra",
	"timed_weaken", "nail", "unhurt_bonus", "lost_hp_bonus", "bleed_count_bonus", "rupture_bonus", "crit_from_sp", "sp_bonus", "stagger_heal", "weaken"]

static var _cache := {}


## 수감자 기본 인격의 스킬 3 (기본 수감자 카드) id
static func base_card_of(sinner: String) -> String:
	for id: String in Cards.ORDER:
		if str(Cards.DEFS[id]["sinner"]) == sinner:
			return id
	return ""


## 고를 수 있는 인격 (스킬 3 카드 id): 기본 인격 12 + 얻은 인격 (보류 카드 제외)
static func options(inv: Inventory) -> Array:
	var out: Array = Cards.ORDER.duplicate()
	for id: String in Cards.IDENTITY_ORDER:
		if int(inv.cards_owned.get(id, 0)) > 0 and not str(Cards.get_def(id)["chapter"]).ends_with("_hold"):
			out.append(id)
	return out


## 선택이 올바르지 않으면 첫 기본 인격으로
static func valid_selection(inv: Inventory) -> String:
	var sel := inv.selected_identity
	return sel if options(inv).has(sel) else str(Cards.ORDER[0])


## 그 인격의 스킬 1·2·3 카드 id
static func skills_of(sel: String) -> Array:
	return [sel + SEP + "1", sel + SEP + "2", sel]


static func deck_of(sel: String) -> Dictionary:
	var s := skills_of(sel)
	return {s[0]: SKILL_COUNTS[0], s[1]: SKILL_COUNTS[1], s[2]: SKILL_COUNTS[2]}


static func is_skill_id(id: String) -> bool:
	return id.contains(SEP)


## 스킬 카드 id → 바탕(스킬 3) 카드 id
static func base_of(id: String) -> String:
	var i := id.find(SEP)
	return id if i < 0 else id.substr(0, i)


## 1·2·3
static func rank_of(id: String) -> int:
	var i := id.find(SEP)
	return 3 if i < 0 else int(id.substr(i + SEP.length()))


## 스킬 1·2 정의 (스킬 3 을 바탕으로 만든 임시 기술)
static func skill_def(id: String) -> Dictionary:
	if _cache.has(id):
		return _cache[id]
	var base := base_of(id)
	var s3 := Cards.get_def(base)
	if s3.is_empty():
		return {}
	var rank := rank_of(id)
	var d := {"name": "스킬 %d" % rank, "sinner": s3["sinner"], "skill_of": base, "rank": rank}
	if str(s3["kind"]) == "guard":
		d.merge({"kind": "arc", "range": 36.0, "arc": 80.0})
		var m := 0.8 if rank == 1 else 1.0
		d["mult"] = m
		d["hits"] = rank
		d["cost"] = 1
	else:
		for k: String in s3:
			if k in ["name", "desc", "chapter", "identity", "shop_after"] or k in S2_DROP:
				continue
			d[k] = s3[k]
		var total := float(s3["mult"]) * int(s3.get("hits", 1))
		if rank == 1:
			d["hits"] = 1
			d["mult"] = snappedf(total * 0.45, 0.05)
			d["cost"] = 1
			d.erase("inflict")
			d.erase("inflicts")
		else:
			var h := maxi(1, int(s3.get("hits", 1)) - 1)
			d["hits"] = h
			d["mult"] = snappedf(float(s3["mult"]) * 0.85 * (1.0 if int(s3.get("hits", 1)) > 1 else 0.7), 0.05)
			d["cost"] = maxi(1, int(s3["cost"]) - (1 if int(s3["cost"]) >= 3 else 0))
			if d.has("inflict"):
				var inf: Array = (d["inflict"] as Array).duplicate()
				inf[1] = ceili(int(inf[1]) / 2.0)
				d["inflict"] = inf
			if d.has("inflicts"):
				var arr: Array = []
				for inf: Array in d["inflicts"]:
					arr.append([inf[0], ceili(int(inf[1]) / 2.0)])
				d["inflicts"] = arr
	d["desc"] = _auto_desc(d)
	_cache[id] = d
	return d


const STATUS_KO := {"burn": "화상", "bleed": "출혈", "tremor": "진동", "rupture": "파열", "sinking": "침잠", "poise": "호흡"}


static func _auto_desc(d: Dictionary) -> String:
	var shape := {"arc": "앞쪽 부채꼴", "line": "일직선", "ring": "주변", "spot": "앞쪽 원형"}
	var t := "%s 피해 %d%%" % [shape.get(str(d["kind"]), ""), int(round(float(d["mult"]) * 100.0))]
	if int(d["hits"]) > 1:
		t += " x%d" % int(d["hits"])
	var parts: Array[String] = []
	if d.has("inflict"):
		parts.append("%s %d" % [STATUS_KO.get(str(d["inflict"][0]), str(d["inflict"][0])), int(d["inflict"][1])])
	for inf: Array in d.get("inflicts", []):
		parts.append("%s %d" % [STATUS_KO.get(str(inf[0]), str(inf[0])), int(inf[1])])
	if not parts.is_empty():
		t += ", " + ", ".join(parts)
	return t + " (임시 스킬)"


## 인격 이름 (기본 인격이면 "기본 인격 로쟈")
static func label_of(sel: String) -> String:
	if Cards.is_identity(sel):
		return Cards.sinner_of(sel)
	return "기본 인격 " + str(Cards.SINNER_NAMES.get(str(Cards.get_def(sel).get("sinner", "")), ""))
