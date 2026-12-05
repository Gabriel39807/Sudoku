"""Composes every sound and music loop of the game from scratch.

Run from flutter_app:  python tool/make_audio.py   (needs numpy and ffmpeg)
"""
import os
import subprocess
import tempfile
import wave

import numpy as np

RATE = 44100
OUT = 'assets/audio'
rng = np.random.default_rng(7)


def hz(note):
    """MIDI note number to frequency."""
    return 440.0 * 2 ** ((note - 69) / 12)


def t_(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def env(sig, attack=0.004, release=0.02):
    a, r = min(int(attack * RATE), len(sig)), min(int(release * RATE), len(sig))
    sig[:a] *= np.linspace(0, 1, a)
    sig[-r:] *= np.linspace(1, 0, r)
    return sig


def tone(note, dur, partials, decay):
    t = t_(dur)
    out = sum(a * np.sin(2 * np.pi * hz(note) * m * t) * np.exp(-t * decay * (1 + 0.5 * i))
              for i, (m, a) in enumerate(partials))
    return env(out)


def marimba(note, dur=0.35):
    return tone(note, dur, [(1, 1.0), (4, 0.25), (9.2, 0.07)], 9)


def bell(note, dur=0.8):
    return tone(note, dur, [(1, 0.8), (2.76, 0.3), (5.4, 0.12), (2, 0.2)], 5)


def keys(note, dur=1.2):
    return tone(note, dur, [(1, 0.8), (2, 0.18), (3, 0.06)], 2.6)


def bass(note, dur=0.4):
    return tone(note, dur, [(1, 1.0), (2, 0.35), (3, 0.1)], 5)


def pad(notes, dur):
    t = t_(dur)
    out = sum(np.sin(2 * np.pi * hz(n) * d * t) for n in notes for d in (0.997, 1.003))
    return env(out / (2 * len(notes)), attack=dur * 0.25, release=dur * 0.3)


def sweep(f0, f1, dur, decay=6.0):
    t = t_(dur)
    f = f0 * (f1 / f0) ** (t / dur)
    return env(np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t * decay))


def noise(dur, decay, bright=True):
    n = rng.uniform(-1, 1, int(dur * RATE))
    if bright:
        n = np.diff(n, prepend=0)
    else:
        n = np.convolve(n, np.ones(24) / 24, mode='same') * 3
    return env(n * np.exp(-t_(dur) * decay), attack=0.001)


def kick():
    return sweep(150, 45, 0.22, 14)


def mix(*events):
    """events: (start_seconds, signal, gain)."""
    length = max(int(s * RATE) + len(sig) for s, sig, _ in events)
    out = np.zeros(length)
    for start, sig, gain in events:
        i = int(start * RATE)
        out[i:i + len(sig)] += sig * gain
    return out


def echo(sig, delay=0.09, gain=0.28, times=3):
    return mix(*[(i * delay, sig, gain ** i) for i in range(times + 1)])


def run(notes, step, voice=marimba, gain=1.0, start=0.0):
    return [(start + i * step, voice(n), gain) for i, n in enumerate(notes)]


def write(path, sig, peak):
    sig = sig / (np.max(np.abs(sig)) or 1) * peak
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes((sig * 32767).astype('<i2').tobytes())


def effects():
    # name: (signal, peak). Everything lives on C major so it never clashes.
    fx = {}
    # The streak: each right number is one step higher than the last.
    for i, n in enumerate([72, 74, 76, 79, 81, 84, 86, 88]):
        name = 'number_placed' if i == 0 else f'combo_{i + 1}'
        parts = [(0, marimba(n, 0.28), 1.0), (0, sweep(hz(n) * 0.5, hz(n), 0.05, 30), 0.35)]
        if i >= 3:
            parts.append((0.05, bell(n + 12, 0.35), 0.12 + i * 0.03))
        fx[name] = (mix(*parts), 0.6 + i * 0.03)
    fx['number_wrong'] = (mix((0, sweep(330, 150, 0.18, 7), 1), (0.11, sweep(240, 90, 0.26, 7), 1)), 0.55)
    fx['note_placed'] = (marimba(91, 0.09), 0.35)
    fx['note_removed'] = (marimba(84, 0.08), 0.3)
    fx['ui_click'] = (mix((0, sweep(380, 900, 0.07, 28), 1), (0, noise(0.02, 200), 0.15)), 0.45)
    fx['ui_back'] = (sweep(800, 360, 0.08, 25), 0.4)
    fx['ui_open'] = (sweep(300, 1100, 0.14, 12), 0.4)
    fx['ui_close'] = (sweep(1000, 300, 0.12, 14), 0.4)
    fx['row_completed'] = (echo(mix(*run([72, 76, 79, 84], 0.055, bell))), 0.7)
    fx['column_completed'] = (echo(mix(*run([74, 77, 81, 86], 0.055, bell))), 0.7)
    fx['subgrid_completed'] = (echo(mix(*run([76, 79, 84, 88], 0.055, bell))), 0.7)
    fx['digit_completed'] = (echo(mix(*run([79, 84, 88, 91, 96], 0.05, bell))), 0.72)
    fanfare = run([72, 76, 79], 0.11) + run([84, 88, 91], 0.0, bell, 0.7, 0.36) + run([72, 76, 79, 84], 0.0, keys, 0.5, 0.36)
    fx['puzzle_completed'] = (echo(mix(*fanfare, (0.36, noise(0.9, 4), 0.25), (0.36, kick(), 0.9)), 0.12), 0.85)
    fx['level_up'] = (echo(mix(*run([67, 72, 76, 79, 84, 88], 0.08), *run([84, 91], 0.0, bell, 0.8, 0.5),
                              (0.1, sweep(300, 2400, 0.45, 2), 0.2))), 0.85)
    fx['mission_completed'] = (echo(mix(*run([79, 84, 91], 0.09, bell))), 0.7)
    fx['achievement_unlocked'] = (echo(mix(*run([72, 79, 84, 88, 91], 0.1, bell), *run([60, 64, 67], 0.0, keys, 0.6, 0.4)), 0.13), 0.8)
    fx['reward_unlocked'] = (echo(mix(*run([76, 83, 88, 95], 0.07, bell))), 0.75)
    shimmer = [(0.04 * i, bell(int(n), 0.45), 0.3) for i, n in enumerate(rng.choice([84, 88, 91, 96, 100], 16))]
    fx['cosmetic_unlocked'] = (echo(mix((0, sweep(200, 1600, 0.4, 2), 0.5), (0.35, keys(72), 0.8), (0.35, keys(79), 0.6), *shimmer)), 0.8)
    fx['streak_reward'] = (echo(mix((0, noise(0.3, 6, bright=False), 0.5), *run([72, 76, 79, 84, 79, 84, 88], 0.07))), 0.8)
    coins = [(0.045 * i, bell(95 + (i % 2) * 5, 0.2), 0.6) for i in range(6)]
    fx['purchase_success'] = (mix((0, noise(0.08, 40), 0.3), *coins), 0.65)
    fx['purchase_fail'] = (mix((0, bass(52, 0.16), 1), (0.13, bass(48, 0.25), 1)), 0.55)
    fx['daily_claim'] = (echo(mix(*run([84, 88, 91, 96], 0.07, bell))), 0.7)
    fx['hint_shown'] = (echo(mix((0, bell(88, 0.4), 1), (0.09, bell(93, 0.4), 0.7))), 0.55)
    fx['campaign_advance'] = (echo(mix(*run([67, 71, 74, 79], 0.09))), 0.7)
    fx['chest_open'] = (echo(mix((0, noise(0.35, 5, bright=False), 0.9), (0, sweep(80, 400, 0.35, 2), 0.7),
                                 (0.33, kick(), 1), (0.33, noise(0.8, 5), 0.3),
                                 *run([72, 76, 79, 84, 88, 91, 96], 0.06, bell, 0.6, 0.36))), 0.9)
    fx['star'] = (echo(mix((0, bell(91, 0.5), 1), (0, kick(), 0.7), (0.02, noise(0.2, 18), 0.25))), 0.75)
    fx['wheel_tick'] = (mix((0, marimba(96, 0.05), 1), (0, noise(0.015, 300), 0.3)), 0.4)
    return fx


def song(bpm, bars, play_bar):
    """A loop whose tails wrap around to its start, so it has no seam."""
    beat = 60 / bpm
    total = int(bars * 4 * beat * RATE)
    out = np.zeros(total)
    for bar in range(bars):
        for start, sig, gain in play_bar(bar, beat):
            i = (int((bar * 4 + start) * beat * RATE)) % total
            idx = (i + np.arange(len(sig))) % total
            np.add.at(out, idx, sig * gain)
    return np.tanh(out * 0.8)


# C  G  Am  F, the progression everyone hums.
CHORDS = [(48, [60, 64, 67]), (43, [59, 62, 67]), (45, [60, 64, 69]), (41, [60, 65, 69])]
HOOK = [
    [(0, 76), (0.5, 79), (1, 84), (2, 83), (2.5, 79), (3, 76)],
    [(0, 74), (0.5, 79), (1.5, 83), (2.5, 81), (3, 79)],
    [(0, 72), (0.5, 76), (1, 81), (2, 79), (2.5, 76), (3.5, 72)],
    [(0, 77), (1, 81), (1.5, 84), (2, 81), (3, 79), (3.5, 77)],
]


def menu_bar(bar, beat):
    root, chord = CHORDS[bar % 4]
    ev = []
    for b in range(4):
        ev.append((b, kick(), 0.55))
        ev.append((b + 0.5, noise(0.05, 80), 0.1))
        ev.append((b, bass(root + (12 if b % 2 else 0), beat * 0.8), 0.32))
        ev += [(b + 0.5, keys(n, 0.25), 0.07) for n in chord]
    for b in (1, 3):
        ev.append((b, noise(0.12, 35), 0.18))
    # Bouncing arpeggio.
    for i, n in enumerate([0, 1, 2, 1, 0, 1, 2, 1]):
        ev.append((i * 0.5, marimba(chord[n] + 12, 0.25), 0.13))
    # The hook rests in the first four bars and comes back higher at the end.
    if bar >= 4:
        for at, n in HOOK[bar % 4]:
            ev.append((at, bell(n, 0.5), 0.17))
            if bar >= 12:
                ev.append((at, marimba(n - 12, 0.3), 0.16))
    if bar % 8 == 7:
        ev += [(3 + i / 4, noise(0.07, 50), 0.1 + i * 0.04) for i in range(4)]
    return ev


def game_bar(bar, beat):
    # Calm and sparse: it has to let the player think.
    root, chord = [(48, [64, 67, 71]), (45, [64, 67, 72]), (41, [64, 69, 72]), (43, [62, 67, 71])][bar % 4]
    ev = [(0, pad(chord, beat * 4.6), 0.2), (0, bass(root, beat * 1.8), 0.22), (2.5, bass(root, beat), 0.14)]
    pattern = [0, 1, 2, 1] if (bar // 4) % 2 == 0 else [2, 1, 0, 1]
    ev += [(i + (0.5 if i % 2 else 0), keys(chord[n] + 12), 0.09) for i, n in enumerate(pattern)]
    ev += [(b + 0.5, noise(0.06, 90), 0.035) for b in range(4)]
    ev += [(0, kick(), 0.18), (2, kick(), 0.12)]
    if bar % 4 == 3:
        ev += [(2, bell(88, 1.2), 0.05), (3, bell(91, 1.2), 0.04)]
    return ev


def main():
    for name, (sig, peak) in effects().items():
        write(f'{OUT}/{name}.wav', sig, peak)
    os.makedirs(f'{OUT}/music', exist_ok=True)
    for name, bpm, bars, bar_fn, peak in [('menu', 116, 16, menu_bar, 0.8), ('game', 76, 16, game_bar, 0.6)]:
        tmp = os.path.join(tempfile.gettempdir(), f'{name}.wav')
        write(tmp, song(bpm, bars, bar_fn), peak)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmp, '-c:a', 'libvorbis', '-q:a', '3',
                        f'{OUT}/music/{name}.ogg'], check=True)
        os.remove(tmp)


main()
