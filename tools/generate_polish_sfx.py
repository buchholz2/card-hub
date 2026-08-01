#!/usr/bin/env python3
"""Regenerate CardHub polish SFX as 16-bit mono WAV (44100 Hz, ~-6 dBFS peak)."""

from __future__ import annotations

import math
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
SFX_DIR = ROOT / "assets" / "audio" / "sfx"
MUSIC_DIR = ROOT / "assets" / "audio" / "music"
AMBIENCE_DIR = ROOT / "assets" / "audio" / "ambience"

SAMPLE_RATE = 44100
PEAK_DBFS = -6.0
PEAK_LINEAR = 10.0 ** (PEAK_DBFS / 20.0)


def t(length_s: float) -> np.ndarray:
    n = max(1, int(round(length_s * SAMPLE_RATE)))
    return np.linspace(0.0, length_s, n, endpoint=False, dtype=np.float64)


def env_adsr(
    length_s: float,
    attack: float = 0.005,
    decay: float = 0.02,
    sustain: float = 0.0,
    release: float | None = None,
) -> np.ndarray:
    n = max(1, int(round(length_s * SAMPLE_RATE)))
    if release is None:
        release = max(0.001, length_s - attack - decay)
    out = np.zeros(n, dtype=np.float64)
    a_n = max(1, int(round(attack * SAMPLE_RATE)))
    d_n = max(1, int(round(decay * SAMPLE_RATE)))
    r_n = max(1, int(round(release * SAMPLE_RATE)))
    a_n = min(a_n, n)
    d_n = min(d_n, max(0, n - a_n))
    r_n = min(r_n, max(0, n - a_n - d_n))
    s_n = max(0, n - a_n - d_n - r_n)
    idx = 0
    if a_n:
        out[idx : idx + a_n] = np.linspace(0.0, 1.0, a_n, endpoint=False)
    idx += a_n
    if d_n:
        out[idx : idx + d_n] = np.linspace(1.0, sustain, d_n, endpoint=False)
    idx += d_n
    if s_n > 0:
        out[idx : idx + s_n] = sustain
        idx += s_n
    rem = max(0, n - idx)
    if rem > 0:
        out[idx : n] = np.linspace(sustain, 0.0, rem, endpoint=False)
    return out[:n]


def env_exp_decay(length_s: float, tau: float = 0.03) -> np.ndarray:
    time = t(length_s)
    return np.exp(-time / max(tau, 1e-4))


def sine(freq: float, length_s: float, phase: float = 0.0) -> np.ndarray:
    time = t(length_s)
    return np.sin(2.0 * math.pi * freq * time + phase)


def normalize_peak(samples: np.ndarray, peak: float = PEAK_LINEAR) -> np.ndarray:
    mx = float(np.max(np.abs(samples)))
    if mx < 1e-12:
        return samples
    return samples * (peak / mx)


def _concat(*parts: np.ndarray) -> np.ndarray:
    if not parts:
        return np.zeros(1, dtype=np.float64)
    return np.concatenate(parts)

def mix(*parts: np.ndarray) -> np.ndarray:
    if not parts:
        return np.zeros(1, dtype=np.float64)
    n = max(p.shape[0] for p in parts)
    out = np.zeros(n, dtype=np.float64)
    for p in parts:
        out[: p.shape[0]] += p
    return out


def soft_clip(x: np.ndarray, drive: float = 1.5) -> np.ndarray:
    return np.tanh(x * drive) / math.tanh(drive)


def noise(length_s: float, seed: int = 0) -> np.ndarray:
    rng = np.random.default_rng(seed)
    return rng.uniform(-1.0, 1.0, max(1, int(round(length_s * SAMPLE_RATE))))


def one_pole_lowpass(x: np.ndarray, cutoff_hz: float) -> np.ndarray:
    rc = 1.0 / (2.0 * math.pi * max(cutoff_hz, 20.0))
    dt = 1.0 / SAMPLE_RATE
    alpha = dt / (rc + dt)
    y = np.zeros_like(x)
    for i in range(1, len(x)):
        y[i] = y[i - 1] + alpha * (x[i] - y[i - 1])
    return y


def one_pole_highpass(x: np.ndarray, cutoff_hz: float) -> np.ndarray:
    rc = 1.0 / (2.0 * math.pi * max(cutoff_hz, 20.0))
    dt = 1.0 / SAMPLE_RATE
    alpha = rc / (rc + dt)
    y = np.zeros_like(x)
    y[0] = x[0]
    for i in range(1, len(x)):
        y[i] = alpha * (y[i - 1] + x[i] - x[i - 1])
    return y


def bandpass_noise(length_s: float, low: float, high: float, seed: int = 0) -> np.ndarray:
    n = noise(length_s, seed)
    w = one_pole_lowpass(n, high)
    w = one_pole_highpass(w, low)
    return w


def wood_thump(length_s: float, base_hz: float = 180.0, seed: int = 1) -> np.ndarray:
    tone = sine(base_hz, length_s) * env_exp_decay(length_s, 0.025)
    tone += 0.35 * sine(base_hz * 2.1, length_s) * env_exp_decay(length_s, 0.018)
    tap = bandpass_noise(length_s, 800.0, 4000.0, seed) * env_exp_decay(length_s, 0.012)
    return 0.55 * tone + 0.45 * tap


def soft_tick(length_s: float, freq: float = 880.0, seed: int = 2) -> np.ndarray:
    tone = sine(freq, length_s) * env_adsr(length_s, 0.002, 0.015, 0.0, length_s - 0.017)
    click = bandpass_noise(length_s, 2000.0, 6000.0, seed) * env_exp_decay(length_s, 0.008)
    return 0.7 * tone + 0.3 * click


def paper_rustle(length_s: float, seed: int = 3) -> np.ndarray:
    n = noise(length_s, seed)
    shaped = one_pole_highpass(one_pole_lowpass(n, 4500.0), 400.0)
    mod = 0.5 + 0.5 * sine(12.0 + (seed % 7), length_s)
    return shaped * mod * env_exp_decay(length_s, length_s * 0.35)


def stamp_impact(length_s: float, strength: float = 1.0, seed: int = 10) -> np.ndarray:
    thump = wood_thump(length_s * 0.45, 120.0 + 20.0 * strength, seed) * strength
    body = bandpass_noise(length_s, 200.0, 1200.0, seed + 1) * env_exp_decay(length_s, 0.08)
    tail = sine(90.0, length_s) * env_exp_decay(length_s, 0.12) * 0.25 * strength
    return mix(thump, 0.4 * body, tail)


def tone_glide(length_s: float, f0: float, f1: float, volume: float = 1.0, soft: bool = True) -> np.ndarray:
    time = t(length_s)
    phase = 2.0 * math.pi * (f0 * time + 0.5 * (f1 - f0) * time * time / max(length_s, 1e-6))
    sig = np.sin(phase) * env_adsr(length_s, 0.02, 0.05, 0.5, length_s * 0.4)
    if soft:
        sig = soft_clip(sig, 1.2)
    return sig * volume


def chime_partial(length_s: float, freq: float, decay: float) -> np.ndarray:
    return sine(freq, length_s) * env_exp_decay(length_s, decay)


def gen_ui_hover() -> np.ndarray:
    return soft_tick(0.040, 920.0, 101)


def gen_ui_click() -> np.ndarray:
    return wood_thump(0.060, 200.0, 102)


def gen_ui_back() -> np.ndarray:
    sig = wood_thump(0.080, 140.0, 103)
    sig += 0.3 * sine(220.0, 0.080) * env_exp_decay(0.080, 0.035)
    return sig


def gen_ui_toggle() -> np.ndarray:
    length = 0.070
    a = sine(660.0, 0.028) * env_exp_decay(0.028, 0.012)
    gap = np.zeros(int(round(0.008 * SAMPLE_RATE)))
    b = sine(880.0, 0.028) * env_exp_decay(0.028, 0.012)
    sig = _concat(a, gap, b)
    n = int(round(length * SAMPLE_RATE))
    if len(sig) < n:
        sig = _concat(sig, np.zeros(n - len(sig)))
    return sig[:n]


def gen_ui_slider() -> np.ndarray:
    return soft_tick(0.040, 740.0, 104)


def gen_ui_error() -> np.ndarray:
    length = 0.120
    buzz = sine(110.0, length) + 0.6 * sine(118.0, length)
    buzz *= env_adsr(length, 0.008, 0.04, 0.35, 0.06)
    buzz = one_pole_lowpass(buzz, 400.0)
    return soft_clip(buzz * 0.5, 1.0)


def gen_card_deal() -> np.ndarray:
    sweep = paper_rustle(0.100, 201)
    slide = bandpass_noise(0.100, 600.0, 3500.0, 202) * env_exp_decay(0.100, 0.04)
    return mix(0.65 * sweep, 0.35 * slide)


def gen_card_select() -> np.ndarray:
    lift = soft_tick(0.050, 520.0, 203)
    air = bandpass_noise(0.050, 1500.0, 5000.0, 204) * env_exp_decay(0.050, 0.015)
    return mix(0.6 * lift, 0.4 * air)


def gen_card_play() -> np.ndarray:
    return wood_thump(0.090, 170.0, 205)


def gen_card_table_hit() -> np.ndarray:
    hit = wood_thump(0.080, 155.0, 206)
    return mix(hit, 0.25 * bandpass_noise(0.080, 300.0, 2500.0, 207) * env_exp_decay(0.080, 0.02))


def gen_card_flip() -> np.ndarray:
    whoosh = bandpass_noise(0.100, 500.0, 6000.0, 208) * env_adsr(0.100, 0.005, 0.03, 0.2, 0.05)
    tick = soft_tick(0.030, 640.0, 209)
    pad = np.zeros(max(0, int(round(0.050 * SAMPLE_RATE))))
    return mix(whoosh, pad, tick)


def gen_card_collect() -> np.ndarray:
    length = 0.150
    out = np.zeros(int(round(length * SAMPLE_RATE)))
    for i, off in enumerate((0.0, 0.038, 0.076, 0.114)):
        chunk = paper_rustle(0.042, 300 + i) * 0.7
        start = int(round(off * SAMPLE_RATE))
        end = min(len(out), start + len(chunk)); out[start:end] += chunk[: end - start]
    return out


def gen_card_shuffle() -> np.ndarray:
    length = 0.300
    out = np.zeros(int(round(length * SAMPLE_RATE)))
    pos = 0.0
    i = 0
    while pos < length - 0.025:
        dur = 0.045 + (i % 3) * 0.012
        end = min(length, pos + dur)
        dur = end - pos
        r = paper_rustle(dur, 400 + i) * (0.6 + 0.1 * (i % 2))
        off = int(round(pos * SAMPLE_RATE))
        out[off : off + len(r)] += r
        pos += dur * 0.78
        i += 1
    return out


def gen_truco_call() -> np.ndarray:
    return stamp_impact(0.250, 0.85, 501)


def gen_retruco_call() -> np.ndarray:
    return stamp_impact(0.300, 1.0, 502)


def gen_vale4_call() -> np.ndarray:
    sig = stamp_impact(0.350, 1.15, 503)
    return soft_clip(sig, 1.25)


def gen_truco_accept() -> np.ndarray:
    length = 0.150
    a = tone_glide(0.055, 440.0, 660.0, 0.6)
    gap = np.zeros(int(round(0.010 * SAMPLE_RATE)))
    b = tone_glide(0.055, 660.0, 880.0, 0.5)
    tail = np.zeros(int(round(0.030 * SAMPLE_RATE)))
    sig = _concat(a, gap, b, tail)
    n = int(round(length * SAMPLE_RATE))
    if len(sig) < n:
        sig = _concat(sig, np.zeros(n - len(sig)))
    return sig[:n]


def gen_truco_flee() -> np.ndarray:
    return tone_glide(0.180, 420.0, 220.0, 0.65)


def gen_round_win() -> np.ndarray:
    return tone_glide(0.200, 330.0, 660.0, 0.7)


def gen_round_draw() -> np.ndarray:
    mid = sine(440.0, 0.150) * env_adsr(0.150, 0.02, 0.05, 0.4, 0.06)
    low = sine(330.0, 0.150) * env_adsr(0.150, 0.02, 0.05, 0.35, 0.06)
    return mix(0.55 * mid, 0.45 * low)


def gen_round_lose() -> np.ndarray:
    return tone_glide(0.200, 440.0, 280.0, 0.65)


def gen_point_gain() -> np.ndarray:
    return mix(
        chime_partial(0.120, 880.0, 0.08),
        chime_partial(0.120, 1320.0, 0.06) * 0.5,
        chime_partial(0.120, 1760.0, 0.05) * 0.25,
    )


def gen_match_win() -> np.ndarray:
    parts = [
        tone_glide(0.120, 392.0, 523.0, 0.45),
        tone_glide(0.120, 523.0, 659.0, 0.4),
        tone_glide(0.140, 659.0, 784.0, 0.35),
    ]
    out = np.zeros(int(round(0.500 * SAMPLE_RATE)))
    offsets = (0, int(round(0.12 * SAMPLE_RATE)), int(round(0.26 * SAMPLE_RATE)))
    for p, off in zip(parts, offsets):
        out[off : off + len(p)] += p
    tail = chime_partial(0.180, 988.0, 0.15) * 0.35
    off2 = int(round(0.32 * SAMPLE_RATE))
    if off2 + len(tail) <= len(out):
        out[off2 : off2 + len(tail)] += tail
    return out


def gen_match_lose() -> np.ndarray:
    length = 0.400
    low = tone_glide(length * 0.55, 330.0, 220.0, 0.55)
    pad = np.zeros(int(round(length * SAMPLE_RATE)))
    pad[: len(low)] += low
    hum = sine(110.0, length) * env_exp_decay(length, 0.25) * 0.25
    return mix(pad, hum)


GENERATORS = {
    "ui_hover.wav": gen_ui_hover,
    "ui_click.wav": gen_ui_click,
    "ui_back.wav": gen_ui_back,
    "ui_toggle.wav": gen_ui_toggle,
    "ui_slider.wav": gen_ui_slider,
    "ui_error.wav": gen_ui_error,
    "card_deal.wav": gen_card_deal,
    "card_select.wav": gen_card_select,
    "card_play.wav": gen_card_play,
    "card_table_hit.wav": gen_card_table_hit,
    "card_flip.wav": gen_card_flip,
    "card_collect.wav": gen_card_collect,
    "card_shuffle.wav": gen_card_shuffle,
    "truco_call.wav": gen_truco_call,
    "retruco_call.wav": gen_retruco_call,
    "vale4_call.wav": gen_vale4_call,
    "truco_accept.wav": gen_truco_accept,
    "truco_flee.wav": gen_truco_flee,
    "round_win.wav": gen_round_win,
    "round_draw.wav": gen_round_draw,
    "round_lose.wav": gen_round_lose,
    "point_gain.wav": gen_point_gain,
    "match_win.wav": gen_match_win,
    "match_lose.wav": gen_match_lose,
}


def write_wav(path: Path, samples: np.ndarray) -> tuple[float, float]:
    samples = normalize_peak(np.asarray(samples, dtype=np.float64))
    peak = float(np.max(np.abs(samples)))
    pcm = np.clip(samples * 32767.0, -32768.0, 32767.0).astype(np.int16)
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(pcm.tobytes())
    duration_s = pcm.shape[0] / SAMPLE_RATE
    peak_db = 20.0 * math.log10(max(peak, 1e-12))
    return duration_s, peak_db


def ensure_placeholder_dirs() -> None:
    for d in (MUSIC_DIR, AMBIENCE_DIR):
        d.mkdir(parents=True, exist_ok=True)
        gitkeep = d / ".gitkeep"
        if not gitkeep.exists():
            gitkeep.write_text("", encoding="utf-8")


def main() -> None:
    SFX_DIR.mkdir(parents=True, exist_ok=True)
    ensure_placeholder_dirs()
    for name, fn in GENERATORS.items():
        dur, peak_db = write_wav(SFX_DIR / name, fn())
        print(f"{name}\t{dur*1000:.2f} ms\t{peak_db:.2f} dBFS")
    print(f"Wrote {len(GENERATORS)} files to {SFX_DIR}")


if __name__ == "__main__":
    main()
