# 스테이지 4 트레일러 편집 (스테이지 4 는 아직 만들지 않음: 배경 테마와 적을 직접 깔아 찍은 장면).
# 입력: game/tests/trailer.gd 로 녹화한 c01.avi ~ c13.avi (작업 폴더). 출력: stage4_trailer.mp4
# 실행: python3 make_trailer_stage4.py <작업 폴더> <Galmuri 글꼴 폴더> <bgm 폴더>
import subprocess, sys, os, json
from PIL import Image, ImageDraw, ImageFont

D, F, BGM = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = 1280, 720
RED = (200, 40, 36); GOLD = (242, 194, 48); WHITE = (236, 232, 224); DIM = (170, 166, 160)
DISC = 'Project Moon 비공식 팬게임 · 비상업 · 원작사와 무관'


def font(sz, b=True):
    return ImageFont.truetype(os.path.join(F, 'Galmuri11-Bold.ttf' if b else 'Galmuri11.ttf'), sz)


def text(d, xy, s, f, fill, anchor='la', shadow=True):
    if shadow:
        d.text((xy[0] + 3, xy[1] + 3), s, font=f, fill=(0, 0, 0, 255), anchor=anchor)
    d.text(xy, s, font=f, fill=fill, anchor=anchor)


# (장면, 스테이지, 큰 글씨, 작은 글씨)
CLIPS = [
    ('c01', '4-1 ~ 4-5', 'K사 연구소', 'K사 드론 · 해킹당한 K사 재생 드론 · K사 1·2등급 적출직'),
    ('c02', '4-6 ~ 4-10', '파괴된 K사 연구소', '완성된 철공 기계 로봇 · 완성된 톱니 기계 로봇'),
    ('c03', '4-11', '로보토미 코퍼레이션 지부', '장미스패너 공방 해결사 · 장미스패너 공방 대표 니코'),
    ('c04', '4-12 ~ 4-14', '로보토미 코퍼레이션 지부', '로보토미 E.G.O::출렁임 · 로보토미 E.G.O::홍적'),
    ('c05', '4-15', '로보토미 코퍼레이션 지부', '로보토미 E.G.O::홍적 · 로보토미 E.G.O::홍적 - 마리르'),
    ('c06', '4-16', '놋쇠 황소', ''),
    ('c07', '4-17', '과거', 'T사 징수직 3등급 직원'),
    ('c08', '4-18', '동백', '결투 — 로보토미 E.G.O::여우비'),
    ('c09', '4-18', '동백', '알싸한 꽃향기 — 개화 E.G.O::동백'),
    ('c10', '4-19', '신사 요정', ''),
    ('c11', '4-20', '누구도 울지 않도록', ''),
    ('c12', '4-21', '동랑', '자아심도 — 뒤틀림'),
    ('c13', '4-21', '동랑', '자아심도 — 개화 E.G.O::마름'),
]
BOSS_FROM = 'c06'  # 이 장면부터 보스 음악


def caption(path, tag, big, small):
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # 아래쪽을 살짝 어둡게
    for y in range(H - 200, H):
        a = int(170 * (y - (H - 200)) / 200)
        d.line((0, y, W, y), fill=(0, 0, 0, a))
    x, y = 56, H - 150
    tw = d.textlength(tag, font=font(26))
    d.rectangle((x, y, x + tw + 28, y + 42), fill=RED + (255,))
    d.text((x + 14, y + 8), tag, font=font(26), fill=WHITE + (255,))
    text(d, (x, y + 54), big, font(44), WHITE + (255,))
    if small:
        text(d, (x, y + 108), small, font(24, False), GOLD + (255,))
    img.save(path)


def card(path, lines):
    img = Image.new('RGB', (W, H), (10, 8, 12))
    d = ImageDraw.Draw(img)
    for (s, sz, b, col, yy) in lines:
        if s == '|bar|':
            d.rectangle((W // 2 - 220, yy, W // 2 + 220, yy + 6), fill=RED)
            continue
        text(d, (W // 2, yy), s, font(sz, b), col, anchor='ma')
    img.save(path)


def run(args):
    subprocess.run(args, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def dur(p):
    out = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'json', p], capture_output=True, text=True).stdout
    return float(json.loads(out)['format']['duration'])


ENC = ['-c:v', 'libx264', '-crf', '19', '-preset', 'medium', '-pix_fmt', 'yuv420p', '-r', '30', '-c:a', 'aac', '-b:a', '160k', '-ar', '48000', '-ac', '2']
parts = []

# 시작 화면
card(f'{D}/intro.png', [('PM City Survival', 30, True, DIM, 250), ('스테이지 4', 84, True, WHITE, 300), ('|bar|', 0, 0, 0, 410), ('4-1 ~ 4-21', 30, False, GOLD, 440)])
run(['ffmpeg', '-y', '-loop', '1', '-t', '3.2', '-i', f'{D}/intro.png', '-f', 'lavfi', '-t', '3.2', '-i', 'anullsrc=r=48000:cl=stereo',
     '-vf', 'fade=in:0:15,fade=out:st=2.7:d=0.5', *ENC, '-shortest', f'{D}/p_intro.mp4'])
parts.append(f'{D}/p_intro.mp4')

boss_t = None
t = 3.2
for (c, tag, big, small) in CLIPS:
    src = f'{D}/{c}.avi'
    dd = dur(src)
    if c == BOSS_FROM:
        boss_t = t
    caption(f'{D}/cap_{c}.png', tag, big, small)
    fo = max(0.0, dd - 0.3)
    co = max(0.0, dd - 0.6)
    run(['ffmpeg', '-y', '-i', src, '-loop', '1', '-i', f'{D}/cap_{c}.png',
         '-filter_complex', f'[1:v]format=rgba,fade=in:st=0.25:d=0.4:alpha=1,fade=out:st={co}:d=0.4:alpha=1[cap];[0:v][cap]overlay=0:0:shortest=1,fade=in:0:8,fade=out:st={fo}:d=0.3[v];[0:a]volume=0.55,afade=in:d=0.2,afade=out:st={fo}:d=0.3[a]',
         '-map', '[v]', '-map', '[a]', '-t', str(dd), *ENC, f'{D}/p_{c}.mp4'])
    parts.append(f'{D}/p_{c}.mp4')
    t += dd

# 끝 화면
card(f'{D}/outro.png', [('스테이지 4', 72, True, WHITE, 230), ('|bar|', 0, 0, 0, 330), ('K사 연구소에서 자아심도까지 · 4-1 ~ 4-21', 28, False, GOLD, 360), ('준비 중', 40, True, WHITE, 420), (DISC, 20, False, DIM, 640)])
run(['ffmpeg', '-y', '-loop', '1', '-t', '4.0', '-i', f'{D}/outro.png', '-f', 'lavfi', '-t', '4.0', '-i', 'anullsrc=r=48000:cl=stereo',
     '-vf', 'fade=in:0:15,fade=out:st=3.2:d=0.8', *ENC, '-shortest', f'{D}/p_outro.mp4'])
parts.append(f'{D}/p_outro.mp4')
total = t + 4.0

with open(f'{D}/list.txt', 'w') as fl:
    for p in parts:
        fl.write(f"file '{p}'\n")
run(['ffmpeg', '-y', '-f', 'concat', '-safe', '0', '-i', f'{D}/list.txt', '-c', 'copy', f'{D}/joined.mp4'])

# 배경 음악: 4-1 ~ 4-15 facility, 4-16 부터 boss (게임에 이미 있는 곡, 코드로 만든 음악)
b1 = boss_t + 0.6
run(['ffmpeg', '-y', '-i', f'{D}/joined.mp4', '-stream_loop', '-1', '-i', f'{BGM}/facility.ogg', '-stream_loop', '-1', '-i', f'{BGM}/boss.ogg',
     '-filter_complex',
     f'[1:a]atrim=0:{b1},afade=in:d=1.5,afade=out:st={b1 - 1.2}:d=1.2,volume=0.8[m1];'
     f'[2:a]atrim=0:{total - boss_t + 0.5},afade=in:d=0.6,afade=out:st={total - boss_t - 2.0}:d=2.0,volume=0.8,adelay={int(boss_t * 1000)}|{int(boss_t * 1000)}[m2];'
     f'[0:a][m1][m2]amix=inputs=3:duration=first:normalize=0,alimiter=limit=0.95[a]',
     '-map', '0:v', '-map', '[a]', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', f'{D}/stage4_trailer.mp4'])
print('ok', round(total, 2), 's', 'boss music from', round(boss_t, 2))
