"""
Synthesizes the CHOSEN.EXE menu, lobby, interface, gacha, time-trial and hero-ability
sounds as 16-bit mono WAV files (44.1 kHz) into assets/audio/ui.

    python tools/audio/synth_ui.py

Everything is procedural (numpy only), so the sounds can be regenerated and tweaked.
Loops are crossfaded end-to-start so they repeat without a click.
"""

import os
import wave

import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "ui")
rng = np.random.default_rng(7)


# ---------------------------------------------------------------- helpers

def t_axis(seconds):
    return np.arange(int(seconds * SR)) / SR


def silence(seconds):
    return np.zeros(int(seconds * SR))


def env_adsr(n, a=0.005, d=0.05, s=0.6, r=0.1):
    a_n, d_n, r_n = int(a * SR), int(d * SR), int(r * SR)
    s_n = max(n - a_n - d_n - r_n, 0)
    e = np.concatenate([
        np.linspace(0, 1, a_n, endpoint=False),
        np.linspace(1, s, d_n, endpoint=False),
        np.full(s_n, s),
        np.linspace(s, 0, r_n),
    ])
    return np.pad(e, (0, max(0, n - len(e))))[:n]


def env_exp(n, decay):
    return np.exp(-np.arange(n) / SR / decay)


def lowpass_fast(x, cutoff):
    # FFT brick-ish lowpass with a soft knee, fine for noise beds
    spec = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    spec *= 1 / (1 + (f / cutoff) ** 4)
    return np.fft.irfft(spec, len(x))


def highpass_fast(x, cutoff):
    spec = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    spec *= 1 - 1 / (1 + (f / max(cutoff, 1)) ** 4)
    return np.fft.irfft(spec, len(x))


def bandpass_fast(x, lo, hi):
    return highpass_fast(lowpass_fast(x, hi), lo)


def noise(seconds):
    return rng.standard_normal(int(seconds * SR))


def pink(seconds):
    n = int(seconds * SR)
    spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    f[0] = 1
    spec /= np.sqrt(f)
    y = np.fft.irfft(spec, n)
    return y / np.max(np.abs(y))


def sine(freq, seconds, phase=0.0):
    t = t_axis(seconds)
    if callable(freq):
        f = freq(t)
        return np.sin(2 * np.pi * np.cumsum(f) / SR + phase)
    return np.sin(2 * np.pi * freq * t + phase)


def square(freq, seconds, duty=0.5):
    t = t_axis(seconds)
    return np.where((t * freq) % 1 < duty, 1.0, -1.0)


def soft_square(freq, seconds, harmonics=9):
    t = t_axis(seconds)
    y = np.zeros_like(t)
    for k in range(1, harmonics * 2, 2):
        y += np.sin(2 * np.pi * freq * k * t) / k
    return y * 0.8


def tri(freq, seconds):
    t = t_axis(seconds)
    return 2 * np.abs(2 * ((t * freq) % 1) - 1) - 1


def place(dst, src, at_seconds, gain=1.0):
    i = int(at_seconds * SR)
    end = min(len(dst), i + len(src))
    if end > i:
        dst[i:end] += src[: end - i] * gain
    return dst


def bitcrush(x, bits=6, hold=4):
    q = 2 ** (bits - 1)
    y = np.round(x * q) / q
    return np.repeat(y[::hold], hold)[: len(x)]


def reverb(x, seconds=1.2, mix=0.25, damp=3500):
    n = int(seconds * SR)
    ir = rng.standard_normal(n) * np.exp(-np.arange(n) / SR / (seconds / 5))
    ir = lowpass_fast(ir, damp)
    ir /= np.max(np.abs(ir)) + 1e-9
    wet = np.convolve(x, ir) * 0.08
    wet = np.pad(wet, (0, len(x) + n - len(wet)))
    dry = np.pad(x, (0, n))
    return dry * (1 - mix) + wet * mix * 4


def loopify(x, fade_seconds=0.6):
    f = int(fade_seconds * SR)
    head, body, tail = x[:f], x[f:-f], x[-f:]
    ramp = np.linspace(0, 1, f)
    mixed = tail * (1 - ramp) + head * ramp
    return np.concatenate([body, mixed])


def mx(*parts):
    """Sum arrays of different lengths (shorter ones are zero-padded)."""
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[: len(p)] += p
    return out


def normalize(x, peak_db=-1.0):
    peak = np.max(np.abs(x)) + 1e-12
    return x / peak * (10 ** (peak_db / 20))


def fade(x, fin=0.003, fout=0.02):
    a, b = int(fin * SR), int(fout * SR)
    y = x.copy()
    if a:
        y[:a] *= np.linspace(0, 1, a)
    if b:
        y[-b:] *= np.linspace(1, 0, b)
    return y


def write(name, x, peak_db=-1.0, loop=False):
    os.makedirs(OUT, exist_ok=True)
    y = normalize(x, peak_db)
    if not loop:
        y = fade(y)
    data = (np.clip(y, -1, 1) * 32767).astype(np.int16)
    path = os.path.join(OUT, f"{name}.wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print(f"{name}: {len(y) / SR:.2f}s")


def blip(freq, seconds, kind="sine", a=0.002, decay=0.08):
    n = int(seconds * SR)
    osc = {"sine": sine, "square": lambda f, s: soft_square(f, s), "tri": tri}[kind](freq, seconds)
    return osc[:n] * env_exp(n, decay) * np.minimum(1, np.arange(n) / max(1, a * SR))


def click(seconds=0.02, tone=2500):
    n = int(seconds * SR)
    return bandpass_fast(noise(seconds), tone * 0.5, tone * 2)[:n] * env_exp(n, seconds / 4)


def bell(freq, seconds, decay=0.6):
    t = t_axis(seconds)
    partials = [(1, 1), (2.76, 0.45), (5.4, 0.25), (8.93, 0.12)]
    y = sum(a * np.sin(2 * np.pi * freq * r * t) * np.exp(-t / (decay / r ** 0.5)) for r, a in partials)
    return y * np.minimum(1, t / 0.002)


def whoosh(seconds, lo=300, hi=3000, rise=True):
    x = noise(seconds)
    n = len(x)
    out = np.zeros(n)
    steps = 24
    seg = n // steps
    for i in range(steps):
        frac = i / (steps - 1)
        c = lo + (hi - lo) * (frac if rise else 1 - frac)
        part = bandpass_fast(x, c * 0.6, c * 1.6)
        out[i * seg:(i + 1) * seg] = part[i * seg:(i + 1) * seg]
    shape = np.sin(np.linspace(0, np.pi, n)) ** 1.5
    return lowpass_fast(out * shape, 6000)


def static_burst(seconds, crackle=True):
    x = noise(seconds) * 0.6
    if crackle:
        for _ in range(int(seconds * 60)):
            i = rng.integers(0, len(x) - 200)
            x[i:i + 120] += rng.standard_normal(120) * 2.5
    hum = sine(60, seconds) * 0.15 + sine(120, seconds) * 0.08
    return highpass_fast(x, 400) + hum


# ---------------------------------------------------------------- menu room

def crt_hum_loop():
    s = 10.0
    t = t_axis(s)
    hum = 0.5 * np.sin(2 * np.pi * 60 * t) + 0.25 * np.sin(2 * np.pi * 120 * t) + 0.12 * np.sin(2 * np.pi * 180 * t)
    hum *= 1 + 0.05 * np.sin(2 * np.pi * 0.3 * t)
    whine = 0.035 * np.sin(2 * np.pi * 7870 * t) * (1 + 0.3 * np.sin(2 * np.pi * 0.11 * t))
    hiss = highpass_fast(noise(s), 3000) * 0.025
    buzz = lowpass_fast(np.sign(np.sin(2 * np.pi * 60 * t)) * 0.05, 900)
    write("CHOSEN_AMB_MenuCRTHum_Loop", loopify(hum * 0.5 + whine + hiss + buzz), peak_db=-6, loop=True)


def rain_loop():
    s = 12.0
    bed = bandpass_fast(pink(s), 250, 5000) * 0.5
    bed += highpass_fast(noise(s), 5000) * 0.04
    drops = np.zeros(int(s * SR))
    for _ in range(int(s * 140)):
        at = rng.uniform(0, s - 0.05)
        d = click(0.012, rng.uniform(1500, 5000)) * rng.uniform(0.05, 0.35)
        place(drops, d, at)
    gutter = np.zeros(int(s * SR))
    for _ in range(int(s * 3)):
        at = rng.uniform(0, s - 0.2)
        f = rng.uniform(500, 900)
        g = blip(f, 0.12, "sine", decay=0.03) * 0.12
        place(gutter, g, at)
    write("CHOSEN_AMB_MenuRain_Loop", loopify(bed + drops + gutter, 1.0), peak_db=-5, loop=True)


def channel_click():
    x = silence(0.09)
    place(x, click(0.012, 3200), 0.0, 1.0)
    place(x, click(0.01, 1800), 0.018, 0.6)
    place(x, blip(1760, 0.05, "sine", decay=0.012), 0.004, 0.25)
    write("CHOSEN_UI_ChannelClick", x, peak_db=-3)


def play_dive():
    s = 2.3
    x = silence(s)
    # cartridge seated: plastic clunk
    clunk = lowpass_fast(noise(0.08), 1400) * env_exp(int(0.08 * SR), 0.018)
    clunk = mx(clunk, blip(140, 0.12, "sine", decay=0.04) * 0.8)
    place(x, clunk, 0.0, 1.0)
    place(x, click(0.015, 2600), 0.03, 0.8)
    # spin-up
    spin_s = 1.25
    f = lambda t: 70 + (900 - 70) * (t / spin_s) ** 2
    spin = sine(f, spin_s) * 0.5 + soft_square(1, spin_s) * 0
    spin += whoosh(spin_s, 200, 4000) * 0.6
    spin *= np.linspace(0.2, 1, len(spin))
    place(x, spin, 0.12, 0.9)
    # static dive
    st = static_burst(0.55) * np.concatenate([np.linspace(0.6, 1, int(0.1 * SR)), np.linspace(1, 0, int(0.45 * SR))])
    place(x, st, 1.36, 1.0)
    place(x, blip(55, 0.6, "sine", decay=0.25), 1.36, 1.2)
    write("CHOSEN_MENU_PlayDive", x, peak_db=-1)


def plush_creak():
    s = 0.9
    x = bandpass_fast(noise(s), 300, 1600)
    t = t_axis(s)
    am = (np.sin(2 * np.pi * 23 * t) > 0.6).astype(float) * 0.7 + 0.3
    shape = np.sin(np.linspace(0, np.pi, len(x))) ** 2
    y = lowpass_fast(x * am * shape, 1800)
    write("CHOSEN_MENU_PlushCreak", y, peak_db=-8)


# ---------------------------------------------------------------- lobby

def lobby_wind_loop():
    s = 14.0
    t = t_axis(s)
    wind = np.zeros(len(t))
    base = pink(s)
    for lo, hi, rate, ph in [(180, 700, 0.07, 0.0), (500, 1600, 0.11, 1.3), (900, 2600, 0.05, 2.1)]:
        band = bandpass_fast(base, lo, hi)
        wind += band * (0.55 + 0.45 * np.sin(2 * np.pi * rate * t + ph))
    rumble = sine(41, s) * 0.35 + sine(55.5, s) * 0.2
    rumble *= 0.7 + 0.3 * np.sin(2 * np.pi * 0.09 * t)
    rumble = lowpass_fast(rumble + lowpass_fast(noise(s), 90) * 0.4, 140)
    write("CHOSEN_AMB_LobbyWind_Loop", loopify(wind * 0.8 + rumble, 1.2), peak_db=-4, loop=True)


def portal_static_loop():
    s = 6.0
    x = static_burst(s, crackle=True) * 0.6
    t = t_axis(s)
    x += sine(60, s) * 0.12 * (1 + 0.5 * np.sin(2 * np.pi * 0.5 * t))
    x += sine(lambda tt: 220 + 30 * np.sin(2 * np.pi * 0.25 * tt), s) * 0.05
    write("CHOSEN_AMB_PortalStatic_Loop", loopify(lowpass_fast(x, 7000), 0.5), peak_db=-5, loop=True)


def glitch_event():
    s = 4.2
    x = silence(s)
    f = lambda t: 140 * np.exp(-t * 1.4) + 32
    drop = sine(f, 3.4) * env_adsr(int(3.4 * SR), 0.02, 0.4, 0.7, 1.5)
    drop += lowpass_fast(noise(3.4), 120) * 0.5 * env_exp(int(3.4 * SR), 1.2)
    place(x, drop, 0.0, 1.0)
    for i in range(9):
        at = 0.15 + i * rng.uniform(0.18, 0.4)
        if at < s - 0.1:
            place(x, mx(click(0.03, 1200), blip(90, 0.05, "square", decay=0.01) * 0.3), at, 0.7)
    write("CHOSEN_AMB_GlitchEvent", x, peak_db=-2)


# ---------------------------------------------------------------- interface

def ui_click():
    x = mx(blip(1320, 0.06, "square", decay=0.012) * 0.6, click(0.008, 4000) * 0.4)
    write("CHOSEN_UI_Click", x, peak_db=-6)


def ui_open_channel():
    x = silence(0.32)
    place(x, static_burst(0.12) * np.linspace(1, 0.2, int(0.12 * SR)), 0.0, 0.7)
    up = lambda t: 600 + 900 * (t / 0.16)
    place(x, sine(up, 0.16) * env_adsr(int(0.16 * SR), 0.005, 0.03, 0.8, 0.05) * 0.6, 0.1, 1.0)
    write("CHOSEN_UI_OpenChannel", x, peak_db=-4)


def ui_error():
    x = silence(0.42)
    b = soft_square(220, 0.13) * env_adsr(int(0.13 * SR), 0.004, 0.02, 0.8, 0.03)
    place(x, b, 0.0, 0.7)
    place(x, soft_square(175, 0.16) * env_adsr(int(0.16 * SR), 0.004, 0.02, 0.8, 0.05), 0.2, 0.7)
    write("CHOSEN_UI_Error", lowpass_fast(x, 3000), peak_db=-4)


def ui_purchase():
    x = silence(1.1)
    place(x, bell(1568, 1.0, 0.5), 0.0, 0.6)
    place(x, bell(2093, 0.9, 0.45), 0.08, 0.6)
    for i in range(6):
        place(x, click(0.02, 6000) * 0.4, 0.02 + i * 0.035, 1.0)
    write("CHOSEN_UI_Purchase", x, peak_db=-3)


def ui_quest_complete():
    x = silence(0.9)
    for i, f in enumerate([523.25, 659.25, 783.99]):
        n = mx(blip(f, 0.4, "square", decay=0.12) * 0.5, blip(f * 2, 0.3, "sine", decay=0.08) * 0.2)
        place(x, n, i * 0.11, 1.0)
    write("CHOSEN_UI_QuestComplete", lowpass_fast(x, 6000), peak_db=-3)


# ---------------------------------------------------------------- gacha

def gacha_crank():
    s = 1.6
    x = silence(s)
    for i in range(10):
        place(x, click(0.018, 2200 + i * 60), i * 0.075, 0.8)
        place(x, blip(300, 0.03, "square", decay=0.006) * 0.2, i * 0.075, 1.0)
    thud = mx(lowpass_fast(noise(0.15), 500) * env_exp(int(0.15 * SR), 0.04), blip(90, 0.2, "sine", decay=0.07))
    place(x, thud, 0.85, 1.0)
    for k, (at, g) in enumerate([(1.05, 0.5), (1.2, 0.28), (1.3, 0.14)]):
        place(x, mx(blip(180 + k * 20, 0.08, "sine", decay=0.025), click(0.01, 1500) * 0.3), at, g)
    write("CHOSEN_GACHA_Crank", x, peak_db=-2)


def reveal(rarity):
    if rarity == "Common":
        x = silence(0.8)
        place(x, bell(880, 0.7, 0.3), 0.0, 0.7)
    elif rarity == "Rare":
        x = silence(1.1)
        place(x, bell(988, 0.9, 0.4), 0.0, 0.6)
        place(x, bell(1319, 0.9, 0.4), 0.09, 0.5)
    elif rarity == "Epic":
        x = silence(1.6)
        for i, f in enumerate([784, 988, 1175, 1568]):
            place(x, bell(f, 1.2, 0.5), i * 0.08, 0.45)
        place(x, whoosh(0.6, 2000, 8000) * 0.4, 0.0, 1.0)
    elif rarity == "Legendary":
        x = silence(2.6)
        chord = [261.63, 329.63, 392.0, 523.25]
        pad = sum(np.sin(2 * np.pi * f * t_axis(2.2)) + 0.3 * np.sin(2 * np.pi * f * 2.003 * t_axis(2.2)) for f in chord)
        pad *= env_adsr(len(pad), 0.25, 0.4, 0.6, 1.0) * 0.3
        place(x, pad, 0.0, 1.0)
        for i, f in enumerate([1047, 1319, 1568, 2093, 2637]):
            place(x, bell(f, 1.5, 0.6), 0.1 + i * 0.09, 0.35)
        x = reverb(x, 1.4, 0.3)[: len(x)]
    else:  # Mythic
        x = silence(3.4)
        chord = [220.0, 277.18, 329.63, 440.0, 554.37]
        pad = sum(np.sin(2 * np.pi * f * t_axis(3.0)) for f in chord)
        pad *= env_adsr(len(pad), 0.05, 0.5, 0.7, 1.5) * 0.3
        place(x, pad, 0.25, 1.0)
        place(x, static_burst(0.35), 0.0, 0.8)
        # stutter
        for i in range(6):
            place(x, bitcrush(bell(1760, 0.08, 0.05), 5, 6), 0.3 + i * 0.05, 0.5)
        for i, f in enumerate([1319, 1760, 2217, 2637, 3520]):
            place(x, bell(f, 1.6, 0.7), 0.6 + i * 0.08, 0.3)
        place(x, blip(46, 1.0, "sine", decay=0.4), 0.25, 1.2)
        x = reverb(x, 1.8, 0.3)[: len(x)]
    write(f"CHOSEN_GACHA_Reveal_{rarity}", x, peak_db=-2)


# ---------------------------------------------------------------- queue / teleport

def queue_tick():
    x = mx(click(0.02, 3000) * 0.6, blip(2000, 0.03, "sine", decay=0.006) * 0.3)
    write("CHOSEN_QUEUE_Tick", x, peak_db=-12)


def queue_found():
    s = 2.4
    x = silence(s)
    riser = whoosh(1.8, 150, 6000) * np.linspace(0.1, 1, int(1.8 * SR)) ** 2
    riser += sine(lambda t: 60 + 500 * (t / 1.8) ** 3, 1.8) * 0.3 * np.linspace(0, 1, int(1.8 * SR))
    place(x, riser, 0.0, 1.0)
    hit = mx(lowpass_fast(noise(0.5), 700) * env_exp(int(0.5 * SR), 0.12), blip(50, 0.6, "sine", decay=0.2) * 1.2)
    place(x, hit, 1.8, 1.0)
    place(x, static_burst(0.4) * np.linspace(1, 0, int(0.4 * SR)), 1.8, 0.5)
    write("CHOSEN_QUEUE_Found", x, peak_db=-1)


# ---------------------------------------------------------------- time trial

def tt_sounds():
    write("CHOSEN_TT_Count", blip(660, 0.18, "square", decay=0.08) * 0.6, peak_db=-4)
    go = blip(1320, 0.45, "square", decay=0.2) * 0.5 + blip(660, 0.45, "square", decay=0.2) * 0.3
    write("CHOSEN_TT_Go", go, peak_db=-3)
    ck = silence(0.5)
    place(ck, bell(1760, 0.45, 0.25), 0.0, 0.6)
    place(ck, bell(2637, 0.4, 0.2), 0.05, 0.4)
    write("CHOSEN_TT_Checkpoint", ck, peak_db=-4)
    fan = silence(1.6)
    for i, f in enumerate([523.25, 659.25, 783.99]):
        place(fan, blip(f, 0.2, "square", decay=0.1) * 0.5, i * 0.12, 1.0)
    chord = sum(blip(f, 1.0, "square", decay=0.5) for f in [523.25, 659.25, 783.99, 1046.5]) * 0.25
    place(fan, chord, 0.38, 1.0)
    write("CHOSEN_TT_Record", lowpass_fast(fan, 7000), peak_db=-3)


# ---------------------------------------------------------------- hero abilities

def ability_sounds():
    # Speedster
    spin = sine(lambda t: 90 + 700 * (t / 0.9) ** 1.5, 0.9) * 0.5 + whoosh(0.9, 300, 3000) * 0.5
    write("CHOSEN_ABL_SpinCharge", spin * env_adsr(len(spin), 0.05, 0.2, 0.9, 0.2), peak_db=-3)
    beat = silence(1.4)
    for at in (0.0, 0.32):
        place(beat, mx(blip(55, 0.25, "sine", decay=0.08), blip(110, 0.2, "sine", decay=0.05) * 0.4), at, 1.0)
    place(beat, sine(lambda t: 300 + 900 * (t / 0.9), 0.9) * env_adsr(int(0.9 * SR), 0.2, 0.2, 0.7, 0.3) * 0.25, 0.45, 1.0)
    write("CHOSEN_ABL_Adrenaline", beat, peak_db=-3)
    # Overdrive
    shield = silence(1.0)
    hum = (sine(lambda t: 180 + 260 * t, 0.9) + 0.4 * soft_square(90, 0.9)) * env_adsr(int(0.9 * SR), 0.08, 0.2, 0.6, 0.3)
    place(shield, hum * 0.4 + static_burst(0.9) * 0.08, 0.0, 1.0)
    write("CHOSEN_ABL_EnergyShield", shield, peak_db=-3)
    block = silence(0.7)
    place(block, static_burst(0.3) * env_exp(int(0.3 * SR), 0.08), 0.0, 1.0)
    place(block, blip(110, 0.5, "square", decay=0.12) * 0.5, 0.0, 1.0)
    place(block, bell(1250, 0.5, 0.2), 0.02, 0.4)
    write("CHOSEN_ABL_ShieldBlock", block, peak_db=-2)
    oc = silence(0.9)
    for i in range(8):
        place(oc, mx(blip(400 + i * 140, 0.06, "square", decay=0.02) * 0.4, click(0.01, 3000) * 0.3), i * 0.06, 1.0)
    place(oc, bell(1568, 0.4, 0.2), 0.5, 0.5)
    write("CHOSEN_ABL_Overclock", oc, peak_db=-3)
    # Project50
    warp = silence(0.6)
    place(warp, sine(lambda t: 1400 * np.exp(-t * 9) + 120, 0.25) * env_exp(int(0.25 * SR), 0.08), 0.0, 0.6)
    place(warp, whoosh(0.3, 3000, 400, rise=False) * 0.6, 0.0, 1.0)
    place(warp, sine(lambda t: 140 + 1200 * (t / 0.2) ** 2, 0.2) * env_exp(int(0.2 * SR), 0.06) * 0.5, 0.28, 1.0)
    write("CHOSEN_ABL_PhaseWarp", bitcrush(warp, 8, 2), peak_db=-3)
    spear = silence(1.0)
    charge = sine(lambda t: 300 + 1500 * (t / 0.35) ** 2, 0.35) * np.linspace(0.2, 1, int(0.35 * SR)) * 0.3
    place(spear, charge, 0.0, 1.0)
    place(spear, whoosh(0.5, 4000, 600, rise=False) * 0.8 + static_burst(0.5) * 0.15 * env_exp(int(0.5 * SR), 0.1), 0.35, 1.0)
    place(spear, blip(70, 0.3, "sine", decay=0.1), 0.35, 0.8)
    write("CHOSEN_ABL_RiftSpear", spear, peak_db=-2)
    slow = silence(2.2)
    drone = sine(lambda t: 420 * np.exp(-t * 0.9) + 60, 2.0) * env_adsr(int(2.0 * SR), 0.05, 0.3, 0.7, 0.8) * 0.4
    place(slow, mx(drone, reverb(blip(880, 0.4, "sine", decay=0.2), 1.5, 0.6) * 0.3), 0.0, 1.0)
    write("CHOSEN_ABL_TimeDistortion", slow, peak_db=-3)
    # Psychic
    lev = whoosh(1.2, 400, 2500) * 0.5 + sine(lambda t: 520 + 200 * t, 1.2) * env_adsr(int(1.2 * SR), 0.3, 0.3, 0.5, 0.5) * 0.15
    write("CHOSEN_ABL_Levitate", lev, peak_db=-5)
    wall = silence(1.2)
    w = (sine(150, 1.1) + 0.5 * sine(225, 1.1) + 0.3 * soft_square(75, 1.1)) * env_adsr(int(1.1 * SR), 0.03, 0.2, 0.6, 0.5) * 0.4
    place(wall, w + static_burst(1.1) * 0.05, 0.0, 1.0)
    place(wall, blip(60, 0.4, "sine", decay=0.15), 0.0, 1.0)
    write("CHOSEN_ABL_KineticBarrier", wall, peak_db=-3)
    awaken = silence(3.0)
    chord = [110, 164.81, 220, 277.18, 329.63]
    pad = sum(np.sin(2 * np.pi * f * t_axis(2.6)) + 0.4 * np.sin(2 * np.pi * f * 2.01 * t_axis(2.6)) for f in chord)
    pad *= env_adsr(len(pad), 0.4, 0.5, 0.6, 1.0) * 0.22
    place(awaken, pad, 0.2, 1.0)
    place(awaken, whoosh(1.0, 200, 7000) * 0.6, 0.0, 1.0)
    place(awaken, blip(45, 1.2, "sine", decay=0.4) * 1.2, 0.9, 1.0)
    place(awaken, static_burst(0.4) * env_exp(int(0.4 * SR), 0.1) * 0.6, 0.9, 1.0)
    write("CHOSEN_ABL_Awaken", reverb(awaken, 1.6, 0.25)[: len(awaken)], peak_db=-1)


if __name__ == "__main__":
    crt_hum_loop()
    rain_loop()
    channel_click()
    play_dive()
    plush_creak()
    lobby_wind_loop()
    portal_static_loop()
    glitch_event()
    ui_click()
    ui_open_channel()
    ui_error()
    ui_purchase()
    ui_quest_complete()
    gacha_crank()
    for r in ("Common", "Rare", "Epic", "Legendary", "Mythic"):
        reveal(r)
    queue_tick()
    queue_found()
    tt_sounds()
    ability_sounds()
