#!/usr/bin/env python3
"""게임 배경음악·효과음 생성기 (게임 오리지널 합성 음원).

공식 음원은 쓰지 않는다. 모든 소리는 이 스크립트가 수식으로 합성한다.
실행: python3 tools/gen_audio.py  →  game/assets/audio/{bgm,sfx}/
배경음악은 OGG(Vorbis), 효과음은 16-bit WAV. 배경음악은 끝과 처음이 이어지도록
꼬리(잔향)를 앞쪽에 겹쳐 넣어 끊김 없이 반복된다.
"""
import os
import subprocess
import sys
import wave

import numpy as np

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "assets", "audio")
rng = np.random.default_rng(20261212)


# ------------------------------------------------------------------ 기본 도구
def t_axis(dur):
    return np.arange(int(dur * SR)) / SR


def mtof(m):
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


def env_adsr(n, a=0.005, d=0.1, s=0.6, r=0.1, hold=None):
    """n 샘플 길이. hold = 서스테인 끝(초). 없으면 n 에서 r 을 뺀 지점."""
    tt = np.arange(n) / SR
    total = n / SR
    h = total - r if hold is None else hold
    e = np.empty(n)
    e[:] = s
    m = tt < a
    e[m] = tt[m] / max(a, 1e-6)
    m = (tt >= a) & (tt < a + d)
    e[m] = 1.0 - (1.0 - s) * (tt[m] - a) / max(d, 1e-6)
    m = tt >= h
    e[m] = s * np.clip(1.0 - (tt[m] - h) / max(r, 1e-6), 0, 1)
    return e


def env_exp(n, tau):
    return np.exp(-np.arange(n) / SR / tau)


def osc(kind, freq, n, phase=0.0, harmonics=12):
    tt = np.arange(n) / SR
    if np.isscalar(freq):
        ph = 2 * np.pi * freq * tt + phase
        f0 = freq
    else:
        ph = 2 * np.pi * np.cumsum(freq) / SR + phase
        f0 = float(np.max(freq))
    if kind == "sine":
        return np.sin(ph)
    out = np.zeros(n)
    nyq = SR / 2
    for k in range(1, harmonics + 1):
        if f0 * k >= nyq * 0.9:
            break
        if kind == "saw":
            out += np.sin(k * ph) / k
        elif kind == "square":
            if k % 2:
                out += np.sin(k * ph) / k
        elif kind == "tri":
            if k % 2:
                out += ((-1) ** ((k - 1) // 2)) * np.sin(k * ph) / (k * k)
    return out * (0.6 if kind != "tri" else 0.8)


def noise(n):
    return rng.uniform(-1, 1, n)


def fft_filter(x, lo=None, hi=None):
    """주파수 영역에서 자르는 간단한 필터 (lo 이하 / hi 이상 제거, 부드러운 경사)."""
    n = len(x)
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(n, 1 / SR)
    g = np.ones_like(f)
    if hi is not None:
        g *= 1.0 / (1.0 + (f / hi) ** 4)
    if lo is not None:
        g *= 1.0 / (1.0 + (lo / np.maximum(f, 1e-3)) ** 4)
    return np.fft.irfft(X * g, n)


def reverb(x, wet=0.25, decay=1.6, pre=0.02, bright=6000):
    n_ir = int(SR * decay * 1.5)
    ir = noise(n_ir) * np.exp(-np.arange(n_ir) / SR / (decay / 6.9))
    ir = fft_filter(ir, lo=200, hi=bright)
    ir[: int(pre * SR)] = 0
    ir /= np.sqrt(np.sum(ir ** 2)) + 1e-9
    m = len(x) + n_ir
    size = 1 << (m - 1).bit_length()
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)[:m]
    out = np.zeros(m)
    out[: len(x)] += x * (1 - wet * 0.5)
    out += y * wet
    return out


def place(buf, sig, start_s, gain=1.0):
    i = int(start_s * SR)
    if i >= len(buf):
        return
    j = min(len(buf), i + len(sig))
    buf[i:j] += sig[: j - i] * gain


def soft_limit(x, drive=1.0):
    return np.tanh(x * drive) / np.tanh(drive)


def normalize(x, peak=0.89):
    m = np.max(np.abs(x)) + 1e-9
    return x * (peak / m)


# ------------------------------------------------------------------ 악기
def rhodes(m, dur, vel=1.0):
    f = mtof(m)
    n = int(dur * SR)
    tine = np.sin(2 * np.pi * f * t_axis(dur) + 0.9 * env_exp(n, 0.25) * np.sin(2 * np.pi * f * 14 * t_axis(dur)) * 0.15)
    body = osc("sine", f, n) + 0.25 * osc("sine", f * 2, n) * env_exp(n, 0.6)
    e = env_adsr(n, a=0.004, d=0.5, s=0.5, r=min(0.3, dur * 0.4)) * env_exp(n, 2.5)
    return (0.6 * body + 0.4 * tine) * e * vel


def bell(m, dur, ratio=3.5, index=2.2, tau=0.9, vel=1.0):
    """FM 종소리 (오르골·금속 종)."""
    f = mtof(m)
    n = int(dur * SR)
    tt = t_axis(dur)
    ie = index * env_exp(n, tau * 0.5)
    s = np.sin(2 * np.pi * f * tt + ie * np.sin(2 * np.pi * f * ratio * tt))
    e = env_adsr(n, a=0.002, d=0.05, s=1.0, r=0.05) * env_exp(n, tau)
    return s * e * vel


def pluck(m, dur, bright=3000, vel=1.0, tau=0.35):
    f = mtof(m)
    n = int(dur * SR)
    s = osc("saw", f, n, harmonics=24) + 0.3 * osc("square", f * 0.5, n, harmonics=12)
    s = fft_filter(s, hi=bright)
    e = env_adsr(n, a=0.002, d=0.05, s=1.0, r=0.04) * env_exp(n, tau)
    return s * e * vel


def pad(ms, dur, cutoff=1400, vel=1.0, detune=0.12, kind="saw"):
    n = int(dur * SR)
    s = np.zeros(n)
    for m in ms:
        for d in (-detune, 0.0, detune):
            s += osc(kind, mtof(m + d), n, phase=rng.uniform(0, 6.28), harmonics=16)
    s = fft_filter(s, hi=cutoff)
    e = env_adsr(n, a=min(0.6, dur * 0.3), d=0.2, s=0.85, r=min(0.6, dur * 0.3))
    return s * e * vel / max(1, len(ms))


def bass(m, dur, kind="sine", cutoff=600, vel=1.0, tau=None):
    f = mtof(m)
    n = int(dur * SR)
    if kind == "sine":
        s = osc("sine", f, n) + 0.15 * osc("sine", 2 * f, n)
    else:
        s = fft_filter(osc(kind, f, n, harmonics=20), hi=cutoff)
    e = env_adsr(n, a=0.004, d=0.08, s=0.8, r=min(0.08, dur * 0.3))
    if tau:
        e *= env_exp(n, tau)
    return s * e * vel


def kick(vel=1.0, tone=52):
    dur = 0.35
    n = int(dur * SR)
    tt = t_axis(dur)
    f = tone + 110 * np.exp(-tt / 0.03)
    s = np.sin(2 * np.pi * np.cumsum(f) / SR)
    click = fft_filter(noise(n), lo=1500) * env_exp(n, 0.004) * 0.3
    return (s * env_exp(n, 0.13) + click) * vel


def snare(vel=1.0, tone=190):
    dur = 0.25
    n = int(dur * SR)
    body = osc("sine", tone, n) * env_exp(n, 0.05)
    nz = fft_filter(noise(n), lo=1200, hi=9000) * env_exp(n, 0.08)
    return (0.5 * body + 0.8 * nz) * vel


def hat(vel=1.0, tau=0.03, lo=6000):
    dur = 0.12
    n = int(dur * SR)
    return fft_filter(noise(n), lo=lo) * env_exp(n, tau) * vel


def brush(vel=1.0):
    dur = 0.18
    n = int(dur * SR)
    e = env_adsr(n, a=0.02, d=0.05, s=0.6, r=0.1)
    return fft_filter(noise(n), lo=2500, hi=9000) * e * vel


# ------------------------------------------------------------------ 곡
def finish_loop(buf, loop_len, tail_wet=0.25, decay=1.6, bright=6000):
    """잔향을 입히고, loop_len 이후로 넘친 꼬리를 앞에 겹쳐 끊김 없는 반복으로 만든다."""
    y = reverb(buf, wet=tail_wet, decay=decay, bright=bright)
    n = int(loop_len * SR)
    out = y[:n].copy()
    rest = y[n:]
    k = 0
    while k < len(rest):
        seg = rest[k:k + n]
        out[: len(seg)] += seg
        k += n
    return out


def song_bus():
    """메피스토펠레스 안: 느긋하고 따뜻한 일렉트릭 피아노 (76 BPM)."""
    bpm = 76
    beat = 60 / bpm
    bars = 8
    L = bars * 4 * beat
    buf = np.zeros(int((L + 3) * SR))
    prog = [
        [50, 57, 60, 64, 65], [46, 53, 57, 60, 62],
        [43, 50, 53, 57, 58], [45, 52, 55, 61, 64],
        [50, 57, 60, 64, 65], [46, 53, 57, 60, 64],
        [43, 50, 55, 58, 62], [45, 49, 55, 57, 61],
    ]
    for b, ch in enumerate(prog):
        t0 = b * 4 * beat
        # 왼손 화음: 1박, 2.5박에 살짝 엇갈려
        for j, m in enumerate(ch[1:]):
            place(buf, rhodes(m, beat * 2.2, 0.32), t0 + j * 0.012)
            place(buf, rhodes(m, beat * 1.4, 0.2), t0 + 2.5 * beat + j * 0.01)
        place(buf, bass(ch[0] - 12, beat * 1.8, vel=0.55), t0)
        place(buf, bass(ch[0] - 12 + 7, beat * 0.9, vel=0.4), t0 + 2 * beat)
        place(buf, bass(ch[0] - 12, beat * 0.9, vel=0.4), t0 + 3 * beat)
        for q in range(8):
            place(buf, brush(0.05 if q % 2 else 0.08), t0 + q * beat / 2 + (0.04 if q % 2 else 0))
    # 오른손 선율 (간결하게)
    mel = [
        (0, 74, 1.5), (1.5, 72, 0.5), (2, 69, 2), (4, 70, 1), (5, 69, 1), (6, 67, 2),
        (8, 65, 1.5), (9.5, 67, 0.5), (10, 69, 2), (12, 67, 1), (13, 64, 1), (14, 61, 2),
        (16, 74, 1.5), (17.5, 76, 0.5), (18, 77, 2), (20, 76, 1), (21, 72, 1), (22, 69, 2),
        (24, 70, 1), (25, 69, 1), (26, 67, 1), (27, 64, 1), (28, 65, 1.5), (29.5, 64, 0.5), (30, 61, 2),
    ]
    for st, m, d in mel:
        place(buf, rhodes(m, d * beat + 0.3, 0.42), st * beat)
    return finish_loop(buf, L, tail_wet=0.3, decay=2.2), L


def song_backstreet():
    """뒷골목: 어둡고 긴장된 E 단조 맥박 (96 BPM)."""
    bpm = 96
    beat = 60 / bpm
    bars = 8
    L = bars * 4 * beat
    buf = np.zeros(int((L + 3) * SR))
    roots = [40, 36, 33, 35, 40, 36, 38, 35]
    chords = [[52, 55, 59], [48, 52, 55], [45, 48, 52], [47, 51, 54],
              [52, 55, 59], [48, 52, 55], [50, 54, 57], [47, 51, 54]]
    for b in range(bars):
        t0 = b * 4 * beat
        place(buf, pad([c + 12 for c in chords[b]], 4 * beat + 0.4, cutoff=900, vel=0.35), t0)
        for q in range(8):
            place(buf, bass(roots[b] - 12 + (12 if q % 4 == 3 else 0), beat * 0.45, kind="saw", cutoff=420, vel=0.5, tau=0.25), t0 + q * beat / 2)
        # 아르페지오 (16분 일부만)
        arp = [chords[b][0] + 12, chords[b][1] + 12, chords[b][2] + 12, chords[b][1] + 24]
        for q in range(16):
            if q % 3 == 0 or q in (7, 14):
                place(buf, pluck(arp[q % 4], 0.3, bright=2200, vel=0.16, tau=0.12), t0 + q * beat / 4)
        place(buf, kick(0.8), t0)
        place(buf, kick(0.6), t0 + 2.5 * beat)
        place(buf, snare(0.35, 170), t0 + beat)
        place(buf, snare(0.4, 170), t0 + 3 * beat)
        for q in range(8):
            place(buf, hat(0.06 if q % 2 else 0.1, tau=0.02), t0 + q * beat / 2)
    # 빗소리 같은 낮은 잡음
    n = int(L * SR)
    rain = fft_filter(noise(n), lo=1500, hi=7000) * 0.03
    buf[:n] += rain
    return finish_loop(buf, L, tail_wet=0.22, decay=1.8, bright=4500), L


def song_facility():
    """로보토미 코퍼레이션 지부: 차갑고 기계적인 C# 단조 (108 BPM)."""
    bpm = 108
    beat = 60 / bpm
    bars = 8
    L = bars * 4 * beat
    buf = np.zeros(int((L + 3) * SR))
    chords = [[61, 64, 68], [57, 61, 64], [54, 57, 61], [56, 60, 63],
              [61, 64, 68], [57, 61, 64], [54, 57, 61], [56, 60, 63]]
    for b in range(bars):
        t0 = b * 4 * beat
        ch = chords[b]
        seq = [ch[0], ch[1], ch[2], ch[1] + 12, ch[2], ch[1], ch[0] + 12, ch[2]]
        for q in range(16):
            m = seq[q % 8]
            n = int(0.18 * SR)
            s = fft_filter(osc("square", mtof(m), n, harmonics=16), hi=1800 + 600 * (b % 2))
            s *= env_adsr(n, a=0.002, d=0.04, s=0.4, r=0.05)
            place(buf, s, t0 + q * beat / 4, 0.1)
        place(buf, bass(ch[0] - 24, 4 * beat, vel=0.4), t0)
        place(buf, pad([ch[0] - 12, ch[2] - 12], 4 * beat + 0.3, cutoff=700, vel=0.25, kind="tri"), t0)
        # 똑딱거리는 기계음
        for q in range(16):
            place(buf, hat(0.05 if q % 4 else 0.09, tau=0.008, lo=8000), t0 + q * beat / 4)
        place(buf, kick(0.55, tone=48), t0)
        place(buf, kick(0.45, tone=48), t0 + 2 * beat)
        if b % 2 == 1:
            place(buf, bell(ch[2] + 12, 2.0, ratio=2.76, index=3.0, tau=0.8, vel=0.12), t0 + 3 * beat)
    return finish_loop(buf, L, tail_wet=0.3, decay=2.4, bright=5000), L


def song_abnormality():
    """환상체 구역(흑단여왕의 사과·종말 달력): 기묘한 오르골 왈츠, A 단조 3/4 (120 BPM)."""
    bpm = 120
    beat = 60 / bpm
    bars = 16
    L = bars * 3 * beat
    buf = np.zeros(int((L + 4) * SR))
    roots = [45, 45, 41, 41, 43, 43, 40, 40, 45, 45, 38, 38, 41, 40, 45, 40]
    chords = {45: [57, 60, 64], 41: [57, 60, 65], 43: [55, 59, 62], 40: [56, 59, 64], 38: [57, 62, 65]}
    for b in range(bars):
        t0 = b * 3 * beat
        r = roots[b]
        place(buf, bass(r - 12, beat * 0.9, kind="tri", cutoff=500, vel=0.45, tau=0.4), t0)
        for k in (1, 2):
            for m in chords[r]:
                place(buf, pluck(m - 12, beat * 0.6, bright=1400, vel=0.07, tau=0.18), t0 + k * beat)
        place(buf, pad([r, r + 7], 3 * beat + 0.3, cutoff=600, vel=0.18, kind="tri"), t0)
    mel = [
        (0, 76, 1), (1, 75, 0.5), (1.5, 76, 0.5), (2, 72, 1), (3, 69, 3),
        (6, 72, 1), (7, 71, 1), (8, 69, 1), (9, 64, 3),
        (12, 71, 1), (13, 72, 1), (14, 74, 1), (15, 71, 3),
        (18, 68, 1), (19, 71, 1), (20, 76, 1), (21, 75, 3),
        (24, 76, 1), (25, 75, 0.5), (25.5, 76, 0.5), (26, 72, 1), (27, 69, 3),
        (30, 74, 1), (31, 72, 1), (32, 69, 1), (33, 65, 3),
        (36, 72, 1), (37, 71, 1), (38, 68, 1), (39, 64, 1.5), (40.5, 65, 0.5), (41, 68, 1),
        (42, 69, 3), (45, 64, 3),
    ]
    for st, m, d in mel:
        place(buf, bell(m + 12, d * beat + 0.8, ratio=4.0, index=1.6, tau=0.7, vel=0.22), st * beat)
        # 살짝 어긋난 메아리 (기묘함)
        place(buf, bell(m + 12 + 0.25, d * beat + 0.5, ratio=4.0, index=1.0, tau=0.5, vel=0.06), st * beat + beat * 0.5)
    return finish_loop(buf, L, tail_wet=0.38, decay=3.0, bright=5500), L


def song_boss():
    """보스(황금빛의 사과): 빠르고 몰아치는 D 단조 (150 BPM)."""
    bpm = 150
    beat = 60 / bpm
    bars = 8
    L = bars * 4 * beat
    buf = np.zeros(int((L + 3) * SR))
    roots = [38, 38, 34, 34, 36, 36, 33, 33]
    chords = {38: [62, 65, 69], 34: [58, 62, 65], 36: [60, 64, 67], 33: [57, 61, 64]}
    for b in range(bars):
        t0 = b * 4 * beat
        r = roots[b]
        for q in range(8):
            m = r - 12 + (12 if q in (3, 6) else 0)
            s = bass(m, beat * 0.48, kind="saw", cutoff=900, vel=0.6, tau=0.2)
            place(buf, soft_limit(s * 2.0, 1.5) * 0.5, t0 + q * beat / 2)
        for q in range(4):
            place(buf, kick(0.9), t0 + q * beat)
        place(buf, snare(0.55), t0 + beat)
        place(buf, snare(0.6), t0 + 3 * beat)
        if b % 2 == 1:
            place(buf, snare(0.3), t0 + 3.75 * beat)
        for q in range(8):
            place(buf, hat(0.12 if q % 2 else 0.07, tau=0.025), t0 + q * beat / 2)
        # 현악 찌르기
        for st in (0, 1.5, 3):
            place(buf, pad(chords[r], beat * 0.45, cutoff=3000, vel=0.25, detune=0.08), t0 + st * beat)
    mel = [
        (0, 74, 1.5), (1.5, 72, 0.5), (2, 74, 1), (3, 77, 1), (4, 76, 2), (6, 72, 2),
        (8, 70, 1.5), (9.5, 69, 0.5), (10, 70, 1), (11, 74, 1), (12, 72, 3), (15, 69, 1),
        (16, 74, 1.5), (17.5, 76, 0.5), (18, 77, 1), (19, 79, 1), (20, 81, 2), (22, 77, 2),
        (24, 76, 1), (25, 73, 1), (26, 76, 1), (27, 79, 1), (28, 77, 2), (30, 76, 1), (31, 73, 1),
    ]
    for st, m, d in mel:
        n = int((d * beat) * SR)
        s = osc("saw", mtof(m), n, harmonics=30) * 0.6 + osc("saw", mtof(m + 0.1), n, harmonics=30) * 0.4
        s = fft_filter(s, hi=3500)
        s *= env_adsr(n, a=0.01, d=0.1, s=0.7, r=0.05)
        place(buf, s, st * beat, 0.16)
    y = finish_loop(buf, L, tail_wet=0.18, decay=1.4, bright=6000)
    return soft_limit(normalize(y, 1.0), 1.3), L


def song_stage2():
    """스테이지 2(카지노·뒷골목): 신나는 라틴풍 F 장조 (128 BPM). 쉐이커·손뼉·통통 튀는 베이스·브라스 같은 선율."""
    bpm = 128
    beat = 60 / bpm
    bars = 16
    L = bars * 4 * beat
    buf = np.zeros(int((L + 3) * SR))
    prog = [(41, [65, 69, 72]), (46, [65, 70, 74]), (48, [64, 67, 72]), (41, [65, 69, 72]),
            (38, [62, 65, 69]), (46, [62, 65, 70]), (48, [64, 67, 70]), (48, [64, 67, 72])]
    for b in range(bars):
        t0 = b * 4 * beat
        root, ch = prog[b % 8]
        # 통통 튀는 베이스 (뿌리음 → 옥타브 → 5도)
        for st, iv in ((0, 0), (1.5, 12), (2, 7), (3, 12), (3.5, 7)):
            place(buf, bass(root - 12 + iv, beat * 0.45, kind="square", cutoff=900, vel=0.55, tau=0.18), t0 + st * beat)
        for q in range(4):
            place(buf, kick(0.75), t0 + q * beat)
        place(buf, snare(0.45, tone=230), t0 + beat)
        place(buf, snare(0.45, tone=230), t0 + 3 * beat)
        for q in range(16):  # 쉐이커 16분
            place(buf, hat(0.10 if q % 4 == 2 else 0.05, tau=0.02, lo=5000), t0 + q * beat / 4)
        # 엇박 피아노 화음
        for st in (0.5, 1.5, 2.5, 3.25, 3.5):
            for j, m in enumerate(ch):
                place(buf, pluck(m, beat * 0.35, bright=4200, vel=0.26, tau=0.12), t0 + st * beat + j * 0.004)
    mel = [
        (0, 72, 0.5), (0.5, 74, 0.5), (1, 76, 1), (2, 77, 0.5), (2.5, 76, 0.5), (3, 74, 1),
        (4, 72, 1.5), (5.5, 70, 0.5), (6, 72, 2),
        (8, 76, 0.5), (8.5, 77, 0.5), (9, 79, 1), (10, 81, 0.5), (10.5, 79, 0.5), (11, 77, 1),
        (12, 76, 1), (13, 74, 1), (14, 72, 2),
        (16, 69, 0.5), (16.5, 70, 0.5), (17, 72, 1), (18, 74, 1), (19, 77, 1),
        (20, 76, 1), (21, 74, 0.5), (21.5, 72, 0.5), (22, 70, 2),
        (24, 72, 0.5), (24.5, 74, 0.5), (25, 76, 0.5), (25.5, 77, 0.5), (26, 79, 1), (27, 76, 1),
        (28, 79, 1), (29, 77, 0.5), (29.5, 76, 0.5), (30, 77, 2),
    ]
    for rep in range(2):
        for st, m, d in mel:
            n = int((d * beat) * SR)
            s1 = osc("saw", mtof(m), n, harmonics=24) * 0.6 + osc("square", mtof(m + 0.08), n, harmonics=24) * 0.4
            s1 = fft_filter(s1, hi=3200)
            s1 *= env_adsr(n, a=0.015, d=0.08, s=0.75, r=0.05)
            place(buf, s1, rep * 32 * beat + st * beat, 0.15)
            if rep == 1:  # 두 번째엔 3도 아래 화음을 얹는다
                place(buf, s1 * 0.5, rep * 32 * beat + st * beat, 0.08)
    y = finish_loop(buf, L, tail_wet=0.2, decay=1.4, bright=7000)
    return soft_limit(normalize(y, 1.0), 1.2), L


def song_city():
    """도서관 스테이지 1 (다리 위 네온 도시): 도시적인 밤 신스팝 E 단조 (102 BPM, 사용자 요청 '도시적인 음악').
    둔탁한 킥·넓은 스네어·엇박 하이햇, 로즈 피아노 7·9화음, 16분 아르페지오, 옥타브로 튀는 베이스, 필터 낀 신스 리드."""
    bpm = 102
    beat = 60 / bpm
    bars = 16
    L = bars * 4 * beat
    buf = np.zeros(int((L + 3) * SR))
    # Em9 - Cmaj7 - Am9 - B7sus4 → B7 (마디마다)
    prog = [(40, [64, 67, 71, 74, 78]), (36, [64, 67, 71, 72, 76]), (45, [64, 67, 69, 72, 71]), (47, [64, 66, 69, 71, 75]),
            (40, [64, 67, 71, 74, 78]), (36, [64, 67, 71, 72, 76]), (45, [64, 67, 69, 72, 76]), (47, [63, 66, 69, 71, 75])]
    arp_order = [0, 2, 1, 3, 2, 4, 3, 1]
    for b in range(bars):
        t0 = b * 4 * beat
        root, ch = prog[b % 8]
        intro = b < 2
        # 드럼: 킥 1·3박 + 2.75 당김, 스네어 2·4, 엇박 열린 하이햇 + 16분 닫힌 하이햇
        if not intro:
            for st in (0, 2, 2.75):
                place(buf, kick(0.8, tone=48), t0 + st * beat)
            place(buf, snare(0.5, tone=200), t0 + beat)
            place(buf, snare(0.5, tone=200), t0 + 3 * beat)
        for q in range(16):
            v = 0.09 if q % 4 == 2 else (0.04 if q % 2 else 0.025)
            place(buf, hat(v, tau=0.06 if q % 4 == 2 else 0.02, lo=6500), t0 + q * beat / 4)
        # 베이스: 8분 옥타브 튐 (뿌리 ↔ 옥타브)
        if not intro:
            for q in range(8):
                iv = 12 if q % 2 else 0
                place(buf, bass(root - 12 + iv, beat * 0.4, kind="saw", cutoff=700, vel=0.5, tau=0.16), t0 + q * beat / 2)
        # 로즈 화음: 1박에 길게, 2.5박에 짧게
        for st, d, v in ((0, 2.2, 0.22), (2.5, 1.2, 0.16)):
            for j, m in enumerate(ch[:4]):
                place(buf, rhodes(m, beat * d, vel=v), t0 + st * beat + j * 0.006)
        # 16분 아르페지오 (높은 음, 짧게)
        for q in range(16):
            m = ch[arp_order[q % 8]] + 12
            place(buf, pluck(m, beat * 0.22, bright=5200, vel=0.13 if q % 4 else 0.18, tau=0.09), t0 + q * beat / 4)
        # 넓게 깔리는 패드 (낮게)
        place(buf, pad([m - 12 for m in ch[:3]], 4 * beat, cutoff=900, vel=0.10, detune=0.15), t0)
    # 신스 리드: 후반 8마디에만 (도시의 밤거리 느낌, 짧은 동기 반복 + 변주)
    mel = [
        (0, 79, 0.75), (0.75, 78, 0.75), (1.5, 76, 1), (3, 74, 0.5), (3.5, 76, 0.5),
        (4, 72, 1.5), (5.5, 71, 0.5), (6, 72, 0.5), (6.5, 74, 1.5),
        (8, 76, 0.75), (8.75, 74, 0.75), (9.5, 72, 1), (11, 71, 0.5), (11.5, 69, 0.5),
        (12, 71, 1), (13, 74, 1), (14, 75, 2),
    ]
    for rep in range(2):
        base_t = (16 + rep * 16) * beat
        for st, m, d in mel:
            n = int((d * beat) * SR)
            s1 = osc("saw", mtof(m), n, harmonics=20) * 0.55 + osc("saw", mtof(m + 0.1), n, harmonics=20) * 0.45
            s1 = fft_filter(s1, hi=2400 + 800 * rep)
            s1 *= env_adsr(n, a=0.02, d=0.1, s=0.7, r=0.08)
            place(buf, s1, base_t + st * beat, 0.12)
    y = finish_loop(buf, L, tail_wet=0.28, decay=1.8, bright=6500)
    return soft_limit(normalize(y, 1.0), 1.2), L


def song_frozen():
    """2-12 얼어붙은 곳: 긴박한 C 단조 (146 BPM). 몰아치는 현 스타카토, 맥박 베이스, 얼음 같은 종소리."""
    bpm = 146
    beat = 60 / bpm
    bars = 16
    L = bars * 4 * beat
    buf = np.zeros(int((L + 3) * SR))
    roots = [36, 36, 32, 32, 34, 34, 31, 31]
    chords = {36: [60, 63, 67], 32: [56, 60, 63], 34: [58, 62, 65], 31: [55, 59, 62]}
    for b in range(bars):
        t0 = b * 4 * beat
        r = roots[b % 8]
        for q in range(16):  # 16분 맥박 베이스
            m = r - 12 + (12 if q % 4 == 3 else 0)
            s = bass(m, beat * 0.22, kind="saw", cutoff=700 + 40 * b, vel=0.5, tau=0.08)
            place(buf, soft_limit(s * 2.0, 1.5) * 0.45, t0 + q * beat / 4)
        for q in (0, 1.5, 2, 3.5) if b % 4 != 3 else (0, 1, 2, 2.5, 3, 3.25, 3.5, 3.75):
            place(buf, kick(0.85), t0 + q * beat)
        place(buf, snare(0.5), t0 + beat)
        place(buf, snare(0.55), t0 + 3 * beat)
        for q in range(8):
            place(buf, hat(0.08, tau=0.02), t0 + q * beat / 2 + beat / 4)
        # 현 스타카토 (8분, 조금씩 밝아진다)
        for q in range(8):
            place(buf, pad(chords[r], beat * 0.22, cutoff=2200 + 60 * b, vel=0.18, detune=0.06), t0 + q * beat / 2)
        if b % 2 == 1:  # 위로 치솟는 경고음
            n = int(beat * SR)
            tt = np.arange(n) / SR
            f = mtof(84) * (1 + 0.5 * tt / (beat))
            s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_adsr(n, a=0.3, d=0.1, s=0.6, r=0.2)
            place(buf, s, t0 + 3 * beat, 0.05)
    ice = [(0, 84), (0.75, 87), (1.5, 91), (2.5, 89), (4, 84), (4.75, 87), (5.5, 92), (6.5, 91)]
    for k in range(bars // 2):
        for st, m in ice:
            place(buf, bell(m - (2 if k % 4 == 2 else 0), beat * 0.8, ratio=3.01, index=1.6, tau=0.35, vel=0.12), k * 8 * beat + st * beat)
    y = finish_loop(buf, L, tail_wet=0.22, decay=1.6, bright=8000)
    return soft_limit(normalize(y, 1.0), 1.4), L


# ------------------------------------------------------------------ 효과음
def sfx_summon():
    """단테의 지휘: 시계 태엽 같은 짧은 째깍 + 상승하는 빛."""
    dur = 0.28
    n = int(dur * SR)
    tt = t_axis(dur)
    f = 600 + 1600 * tt / dur
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_adsr(n, a=0.01, d=0.05, s=0.5, r=0.15) * 0.25
    tick = fft_filter(noise(n), lo=3000) * env_exp(n, 0.006) * 0.6
    return s + tick


def sfx_swing(heavy=False):
    dur = 0.22 if not heavy else 0.3
    n = int(dur * SR)
    tt = t_axis(dur)
    nz = noise(n)
    # 쓸려 가는 바람: 대역을 위아래로 움직인다
    lo, hi = (900, 5000) if not heavy else (300, 2200)
    s = fft_filter(nz, lo=lo, hi=hi)
    e = np.sin(np.pi * np.clip(tt / dur, 0, 1)) ** 1.5
    out = s * e
    if heavy:
        out += osc("sine", 90, n) * env_exp(n, 0.08) * 0.2
    return out


def sfx_hit():
    dur = 0.2
    n = int(dur * SR)
    tt = t_axis(dur)
    f = 140 + 200 * np.exp(-tt / 0.02)
    thud = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_exp(n, 0.05)
    crack = fft_filter(noise(n), lo=1500, hi=8000) * env_exp(n, 0.015)
    return thud * 0.8 + crack * 0.6


def sfx_enemy_die(big=False):
    dur = 0.55 if not big else 1.2
    n = int(dur * SR)
    tt = t_axis(dur)
    f = (220 if not big else 120) * np.exp(-tt / (0.18 if not big else 0.5))
    tone = np.sin(2 * np.pi * np.cumsum(f + 30) / SR) * env_exp(n, 0.2 if not big else 0.5)
    crunch = fft_filter(noise(n), lo=300, hi=4000) * env_exp(n, 0.09 if not big else 0.3)
    out = tone * 0.6 + crunch * 0.7
    if big:
        k = kick(1.0, tone=40)
        out[: len(k)] += k
        out = reverb(out, wet=0.35, decay=1.5)[:n + int(0.6 * SR)]
    return out


def sfx_book_open():
    """도서관 사망음: 책 펼치는 소리 (사용자 지정). 절차적 합성:
    표지가 열리며 낮게 '툭' → 책장이 여러 장 '파라락' 넘어감 → 마지막 장이 펼쳐지며 바람 '스윽'."""
    rng = np.random.default_rng(37)
    dur = 1.15
    n = int(dur * SR)
    out = np.zeros(n)
    # 1) 표지: 두꺼운 종이·가죽이 벌어지는 낮은 둔음 + 짧은 마찰
    m = int(0.18 * SR)
    tt = np.arange(m) / SR
    thud = np.sin(2 * np.pi * np.cumsum(95 + 60 * np.exp(-tt / 0.03)) / SR) * env_exp(m, 0.05)
    rub = fft_filter(noise(m), lo=250, hi=1800) * env_exp(m, 0.06)
    place(out, thud * 0.7 + rub * 0.45, 0.0)
    # 2) 책장 넘김: 종이 한 장마다 짧은 고역 마찰 + 끝에 '팍' 하는 가벼운 딱소리, 간격이 점점 벌어짐
    t0 = 0.09
    for i in range(9):
        L = int(rng.uniform(0.035, 0.06) * SR)
        e = np.sin(np.linspace(0, np.pi, L)) ** 1.5
        sheet = fft_filter(noise(L), lo=1800, hi=9000) * e * rng.uniform(0.35, 0.6)
        flick = fft_filter(noise(int(0.012 * SR)), lo=2500, hi=7000) * env_exp(int(0.012 * SR), 0.003) * 0.5
        place(out, sheet, t0)
        place(out, flick, t0 + L / SR * 0.85)
        t0 += 0.032 + i * 0.007
    # 3) 마지막 장이 내려앉음: 부드러운 바람 소리 '스윽'
    L = int(0.45 * SR)
    e = np.sin(np.linspace(0, np.pi, L)) ** 2 * np.linspace(1, 0.4, L)
    whoosh = fft_filter(noise(L), lo=500, hi=3500) * e * 0.35
    place(out, whoosh, t0 - 0.02)
    tap = fft_filter(noise(int(0.03 * SR)), lo=200, hi=1500) * env_exp(int(0.03 * SR), 0.01) * 0.35
    place(out, tap, t0 + 0.3)
    return reverb(out, wet=0.18, decay=0.6, bright=7000)[:n]


def sfx_player_hurt():
    dur = 0.3
    n = int(dur * SR)
    tt = t_axis(dur)
    f = 260 * np.exp(-tt / 0.1) + 60
    s = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * env_exp(n, 0.07)
    s = fft_filter(s, hi=2500)
    return s * 0.5 + fft_filter(noise(n), lo=800, hi=5000) * env_exp(n, 0.03) * 0.5


def sfx_dodge():
    dur = 0.25
    n = int(dur * SR)
    tt = t_axis(dur)
    s = fft_filter(noise(n), lo=1800, hi=9000)
    e = (tt / dur) ** 0.5 * np.exp(-tt / 0.08)
    return s * e * 1.6


def sfx_pickup():
    a = bell(88, 0.12, ratio=2.0, index=0.6, tau=0.08)
    b = bell(95, 0.35, ratio=2.0, index=0.6, tau=0.15)
    out = np.zeros(int(0.45 * SR))
    place(out, a, 0, 0.5)
    place(out, b, 0.06, 0.5)
    return out


def sfx_heal():
    out = np.zeros(int(0.8 * SR))
    for i, m in enumerate([72, 76, 79, 84]):
        place(out, bell(m, 0.5, ratio=2.0, index=0.8, tau=0.3), i * 0.06, 0.3)
    return reverb(out, wet=0.3, decay=0.8)[: int(1.0 * SR)]


def sfx_click():
    n = int(0.05 * SR)
    return osc("sine", 1800, n) * env_exp(n, 0.008) * 0.6 + fft_filter(noise(n), lo=4000) * env_exp(n, 0.003) * 0.3


def sfx_dialog():
    n = int(0.09 * SR)
    s = osc("square", 660, n, harmonics=8) * env_adsr(n, a=0.002, d=0.02, s=0.6, r=0.04)
    return fft_filter(s, hi=3000) * 0.5


def sfx_warn():
    """적의 범위 공격 예고: 낮게 울리는 경고음."""
    dur = 0.4
    n = int(dur * SR)
    tt = t_axis(dur)
    f = 180 + 40 * np.sin(2 * np.pi * 9 * tt)
    s = osc("tri", f, n) * env_adsr(n, a=0.02, d=0.05, s=0.8, r=0.15)
    return s * 0.5


def sfx_bus_engine():
    """부릉부릉: 낮은 엔진 회전음 두 번."""
    out = np.zeros(int(1.4 * SR))
    for k, st in enumerate((0.0, 0.5)):
        dur = 0.7
        n = int(dur * SR)
        tt = t_axis(dur)
        f = 38 + 30 * np.sin(np.pi * np.clip(tt / 0.45, 0, 1)) + (6 if k else 0)
        ph = 2 * np.pi * np.cumsum(f) / SR
        # 실린더 폭발음: 회전마다 터지는 펄스
        s = np.maximum(0, np.sin(ph)) ** 6 * 1.4 + 0.3 * np.sin(ph * 0.5)
        s += fft_filter(noise(n), hi=900) * 0.25
        s = fft_filter(s, hi=1600)
        e = env_adsr(n, a=0.03, d=0.1, s=0.8, r=0.2)
        place(out, s * e, st, 0.8)
    return out


def sfx_stage_clear():
    out = np.zeros(int(2.0 * SR))
    for i, m in enumerate([62, 66, 69, 74]):
        place(out, rhodes(m, 0.6, 0.5), i * 0.11)
        place(out, bell(m + 12, 0.6, ratio=2.0, index=0.8, tau=0.4, vel=0.25), i * 0.11)
    for m in [62, 66, 69, 74, 78]:
        place(out, rhodes(m, 1.3, 0.3), 0.5)
    return reverb(out, wet=0.35, decay=1.6)[: int(2.6 * SR)]


def sfx_game_over():
    out = np.zeros(int(2.6 * SR))
    for i, m in enumerate([69, 65, 62, 57]):
        place(out, rhodes(m, 0.9, 0.45), i * 0.32)
    place(out, pad([45, 52, 57], 1.6, cutoff=700, vel=0.5), 1.0)
    return reverb(out, wet=0.4, decay=2.0)[: int(3.2 * SR)]


def sfx_transform():
    dur = 1.2
    n = int(dur * SR)
    tt = t_axis(dur)
    f = 110 * 2 ** (tt / dur * 2)
    s = osc("saw", f, n, harmonics=20)
    s = fft_filter(s, hi=1500) * env_adsr(n, a=0.3, d=0.1, s=0.9, r=0.3)
    nz = fft_filter(noise(n), lo=200, hi=1200) * env_adsr(n, a=0.6, d=0.1, s=0.8, r=0.3) * 0.5
    return reverb((s * 0.5 + nz), wet=0.3, decay=1.2)[: int(1.6 * SR)]


# ------------------------------------------------------------------ 저장
def sfx_maracas():
    """마리아치: 찰칵찰칵 — 마라카스를 두 번 흔드는 소리."""
    dur = 0.32
    n = int(dur * SR)
    out = np.zeros(n)
    for st in (0.0, 0.14):
        m = int(0.12 * SR)
        x = fft_filter(noise(m), lo=4000, hi=12000) * env_adsr(m, a=0.01, d=0.03, s=0.3, r=0.06)
        place(out, x, st)
    return out


def sfx_freeze():
    """얼어붙음: 얼음 갈라지는 소리 + 반짝이는 고음."""
    dur = 0.7
    n = int(dur * SR)
    crack = fft_filter(noise(n), lo=1500, hi=9000) * env_exp(n, 0.04)
    tt = t_axis(dur)
    shim = (np.sin(2 * np.pi * 2093 * tt) + np.sin(2 * np.pi * 3136 * tt) * 0.6) * env_exp(n, 0.25) * 0.25
    return crack * 0.7 + shim


def sfx_card():
    """도상구축 카드: 종이 넘기는 소리 + 짧게 올라가는 맑은 음."""
    dur = 0.32
    n = int(dur * SR)
    flick = fft_filter(noise(n), lo=2500, hi=8000) * env_exp(n, 0.02) * 0.6
    tt = t_axis(dur)
    tone = (np.sin(2 * np.pi * 1318.5 * tt) * env_exp(n, 0.06) + np.sin(2 * np.pi * 1975.5 * tt) * env_exp(n, 0.12) * 0.7) * 0.3
    tone[: int(0.05 * SR)] *= 0.0
    return flick + tone


def sfx_ego():
    """E.G.O 발현: 낮게 울리는 웅웅거림 + 철사가 조여드는 듯한 긁힘."""
    dur = 0.9
    n = int(dur * SR)
    tt = t_axis(dur)
    drone = (osc("saw", 55, n) * 0.5 + osc("saw", 82.4, n) * 0.35)
    drone = fft_filter(drone, hi=900) * env_adsr(n, a=0.08, d=0.2, s=0.6, r=0.4) * 0.5
    scrape = fft_filter(noise(n), lo=1800, hi=5000) * (np.sin(2 * np.pi * 9 * tt) * 0.5 + 0.5) * env_exp(n, 0.35) * 0.35
    return reverb(drone + scrape, wet=0.3)


def sfx_guard():
    """방패 막기: 묵직한 금속 부딪힘."""
    dur = 0.4
    n = int(dur * SR)
    tt = t_axis(dur)
    ring = sum(np.sin(2 * np.pi * f * tt) * env_exp(n, tau) * a for f, tau, a in [(420, 0.18, 0.5), (1130, 0.1, 0.3), (2270, 0.06, 0.2)])
    thud = osc("sine", 110, n) * env_exp(n, 0.05) * 0.5
    clank = fft_filter(noise(n), lo=2000) * env_exp(n, 0.01) * 0.4
    return ring + thud + clank


def sfx_rewind():
    """시계 되감기: 빠르게 거꾸로 감기는 태엽 째깍거림 + 내려갔다 올라오는 울림 + 종소리."""
    dur = 1.1
    n = int(dur * SR)
    tt = t_axis(dur)
    out = np.zeros(n)
    # 점점 느려지는 째깍 (태엽이 풀리는 느낌)
    t = 0.0
    gap = 0.035
    while t < 0.85:
        i = int(t * SR)
        m = min(n - i, int(0.02 * SR))
        click = fft_filter(noise(m), lo=2500) * env_exp(m, 0.004) * 0.5
        out[i:i + m] += click
        t += gap
        gap *= 1.09
    f = 300 + 500 * np.abs(np.sin(np.pi * tt / dur))
    sweep = np.sin(2 * np.pi * np.cumsum(f[::-1]) / SR) * env_adsr(n, a=0.05, d=0.2, s=0.5, r=0.3) * 0.25
    bell_t = tt - 0.8
    ding = np.where(bell_t > 0, np.sin(2 * np.pi * 1568 * bell_t) * np.exp(-np.clip(bell_t, 0, None) / 0.25), 0) * 0.35
    return reverb(out + sweep + ding, wet=0.25)


def edge_fade(x, fin=0.001, fout=0.012):
    """효과음 앞뒤 끝을 아주 짧게 줄여 '딱' 하는 잡음을 없앤다."""
    x = x.copy()
    a = int(fin * SR)
    b = int(fout * SR)
    x[:a] *= np.linspace(0, 1, a)
    x[-b:] *= np.linspace(1, 0, b)
    return x


def write_wav(path, x):
    x = np.clip(x, -1, 1)
    data = (x * 32767).astype("<i2").tobytes()
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)


def write_ogg(path, x, quality=4):
    tmp = path + ".tmp.wav"
    write_wav(tmp, x)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", str(quality), path], check=True)
    os.remove(tmp)


def choir(ms, dur, vel=1.0, vowel="a", spread=0.08, sag=0.0, vib_depth=0.004):
    """합창 '아/오': 여러 목소리(살짝 다른 음높이·비브라토)의 톱니파를 모음 포먼트로 거른다."""
    n = int(dur * SR)
    tt = np.arange(n) / SR
    s = np.zeros(n)
    for m in ms:
        for v in range(4):
            vib = 1 + vib_depth * np.sin(2 * np.pi * rng.uniform(4.6, 5.6) * tt + rng.uniform(0, 6.28))
            bend = 2 ** (-sag * (tt / max(dur, 0.01)) ** 2 / 12)  # 끝으로 갈수록 음이 처진다 (타락한 합창)
            f = mtof(m + rng.uniform(-spread, spread)) * vib * bend
            s += osc("saw", f, n, phase=rng.uniform(0, 6.28), harmonics=40)
    spec = np.fft.rfft(s)
    fr = np.fft.rfftfreq(n, 1 / SR)
    forms = {"a": [(730, 90, 1.0), (1090, 110, 0.5), (2440, 160, 0.25)], "o": [(450, 80, 1.0), (800, 100, 0.45), (2830, 160, 0.12)]}[vowel]
    g = np.zeros_like(fr)
    for fc, bw, amp in forms:
        g += amp * np.exp(-0.5 * ((fr - fc) / bw) ** 2)
    g += 0.08 * np.exp(-fr / 400.0)  # 낮은 울림
    s = np.fft.irfft(spec * g, n)
    e = env_adsr(n, a=min(0.9, dur * 0.35), d=0.3, s=0.9, r=min(1.0, dur * 0.35))
    return s * e * vel / max(1, len(ms))


def organ(ms, dur, vel=1.0, detune=0.0, trem=0.04):
    """파이프 오르간: 8'·4'·2⅔'·2'·16' 스톱(사인 합)에 느린 트레몰로."""
    n = int(dur * SR)
    tt = np.arange(n) / SR
    s = np.zeros(n)
    for m in ms:
        f = mtof(m + detune)
        for mult, a in ((0.5, 0.35), (1, 1.0), (2, 0.6), (3, 0.3), (4, 0.25), (6, 0.1), (8, 0.08)):
            if f * mult < SR * 0.45:
                s += a * np.sin(2 * np.pi * f * mult * tt + rng.uniform(0, 6.28))
    s *= 1 + trem * np.sin(2 * np.pi * 5.2 * tt)
    e = env_adsr(n, a=0.08, d=0.1, s=0.95, r=min(0.5, dur * 0.25))
    return s * e * vel / max(1, len(ms))


def church_bell(m, dur, vel=1.0):
    """교회 종: 어긋난 배음(험·프라임·3도·5도·옥타브)이 길게 울린다."""
    f = mtof(m)
    n = int(dur * SR)
    tt = np.arange(n) / SR
    s = np.zeros(n)
    for ratio, a, tau in ((0.5, 0.6, 4.0), (1.0, 1.0, 2.5), (1.19, 0.5, 1.6), (1.5, 0.35, 1.2), (2.0, 0.45, 1.0), (2.61, 0.2, 0.6), (3.0, 0.15, 0.5)):
        s += a * np.sin(2 * np.pi * f * ratio * tt) * env_exp(n, tau)
    s *= env_adsr(n, a=0.002, d=0.02, s=1.0, r=0.05)
    return s * vel


def timpani(m, vel=1.0):
    n = int(2.2 * SR)
    tt = np.arange(n) / SR
    f = mtof(m) * (1 + 0.06 * np.exp(-tt / 0.05))
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_exp(n, 0.9) + 0.4 * np.sin(2 * np.pi * np.cumsum(f * 1.5) / SR) * env_exp(n, 0.4)
    s += fft_filter(noise(n), hi=900) * env_exp(n, 0.04) * 0.6
    return s * vel


def song_holy():
    """3-15 최후의 전투: 아주 성스러운 D 장조 (66 BPM). 파이프 오르간, 합창, 교회 종, 팀파니.
    I – V – vi – iii – IV – I – ii – V(sus4→V) 를 두 번, 두 번째는 합창 선율이 높이 올라가며 종이 더 울린다 (게임 오리지널 작곡)."""
    bpm = 66
    beat = 60 / bpm
    bars = 16
    L = bars * 4 * beat
    buf = np.zeros(int((L + 6) * SR))
    prog = [  # (베이스, 화음)
        (38, [62, 66, 69]), (33, [61, 64, 69]), (35, [62, 66, 71]), (30, [61, 66, 69]),
        (31, [62, 67, 71]), (38, [62, 66, 69]), (40, [64, 67, 71]), (33, [62, 67, 69]),
    ]
    for b in range(bars):
        t0 = b * 4 * beat
        r, ch = prog[b % 8]
        last = b % 8 == 7
        # 오르간: 페달 베이스 + 화음 (마지막 마디는 sus4 → 3도로 풀린다)
        place(buf, organ([r, r + 12], 4 * beat + 0.3, vel=0.5), t0)
        if last:
            place(buf, organ(ch, 2 * beat + 0.2, vel=0.42), t0)
            place(buf, organ([61, 64, 69], 2 * beat + 0.3, vel=0.42), t0 + 2 * beat)
        else:
            place(buf, organ(ch, 4 * beat + 0.3, vel=0.42), t0)
        # 합창 화음 (뒤 절반에서 더 크게, '오' → '아')
        place(buf, choir([m + 12 if k == 2 else m for k, m in enumerate(ch)], 4 * beat + 0.8, vel=0.55 if b >= 8 else 0.4, vowel="a" if b >= 8 else "o"), t0)
        # 팀파니: 마디 첫 박, 프레이즈 끝에서 굴림
        place(buf, timpani(r if r >= 33 else r + 12, vel=0.35), t0)
        if last:
            for q in range(8):
                place(buf, timpani(33, vel=0.12 + 0.03 * q), t0 + 2 * beat + q * beat / 4)
        # 교회 종: 프레이즈 처음, 뒤 절반에서는 두 마디마다
        if b % 8 == 0 or (b >= 8 and b % 2 == 0):
            place(buf, church_bell(62 if b % 4 == 0 else 69, 6.0, vel=0.35), t0)
        # 맑은 종소리 아르페지오 (높은 곳에서 반짝임)
        if b >= 4:
            for q, m in enumerate(ch + [ch[1] + 12]):
                place(buf, bell(m + 12, beat * 1.5, ratio=2.0, index=0.8, tau=0.8, vel=0.06), t0 + q * beat)
    # 합창 소프라노 선율 (두 번째 바퀴에서 한 옥타브 위로 펼쳐진다)
    mel = [(0, 74, 4), (4, 73, 4), (8, 71, 3), (11, 73, 1), (12, 69, 4), (16, 71, 2), (18, 74, 2), (20, 78, 4),
           (24, 76, 3), (27, 74, 1), (28, 73, 2), (30, 76, 2)]
    for rep, vel in ((0, 0.28), (1, 0.38)):
        for st, m, d in mel:
            place(buf, choir([m + 12 * rep], d * beat + 0.4, vel=vel, vowel="a"), (rep * 32 + st) * beat)
    y = finish_loop(buf, L, tail_wet=0.42, decay=3.2, bright=7000)
    return soft_limit(normalize(y, 1.0), 1.15), L


def song_holy_corrupt():
    """3-15 2페이즈 (온전한 인간을 꿈꾸는 크로머): 성스러운 곡이 타락한 판. D 단조·프리지안 (60 BPM).
    같은 선율을 단조로 비틀고, 음이 처지며 어긋나는 합창, 반음 부딪힘이 섞인 오르간, 거꾸로 부풀어 오는 종,
    낮게 깔린 드론과 심장 박동 같은 팀파니 (게임 오리지널 작곡)."""
    bpm = 60
    beat = 60 / bpm
    bars = 16
    L = bars * 4 * beat
    buf = np.zeros(int((L + 7) * SR))
    prog = [  # Dm – B♭ – E♭(나폴리) – A, Dm – Gm – E♭ – C#dim
        (38, [62, 65, 69]), (34, [62, 65, 70]), (39, [63, 67, 70]), (33, [61, 64, 69]),
        (38, [62, 65, 69]), (31, [62, 67, 70]), (39, [63, 67, 70]), (37, [61, 64, 67]),
    ]
    for b in range(bars):
        t0 = b * 4 * beat
        r, ch = prog[b % 8]
        rot = 0.12 + 0.02 * b  # 점점 더 어긋난다
        # 낮은 드론 (베이스 아래에서 계속 웅웅거림)
        place(buf, organ([26], 4 * beat + 0.4, vel=0.35, detune=-rot, trem=0.12), t0)
        place(buf, organ([r, r + 12], 4 * beat + 0.3, vel=0.45, detune=-rot * 0.5, trem=0.08), t0)
        # 오르간 화음 + 반음 부딪힘 (화음 맨 위 음 반음 위)
        place(buf, organ(ch + [ch[0] + 1], 4 * beat + 0.3, vel=0.4, detune=-rot * 0.3, trem=0.1), t0)
        # 처지며 어긋나는 합창
        place(buf, choir([m + 12 if k == 2 else m for k, m in enumerate(ch)], 4 * beat + 0.8, vel=0.5 if b >= 8 else 0.38,
                         vowel="o", spread=0.3, sag=0.6 + 0.05 * b, vib_depth=0.012), t0)
        # 심장 박동 팀파니 (쿵-쿵)
        for q in (0, 0.45, 2, 2.45):
            place(buf, timpani(26 if q in (0, 2) else 27, vel=0.4 if q in (0, 2) else 0.25), t0 + q * beat)
        # 거꾸로 부풀어 오르는 종 (다음 마디 첫 박에 맞춰 끝난다)
        if b % 2 == 1:
            rb = church_bell(63 if b % 4 == 1 else 62, 3.0, vel=0.32)[::-1]
            place(buf, rb, t0 + 4 * beat - 3.0)
        if b % 4 == 0:
            place(buf, church_bell(50, 6.0, vel=0.3), t0)
        # 흐트러진 높은 종 (반음 어긋나게)
        if b >= 4:
            for q, m in enumerate(ch + [ch[0] + 13]):
                place(buf, bell(m + 12, beat * 1.5, ratio=2.41, index=1.2, tau=0.6, vel=0.05), t0 + q * beat + rng.uniform(0, 0.08))
    # 1페이즈 선율을 단조로 비틀어 (가운데 음을 반음 내린다)
    mel = [(0, 74, 4), (4, 72, 4), (8, 70, 3), (11, 73, 1), (12, 69, 4), (16, 70, 2), (18, 74, 2), (20, 77, 4),
           (24, 75, 3), (27, 74, 1), (28, 73, 2), (30, 74, 2)]
    for rep, vel in ((0, 0.26), (1, 0.36)):
        for st, m, d in mel:
            place(buf, choir([m + 12 * rep], d * beat + 0.4, vel=vel, vowel="a", spread=0.2, sag=0.9, vib_depth=0.015), (rep * 32 + st) * beat)
    y = finish_loop(buf, L, tail_wet=0.5, decay=3.8, bright=5000)
    return soft_limit(normalize(y, 1.0), 1.3), L


# ------------------------------------------------------------------ 스테이지 4 보스 전용 곡
def gayageum(m, dur, vel=1.0, bend=0.0, vib=0.0):
    """뜯는 현 (가야금 느낌): 밝게 뜯고 빨리 사그라든다. bend = 끝에서 반음 단위로 밀어 올림, vib = 떨림(농현)."""
    n = int(dur * SR)
    tt = np.arange(n) / SR
    f = mtof(m) * 2 ** ((bend * np.clip((tt - 0.12) / max(dur - 0.12, 0.01), 0, 1)) / 12)
    f = f * (1 + vib * np.sin(2 * np.pi * 5.5 * tt) * np.clip(tt / 0.3, 0, 1))
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = np.zeros(n)
    for h, a, tau in ((1, 1.0, 1.2), (2, 0.55, 0.5), (3, 0.3, 0.3), (4, 0.18, 0.2), (5, 0.1, 0.12)):
        s += a * np.sin(h * ph) * env_exp(n, tau)
    s += fft_filter(noise(n), lo=2000, hi=7000) * env_exp(n, 0.006) * 0.25
    return s * env_adsr(n, a=0.002, d=0.05, s=1.0, r=0.05) * vel


def flute(m, dur, vel=1.0, bend_in=0.0, vib=0.012, breath=0.12):
    """대나무 피리 (대금 느낌): 숨소리 섞인 사인, 늦게 들어오는 떨림, 음 머리에서 아래→제자리로 꺾어 올림."""
    n = int(dur * SR)
    tt = np.arange(n) / SR
    f = mtof(m) * 2 ** ((-bend_in * np.exp(-tt / 0.08)) / 12) * (1 + vib * np.sin(2 * np.pi * 5.0 * tt) * np.clip((tt - 0.2) / 0.4, 0, 1))
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = np.sin(ph) + 0.22 * np.sin(2 * ph) + 0.06 * np.sin(3 * ph)
    s += fft_filter(noise(n), lo=mtof(m) * 0.8, hi=mtof(m) * 4) * breath
    return s * env_adsr(n, a=0.06, d=0.1, s=0.85, r=min(0.25, dur * 0.3)) * vel


def janggu(kind="deong", vel=1.0):
    """장구 느낌 북: deong = 양편(낮게 둥), kung = 북편, deok = 채편(딱)."""
    n = int(0.4 * SR)
    tt = np.arange(n) / SR
    if kind == "deok":
        s = fft_filter(noise(n), lo=1800, hi=6000) * env_exp(n, 0.02) + np.sin(2 * np.pi * 420 * tt) * env_exp(n, 0.03) * 0.5
    else:
        f0 = 95 if kind == "kung" else 120
        f = f0 * (1 + 0.4 * np.exp(-tt / 0.02))
        s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_exp(n, 0.16)
        if kind == "deong":
            s += fft_filter(noise(n), lo=1800, hi=6000) * env_exp(n, 0.02) * 0.6
    return s * vel


def strings(ms, dur, vel=1.0, cutoff=2600, trem=0.0):
    """현악 합주: 여러 겹 톱니파, 천천히 부풀고, trem>0 이면 활을 빠르게 떠는 트레몰로(퍼덕임)."""
    s = pad(ms, dur, cutoff=cutoff, vel=vel, detune=0.08)
    if trem > 0:
        tt = np.arange(len(s)) / SR
        s *= 0.55 + 0.45 * np.abs(np.sin(np.pi * trem * tt))
    return s


def song_camellia():
    """4-18 동백 (결투 → 알싸한 꽃향기): '알싸한 꽃향기가 느껴지는' 곡 (사용자 요청, 작곡은 게임 오리지널).
    E 단조 5음 음계, 느린 12/8 (72 BPM, 굿거리 장단 느낌의 장구), 뜯는 현 아르페지오와 꺾이는 피리 선율이 달큰하게,
    그 위에 장2도로 부딪히는 현(알싸하게 톡 쏘는 맛)과 여우비처럼 떨어지는 높은 방울 소리."""
    bpm = 72
    beat = 60 / bpm  # 점4분 = 1박, 한 박을 셋으로 쪼갬
    sub = beat / 3
    bars = 16
    L = bars * 4 * beat
    buf = np.zeros(int((L + 5) * SR))
    # 마디마다 (베이스, 화음) — Em - D - C - Bm / Em - Am - C - B(sus)
    prog = [(40, [64, 67, 71, 74]), (38, [62, 66, 69, 74]), (36, [60, 64, 67, 71]), (35, [62, 66, 71, 74]),
            (40, [64, 67, 71, 76]), (45, [64, 69, 72, 76]), (36, [64, 67, 71, 74]), (35, [63, 66, 71, 73])]
    # 굿거리 느낌 장구 (12 쪼갬 중 자리, 종류, 세기)
    gut = [(0, "deong", 0.55), (3, "deok", 0.3), (5, "deok", 0.2), (6, "kung", 0.4), (8, "deok", 0.25), (9, "deok", 0.3), (10, "deok", 0.18), (11, "deok", 0.15)]
    for b in range(bars):
        t0 = b * 4 * beat
        r, ch = prog[b % 8]
        intro = b < 2
        if not intro:
            for st, k, v in gut:  # 한 마디 = 12 쪼갬 = 굿거리 한 장단
                place(buf, janggu(k, v), t0 + st * sub)
        # 낮은 현 베이스 (길게)
        place(buf, bass(r - 12, 4 * beat, kind="saw", cutoff=500, vel=0.32), t0)
        # 현 화음 + 장2도 부딪힘 (알싸함): 맨 위 음 위로 온음
        place(buf, strings(ch[:3] + [ch[2] + 2], 4 * beat + 0.4, vel=0.22, cutoff=2000), t0)
        # 뜯는 현 아르페지오 (셋잇단, 위아래로)
        order = [0, 1, 2, 3, 2, 1]
        for q in range(12):
            m = ch[order[q % 6]] + (12 if q % 6 == 3 else 0)
            place(buf, gayageum(m, sub * 3, vel=0.2 if q % 3 == 0 else 0.12, vib=0.004 if q % 6 == 3 else 0.0), t0 + q * sub)
        # 여우비 방울: 높고 맑게, 드문드문 (무작위 아닌 고정 자리)
        if b >= 2:
            for q, m in ((1, 88), (4, 91), (7, 86), (10, 93)) if b % 2 else ((2, 91), (8, 88)):
                place(buf, bell(m, beat * 1.2, ratio=3.0, index=1.0, tau=0.4, vel=0.05), t0 + q * sub)
    # 피리 선율 (E 단조 5음: E G A B D), 음 머리를 아래에서 꺾어 올리고 길게 떤다
    mel = [(0, 76, 3, 1.0), (3, 74, 1.5, 0), (4.5, 71, 1.5, 0), (6, 74, 2, 1.0), (8, 76, 1, 0), (9, 79, 3, 1.5), (12, 76, 4, 0.5),
           (16, 81, 3, 1.0), (19, 79, 1, 0), (20, 76, 2, 0), (22, 74, 2, 0.5), (24, 71, 3, 1.0), (27, 74, 1, 0), (28, 76, 4, 1.0)]
    for rep in range(2):  # 앞 8마디 한 번, 뒤 8마디는 뜯는 현이 한 옥타브 아래에서 같은 선율을 따라간다
        base_t = rep * 32 * beat
        for st, m, d, bi in mel:
            place(buf, flute(m, d * beat + 0.15, vel=0.24 + 0.04 * rep, bend_in=bi, vib=0.016), base_t + st * beat)
            if rep == 1:
                place(buf, gayageum(m - 12, d * beat, vel=0.14, bend=0.0, vib=0.006), base_t + st * beat)
    y = finish_loop(buf, L, tail_wet=0.38, decay=2.6, bright=7500)
    return soft_limit(normalize(y, 1.0), 1.2), L


def song_dongrang():
    """4-21 동랑 (자아심도): '새가 날아가려고 애쓰다 자유를 찾는 것 같은' 곡 (사용자 요청, 작곡은 게임 오리지널).
    앞 16마디: D 단조, 퍼덕이는 현 트레몰로가 위로 치솟다 다시 떨어지고, 피리가 오르려다 꺾여 내려오며, 북이 머뭇거린다.
    뒤 16마디: D 장조로 열리며 넓은 현과 종, 힘찬 북, 피리 선율이 높이 날아올라 길게 뻗는다. (100 BPM)"""
    bpm = 100
    beat = 60 / bpm
    bars = 32
    L = bars * 4 * beat
    buf = np.zeros(int((L + 5) * SR))
    strug = [(38, [62, 65, 69]), (34, [62, 65, 70]), (36, [60, 64, 67]), (33, [61, 64, 69])]
    free = [(38, [62, 66, 69, 74]), (35, [62, 66, 71, 74]), (31, [62, 67, 71, 74]), (33, [61, 64, 69, 76])]
    for b in range(bars):
        t0 = b * 4 * beat
        freed = b >= 16
        r, ch = (free if freed else strug)[b % 4]
        k = b % 16
        if not freed:
            # 날갯짓: 16분 현 스타카토가 화음을 타고 올라가다 (마디 끝에서) 아래로 떨어진다
            climb = ch + [m + 12 for m in ch] + [ch[0] + 24]
            reach = 3 + min(k // 2, 4)  # 갈수록 조금 더 높이 오른다
            for q in range(16):
                idx = q % (reach * 2)
                idx = idx if idx < reach else reach * 2 - idx - 1
                m = climb[min(idx, len(climb) - 1)] - (12 if q >= 12 else 0)
                place(buf, pluck(m, beat * 0.2, bright=3400, vel=0.12 + 0.01 * (k % 4), tau=0.07), t0 + q * beat / 4)
            place(buf, strings([r, r + 7], 4 * beat + 0.3, vel=0.2, cutoff=900, trem=8.0), t0)
            place(buf, strings(ch, 4 * beat + 0.3, vel=0.16, cutoff=1500, trem=6.0 if k >= 8 else 0.0), t0)
            # 머뭇거리는 북: 1박, 그리고 엇박에 두 번 (끝 4마디는 점점 잦아진다)
            hits = (0, 1.5, 2.75) if k < 12 else (0, 1, 1.5, 2, 2.5, 3, 3.25, 3.5, 3.75)
            for q in hits:
                place(buf, timpani(r if r >= 33 else r + 12, vel=0.25 + (0.1 if k >= 12 else 0)), t0 + q * beat)
            # 오르려다 꺾이는 피리: 2마디마다 위로 뻗다 반음 아래로 처진다
            if k % 2 == 0 and k >= 2:
                top = 74 + min(k, 12) // 2
                for j, (st, m, d) in enumerate(((0, 69, 0.5), (0.5, 72, 0.5), (1, top, 1.5), (2.5, top - 1, 1.5))):
                    place(buf, flute(m, d * beat + 0.1, vel=0.2, bend_in=1.5 if j == 2 else 0.0, vib=0.02), t0 + st * beat)
        else:
            # 자유: 힘찬 북과 넓게 열린 현, 높은 종, 날아오르는 피리
            for q in (0, 1.5, 2, 3.5):
                place(buf, kick(0.75, tone=50), t0 + q * beat)
            place(buf, snare(0.42), t0 + beat)
            place(buf, snare(0.42), t0 + 3 * beat)
            for q in range(8):
                place(buf, hat(0.06, tau=0.04), t0 + q * beat / 2)
            place(buf, bass(r - 12, beat * 1.9, kind="saw", cutoff=650, vel=0.42), t0)
            place(buf, bass(r - 12, beat * 1.9, kind="saw", cutoff=650, vel=0.36), t0 + 2 * beat)
            place(buf, strings(ch + [ch[0] + 12], 4 * beat + 0.4, vel=0.26, cutoff=3200), t0)
            # 위로 퍼지는 8분 아르페지오 (날갯짓이 이제 가볍다)
            for q in range(8):
                m = (ch + [m2 + 12 for m2 in ch])[q % 8] + 12
                place(buf, bell(m, beat * 0.9, ratio=2.0, index=0.7, tau=0.5, vel=0.06), t0 + q * beat / 2)
            if k == 0:  # 풀려나는 순간: 큰 종
                place(buf, church_bell(62, 6.0, vel=0.35), t0)
                place(buf, timpani(38, vel=0.5), t0)
    # 자유 부분의 피리 선율 (D 장조, 높이 뻗어 나간다)
    mel = [(0, 78, 2), (2, 81, 2), (4, 86, 4), (8, 85, 1), (9, 83, 1), (10, 81, 2), (12, 78, 1), (13, 81, 1), (14, 83, 2),
           (16, 86, 3), (19, 88, 1), (20, 90, 4), (24, 88, 2), (26, 86, 2), (28, 85, 2), (30, 81, 2),
           (32, 83, 2), (34, 86, 2), (36, 88, 4), (40, 90, 2), (42, 88, 1), (43, 86, 1), (44, 85, 4),
           (48, 86, 2), (50, 88, 2), (52, 90, 3), (55, 93, 1), (56, 90, 8)]
    for st, m, d in mel:
        place(buf, flute(m - 12, d * beat + 0.15, vel=0.3, bend_in=1.0 if d >= 3 else 0.3, vib=0.014), 64 * beat + st * beat)
    y = finish_loop(buf, L, tail_wet=0.35, decay=2.4, bright=8000)
    return soft_limit(normalize(y, 1.0), 1.2), L


def main():
    bgm_dir = os.path.join(ROOT, "bgm")
    sfx_dir = os.path.join(ROOT, "sfx")
    os.makedirs(bgm_dir, exist_ok=True)
    os.makedirs(sfx_dir, exist_ok=True)
    songs = {
        "bus": song_bus, "backstreet": song_backstreet, "facility": song_facility,
        "abnormality": song_abnormality, "boss": song_boss,
        "stage2": song_stage2, "frozen": song_frozen, "holy": song_holy, "holy_corrupt": song_holy_corrupt, "city": song_city,
        "camellia": song_camellia, "dongrang": song_dongrang,
    }
    only = sys.argv[1:]
    for name, fn in songs.items():
        if only and name not in only:
            continue
        y, L = fn()
        y = normalize(soft_limit(normalize(y, 1.0), 1.2), 0.85)
        write_ogg(os.path.join(bgm_dir, name + ".ogg"), y)
        print("bgm", name, "%.1fs" % L)
    effects = {
        "summon": sfx_summon(), "swing": sfx_swing(False), "swing_heavy": sfx_swing(True),
        "hit": sfx_hit(), "enemy_die": sfx_enemy_die(False), "boss_die": sfx_enemy_die(True),
        "player_hurt": sfx_player_hurt(), "dodge": sfx_dodge(), "pickup": sfx_pickup(),
        "heal": sfx_heal(), "click": sfx_click(), "dialog": sfx_dialog(), "warn": sfx_warn(),
        "bus_engine": sfx_bus_engine(), "stage_clear": sfx_stage_clear(), "game_over": sfx_game_over(),
        "transform": sfx_transform(), "maracas": sfx_maracas(), "freeze": sfx_freeze(),
        "card": sfx_card(), "ego": sfx_ego(), "guard": sfx_guard(), "rewind": sfx_rewind(), "book_open": sfx_book_open(),
    }
    if not only or "sfx" in only or any(k in effects for k in only):
        for name, x in effects.items():
            if only and "sfx" not in only and name not in only:
                continue
            write_wav(os.path.join(sfx_dir, name + ".wav"), normalize(edge_fade(x), 0.8))
            print("sfx", name, "%.2fs" % (len(x) / SR))


if __name__ == "__main__":
    main()
