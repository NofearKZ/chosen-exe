"""
CHOSEN.EXE — Phase 2 Signature Ability, Passive & Movement SFX Synthesizer
Generates 18 studio-grade 16-bit mono WAV files (44.1 kHz, -1 dBTP normalized, zero-click loops)
into D:\Games\robl\assets\audio\phase2\:

  Killer Signature SFX:
    1. CHOSEN_SFX_CrimsonPursuit_Lock.wav   — OriginalX Bloodlust 100% lock-on horror screech + glitch pulse
    2. CHOSEN_SFX_CrimsonPursuit_Flight.wav — OriginalX terrifying swooping jet-howl loop (seamless)
    3. CHOSEN_SFX_CrimsonPursuit_Impact.wav — OriginalX brutal crimson impact crunch + sub drop
    4. CHOSEN_SFX_Mimic_Transform.wav       — Mimic bone-crack + Black Sun monstrous roar
    5. CHOSEN_SFX_Mimic_Revert.wav          — Mimic eerie shrinking hiss back to Disguise
    6. CHOSEN_SFX_BlackSun_Pounce.wav       — Mimic TrueForm leaping shockwave slam
    7. CHOSEN_SFX_CursedPlush_Giggle.wav    — Tails Doll detuned haunted music-box giggle + snare snap
    8. CHOSEN_SFX_Bloodlust_Ready.wav       — OriginalX menacing heartbeat sting when Bloodlust hits 100%

  Survivor Signature Ability & Passive SFX:
    9. CHOSEN_SFX_SpinJump.wav              — Crisp Genesis/Modern curled Spin Jump spring-whir
   10. CHOSEN_SFX_RingBoost_Ignite.wav      — Modern Speedster supersonic Ring Boost sonic boom
   11. CHOSEN_SFX_RingBoost_Loop.wav        — Modern Speedster supersonic wind-turbine hum (seamless loop)
   12. CHOSEN_SFX_PikoHammer_Smash.wav      — Hammer comic-book overhead whoosh + heavy shockwave crunch
   13. CHOSEN_SFX_CounterGuard_Parry.wav    — Guardian metallic anime/comic parry CLANG + emerald spark
   14. CHOSEN_SFX_BassDrop.wav              — Crocodile Vector sub-bass 808 DJ drop + reptile growl
   15. CHOSEN_SFX_FireTornado.wav           — Sol Burning Blaze roaring swirling flame vortex
   16. CHOSEN_SFX_PsychicHold.wav           — Psychic Silver harmonic telekinetic lock hum
   17. CHOSEN_SFX_HealPulse.wav             — Rabbit warm crystalline bell triad heal chime
   18. CHOSEN_SFX_PropellerLift_Loop.wav    — TwinTail rhythmic twin-tail helicopter rotor (seamless loop)
   19. CHOSEN_SFX_HoverSkate_Loop.wav       — Project50 Air-Shoe smooth jet-hover skate glide (seamless loop)
   20. CHOSEN_SFX_Comic_HitConfirm.wav      — Snappy punchy comic impact confirm sting

Run:
    python tools/audio/synth_phase2_sfx.py
"""

import os
import wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "phase2")
rng = np.random.default_rng(2026)


def t_axis(seconds: float) -> np.ndarray:
    return np.arange(int(seconds * SR), dtype=np.float64) / SR


def env_exp(n: int, decay: float) -> np.ndarray:
    return np.exp(-np.arange(n, dtype=np.float64) / SR / max(1e-4, decay))


def lowpass(x: np.ndarray, cutoff: float) -> np.ndarray:
    spec = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1.0 / SR)
    spec *= 1.0 / (1.0 + (f / max(10.0, cutoff)) ** 4)
    return np.fft.irfft(spec, len(x))


def highpass(x: np.ndarray, cutoff: float) -> np.ndarray:
    spec = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1.0 / SR)
    spec *= 1.0 - 1.0 / (1.0 + (f / max(10.0, cutoff)) ** 4)
    return np.fft.irfft(spec, len(x))


def bandpass(x: np.ndarray, lo: float, hi: float) -> np.ndarray:
    return highpass(lowpass(x, hi), lo)


def noise(seconds: float) -> np.ndarray:
    return rng.standard_normal(int(seconds * SR))


def pink(seconds: float) -> np.ndarray:
    n = int(seconds * SR)
    spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1.0 / SR)
    f[0] = 1.0
    spec /= np.sqrt(f)
    y = np.fft.irfft(spec, n)
    return y / (np.max(np.abs(y)) + 1e-12)


def fm_sweep(f0: float, f1: float, seconds: float, exp_curve: float = 1.0, mod_hz: float = 0.0, mod_idx: float = 0.0) -> np.ndarray:
    t = t_axis(seconds)
    u = (t / max(1e-4, seconds)) ** exp_curve
    f = f0 + (f1 - f0) * u
    phase = 2.0 * np.pi * np.cumsum(f) / SR
    if mod_hz > 0.0 and mod_idx > 0.0:
        phase += mod_idx * np.sin(2.0 * np.pi * mod_hz * t)
    return np.sin(phase)


def saw(freq, seconds: float) -> np.ndarray:
    t = t_axis(seconds)
    if callable(freq):
        ph = np.cumsum(freq(t)) / SR
    else:
        ph = t * freq
    return 2.0 * (ph % 1.0) - 1.0


def soft_clip(x: np.ndarray, drive: float = 2.0) -> np.ndarray:
    return np.tanh(x * drive) / np.tanh(drive)


def bitcrush(x: np.ndarray, bits: int = 5, hold: int = 4) -> np.ndarray:
    q = 2 ** (bits - 1)
    y = np.round(x * q) / q
    return np.repeat(y[::hold], hold)[: len(x)]


def reverb(x: np.ndarray, seconds: float = 0.9, mix: float = 0.24, damp: float = 3200.0) -> np.ndarray:
    n = int(seconds * SR)
    ir = rng.standard_normal(n) * np.exp(-np.arange(n) / SR / (seconds / 5.2))
    ir = lowpass(ir, damp)
    ir /= np.max(np.abs(ir)) + 1e-9
    wet = np.convolve(x, ir) * 0.08
    wet = np.pad(wet, (0, max(0, len(x) + n - len(wet))))[: len(x) + n]
    dry = np.pad(x, (0, n))
    return dry * (1.0 - mix) + wet * mix * 3.8


def loopify(x: np.ndarray, fade_seconds: float = 0.35) -> np.ndarray:
    f = min(int(fade_seconds * SR), len(x) // 3)
    head, body, tail = x[:f], x[f:-f], x[-f:]
    ramp = np.linspace(0.0, 1.0, f)
    mixed = tail * (1.0 - ramp) + head * ramp
    return np.concatenate([body, mixed])


def mx(*parts: np.ndarray) -> np.ndarray:
    n = max(len(p) for p in parts)
    out = np.zeros(n, dtype=np.float64)
    for p in parts:
        out[: len(p)] += p
    return out


def place(dst: np.ndarray, src: np.ndarray, at_seconds: float, gain: float = 1.0) -> np.ndarray:
    i = int(at_seconds * SR)
    end = min(len(dst), i + len(src))
    if end > i:
        dst[i:end] += src[: end - i] * gain
    return dst


def write_wav(name: str, x: np.ndarray, peak_db: float = -1.0, is_loop: bool = False):
    os.makedirs(OUT, exist_ok=True)
    y = x.copy()
    if not is_loop:
        fin = min(int(0.003 * SR), len(y) // 4)
        fout = min(int(0.025 * SR), len(y) // 3)
        if fin > 0:
            y[:fin] *= np.linspace(0.0, 1.0, fin)
        if fout > 0:
            y[-fout:] *= np.linspace(1.0, 0.0, fout)
    peak = np.max(np.abs(y)) + 1e-12
    y = y / peak * (10.0 ** (peak_db / 20.0))
    rms = np.sqrt(np.mean(y * y) + 1e-12)
    rms_db = 20.0 * np.log10(rms)
    pcm = (np.clip(y, -1.0, 1.0) * 32767.0).astype(np.int16)
    path = os.path.join(OUT, f"{name}.wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print(f"  [SFX] {name}.wav  ({len(y)/SR:.2f}s | peak={peak_db:.1f}dBFS | rms={rms_db:.1f}dBFS)")


# ----------------------------------------------------------------------------
# Killer Signature SFX
# ----------------------------------------------------------------------------

def sfx_crimson_pursuit_lock():
    s = 0.72
    t = t_axis(s)
    screech = soft_clip(fm_sweep(340, 1980, s, 1.6, mod_hz=64, mod_idx=4.2), 3.2) * np.linspace(0.2, 1.0, len(t))
    glitch = bitcrush(bandpass(noise(s), 900, 4800), bits=4, hold=6) * (0.5 + 0.5 * np.sin(2 * np.pi * 24 * t)) * 0.45
    sub = fm_sweep(95, 42, s, 0.7) * np.sin(np.pi * t / s) * 0.75
    ping = fm_sweep(1320, 1760, 0.18) * env_exp(int(0.18 * SR), 0.06)
    y = mx(screech * 0.52, glitch, sub)
    place(y, ping, 0.04, 0.45)
    place(y, ping * 1.15, 0.36, 0.55)
    write_wav("CHOSEN_SFX_CrimsonPursuit_Lock", reverb(y, 0.55, 0.22), peak_db=-1.0)


def sfx_crimson_pursuit_flight():
    s = 2.4
    t = t_axis(s)
    wob = 1.0 + 0.18 * np.sin(2 * np.pi * 3.5 * t)
    wind = bandpass(pink(s), 260, 2600) * (0.65 + 0.35 * np.sin(2 * np.pi * 2.2 * t))
    drone = soft_clip(np.sin(2 * np.pi * 78 * t + 2.4 * np.sin(2 * np.pi * 19 * t)) * wob, 2.6) * 0.48
    howl = bandpass(saw(lambda tt: 240 + 45 * np.sin(2 * np.pi * 1.5 * tt), s), 200, 1400) * 0.28
    y = loopify(wind * 0.72 + drone + howl, fade_seconds=0.35)
    write_wav("CHOSEN_SFX_CrimsonPursuit_Flight", y, peak_db=-2.0, is_loop=True)


def sfx_crimson_pursuit_impact():
    s = 0.85
    sub = fm_sweep(145, 28, s, 0.45) * env_exp(int(s * SR), 0.16)
    crunch = soft_clip(bandpass(noise(0.32), 220, 4600) * env_exp(int(0.32 * SR), 0.07), 3.4)
    tear = bitcrush(fm_sweep(980, 110, 0.42, 0.6, mod_hz=55, mod_idx=5.0), bits=5, hold=4) * env_exp(int(0.42 * SR), 0.11)
    y = mx(sub * 0.95, crunch * 0.78, tear * 0.48)
    write_wav("CHOSEN_SFX_CrimsonPursuit_Impact", reverb(y, 0.75, 0.26), peak_db=-1.0)


def sfx_mimic_transform():
    s = 1.35
    t = t_axis(s)
    roar = soft_clip(fm_sweep(175, 58, s, 0.75, mod_hz=31, mod_idx=6.5) * np.sin(np.pi * t / s) ** 0.5, 3.6)
    sub = fm_sweep(110, 26, s, 0.55) * env_exp(len(t), 0.42)
    y = mx(roar * 0.65, sub * 0.85, bandpass(pink(s), 160, 1800) * np.sin(np.pi * t / s) * 0.35)
    # Bone snaps during first 0.55s
    for at, f in ((0.06, 1600), (0.17, 2200), (0.29, 1300), (0.43, 1950)):
        snap = bandpass(noise(0.06), f * 0.6, f * 1.8) * env_exp(int(0.06 * SR), 0.012)
        place(y, soft_clip(snap, 2.8), at, 0.82)
    write_wav("CHOSEN_SFX_Mimic_Transform", reverb(y, 0.95, 0.28), peak_db=-1.0)


def sfx_mimic_revert():
    s = 0.85
    t = t_axis(s)
    hiss = bandpass(pink(s), 450, 3800) * env_exp(len(t), 0.24)
    shrink = fm_sweep(120, 480, s, 1.3, mod_hz=22, mod_idx=2.5) * env_exp(len(t), 0.20)
    y = mx(hiss * 0.65, shrink * 0.48)
    write_wav("CHOSEN_SFX_Mimic_Revert", reverb(y, 0.55, 0.22), peak_db=-1.5)


def sfx_blacksun_pounce():
    s = 0.92
    whoosh = bandpass(pink(0.32), 200, 2200) * np.sin(np.linspace(0, np.pi, int(0.32 * SR)))
    boom = fm_sweep(130, 24, 0.72, 0.42) * env_exp(int(0.72 * SR), 0.18)
    rubble = lowpass(noise(0.60), 1400) * env_exp(int(0.60 * SR), 0.14)
    y = np.zeros(int(s * SR))
    place(y, whoosh, 0.0, 0.75)
    place(y, soft_clip(boom, 2.2), 0.16, 1.0)
    place(y, rubble, 0.17, 0.65)
    write_wav("CHOSEN_SFX_BlackSun_Pounce", reverb(y, 0.80, 0.24), peak_db=-1.0)


def sfx_cursed_plush_giggle():
    s = 1.15
    y = np.zeros(int(s * SR))
    # Haunted detuned music-box notes descending eerily + stitch snap!
    notes = [(0.02, 1174.6), (0.17, 1108.7), (0.33, 987.8), (0.50, 830.6), (0.68, 783.9)]
    for at, hz in notes:
        nt = t_axis(0.32)
        bell = (
            np.sin(2 * np.pi * hz * nt)
            + 0.42 * np.sin(2 * np.pi * (hz * 2.012) * nt)
            + 0.22 * np.sin(2 * np.pi * (hz * 3.98) * nt)
        ) * env_exp(len(nt), 0.08)
        place(y, bell, at, 0.48)
    snap = bandpass(noise(0.09), 1800, 6200) * env_exp(int(0.09 * SR), 0.018)
    place(y, snap, 0.0, 0.55)
    write_wav("CHOSEN_SFX_CursedPlush_Giggle", reverb(y, 0.95, 0.36, damp=2600), peak_db=-1.5)


def sfx_bloodlust_ready():
    s = 1.05
    y = np.zeros(int(s * SR))
    # Double heavy dread heartbeat + crimson riser chime
    for at, amp in ((0.02, 0.85), (0.24, 1.0)):
        beat = fm_sweep(88, 34, 0.22, 0.5) * env_exp(int(0.22 * SR), 0.065)
        place(y, soft_clip(beat, 2.0), at, amp)
    sting = fm_sweep(220, 660, 0.68, 1.4, mod_hz=12, mod_idx=1.8) * env_exp(int(0.68 * SR), 0.24)
    place(y, sting, 0.22, 0.45)
    write_wav("CHOSEN_SFX_Bloodlust_Ready", reverb(y, 0.75, 0.25), peak_db=-1.0)


# ----------------------------------------------------------------------------
# Survivor Signature Ability, Passive & Movement SFX
# ----------------------------------------------------------------------------

def sfx_spin_jump():
    s = 0.42
    t = t_axis(s)
    # Iconic Sonic curled Spin Jump rapid rising FM whir!
    whir = fm_sweep(260, 1280, s, 0.85, mod_hz=44, mod_idx=2.6) * env_exp(len(t), 0.14)
    pop = fm_sweep(190, 560, 0.12, 0.6) * env_exp(int(0.12 * SR), 0.035)
    air = bandpass(noise(s), 800, 4200) * env_exp(len(t), 0.10) * 0.22
    y = mx(whir * 0.72, pop * 0.58, air)
    write_wav("CHOSEN_SFX_SpinJump", y, peak_db=-1.0)


def sfx_ring_boost_ignite():
    s = 0.88
    t = t_axis(s)
    boom = fm_sweep(170, 36, 0.45, 0.42) * env_exp(int(0.45 * SR), 0.11)
    jet = bandpass(pink(s), 350, 5500) * env_exp(len(t), 0.26)
    shimmer = (
        fm_sweep(587.3, 1174.6, 0.35, 0.7) * 0.4
        + fm_sweep(880.0, 1760.0, 0.35, 0.7) * 0.3
    ) * env_exp(int(0.35 * SR), 0.12)
    y = mx(soft_clip(boom, 2.2) * 0.90, jet * 0.68, shimmer * 0.48)
    write_wav("CHOSEN_SFX_RingBoost_Ignite", reverb(y, 0.55, 0.18), peak_db=-1.0)


def sfx_ring_boost_loop():
    s = 2.0
    t = t_axis(s)
    wind = bandpass(pink(s), 420, 4800) * (0.78 + 0.22 * np.sin(2 * np.pi * 4.0 * t))
    turbine = (
        np.sin(2 * np.pi * 220 * t) * 0.25
        + np.sin(2 * np.pi * 440 * t) * 0.18
        + np.sin(2 * np.pi * 660 * t + 0.5 * np.sin(2 * np.pi * 6 * t)) * 0.10
    )
    y = loopify(wind * 0.75 + turbine * 0.42, fade_seconds=0.30)
    write_wav("CHOSEN_SFX_RingBoost_Loop", y, peak_db=-3.0, is_loop=True)


def sfx_piko_hammer_smash():
    s = 0.78
    whoosh = bandpass(pink(0.20), 280, 2600) * np.sin(np.linspace(0, np.pi, int(0.20 * SR)))
    thud = fm_sweep(195, 34, 0.45, 0.38) * env_exp(int(0.45 * SR), 0.11)
    # Subtle playful comic rubber-mallet ping layered with serious heavy crunch!
    boing = fm_sweep(420, 880, 0.16, 0.5) * env_exp(int(0.16 * SR), 0.045)
    crack = soft_clip(bandpass(noise(0.24), 450, 5200) * env_exp(int(0.24 * SR), 0.055), 2.8)
    y = np.zeros(int(s * SR))
    place(y, whoosh, 0.0, 0.70)
    place(y, soft_clip(thud, 2.4), 0.12, 1.0)
    place(y, crack, 0.13, 0.65)
    place(y, boing, 0.13, 0.42)
    write_wav("CHOSEN_SFX_PikoHammer_Smash", reverb(y, 0.55, 0.20), peak_db=-1.0)


def sfx_counter_guard_parry():
    s = 0.90
    t = t_axis(s)
    # Crisp anime/comic metallic parry CLANG + shimmering emerald ring!
    partials = [(1.0, 1.0), (1.498, 0.65), (2.756, 0.50), (4.12, 0.35), (6.05, 0.22)]
    clang = sum(a * np.sin(2 * np.pi * 620 * r * t) * np.exp(-t / (0.28 / (r ** 0.45))) for r, a in partials)
    impact = fm_sweep(210, 48, 0.24, 0.45) * env_exp(int(0.24 * SR), 0.055)
    spark = highpass(noise(0.16), 3400) * env_exp(int(0.16 * SR), 0.035)
    y = mx(soft_clip(clang, 1.8) * 0.72, impact * 0.85, spark * 0.42)
    write_wav("CHOSEN_SFX_CounterGuard_Parry", reverb(y, 0.80, 0.26), peak_db=-1.0)


def sfx_bass_drop():
    s = 1.05
    # Vector Crocodile massive 808 DJ bass drop + funky chord punch + croc growl!
    sub808 = fm_sweep(130, 31, s, 0.36) * env_exp(int(s * SR), 0.34)
    punch = soft_clip(fm_sweep(260, 52, 0.16, 0.5) * env_exp(int(0.16 * SR), 0.04), 3.0)
    growl = soft_clip(fm_sweep(140, 72, 0.48, 0.8, mod_hz=38, mod_idx=4.8) * env_exp(int(0.48 * SR), 0.16), 2.8)
    y = mx(soft_clip(sub808, 1.9) * 0.95, punch * 0.65, growl * 0.38)
    write_wav("CHOSEN_SFX_BassDrop", reverb(y, 0.65, 0.20), peak_db=-1.0)


def sfx_fire_tornado():
    s = 1.25
    t = t_axis(s)
    swirl = 0.6 + 0.4 * np.sin(2 * np.pi * 6.5 * t)
    flame = bandpass(pink(s), 180, 3200) * swirl * np.sin(np.pi * t / s) ** 0.6
    roar = lowpass(noise(s), 520) * np.sin(np.pi * t / s) ** 0.5
    crackle = highpass(noise(s), 3600) * (rng.uniform(0, 1, len(t)) > 0.96) * 1.4
    ignite = fm_sweep(160, 46, 0.30, 0.5) * env_exp(int(0.30 * SR), 0.08)
    y = mx(flame * 0.75, roar * 0.65, crackle * 0.30, ignite * 0.62)
    write_wav("CHOSEN_SFX_FireTornado", reverb(y, 0.60, 0.22), peak_db=-1.0)


def sfx_psychic_hold():
    s = 1.15
    t = t_axis(s)
    env = np.sin(np.pi * t / s) ** 0.55
    # Iconic Silver ethereal shimmering telekinetic harmonic lock!
    hum = (
        np.sin(2 * np.pi * 330 * t + 1.2 * np.sin(2 * np.pi * 7.5 * t)) * 0.45
        + np.sin(2 * np.pi * 495 * t + 0.9 * np.sin(2 * np.pi * 11.0 * t)) * 0.35
        + np.sin(2 * np.pi * 990 * t) * 0.18
    ) * env
    air = bandpass(pink(s), 600, 4400) * env * 0.26
    y = mx(hum * 0.78, air)
    write_wav("CHOSEN_SFX_PsychicHold", reverb(y, 0.85, 0.32), peak_db=-1.2)


def sfx_heal_pulse():
    s = 1.10
    y = np.zeros(int(s * SR))
    # Warm shimmering ascending major-9 crystalline bell arpeggio!
    chord = [(0.00, 523.25), (0.06, 659.25), (0.12, 783.99), (0.18, 1046.50), (0.25, 1174.66)]
    for at, hz in chord:
        nt = t_axis(0.75)
        chime = (
            np.sin(2 * np.pi * hz * nt)
            + 0.35 * np.sin(2 * np.pi * hz * 2.0 * nt) * np.exp(-nt / 0.18)
            + 0.16 * np.sin(2 * np.pi * hz * 3.0 * nt) * np.exp(-nt / 0.10)
        ) * env_exp(len(nt), 0.26)
        place(y, chime, at, 0.42)
    write_wav("CHOSEN_SFX_HealPulse", reverb(y, 0.95, 0.30), peak_db=-1.2)


def sfx_propeller_lift_loop():
    s = 1.6
    t = t_axis(s)
    # Rapid rhythmic Tails twin-tail helicopter rotor thwack (16 Hz pulse)!
    blade = (0.5 + 0.5 * np.sin(2 * np.pi * 16.0 * t)) ** 2.4
    whoosh = bandpass(pink(s), 160, 1800) * blade
    sub = np.sin(2 * np.pi * 96 * t) * blade * 0.28
    y = loopify(whoosh * 0.85 + sub, fade_seconds=0.25)
    write_wav("CHOSEN_SFX_PropellerLift_Loop", y, peak_db=-2.5, is_loop=True)


def sfx_hover_skate_loop():
    s = 2.0
    t = t_axis(s)
    # Shadow Air-Shoe sleek turbine hover skate glide
    air = bandpass(pink(s), 520, 3800) * (0.82 + 0.18 * np.sin(2 * np.pi * 2.5 * t))
    jet = (np.sin(2 * np.pi * 145 * t) * 0.22 + np.sin(2 * np.pi * 290 * t) * 0.14)
    y = loopify(air * 0.65 + jet * 0.38, fade_seconds=0.30)
    write_wav("CHOSEN_SFX_HoverSkate_Loop", y, peak_db=-4.0, is_loop=True)


def sfx_comic_hit_confirm():
    s = 0.28
    snap = soft_clip(bandpass(noise(0.08), 800, 6200) * env_exp(int(0.08 * SR), 0.018), 2.5)
    thump = fm_sweep(240, 68, 0.16, 0.5) * env_exp(int(0.16 * SR), 0.04)
    ring = fm_sweep(1040, 1480, 0.18, 0.6) * env_exp(int(0.18 * SR), 0.05)
    y = mx(snap * 0.65, thump * 0.85, ring * 0.32)
    write_wav("CHOSEN_SFX_Comic_HitConfirm", y, peak_db=-1.0)


def main():
    print(f"Synthesizing 20 CHOSEN.EXE Phase 2 SFX WAVs -> {OUT}")
    sfx_crimson_pursuit_lock()
    sfx_crimson_pursuit_flight()
    sfx_crimson_pursuit_impact()
    sfx_mimic_transform()
    sfx_mimic_revert()
    sfx_blacksun_pounce()
    sfx_cursed_plush_giggle()
    sfx_bloodlust_ready()
    sfx_spin_jump()
    sfx_ring_boost_ignite()
    sfx_ring_boost_loop()
    sfx_piko_hammer_smash()
    sfx_counter_guard_parry()
    sfx_bass_drop()
    sfx_fire_tornado()
    sfx_psychic_hold()
    sfx_heal_pulse()
    sfx_propeller_lift_loop()
    sfx_hover_skate_loop()
    sfx_comic_hit_confirm()
    print("ALL 20 PHASE 2 SFX GENERATED!")


if __name__ == "__main__":
    main()
