class_name Stage3Art
extends RefCounted
## 스테이지 3 배경 테마 픽셀 아트 (코드로 그림, 원작 이미지 추출 아님).
## 사용자 제공 배경 그림 6장을 분위기 참고로만 삼았다. 아직 어느 스테이지에도 연결하지 않은 미리보기 단계.
##  kcorp_gate:   K사 검문소 — 흰빛 도는 바닥, 주황 유도선·화살표, 초록 K 표식 셔터 벽, 보라 천장등
##  kalf_road:    칼프 마을로 가는 길 — 붉은 거목 숲, 낙엽 깔린 어두운 길, 눈 조각
##  kalf_village: 칼프 마을 — 눈 덮인 광장, 돌바닥, 불타는 목조 가옥
##  kalf_manor:   칼프 마을 (저택 앞) — 불타는 저택, 벽돌 길, 눈, 돌담, 늘어선 말뚝
##  underground:  지하 — 아주 어두운 갈라진 돌바닥, 벽돌 벽, 촛불
##  last_battle:  최후의 전투 — 붉고 분홍빛 도는 울퉁불퉁한 언덕 지형, 빛나는 하늘
##  library_bridge: 기술과학의 층 (도서관 스테이지 1, 사용자 지정 이름) — 사용자 제공 배경 그림(다리 위 도로, 아래·뒤로 보이는 보라·청록 네온 도시,
##                  녹슨 철탑과 사슬, 톱니바퀴)을 위에서 내려다본 모습으로 옮김: 점선 차선이 있는 회색 아스팔트,
##                  녹슨 강철 난간, 장애물은 네온 창이 빛나는 빌딩 옥상·녹슨 철탑, 소품은 사슬 기둥·네온 간판·톱니

const T := 16
const RISE := StageArt.RISE
const FACADE := StageArt.FACADE
const TILE := BackstreetArt.Tile

const THEMES := ["kcorp_gate", "kalf_road", "kalf_village", "kalf_manor", "underground", "last_battle"]
## 도서관 테마 (같은 방식으로 그린다)
const LIBRARY_THEMES := ["library_bridge"]
## 놋쇠 황소와 함께 받은 배경 (사용자 제공 그림: 용암 기둥, 거대한 휜 뼈 고리, 불타는 큰 화로, 용암이 흐르는 갈라진 검은 돌바닥).
## 이름은 아직 정해지지 않았고 어느 스테이지에도 연결하지 않음.
const EXTRA_THEMES := ["brazen_altar", "fairy_grotto", "talisman_hall"]

## 미리보기 화면에 쓰는 이름 (사용자가 정한 이름)
const NAMES := {
	"kcorp_gate": "K사 검문소",
	"kalf_road": "칼프 마을로 가는 길",
	"kalf_village": "칼프 마을",
	"kalf_manor": "칼프 마을",
	"underground": "지하",
	"last_battle": "최후의 전투",
	"library_bridge": "기술과학의 층",  # 사용자 지정 배경 이름
	"brazen_altar": "이름 미정 (놋쇠 황소 배경)",
	"fairy_grotto": "이름 미정 (신사 요정 배경)",
	"talisman_hall": "이름 미정 (누구도 울지 않도록 배경)",
}

const PROP_KINDS := {
	"kcorp_gate": ["barrier", "barrier", "suitcase", "suitcase", "green_case"],
	"kalf_road": ["rock", "rock", "leaf_pile", "lamp_post", "sign_board"],
	"kalf_village": ["lamp_post", "burning_debris", "snow_pile", "barrel"],
	"kalf_manor": ["stake", "stake", "stake", "debris", "snow_pile"],
	"underground": ["candle", "candle", "rubble", "rubble"],
	"last_battle": ["lump", "lump", "lump_tall"],
	"library_bridge": ["chain_post", "chain_post", "neon_sign", "neon_lamp", "gear_scrap"],
	"brazen_altar": ["ember_rock", "ember_rock", "ground_fire", "horn_arc", "broken_column"],
	"fairy_grotto": ["crystal_shard", "crystal_shard", "glow_fungus", "glow_fungus", "stalagmite"],
	"talisman_hall": ["candle_one", "candle_one", "candle_group", "tag_scatter", "tag_scatter"],
}

static var _glows: Dictionary = {}


static func has(theme: String) -> bool:
	return theme in THEMES or theme in LIBRARY_THEMES or theme in EXTRA_THEMES or Stage4Art.has(theme)


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	PlaceholderArt._px(img, x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w > 0 and h > 0:
		img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height())), c)


static func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	PlaceholderArt._disc(img, cx, cy, r, c)


static func _speckle(img: Image, r: Rect2i, rng: RandomNumberGenerator, n: int, colors: Array) -> void:
	BackstreetArt._speckle(img, r, rng, n, colors)


static func _line(img: Image, a: Vector2, b: Vector2, c: Color) -> void:
	SinnerArt._line(img, a, b, c)


static func glow_color(theme: String) -> Color:
	if Stage4Art.has(theme):
		return Stage4Art.glow_color(theme)
	match theme:
		"kcorp_gate": return Color("#c060ff")
		"kalf_road": return Color("#ff4a3a")
		"kalf_village": return Color("#ff8a30")
		"kalf_manor": return Color("#ff7a2a")
		"underground": return Color("#ffd070")
		"last_battle": return Color("#ff6a8a")
		"library_bridge": return Color("#c060ff")
		"brazen_altar": return Color("#ff6a1a")
		"fairy_grotto": return Color("#3ae8b0")
		"talisman_hall": return Color("#ff9a3a")
	return BackstreetArt.GLOW_TEAL


static func tint(theme: String) -> Color:
	if Stage4Art.has(theme):
		return Stage4Art.tint(theme)
	match theme:
		"kcorp_gate": return Color(0.90, 0.94, 1.04)
		"kalf_road": return Color(0.98, 0.66, 0.66)
		"kalf_village": return Color(0.90, 0.80, 0.92)
		"kalf_manor": return Color(0.92, 0.78, 0.74)
		"underground": return Color(0.74, 0.70, 0.64)
		"last_battle": return Color(1.04, 0.70, 0.82)
		"library_bridge": return Color(0.90, 0.84, 1.06)
		"brazen_altar": return Color(1.06, 0.74, 0.62)
		"fairy_grotto": return Color(0.74, 1.0, 0.94)
		"talisman_hall": return Color(1.04, 0.80, 0.64)
	return Color(0.8, 0.8, 0.8)


static func fog_color(theme: String) -> Color:
	if Stage4Art.has(theme):
		return Stage4Art.fog_color(theme)
	match theme:
		"kcorp_gate": return Color(0.75, 0.6, 1.0, 0.05)
		"kalf_road": return Color(0.9, 0.3, 0.3, 0.09)
		"kalf_village": return Color(0.7, 0.6, 0.9, 0.08)
		"kalf_manor": return Color(0.5, 0.3, 0.25, 0.10)
		"underground": return Color(0.2, 0.18, 0.15, 0.14)
		"last_battle": return Color(1.0, 0.45, 0.65, 0.10)
		"library_bridge": return Color(0.75, 0.4, 1.0, 0.08)
		"brazen_altar": return Color(1.0, 0.25, 0.08, 0.12)
		"fairy_grotto": return Color(0.2, 0.9, 0.7, 0.10)
		"talisman_hall": return Color(0.9, 0.45, 0.15, 0.10)
	return Color(0.75, 0.82, 0.86, 0.10)


static func mote_color(theme: String, i: int) -> Color:
	if Stage4Art.has(theme):
		return Stage4Art.mote_color(theme, i)
	match theme:
		"kcorp_gate": return Color(0.8, 0.6, 1.0, 0.35) if i % 2 == 0 else Color(0.5, 1.0, 0.6, 0.3)
		"kalf_road": return Color(1.0, 0.85, 0.85, 0.5) if i % 3 == 0 else Color(1.0, 0.35, 0.25, 0.45)
		"kalf_village", "kalf_manor": return Color(1.0, 0.6, 0.2, 0.55) if i % 2 == 0 else Color(1.0, 0.95, 0.9, 0.45)
		"underground": return Color(1.0, 0.85, 0.5, 0.25)
		"last_battle": return Color(1.0, 0.7, 0.8, 0.5)
		"library_bridge": return Color(0.85, 0.5, 1.0, 0.45) if i % 2 == 0 else Color(0.4, 0.9, 1.0, 0.4)
		"brazen_altar": return Color(1.0, 0.6, 0.15, 0.6) if i % 2 == 0 else Color(1.0, 0.85, 0.4, 0.5)  # 불티
		"fairy_grotto": return Color(0.6, 1.0, 0.85, 0.5) if i % 2 == 0 else Color(0.85, 1.0, 1.0, 0.4)  # 물방울·반짝임
		"talisman_hall": return Color(1.0, 0.7, 0.3, 0.5) if i % 2 == 0 else Color(1.0, 0.9, 0.6, 0.35)  # 촛불 불티
	return Color(1, 1, 1, 0.6)


static func block_limit(theme: String) -> int:
	if Stage4Art.has(theme):
		return Stage4Art.block_limit(theme)
	match theme:
		"kcorp_gate": return 12
		"kalf_road": return 18
		"kalf_village": return 14
		"kalf_manor": return 12
		"underground": return 13
		"last_battle": return 15
		"library_bridge": return 12
		"brazen_altar": return 10
		"fairy_grotto": return 10
		"talisman_hall": return 10
	return 15


# ───────────────────────── 바닥 타일 ─────────────────────────

static func _palette(theme: String) -> Dictionary:
	match theme:
		"kcorp_gate": return {"base": Color("#c8d2ec"), "lt": Color("#dce4f6"), "dk": Color("#aab6d6"), "line": Color("#d0742e")}
		"kalf_road": return {"base": Color("#3a1e1a"), "lt": Color("#4a2620"), "dk": Color("#2a1412"), "line": Color("#5a2a20")}
		"kalf_village": return {"base": Color("#c8bcd8"), "lt": Color("#dcd2e8"), "dk": Color("#a89ac0"), "line": Color("#6a7a6a")}
		"kalf_manor": return {"base": Color("#5a2a22"), "lt": Color("#6a342a"), "dk": Color("#46201a"), "line": Color("#2e1410")}
		"underground": return {"base": Color("#2a2824"), "lt": Color("#34302a"), "dk": Color("#201e1a"), "line": Color("#121110")}
		"last_battle": return {"base": Color("#6a2a34"), "lt": Color("#8a3a44"), "dk": Color("#4e1e28"), "line": Color("#3a141c")}
		"library_bridge": return {"base": Color("#4a4a50"), "lt": Color("#56565c"), "dk": Color("#3c3c42"), "line": Color("#d8d4cc")}
		"brazen_altar": return {"base": Color("#241614"), "lt": Color("#2e1c18"), "dk": Color("#180e0c"), "line": Color("#ff7a1a")}
		"fairy_grotto": return {"base": Color("#0e2a26"), "lt": Color("#14362f"), "dk": Color("#0a1e1b"), "line": Color("#3ae8b0")}
		"talisman_hall": return {"base": Color("#2a1610"), "lt": Color("#341c14"), "dk": Color("#1c0e0a"), "line": Color("#e8862a")}
	return {"base": Color("#333"), "lt": Color("#3a3a3a"), "dk": Color("#2a2a2a"), "line": Color("#222")}


## variant 0~2: 바탕(무늬를 약하게, 맵의 대부분), 3: 두 번째 바닥면 (floor_override 가 정한 구역에만 깐다)
static func _floor_base(img: Image, ox: int, theme: String, rng: RandomNumberGenerator, variant: int) -> void:
	var p := _palette(theme)
	_rect(img, ox, 0, T, T, p["base"])
	match theme:
		"kcorp_gate":  # 밝은 바닥 패널 + 옅은 이음매
			_speckle(img, Rect2i(ox, 0, T, T), rng, 3, [p["lt"]])
			_rect(img, ox, 15, T, 1, p["base"].darkened(0.06))
			if variant == 1:
				_rect(img, ox + 15, 0, 1, T, p["base"].darkened(0.06))
			if variant == 2:
				_rect(img, ox, 0, T, T, p["base"].lerp(Color("#b8b0e8"), 0.25))  # 보라 조명이 비친 자리
		"kalf_road":  # 낙엽이 깔린 숲 바닥
			_speckle(img, Rect2i(ox, 0, T, T), rng, 22 if variant < 3 else 8, [p["lt"], p["dk"], Color("#5a2e1e")])
			if variant == 3:  # 숲 사이로 난 길: 더 평평하고 붉은 빛이 도는 흙
				_rect(img, ox, 0, T, T, Color("#4a2420"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [Color("#56302a"), Color("#3e1c18")])
		"kalf_village":  # 눈 덮인 바닥
			_speckle(img, Rect2i(ox, 0, T, T), rng, 5, [p["lt"], p["dk"]])
			if variant == 3:  # 눈이 녹아 드러난 돌바닥
				_rect(img, ox, 0, T, T, Color("#4a4e44"))
				for k in 5:
					var sx := ox + (k % 3) * 6 - (k / 3) * 3
					var sy := (k / 3) * 8 + 1
					_rect(img, sx, sy, 5, 6, Color("#6a7262"))
					_rect(img, sx, sy, 5, 1, Color("#828a78"))
		"kalf_manor":  # 바탕은 붉은빛이 도는 눈, 길은 벽돌
			_rect(img, ox, 0, T, T, Color("#a498a0"))
			_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [Color("#b4a8b0"), Color("#8a7e88")])
			if variant == 3:
				_rect(img, ox, 0, T, T, p["base"])
				_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [p["lt"], p["dk"]])
				for y in [0, 8]:
					_rect(img, ox, y + 7, T, 1, p["line"])
					var off := 0 if y == 0 else 4
					_rect(img, ox + (off + 3) % T, y, 1, 7, p["line"])
					_rect(img, ox + (off + 11) % T, y, 1, 7, p["line"])
		"underground":  # 어두운 돌바닥
			_speckle(img, Rect2i(ox, 0, T, T), rng, 8, [p["lt"], p["dk"]])
			if variant == 3:  # 촛불 빛이 닿는 가운데 바닥
				_rect(img, ox, 0, T, T, Color("#4a463c"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [Color("#56524a"), Color("#3e3a32")])
		"last_battle":  # 울퉁불퉁한 작은 덩어리가 빽빽한 땅
			_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [p["dk"]])
			for k in 6:
				var cx := ox + rng.randi_range(1, 14)
				var cy := rng.randi_range(1, 14)
				_disc(img, cx, cy, rng.randf_range(1.2, 2.2), p["lt"] if k % 2 else p["base"].lightened(0.06))
				_px(img, cx, cy + 2, p["line"])
		"library_bridge":  # 거친 아스팔트 (보랏빛이 비침)
			_speckle(img, Rect2i(ox, 0, T, T), rng, 14, [p["lt"], p["dk"], Color("#4e4858")])
			if variant == 2:
				_rect(img, ox, 0, T, T, p["base"].lerp(Color("#8a5ab8"), 0.12))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 10, [p["lt"], p["dk"]])
			if variant == 3:  # 녹슨 강철 다리 상판 (가장자리) — 볼트 줄
				_rect(img, ox, 0, T, T, Color("#4a3a30"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 12, [Color("#5a4636"), Color("#3a2c24"), Color("#6a4a30")])
				_rect(img, ox, 7, T, 2, Color("#2e241e"))
				for x in range(ox + 2, ox + T, 5):
					_px(img, x, 3, Color("#8a7a6a"))
					_px(img, x, 12, Color("#8a7a6a"))
		"brazen_altar":  # 갈라진 검은 돌판: 칸 가장자리가 판 사이 틈 (가끔 용암 빛이 새어 나옴)
			_speckle(img, Rect2i(ox, 0, T, T), rng, 8, [p["lt"], p["dk"]])
			for k in T:
				var jy := 15 - (1 if (k * 7 + variant) % 5 == 0 else 0)
				var jx := 15 - (1 if (k * 5 + variant) % 6 == 0 else 0)
				var hot := variant == 2 and k % 6 < 3
				_px(img, ox + k, jy, p["line"] if hot else Color("#0a0505"))
				_px(img, ox + jx, k, Color("#c8400e") if variant == 1 and k % 7 == 3 else Color("#0a0505"))
			if variant == 1:  # 판 안의 가는 금
				var q := Vector2i(ox + rng.randi_range(3, 8), 2)
				for k in 6:
					_px(img, q.x, q.y, Color("#120808"))
					q += Vector2i(rng.randi_range(0, 1), 1)
			if variant == 3:  # 흐르는 용암 줄기
				_rect(img, ox, 0, T, T, Color("#c83a0a"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 26, [Color("#ff8a1a"), Color("#ffc040"), Color("#e8520e"), Color("#a02a08")])
				_rect(img, ox, 0, T, 1, Color("#5a1a0a"))
				_rect(img, ox, 15, T, 1, Color("#5a1a0a"))
		"talisman_hall":  # 어두운 나무 바닥에 흩어진 주황 부적 (두 번째 바닥면은 부적이 빽빽이 덮인 자리)
			for k in T:
				_px(img, ox + k, 7 + (1 if (k + variant) % 9 == 0 else 0), p["dk"])
				_px(img, ox + k, 15, Color("#120806"))
			_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [p["lt"]])
			var n_tags: int = [1, 2, 0, 14][variant]
			if variant == 3:
				_rect(img, ox, 0, T, T, Color("#3a1a0c"))
			for k in n_tags:
				var x := ox + rng.randi_range(-2, 13)
				var y := rng.randi_range(-1, 13)
				var vert := rng.randi() % 2 == 0
				var col: Color = [Color("#e8862a"), Color("#c8601a"), Color("#f0a040"), Color("#a8481a")][rng.randi() % 4]
				if variant == 3:
					col = col.darkened(0.35)
				var tw := (2 if vert else 4) + (rng.randi_range(0, 1) if variant == 3 else 0)
				var th := (4 if vert else 2) + (rng.randi_range(0, 1) if variant == 3 else 0)
				for yy in th:  # 타일 가장자리를 넘으면 반대편으로 감아 이음매를 숨긴다
					for xx in tw:
						_px(img, ox + posmod(x - ox + xx, T), posmod(y + yy, T), col)
				_px(img, ox + posmod(x - ox + 1, T), posmod(y + 1, T), Color("#7a2a10"))
				if variant == 3:
					_px(img, ox + posmod(x - ox + tw, T), posmod(y + th, T), Color("#2a0e06"))  # 그림자
		"fairy_grotto":  # 얕은 물에 잠긴 짙은 청록 돌판 (판 사이 틈, 잔물결 빛)
			_speckle(img, Rect2i(ox, 0, T, T), rng, 6, [p["lt"], p["dk"]])
			for k in T:
				_px(img, ox + k, 15 - (1 if (k * 5 + variant) % 7 == 0 else 0), Color("#06120f"))
				_px(img, ox + 15 - (1 if (k * 3 + variant) % 6 == 0 else 0), k, Color("#06120f"))
			var ry := rng.randi_range(3, 11)
			for k in rng.randi_range(4, 8):  # 잔물결 하이라이트
				_px(img, ox + 2 + k + rng.randi_range(0, 2), ry + (k % 2), Color("#2a6a5a") if variant != 2 else Color("#4ab89a"))
			if variant == 3:  # 빛나는 얕은 물웅덩이
				_rect(img, ox, 0, T, T, Color("#124a40"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 16, [Color("#185a4e"), Color("#0e3a32")])
				for k in 2:  # 짧고 불규칙한 물결 빛
					var x0 := ox + rng.randi_range(0, 9)
					var row := rng.randi_range(1, 14)
					_rect(img, x0, row, rng.randi_range(2, 5), 1, Color("#3ac8a0"))
					if k == 0:
						_px(img, x0 + rng.randi_range(0, 2), row, Color("#8affd8"))


## 구역마다 정해 깔 바닥 (-1 이면 무작위 바탕). 맵 크기 w x h 칸.
static func floor_override(theme: String, c: Vector2i, w: int, h: int, top_row: int) -> int:
	if Stage4Art.has(theme):
		return Stage4Art.floor_override(theme, c, w, h, top_row)
	match theme:
		"kcorp_gate":  # 가로 유도선 두 줄 + 일정 간격 화살표
			if c.y == top_row + 6 or c.y == h - 9:
				return TILE.MANHOLE if c.x % 15 == 7 else TILE.ROAD_LINE
		"kalf_road":  # 숲 사이를 가로지르는 길
			if c.y >= top_row + 1 and c.y <= top_row + 4:
				return TILE.PUDDLE
		"kalf_village":  # 광장 가운데 드러난 돌바닥
			var d := Vector2((c.x - w * 0.5) / (w * 0.2), (c.y - h * 0.55) / (h * 0.2))
			if d.length() < 1.0 - 0.15 * sin(c.x * 0.7 + c.y * 1.3):
				return TILE.PUDDLE
		"kalf_manor":  # 저택으로 곧게 뻗은 벽돌 길 + 저택 앞 마당
			if absi(c.x - w / 2) <= 5 - (1 if (c.y * 7) % 5 == 0 else 0) or (c.y <= top_row + 4 and absi(c.x - w / 2) <= 14):
				return TILE.PUDDLE
		"underground":
			var d := Vector2((c.x - w * 0.5) / (w * 0.42), (c.y - h * 0.45) / (h * 0.3))
			if d.length() < 1.0:
				return TILE.PUDDLE
		"library_bridge":  # 위·아래 가장자리는 강철 상판, 차선은 가로 점선 (3줄)
			if c.y <= top_row + 1 or c.y >= h - 3:
				return TILE.PUDDLE
			var lanes := [top_row + 6, (top_row + h) / 2, h - 8]
			if c.y in lanes:
				return TILE.ROAD_LINE if c.x % 4 < 2 else -1
		"brazen_altar":  # 가운데를 구불구불 가로지르는 용암 줄기 (발밑 장식, 막히지 않음)
			var mid := (top_row + h) / 2 + int(round(3.0 * sin(c.x * 0.22) + 1.5 * sin(c.x * 0.07)))
			if c.y == mid:
				return TILE.PUDDLE
		"talisman_hall":  # 가운데 넓게 부적이 수북이 깔린 자리
			var d := Vector2((c.x - w * 0.5) / (w * 0.42), (c.y - (top_row + h) * 0.5) / (h * 0.3))
			if d.length() < 1.0 - 0.15 * sin(c.x * 0.8 + c.y * 1.3):
				return TILE.PUDDLE
		"fairy_grotto":  # 가운데 넓게 고인 빛나는 물 (발밑 장식, 막히지 않음)
			var d := Vector2((c.x - w * 0.5) / (w * 0.38), (c.y - (top_row + h) * 0.5) / (h * 0.28))
			if d.length() < 1.0 - 0.18 * sin(c.x * 0.6 + c.y * 1.1) - 0.1 * cos(c.x * 0.23):
				return TILE.PUDDLE
	return -1


static func tileset(theme: String) -> ImageTexture:
	if Stage4Art.has(theme):
		return Stage4Art.tileset(theme)
	return PlaceholderArt._make("st3_tiles_" + theme, T * BackstreetArt.TILE_COUNT, T, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 131 + THEMES.find(theme)
		var p := _palette(theme)
		var variants := {TILE.ASPHALT: 0, TILE.ASPHALT_B: 1, TILE.ASPHALT_C: 2, TILE.CRACK: 0, TILE.PUDDLE: 3, TILE.ROAD_LINE: 0, TILE.DEBRIS: 1, TILE.MANHOLE: 0, TILE.ASPHALT_SOLID: 0}
		for i: int in variants:
			_floor_base(img, i * T, theme, rng, variants[i])
		var ox := TILE.ROAD_LINE * T
		if theme == "kcorp_gate":  # 주황 유도선 (두 줄)
			_rect(img, ox, 5, T, 2, p["line"])
			_rect(img, ox, 9, T, 2, p["line"])
		if theme == "library_bridge":  # 흰 점선 차선 한 토막
			_rect(img, ox + 1, 7, T - 2, 2, p["line"])
			_rect(img, ox + 1, 7, T - 2, 1, p["line"].lightened(0.2))
		ox = TILE.CRACK * T  # 드물게 나오는 자국
		match theme:
			"kcorp_gate":  # 바퀴 자국
				_rect(img, ox + 1, 6, 13, 1, p["dk"])
				_rect(img, ox + 3, 9, 11, 1, p["dk"])
			"kalf_road", "kalf_village":  # 눈 조각
				_disc(img, ox + 7, 8, 3.5, Color("#d8b0b8") if theme == "kalf_road" else Color("#ece6f4"))
				_disc(img, ox + 11, 9, 2.0, Color("#c8a0a8") if theme == "kalf_road" else Color("#dcd2e8"))
			"kalf_manor":  # 검붉은 얼룩
				_disc(img, ox + 8, 8, 3.0, Color("#6a2420"))
				_disc(img, ox + 10, 10, 1.6, Color("#5a1a18"))
			"underground":
				var q := Vector2i(ox + 1, 6)
				for k in 13:
					_px(img, q.x, q.y, p["line"])
					q.x += 1
					q.y = clampi(q.y + rng.randi_range(-1, 1), 1, 14)
		ox = TILE.DEBRIS * T
		match theme:
			"kcorp_gate":  # 바닥에 떨어진 서류
				_rect(img, ox + 4, 6, 6, 4, Color("#f4f6fc"))
				_rect(img, ox + 5, 7, 4, 1, Color("#9aa4c0"))
			"kalf_road":  # 부러진 나뭇가지
				_line(img, Vector2(ox + 2, 11), Vector2(ox + 13, 6), Color("#1a0c0a"))
				_line(img, Vector2(ox + 8, 8), Vector2(ox + 11, 3), Color("#1a0c0a"))
			"kalf_village", "kalf_manor":  # 타다 남은 나무 조각
				_rect(img, ox + 3, 8, 8, 2, Color("#2a1a12"))
				_px(img, ox + 9, 8, Color("#ff8a30"))
				_rect(img, ox + 8, 11, 5, 2, Color("#3a2216"))
			"underground":
				_speckle(img, Rect2i(ox + 2, 4, 12, 10), rng, 10, [Color("#4a443a"), Color("#3a362e")])
			"last_battle":
				_disc(img, ox + 8, 8, 4.0, p["lt"])
				_disc(img, ox + 7, 7, 2.0, Color("#c06a74"))
			"talisman_hall":  # 녹아 굳은 촛농
				_disc(img, ox + 7, 9, 2.5, Color("#e8dcc8"))
				_px(img, ox + 10, 10, Color("#d8ccb8"))
			"fairy_grotto":  # 물에 잠긴 작은 자갈
				_disc(img, ox + 6, 8, 2.0, Color("#1e4a42"))
				_disc(img, ox + 10, 10, 1.5, Color("#1a3e38"))
				_px(img, ox + 5, 7, Color("#4ab89a"))
			"brazen_altar":  # 식어 가는 불씨 돌
				_disc(img, ox + 7, 8, 3.0, Color("#3a1e18"))
				_px(img, ox + 7, 7, Color("#ff7a1a"))
				_px(img, ox + 9, 9, Color("#c8400e"))
			"library_bridge":  # 기름 얼룩 + 타이어 자국
				_disc(img, ox + 7, 8, 2.5, Color("#403e46"))
				_rect(img, ox + 1, 12, 14, 1, p["dk"])
		ox = TILE.MANHOLE * T
		match theme:
			"kcorp_gate":  # 주황 화살표 (>>>)
				for k in 3:
					var ax := ox + 2 + k * 5
					_line(img, Vector2(ax, 4), Vector2(ax + 3, 8), p["line"])
					_line(img, Vector2(ax + 3, 8), Vector2(ax, 12), p["line"])
					_line(img, Vector2(ax + 1, 4), Vector2(ax + 4, 8), p["line"])
					_line(img, Vector2(ax + 4, 8), Vector2(ax + 1, 12), p["line"])
			"kalf_road":  # 붉은 빛이 비스듬히 떨어진 자리
				_rect(img, ox + 2, 6, 12, 4, Color("#6a2a24"))
			"kalf_village", "kalf_manor":  # 불빛이 비친 눈
				_disc(img, ox + 8, 8, 4.0, p["base"].lerp(Color("#ff9a60"), 0.35))
			"underground":  # 촛불 빛이 닿은 자리
				_disc(img, ox + 8, 8, 4.0, Color("#4a4234"))
			"last_battle":
				_disc(img, ox + 8, 8, 4.5, Color("#c04a64"))
			"talisman_hall":  # 촛불 빛이 비친 자리
				_disc(img, ox + 8, 8, 5.0, p["base"].lerp(Color("#ff9a3a"), 0.22))
			"fairy_grotto":  # 수정 빛이 비친 자리
				_disc(img, ox + 8, 8, 5.0, p["base"].lerp(Color("#3ae8b0"), 0.25))
			"brazen_altar":  # 용암 빛이 비친 자리
				_disc(img, ox + 8, 8, 5.0, p["base"].lerp(Color("#ff5a1a"), 0.25))
			"library_bridge":  # 네온 빛이 비친 자리
				_disc(img, ox + 8, 8, 5.0, p["base"].lerp(Color("#c060ff"), 0.22))
				_disc(img, ox + 9, 9, 2.5, p["base"].lerp(Color("#40d8ff"), 0.2))
		# 막힌 칸
		ox = TILE.RUBBLE * T
		_rect(img, ox, 0, T, T, p["dk"])
		for k in 8:
			_rect(img, ox + rng.randi_range(0, 11), rng.randi_range(1, 11), rng.randi_range(3, 5), rng.randi_range(3, 4), [p["lt"], p["dk"].darkened(0.2), p["base"]][k % 3])
		# 테두리 벽
		ox = TILE.FENCE * T
		match theme:
			"kcorp_gate":
				_rect(img, ox, 0, T, T, Color("#1a1e2a"))
				for y in range(1, T, 3):
					_rect(img, ox, y, T, 1, Color("#2a3042"))
				_rect(img, ox + 7, 0, 2, T, Color("#3ae06a"))
			"kalf_road":
				_rect(img, ox, 0, T, T, Color("#2a0e0c"))
				for k in 3:
					_rect(img, ox + 1 + k * 5, 0, 4, T, Color("#4a1612"))
			"kalf_village":
				_rect(img, ox, 0, T, T, Color("#3a2a24"))
				_rect(img, ox, 0, T, 4, Color("#dcd2e8"))
			"kalf_manor":
				_rect(img, ox, 0, T, T, Color("#1e1a1a"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 20, [Color("#2e2828"), Color("#141010")])
				_rect(img, ox, 0, T, 3, Color("#d8c8c0"))
			"last_battle":  # 언덕 사이 빈틈이 바닥처럼 보이게
				_floor_base(img, ox, theme, rng, 0)
			"talisman_hall":  # 세로 나무 판자 벽 + 매달린 부적
				_rect(img, ox, 0, T, T, Color("#24120c"))
				for x in [0, 5, 10, 15]:
					_rect(img, ox + x, 0, 1, T, Color("#140806"))
				_rect(img, ox, 2, T, 1, Color("#8a6a48"))  # 가로로 걸린 밧줄
				_rect(img, ox + 3, 3, 2, 4, Color("#e8862a"))
				_rect(img, ox + 11, 3, 2, 4, Color("#e8862a"))
			"fairy_grotto":  # 젖은 동굴 바위 벽 + 청록 물줄기
				_rect(img, ox, 0, T, T, Color("#0a1a18"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 18, [Color("#14302a"), Color("#06100e")])
				_rect(img, ox + 6, 0, 2, T, Color("#2a8a72"))
				_px(img, ox + 6, 5, Color("#8affd8"))
				_px(img, ox + 7, 11, Color("#5ae8c0"))
			"brazen_altar":  # 검은 바위 벽 + 갈라진 틈의 용암
				_rect(img, ox, 0, T, T, Color("#140a08"))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 18, [Color("#24140e"), Color("#0a0404")])
				_line(img, Vector2(ox + 3, 0), Vector2(ox + 9, 15), Color("#c8400e"))
				_px(img, ox + 6, 7, Color("#ffa030"))
			"library_bridge":  # 녹슨 강철 트러스 난간 + 아래로 비치는 보라 네온
				_rect(img, ox, 0, T, T, Color("#1a1420"))
				_rect(img, ox, 0, T, 2, Color("#6a4a34"))
				_rect(img, ox, 14, T, 2, Color("#6a4a34"))
				_line(img, Vector2(ox, 2), Vector2(ox + 15, 13), Color("#5a3e2c"))
				_line(img, Vector2(ox, 13), Vector2(ox + 15, 2), Color("#5a3e2c"))
				_px(img, ox + 7, 7, Color("#c060ff"))
				_px(img, ox + 3, 10, Color("#40d8ff"))
			_:
				_rect(img, ox, 0, T, T, p["dk"].darkened(0.4))
				_speckle(img, Rect2i(ox, 0, T, T), rng, 14, [p["dk"], p["base"].darkened(0.3)])
	)


# ───────────────────────── 블록 (장애물) ─────────────────────────

static func block_glows(key: String) -> Array:
	return _glows.get(key, Stage4Art.block_glows(key))


static func block(theme: String, wc: int, hc: int, seed_value: int) -> ImageTexture:
	if Stage4Art.has(theme):
		return Stage4Art.block(theme, wc, hc, seed_value)
	var key := StageArt.block_key(theme, wc, hc, seed_value)
	var w := wc * T
	var h := hc * T + RISE
	return PlaceholderArt._make(key, w, h, func(img: Image) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var glows: Array = []
		match theme:
			"kcorp_gate": _k_shutter(img, w, h, rng, glows)
			"kalf_road": _red_trees(img, w, h, rng, glows)
			"kalf_village": _timber_house(img, w, h, rng, glows)
			"kalf_manor": _manor_wall(img, w, h, rng, glows)
			"underground": _brick_wall(img, w, h, rng, glows)
			"last_battle": _mound(img, w, h, rng, glows)
			"brazen_altar":
				if wc <= 2 and hc <= 2:
					_lava_pillar(img, w, h, rng, glows)
				elif wc >= 4 and hc >= 3 and seed_value % 3 == 0:
					_brazier(img, w, h, rng, glows)
				else:
					_lava_rock(img, w, h, rng, glows)
			"talisman_hall":
				if wc <= 2 and hc <= 2:
					_candle_altar(img, w, h, rng, glows)
				else:
					_tag_heap(img, w, h, rng, glows)
			"fairy_grotto":
				if wc <= 2 and hc <= 2:
					_waterfall(img, w, h, rng, glows)
				elif seed_value % 2 == 0:
					_crystal_mound(img, w, h, rng, glows)
				else:
					_cave_rock(img, w, h, rng, glows)
			"library_bridge":
				if wc <= 2 and hc <= 2:
					_pylon(img, w, h, rng, glows)
				else:
					_neon_tower(img, w, h, rng, glows)
		_glows[key] = glows
	)


static func _frame(img: Image, w: int, h: int, rng: RandomNumberGenerator, top: Color, face: Color) -> int:
	var fy := h - FACADE
	_rect(img, 0, 0, w, fy, top)
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 16, [top.lightened(0.08), top.darkened(0.12)])
	_rect(img, 0, fy - 1, w, 1, top.lightened(0.15))
	_rect(img, 0, fy, w, FACADE, face)
	_rect(img, 0, fy, w, 2, face.darkened(0.45))
	_rect(img, 0, h - 2, w, 2, face.darkened(0.35))
	return fy


## 픽셀 글자 K (5x7) — K사 표식
static func _letter_k(img: Image, x: int, y: int, c: Color) -> void:
	_rect(img, x, y, 1, 7, c)
	_rect(img, x + 1, y, 1, 7, c)
	for k in 4:
		_px(img, x + 2 + k, y + 3 - k, c)
		_px(img, x + 2 + k, y + 3 + k, c)


## K사 검문소: 철제 셔터 벽(가로 슬랫), 초록 줄무늬 기둥, 초록 K 표식, 천장에서 비추는 보라 등.
static func _k_shutter(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1e2432"), Color("#262c3c"))
	for y in range(2, fy - 1, 4):  # 윗면: 천장 격자
		_rect(img, 0, y, w, 1, Color("#3a4258"))
	for x in range(6, w, 12):
		_rect(img, x, 0, 1, fy, Color("#3a4258"))
	for y in range(fy + 3, h - 2, 2):  # 셔터 슬랫
		_rect(img, 0, y, w, 1, Color("#1a1e2a"))
	var px := 0
	while px < w:  # 초록 줄무늬 기둥
		_rect(img, px, fy, 3, FACADE, Color("#101418"))
		for y in range(fy, h, 4):
			_rect(img, px, y, 3, 2, Color("#3ae06a"))
		px += 32
	for x in range(10, w - 8, 32):  # K 표식
		_letter_k(img, x + 3, fy + 7, Color("#5af08a"))
		glows.append([Vector2(x + 6, fy + 10), Color("#3ae06a"), 0.6])
	if w >= 48:  # 매달린 보라 천장등
		for x in range(w / 4, w, w / 2):
			_rect(img, x, fy - 8, 1, 6, Color("#0e1016"))
			_rect(img, x - 2, fy - 3, 5, 3, Color("#2a2034"))
			_rect(img, x - 1, fy - 1, 3, 1, Color("#e080ff"))
			glows.append([Vector2(x, fy + 2), Color("#c060ff"), 1.4])
	_rect(img, 0, fy + 1, w, 1, Color("#e8eef8"))  # 형광 띠


## 칼프 마을로 가는 길: 붉은 거목 무리 (윗면은 바늘잎 덮개, 앞면은 굵은 줄기).
static func _red_trees(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := h - FACADE
	_rect(img, 0, 0, w, h, Color(0, 0, 0, 0))
	# 앞면: 줄기들
	var x := rng.randi_range(0, 4)
	while x < w - 4:
		var tw := rng.randi_range(8, 14)
		tw = mini(tw, w - x)
		_rect(img, x, fy - 4, tw, FACADE + 4, Color("#5a1a16"))
		_rect(img, x, fy - 4, 2, FACADE + 4, Color("#7a2a22"))
		_rect(img, x + tw - 2, fy - 4, 2, FACADE + 4, Color("#2a0a08"))
		for k in tw / 3:  # 세로 껍질 결
			_rect(img, x + 2 + k * 3, fy - 2 + rng.randi_range(0, 3), 1, rng.randi_range(8, 16), Color("#3a100e"))
		_rect(img, x - 1, h - 3, tw + 2, 2, Color("#2a0a08"))  # 뿌리 그늘
		_px(img, x + 1, h - 4, Color("#d8b0b8"))  # 눈
		x += tw + rng.randi_range(2, 6)
	# 윗면: 겹친 바늘잎 덮개
	for k in w * fy / 30 + 4:
		var cx := rng.randf_range(0, w)
		var cy := rng.randf_range(2, fy - 2)
		_disc(img, cx, cy, rng.randf_range(4.0, 7.0), [Color("#3a0e0e"), Color("#4a1412"), Color("#2a0a0a")][k % 3])
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 10, [Color("#6a2018"), Color("#1e0606")])
	for k in w / 10:  # 가지 끝 눈
		_rect(img, rng.randi_range(0, w - 3), rng.randi_range(0, maxi(1, fy - 3)), 3, 1, Color("#e0b8c0"))
	glows.append([Vector2(w / 2, fy), Color("#ff4a3a"), 0.5])


## 칼프 마을: 눈 덮인 지붕의 목조 가옥, 주황 창 불빛, 일부는 불길에 휩싸였다.
static func _timber_house(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#4a2e24"), Color("#5a3a2a"))
	# 윗면: 눈 덮인 지붕 (용마루 + 눈)
	_rect(img, 0, 0, w, fy, Color("#dcd2e8"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 12, [Color("#c8bcd8"), Color("#ece6f4")])
	_rect(img, 0, fy / 2, w, 1, Color("#8a7a9a"))
	for k in w / 14:
		_rect(img, rng.randi_range(0, w - 6), rng.randi_range(0, fy - 3), rng.randi_range(3, 6), 2, Color("#5a3a2e"))
	_rect(img, 0, fy - 2, w, 2, Color("#3a2218"))
	# 앞면: 반목조 기둥과 대각 버팀목
	for x in range(0, w, 14):
		_rect(img, x, fy, 2, FACADE, Color("#2a1810"))
		if x + 14 <= w:
			_line(img, Vector2(x + 2, fy + 2), Vector2(x + 13, fy + FACADE - 3), Color("#2a1810"))
	_rect(img, 0, fy + 10, w, 1, Color("#2a1810"))
	var burning := rng.randf() < 0.5 and w >= 64
	for x in range(5, w - 8, 14):  # 창
		var lit := rng.randf() < 0.75
		_rect(img, x, fy + 3, 6, 6, Color("#1a0c08"))
		_rect(img, x + 1, fy + 4, 4, 4, Color("#ff8a50") if lit else Color("#3a2018"))
		_px(img, x + 3, fy + 4, Color("#1a0c08"))
		if lit:
			glows.append([Vector2(x + 3, fy + 6), Color("#ff8a30"), 0.7])
	_rect(img, w / 2 - 4, fy + 12, 8, FACADE - 13, Color("#1e100a"))  # 문
	if burning:  # 불길
		var fx := rng.randi_range(8, w - 24)
		for k in 14:
			var bx := fx + rng.randi_range(0, 16)
			var top := fy - rng.randi_range(6, 18)
			for y in range(top, fy + 12):
				var c := Color("#ffe070") if y < top + 3 else (Color("#ff8a20") if y < fy else Color("#e04a18"))
				_px(img, bx + int(sin(y * 0.6 + k) * 1.5), y, c)
		glows.append([Vector2(fx + 8, fy), Color("#ff7a20"), 2.0])


## 칼프 마을(저택 앞): 눈 쌓인 검은 돌담 + 철책, 넓은 블록은 불타는 저택 정면.
static func _manor_wall(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1e1a1a"), Color("#2a2424"))
	_rect(img, 0, 0, w, fy, Color("#d8c8c0"))  # 담 위 눈
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 10, [Color("#c4b0a8"), Color("#ece0da")])
	for y in range(fy + 2, h - 2, 5):  # 거친 돌 쌓기
		var off := (y / 5) % 2 * 4
		for x in range(-off, w, 8):
			_rect(img, x, y, 7, 4, Color("#2e2828") if (x + y) % 3 else Color("#3a3232"))
	for x in range(1, w, 4):  # 철책 끝
		_rect(img, x, fy - 6, 1, 6, Color("#141010"))
		_px(img, x, fy - 7, Color("#3a3232"))
	if w >= 112 and rng.randf() < 0.5:  # 불타는 저택
		var mx := w / 2 - 28
		_rect(img, mx, 0, 56, fy + 14, Color("#3a2218"))
		for k in 4:  # 창 4줄
			for j in 6:
				_rect(img, mx + 4 + j * 9, 4 + k * 6, 4, 4, Color("#ffd070"))
		_rect(img, mx + 23, fy + 2, 10, 12, Color("#ffb050"))  # 열린 정문
		for k in 30:  # 지붕을 덮은 불길
			var bx := mx + rng.randi_range(-4, 58)
			var top := rng.randi_range(-2, 8)
			for y in range(top, top + rng.randi_range(4, 10)):
				_px(img, bx + int(sin(y * 0.7 + k) * 1.5), maxi(0, y), Color("#ffe070") if y < top + 2 else Color("#ff6a1a"))
		glows.append([Vector2(w / 2, 8), Color("#ff7a2a"), 3.0])
		glows.append([Vector2(w / 2, fy + 8), Color("#ffb050"), 1.4])


## 지하: 뿌리가 늘어진 낡은 벽돌 벽, 바닥에 촛불.
static func _brick_wall(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#141210"), Color("#262220"))
	for y in range(fy + 2, h - 2, 4):
		var off := (y / 4) % 2 * 4
		for x in range(-off, w, 8):
			_rect(img, x + 1, y, 7, 3, Color("#302a26") if rng.randf() < 0.7 else Color("#3a2a24"))
	for k in w / 12:  # 늘어진 뿌리
		var x := rng.randi_range(0, w - 1)
		var y := fy
		for s in rng.randi_range(6, FACADE - 2):
			_px(img, x, y, Color("#0e0c0a"))
			y += 1
			if rng.randf() < 0.3:
				x = clampi(x + rng.randi_range(-1, 1), 0, w - 1)
	for x in range(6, w - 4, rng.randi_range(18, 26)):  # 촛불
		if rng.randf() < 0.7:
			_rect(img, x, h - 7, 2, 4, Color("#e8dcc0"))
			_px(img, x, h - 8, Color("#ffe080"))
			_px(img, x + 1, h - 9, Color("#fff0b0"))
			_rect(img, x - 2, h - 3, 6, 1, Color("#4a4034"))
			glows.append([Vector2(x + 1, h - 8), Color("#ffd070"), 1.1])


## 최후의 전투: 작은 덩어리가 겹겹이 쌓인 붉은 언덕, 꼭대기가 빛을 받는다.
static func _mound(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := h - FACADE
	var peak := w / 2.0
	# 언덕 실루엣 안을 작은 원들로 채운다 (위쪽일수록 밝게)
	for k in w * h / 6:
		var x := rng.randf_range(0, w)
		var dist := absf(x - peak) / peak
		var top := lerpf(1.0, fy * 0.8, dist)
		var y := rng.randf_range(top, h - 2)
		var lit := 1.0 - (y - top) / maxf(1.0, h - top)
		var c := Color("#4a1622").lerp(Color("#d86a7a"), lit * 0.8)
		_disc(img, x, y, rng.randf_range(1.2, 2.6), c)
		if rng.randf() < 0.2:
			_px(img, int(x), int(y) + 2, Color("#2a0a12"))
	_rect(img, 0, h - 2, w, 2, Color("#2a0a12"))
	glows.append([Vector2(peak, 4), Color("#ff6a8a"), 1.2])


## 도서관: 네온 빌딩 — 윗면은 어두운 보라 옥상(실외기·안테나·네온 테두리), 앞면은 분홍·청록·주황 창이 빽빽한 벽.
static func _neon_tower(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a2234"), Color("#1c1828"))
	var trim: Color = [Color("#e060ff"), Color("#40d8ff"), Color("#ff60a0")][rng.randi_range(0, 2)]
	_rect(img, 0, 0, w, 1, trim)  # 옥상 네온 테두리
	_rect(img, 0, 0, 1, fy, trim.darkened(0.3))
	_rect(img, w - 1, 0, 1, fy, trim.darkened(0.3))
	for k in maxi(1, w * fy / 300):  # 옥상 실외기
		var ux := rng.randi_range(2, maxi(3, w - 10))
		var uy := rng.randi_range(2, maxi(3, fy - 8))
		_rect(img, ux, uy, 7, 5, Color("#3e3648"))
		_rect(img, ux + 1, uy + 1, 5, 1, Color("#56506a"))
		_disc(img, ux + 3.5, uy + 3, 1.5, Color("#241e2c"))
	if fy > 8:  # 안테나
		var ax := rng.randi_range(4, w - 4)
		_rect(img, ax, 2, 1, fy - 4, Color("#6a6478"))
		_px(img, ax, 2, Color("#ff4a5a"))
		glows.append([Vector2(ax, 2), Color("#ff4a5a"), 0.4])
	var cols := [Color("#ff60c0"), Color("#40d8ff"), Color("#ffa040"), Color("#a070ff"), Color("#2a2438")]
	for y in range(fy + 4, h - 4, 4):  # 앞면 창
		for x in range(2, w - 3, 4):
			var c: Color = cols[rng.randi_range(0, 4)] if rng.randf() < 0.75 else cols[4]
			_rect(img, x, y, 2, 2, c)
	_rect(img, 0, fy + 2, w, 1, trim)  # 앞면 네온 띠
	glows.append([Vector2(w / 2, fy + 2), trim, 1.0])
	if w >= 48:
		glows.append([Vector2(w / 4, fy + 10), Color("#40d8ff"), 0.6])
		glows.append([Vector2(w * 3 / 4, fy + 10), Color("#ff60c0"), 0.6])


## 도서관: 다리를 잡아 매는 녹슨 철탑 (격자 기둥 + 위에서 뻗는 사슬)
static func _pylon(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#4a3426"), Color("#3a2a20"))
	for y in range(0, fy, 4):  # 윗면 격자
		_rect(img, 0, y, w, 1, Color("#2a1e16"))
	_rect(img, 0, 0, w, 1, Color("#7a5a3e"))
	for y in range(fy + 2, h - 2, 6):  # 앞면 X 트러스
		_line(img, Vector2(1, y), Vector2(w - 2, y + 5), Color("#6a4a32"))
		_line(img, Vector2(1, y + 5), Vector2(w - 2, y), Color("#6a4a32"))
	_rect(img, 0, fy, 2, FACADE, Color("#5a4030"))
	_rect(img, w - 2, fy, 2, FACADE, Color("#2a1e16"))
	for k in 2:  # 위로 뻗은 사슬 고리
		var x0 := 3 + k * (w - 8)
		for y in range(1, fy - 1, 3):
			_rect(img, x0, y, 2, 2, Color("#8a8a90") if y % 2 else Color("#5a5a62"))
	glows.append([Vector2(w / 2, h - 2), Color("#c060ff"), 0.4])


## 이름 미정 배경 (놋쇠 황소): 위에서 본 용암 기둥 — 윗면은 끓는 용암, 앞면은 흘러내리는 불빛 줄기
static func _lava_pillar(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#e8520e"), Color("#ff8a1a"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 6, [Color("#ffc040"), Color("#ff7a1a"), Color("#c83a0a")])
	for x in range(1, w - 1, 3):  # 앞면: 흘러내리는 줄무늬
		var c := Color("#ffd060") if (x / 3) % 2 == 0 else Color("#e8520e")
		_rect(img, x, fy + 2, 1, FACADE - 4, c)
	_rect(img, 0, h - 2, w, 2, Color("#5a1a0a"))
	glows.append([Vector2(w / 2, fy / 2), Color("#ff8a1a"), 1.2])
	glows.append([Vector2(w / 2, h - 4), Color("#ff6a1a"), 0.8])


## 검은 바위 덩어리 + 용암이 비치는 틈
static func _lava_rock(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a1812"), Color("#1a0c0a"))
	for k in maxi(2, w / 10):
		var a := Vector2(rng.randi_range(1, w - 2), rng.randi_range(1, maxi(2, fy - 2)))
		var b := a + Vector2(rng.randi_range(-8, 8), rng.randi_range(3, 9))
		_line(img, a, b, Color("#c8400e"))
		_px(img, int(a.x), int(a.y), Color("#ffa030"))
	for k in maxi(1, w / 16):
		var x := rng.randi_range(2, w - 3)
		_line(img, Vector2(x, fy + 2), Vector2(x + rng.randi_range(-2, 2), h - 3), Color("#a02a08"))
	glows.append([Vector2(w / 2, fy / 2), Color("#ff5a1a"), 0.5])


## 큰 화로: 테두리에 고리가 달린 청동 그릇, 안에 타오르는 불과 검은 석탄
static func _brazier(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	_lava_rock(img, w, h, rng, glows)
	var fy := h - FACADE
	var cx := w / 2
	var cy := fy / 2 + 2
	var rx := w * 0.38
	var ry := fy * 0.36
	_disc(img, cx, cy + 2, 1.0, Color("#000000"))
	for y in range(int(cy - ry) - 2, int(cy + ry) + 3):  # 청동 테두리 (위에서 본 둥근 그릇)
		for x in range(int(cx - rx) - 2, int(cx + rx) + 3):
			var d := Vector2((x - cx) / (rx + 2.0), (y - cy) / (ry + 2.0)).length()
			if d <= 1.0:
				_px(img, x, y, Color("#6a4a2a") if d > 0.82 else Color("#1a0e0a"))
				if d > 0.82 and d < 0.9:
					_px(img, x, y, Color("#a07a48"))
	for k in 4:  # 테두리 고리
		var a := TAU * k / 4.0 + PI / 4.0
		var q := Vector2(cx + cos(a) * (rx + 1.0), cy + sin(a) * (ry + 1.0))
		_disc(img, q.x, q.y, 2.0, Color("#3a2414"))
		_px(img, int(q.x), int(q.y), Color("#a07a48"))
	for k in 12:  # 불과 석탄
		var q := Vector2(cx + rng.randf_range(-rx * 0.7, rx * 0.7), cy + rng.randf_range(-ry * 0.6, ry * 0.6))
		_disc(img, q.x, q.y, rng.randf_range(1.5, 3.0), [Color("#ffc040"), Color("#ff7a1a"), Color("#2a1410")][k % 3])
	_rect(img, int(cx - rx * 0.6), fy + 3, int(rx * 1.2), 4, Color("#6a4a2a"))  # 앞면의 그릇 몸통
	_rect(img, int(cx - rx * 0.6), fy + 3, int(rx * 1.2), 1, Color("#a07a48"))
	for k in 3:  # 몸통의 얼굴 무늬 자리
		_disc(img, cx - rx * 0.4 + k * rx * 0.4, fy + 5, 1.2, Color("#3a2414"))
	glows.append([Vector2(cx, cy), Color("#ff8a1a"), 1.6])


## 이름 미정 배경 (누구도 울지 않도록): 흰 양초가 빽빽이 선 받침 (녹아내린 촛농)
static func _candle_altar(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#d8ccb8"), Color("#c8bca8"))
	for k in w * fy / 18:  # 위에서 본 양초 머리 + 불꽃
		var q := Vector2(rng.randi_range(2, w - 3), rng.randi_range(2, maxi(3, fy - 3)))
		_disc(img, q.x, q.y, 1.8, Color("#f0e8d8"))
		_px(img, int(q.x), int(q.y), Color("#ffd060"))
		_px(img, int(q.x), int(q.y) - 1, Color("#ff8a2a"))
	for x in range(1, w - 1, 3):  # 앞면: 흘러내린 촛농 줄
		_rect(img, x, fy + 2, 2, rng.randi_range(4, FACADE - 4), Color("#f0e8d8"))
	glows.append([Vector2(w / 2, fy / 2), Color("#ffb050"), 1.2])


## 수북이 쌓인 부적 더미
static func _tag_heap(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#5a2a14"), Color("#3a1a0c"))
	for k in w * h / 7:
		var x := rng.randi_range(0, w - 4)
		var y := rng.randi_range(0, h - 4)
		var vert := rng.randi() % 2 == 0
		var col: Color = [Color("#e8862a"), Color("#c8601a"), Color("#f0a040"), Color("#a8481a")][rng.randi() % 4]
		if y > fy:
			col = col.darkened(0.3)
		_rect(img, x, y, 2 if vert else 4, 4 if vert else 2, col)
		_px(img, x + 1, y + 1, Color("#7a2a10"))
	_rect(img, 0, fy, w, 1, Color("#2a1008"))
	glows.append([Vector2(w / 2, fy / 2), Color("#ff8a2a"), 0.5])


## 이름 미정 배경 (신사 요정): 위에서 본 떨어지는 물기둥 — 윗면은 물보라, 앞면은 빛나는 물줄기
static func _waterfall(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#2a9a80"), Color("#3ac8a0"))
	_speckle(img, Rect2i(0, 0, w, fy), rng, w * fy / 5, [Color("#8affd8"), Color("#5ae8c0"), Color("#1a6a5a")])
	for x in range(1, w - 1, 2):  # 앞면: 떨어지는 물줄기
		var c := Color("#b8fff0") if (x / 2) % 3 == 0 else (Color("#5ae8c0") if (x / 2) % 3 == 1 else Color("#2a9a80"))
		_rect(img, x, fy + 2, 1, FACADE - 4, c)
	_rect(img, 0, h - 3, w, 3, Color("#d8fff4"))  # 바닥에 부딪히는 물보라
	glows.append([Vector2(w / 2, fy / 2), Color("#5ae8c0"), 1.1])
	glows.append([Vector2(w / 2, h - 4), Color("#8affd8"), 0.8])


## 빛나는 청록 수정 덩어리 (윗면은 깎인 면, 앞면은 갈라진 금)
static func _crystal_mound(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#1a3a34"), Color("#0e2420"))
	var cx := w / 2.0
	var cy := fy / 2.0
	var rx := w * 0.42
	var ry := fy * 0.42
	for y in fy:
		for x in w:
			var u := Vector2((x - cx) / rx, (y - cy) / ry)
			if u.length() > 1.0:
				continue
			var facet := int(floor((atan2(u.y, u.x) + PI) / (TAU / 6.0)))
			var c: Color = [Color("#3ae8b0"), Color("#5af0c8"), Color("#2ac898"), Color("#7affd8"), Color("#28b088"), Color("#4adcb0")][facet % 6]
			if u.length() > 0.85:
				c = Color("#1a8a6a")
			_px(img, x, y, c)
	for k in 4:  # 면 사이 금
		var a := TAU * k / 4.0 + rng.randf() * 0.5
		_line(img, Vector2(cx, cy), Vector2(cx + cos(a) * rx * 0.9, cy + sin(a) * ry * 0.9), Color("#b8fff0"))
	_rect(img, int(cx - rx * 0.8), fy + 2, int(rx * 1.6), FACADE - 5, Color("#2ac898"))
	_rect(img, int(cx - rx * 0.8), fy + 2, int(rx * 1.6), 1, Color("#8affd8"))
	for k in 3:
		var x := int(cx - rx * 0.6 + k * rx * 0.6)
		_line(img, Vector2(x, fy + 3), Vector2(x + 2, h - 4), Color("#1a6a5a"))
	glows.append([Vector2(cx, cy), Color("#3ae8b0"), 1.5])


## 젖은 동굴 바위 (이끼 같은 청록 얼룩)
static func _cave_rock(img: Image, w: int, h: int, rng: RandomNumberGenerator, glows: Array) -> void:
	var fy := _frame(img, w, h, rng, Color("#14302a"), Color("#0a1c18"))
	for k in maxi(3, w / 6):
		_disc(img, rng.randi_range(2, w - 3), rng.randi_range(2, maxi(3, fy - 3)), rng.randf_range(1.2, 2.6), Color("#1e4a40"))
	for k in maxi(2, w / 12):
		var x := rng.randi_range(2, w - 3)
		_line(img, Vector2(x, fy + 2), Vector2(x, h - 3), Color("#2a6a5a"))
	glows.append([Vector2(w / 2, fy / 2), Color("#2ac898"), 0.4])


# ───────────────────────── 소품 ─────────────────────────

static func prop(theme: String, kind: String, variant: int = 0) -> ImageTexture:
	if Stage4Art.has(theme):
		return Stage4Art.prop(theme, kind, variant)
	var key := "st3_%s_%s_%d" % [theme, kind, variant]
	match kind:
		"barrier":  # 흰 바리케이드 + 주황 띠
			return PlaceholderArt._make(key, 16, 14, func(img: Image) -> void:
				_rect(img, 0, 3, 16, 6, Color("#e8eef8"))
				_rect(img, 0, 3, 16, 1, Color("#ffffff"))
				_rect(img, 0, 6, 16, 1, Color("#e88a3a"))
				_rect(img, 1, 9, 2, 5, Color("#5a6070"))
				_rect(img, 13, 9, 2, 5, Color("#5a6070"))
			)
		"suitcase":
			return PlaceholderArt._make(key, 12, 10, func(img: Image) -> void:
				var c: Color = [Color("#3a4a9a"), Color("#6a3a4a"), Color("#3a3a5a"), Color("#5a4a8a")][variant % 4]
				_rect(img, 1, 3, 10, 7, c)
				_rect(img, 1, 3, 10, 1, c.lightened(0.25))
				_rect(img, 4, 1, 4, 2, Color("#1a1a22"))
				_rect(img, 5, 5, 2, 2, Color("#c8c8d0"))
			)
		"green_case":  # 초록 K사 운반함
			return PlaceholderArt._make(key, 14, 18, func(img: Image) -> void:
				_rect(img, 1, 2, 12, 16, Color("#2a7a4a"))
				_rect(img, 1, 2, 12, 2, Color("#3aa060"))
				_rect(img, 3, 6, 8, 5, Color("#e8f0e8"))
				_rect(img, 5, 7, 1, 3, Color("#2a7a4a"))
				_px(img, 6, 8, Color("#2a7a4a"))
				_px(img, 7, 7, Color("#2a7a4a"))
				_px(img, 7, 9, Color("#2a7a4a"))
				_rect(img, 1, 14, 12, 1, Color("#e84a4a"))
			)
		"rock":
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				_disc(img, 7, 6, 5.0, Color("#3a3434"))
				_disc(img, 6, 5, 3.5, Color("#4a4444"))
				_rect(img, 3, 1, 6, 2, Color("#d8b0b8"))
			)
		"leaf_pile":
			return PlaceholderArt._make(key, 16, 8, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 7 + variant
				for k in 20:
					_px(img, rng.randi_range(1, 14), rng.randi_range(2, 7), [Color("#7a2a1a"), Color("#5a1a12"), Color("#9a3a22")][k % 3])
			)
		"lamp_post":  # 검은 철 가로등 (켜지지 않음)
			return PlaceholderArt._make(key, 8, 30, func(img: Image) -> void:
				_rect(img, 3, 4, 2, 26, Color("#141212"))
				_rect(img, 1, 0, 6, 5, Color("#1e1a1a"))
				_rect(img, 2, 1, 4, 3, Color("#ffb060") if theme == "kalf_village" else Color("#3a2a2a"))
				_rect(img, 1, 28, 6, 2, Color("#141212"))
			)
		"sign_board":  # 글씨 없는 낡은 나무 표지판
			return PlaceholderArt._make(key, 16, 16, func(img: Image) -> void:
				_rect(img, 2, 8, 2, 8, Color("#3a2216"))
				_rect(img, 12, 8, 2, 8, Color("#3a2216"))
				_rect(img, 0, 1, 16, 8, Color("#6a4a32"))
				_rect(img, 0, 4, 16, 1, Color("#4a3022"))
				_rect(img, 0, 0, 16, 2, Color("#e0c8cc"))
			)
		"burning_debris":
			return PlaceholderArt._make(key, 16, 16, func(img: Image) -> void:
				_rect(img, 2, 12, 12, 3, Color("#2a1810"))
				_line(img, Vector2(3, 14), Vector2(12, 9), Color("#3a2216"))
				for k in 6:
					var x := 4 + k * 2
					for y in range(4 + (k * 3) % 5, 12):
						_px(img, x + (y % 2), y, Color("#ffe070") if y < 7 else Color("#ff7a20"))
			)
		"snow_pile":
			return PlaceholderArt._make(key, 16, 8, func(img: Image) -> void:
				var c := Color("#dcd2e8") if theme == "kalf_village" else Color("#d8c8c0")
				_disc(img, 6, 6, 4.5, c)
				_disc(img, 11, 6.5, 3.5, c.darkened(0.08))
			)
		"barrel":
			return PlaceholderArt._make(key, 12, 14, func(img: Image) -> void:
				_rect(img, 2, 2, 8, 12, Color("#5a3a22"))
				_rect(img, 2, 4, 8, 1, Color("#2a1a10"))
				_rect(img, 2, 10, 8, 1, Color("#2a1a10"))
				_rect(img, 2, 1, 8, 2, Color("#dcd2e8"))
			)
		"stake":  # 늘어선 나무 말뚝
			return PlaceholderArt._make(key, 8, 30, func(img: Image) -> void:
				_rect(img, 3, 2, 2, 28, Color("#2a1a14"))
				_px(img, 3, 1, Color("#2a1a14"))
				_rect(img, 1, 8, 6, 1, Color("#1a100c"))
				_rect(img, 4, 3, 1, 25, Color("#3e2a20"))
			)
		"debris":
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 33 + variant
				for k in 6:
					_rect(img, rng.randi_range(0, 11), rng.randi_range(3, 8), rng.randi_range(3, 5), 2, [Color("#2a1a14"), Color("#3a3232"), Color("#4a2a1a")][k % 3])
			)
		"candle":
			return PlaceholderArt._make(key, 10, 12, func(img: Image) -> void:
				_rect(img, 1, 10, 8, 2, Color("#3a3430"))
				_rect(img, 2, 5, 2, 5, Color("#e8dcc0"))
				_rect(img, 6, 7, 2, 3, Color("#d8ccb0"))
				_px(img, 2, 4, Color("#ffe080"))
				_px(img, 3, 3, Color("#fff4c0"))
				_px(img, 6, 6, Color("#ffe080"))
			)
		"rubble":
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				_disc(img, 5, 6, 3.5, Color("#2e2a26"))
				_disc(img, 10, 7, 2.5, Color("#3a3430"))
				_rect(img, 2, 8, 12, 2, Color("#1a1816"))
			)
		"lump", "lump_tall":
			return PlaceholderArt._make(key, 16, 18 if kind == "lump_tall" else 10, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 55 + variant
				var hh := 18 if kind == "lump_tall" else 10
				for k in 30 if kind == "lump_tall" else 14:
					var y := rng.randf_range(2, hh - 2)
					var spread := 7.0 * (y / hh)
					_disc(img, 8 + rng.randf_range(-spread, spread), y, rng.randf_range(1.2, 2.2), Color("#4a1622").lerp(Color("#d86a7a"), 1.0 - y / hh))
			)
		"chain_post":  # 녹슨 쇠기둥 + 늘어진 사슬
			return PlaceholderArt._make(key, 16, 18, func(img: Image) -> void:
				_rect(img, 1, 4, 4, 14, Color("#5a4030"))
				_rect(img, 1, 4, 1, 14, Color("#7a5a3e"))
				_rect(img, 0, 2, 6, 3, Color("#3a2a20"))
				for k in 6:
					var x := 5 + k * 2
					var y := 6 + int(round(3.0 * sin(PI * k / 5.0)))
					_rect(img, x, y, 2, 2, Color("#8a8a92") if k % 2 else Color("#5e5e66"))
			)
		"neon_sign":  # 글씨 없는 네온 간판 (분홍 테 + 청록 줄)
			return PlaceholderArt._make(key, 16, 20, func(img: Image) -> void:
				var c: Color = [Color("#ff60c0"), Color("#40d8ff"), Color("#a070ff")][variant % 3]
				_rect(img, 7, 10, 2, 10, Color("#2a2430"))
				_rect(img, 1, 1, 14, 9, Color("#1a1422"))
				_rect(img, 1, 1, 14, 1, c)
				_rect(img, 1, 9, 14, 1, c)
				_rect(img, 1, 1, 1, 9, c)
				_rect(img, 14, 1, 1, 9, c)
				_rect(img, 4, 4, 8, 1, c.lightened(0.3))
				_rect(img, 4, 6, 5, 1, Color("#40d8ff") if variant % 3 != 1 else Color("#ff60c0"))
			)
		"neon_lamp":  # 보랏빛 가로등
			return PlaceholderArt._make(key, 10, 30, func(img: Image) -> void:
				_rect(img, 4, 4, 2, 26, Color("#2a2430"))
				_rect(img, 1, 1, 8, 4, Color("#1a1620"))
				_rect(img, 2, 3, 6, 2, Color("#e0a0ff"))
				_rect(img, 2, 28, 6, 2, Color("#2a2430"))
			)
		"gear_scrap":  # 바닥에 떨어진 녹슨 톱니바퀴 조각
			return PlaceholderArt._make(key, 16, 12, func(img: Image) -> void:
				_disc(img, 8, 7, 5.0, Color("#6a4a30"))
				for k in 8:
					var a := TAU * k / 8.0
					_disc(img, 8 + cos(a) * 5.5, 7 + sin(a) * 4.0, 1.3, Color("#5a3e28"))
				_disc(img, 8, 7, 2.0, Color("#2a1e16"))
				_px(img, 6, 5, Color("#8a6a48"))
			)
		"ember_rock":  # 불씨가 남은 검은 바위
			return PlaceholderArt._make(key, 14, 10, func(img: Image) -> void:
				_disc(img, 7, 6, 5.0, Color("#1e100c"))
				_disc(img, 6, 5, 3.0, Color("#2e1a14"))
				_px(img, 8, 7, Color("#ff7a1a"))
				_px(img, 4, 6, Color("#c8400e"))
				if variant % 2:
					_px(img, 9, 4, Color("#ffc040"))
			)
		"ground_fire":  # 바닥에서 타오르는 작은 불꽃
			return PlaceholderArt._make(key, 12, 16, func(img: Image) -> void:
				_disc(img, 6, 13, 4.0, Color("#c83a0a"))
				_disc(img, 6, 10, 3.0, Color("#ff7a1a"))
				_disc(img, 6, 7, 2.0, Color("#ffc040"))
				_px(img, 6, 3, Color("#ffe080"))
				_px(img, 4, 5, Color("#ff9a2a"))
			)
		"horn_arc":  # 땅에서 솟아 휘어 오른 거대한 뼈 고리 (일부)
			return PlaceholderArt._make(key, 24, 30, func(img: Image) -> void:
				for i in 40:
					var t := i / 39.0
					var q := Vector2(3 + 18 * t, 29 - 26 * sin(t * PI * 0.5))
					var r := lerpf(3.0, 1.2, t)
					_disc(img, q.x, q.y, r + 0.6, Color("#140a08"))
					_disc(img, q.x, q.y, r, Color("#4a2a20"))
					_px(img, int(q.x), int(q.y - r * 0.5), Color("#c8602a"))
			)
		"candle_one":  # 흰 양초 하나 (녹아내린 촛농)
			return PlaceholderArt._make(key, 8, 16, func(img: Image) -> void:
				var hh := 8 + variant % 3 * 2
				_rect(img, 2, 15 - hh, 4, hh, Color("#f0e8d8"))
				_rect(img, 5, 15 - hh, 1, hh, Color("#c8bca8"))
				_rect(img, 1, 14, 6, 2, Color("#e8dcc8"))
				_px(img, 4, 14 - hh, Color("#ffd060"))
				_px(img, 4, 13 - hh, Color("#ff8a2a"))
			)
		"candle_group":  # 키가 다른 양초 무리
			return PlaceholderArt._make(key, 16, 18, func(img: Image) -> void:
				for k in 4:
					var x := 1 + k * 4
					var hh := [12, 7, 14, 9][(k + variant) % 4] as int
					_rect(img, x, 17 - hh, 3, hh, Color("#f0e8d8"))
					_px(img, x + 2, 17 - hh, Color("#c8bca8"))
					_px(img, x + 1, 16 - hh, Color("#ffd060"))
				_rect(img, 0, 16, 16, 2, Color("#e8dcc8"))
			)
		"tag_scatter":  # 바닥에 흩어진 부적 몇 장
			return PlaceholderArt._make(key, 16, 10, func(img: Image) -> void:
				var rng := RandomNumberGenerator.new()
				rng.seed = 41 + variant
				for k in 5:
					var x := rng.randi_range(0, 11)
					var y := rng.randi_range(0, 6)
					_rect(img, x, y, 4, 3, [Color("#e8862a"), Color("#f0a040"), Color("#c8601a")][k % 3])
					_px(img, x + 1, y + 1, Color("#7a2a10"))
			)
		"crystal_shard":  # 바닥에서 솟은 작은 청록 수정
			return PlaceholderArt._make(key, 12, 16, func(img: Image) -> void:
				for i in 12:
					var hw := int(round(3.0 * (1.0 - i / 12.0))) + 1
					_rect(img, 6 - hw, 15 - i, hw, 1, Color("#2ac898"))
					_rect(img, 6, 15 - i, hw, 1, Color("#5af0c8"))
				_px(img, 6, 3, Color("#b8fff0"))
				if variant % 2:
					for i in 6:
						_rect(img, 1, 15 - i, 2, 1, Color("#3ae8b0"))
			)
		"glow_fungus":  # 물가의 작은 빛나는 버섯 무리
			return PlaceholderArt._make(key, 14, 10, func(img: Image) -> void:
				for k in 3:
					var x := 2 + k * 4 + (variant % 2)
					var y := 5 + (k % 2) * 2
					_rect(img, x + 1, y + 1, 1, 9 - y - 1, Color("#1a4a40"))
					_rect(img, x - 1, y, 4, 2, Color("#5ae8c0"))
					_px(img, x, y, Color("#b8fff0"))
			)
		"stalagmite":  # 젖은 석순
			return PlaceholderArt._make(key, 12, 20, func(img: Image) -> void:
				for i in 18:
					var hw := int(round(4.5 * (1.0 - i / 18.0))) + 1
					_rect(img, 6 - hw, 19 - i, hw * 2, 1, Color("#14302a"))
					_px(img, 6 - hw, 19 - i, Color("#2a6a5a"))
				_px(img, 6, 2, Color("#5ae8c0"))
			)
		"broken_column":  # 부서진 돌기둥 밑동
			return PlaceholderArt._make(key, 14, 18, func(img: Image) -> void:
				_rect(img, 2, 5, 10, 13, Color("#3a2420"))
				_rect(img, 2, 5, 2, 13, Color("#4a302a"))
				for x in [5, 8]:
					_rect(img, x, 6, 1, 12, Color("#24140e"))
				_rect(img, 1, 15, 12, 3, Color("#2a1814"))
				_px(img, 3, 4, Color("#3a2420"))
				_px(img, 7, 3, Color("#3a2420"))
				_px(img, 10, 4, Color("#3a2420"))
			)
	return PlaceholderArt._make("st3_none", 1, 1, func(_img: Image) -> void: pass)
