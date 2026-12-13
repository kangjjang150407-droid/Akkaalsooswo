# PROJECT MOON: CITY SURVIVAL — 게임 프로젝트 (비공식 팬게임)

Project Moon 세계관 기반 **비공식·비상업 팬게임**의 Godot 프로젝트다. 설계는 `../docs/` 와 설계 문서(Claude Docs)를 따른다.

- 엔진: Godot 4.8 (GDScript, Compatibility 렌더러)
- 화면: 가로 전용 (Android `userLandscape`), 내부 해상도 640×360, 화면비에 따라 시야 확장
- 현재 단계: **7단계 최적화 및 APK** — 6단계 그래픽 개선(조명·파티클·셰이더·수감자별 카드 연출·UI) 완료, 5단계 멀티플레이는 솔로 결정으로 건너뜀. 성능 측정: `xvfb-run -a godot --rendering-driver opengl3 --script res://tests/perf.gd [-- 스테이지번호]`

## 폴더

| 폴더 | 내용 |
| --- | --- |
| `src/core` | 진입점(`main.gd`), 입력 등록 |
| `src/player` | 단테 (이동, 기본 공격, 회피, 체력·정신력) |
| `src/enemy` | 뒷골목 불량배 (게임 오리지널 일반 적) |
| `src/world` | 맵 생성, 카메라, 전리품 |
| `src/inventory` | 인벤토리 로직 (화면과 분리) |
| `src/data` | 아이템 데이터 (`items.json`, 원작 검증 상태 포함) |
| `src/ui` | 가로 HUD, 가방 팝업, 테마 |
| `src/vfx` | 참격, 피격 불꽃, 피해 숫자 |
| `src/art` | **임시 에셋**: 코드로 그린 플레이스홀더 픽셀 아트. `char_frames.gd`(단테·불량배 애니메이션), `sinner_art.gd`(수감자와 공격 동작), `backstreet_art.gd`(뒷골목 타일·건물·소품) |
| `tests` | 단위 테스트, 스모크 테스트, 스크린샷 스크립트 |

## 실행·테스트·빌드

```bash
# 에디터로 열기
godot --path game -e

# PC에서 실행 (마우스 클릭이 터치로 동작, 키보드: WASD 이동 / J 공격 / K 회피 / I 가방 / 1~4 퀵슬롯)
godot --path game

# 테스트 (단위 + 실제 씬 자동 조작)
godot --headless --path game --script res://tests/run_tests.gd

# Android 디버그 APK (Android SDK, export templates, 디버그 키스토어가 설정되어 있어야 함)
godot --headless --path game --export-debug "Android" ../build/PMCitySurvival-debug.apk
```

## 사용한 외부 자원

- 폰트 `assets/fonts/Galmuri11.ttf` — Galmuri (Lee Minseo), SIL Open Font License 1.1. 라이선스: `assets/fonts/Galmuri-LICENSE.txt`
- 그 외 그래픽은 모두 코드로 그린 임시 에셋이다. 원작 게임 파일에서 추출한 자원은 쓰지 않는다.
