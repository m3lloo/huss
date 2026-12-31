"""Writes the film scores and the little sounds of the world.

    python tool/make_sounds.py assets/sounds

Everything is made here from sine waves, so there is nothing to license. Needs
numpy and ffmpeg.
"""
import subprocess
import sys
import wave
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np

SR = 32000
OUT = Path(sys.argv[1] if len(sys.argv) > 1 else 'assets/sounds')
NAMES = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}


def hz(midi):
    return 440 * 2 ** ((midi - 69) / 12)


def chord(name):
    """'Am7' -> root pitch class and the notes above it."""
    root = NAMES[name[0]]
    rest = name[1:]
    if rest[:1] in '#b' and rest:
        root += 1 if rest[0] == '#' else -1
        rest = rest[1:]
    kinds = {'': (0, 4, 7), 'm': (0, 3, 7), 'maj7': (0, 4, 7, 11),
             'm7': (0, 3, 7, 10), 'sus': (0, 5, 7), '7': (0, 4, 7, 10),
             'add9': (0, 4, 7, 14), 'dim': (0, 3, 6)}
    return root % 12, kinds[rest]


def keys(f, dur, vel, bright=1.0):
    """A soft felt piano."""
    n = int(SR * min(dur + 1.6, 6))
    t = np.arange(n) / SR
    out = np.zeros(n)
    for k, amp in enumerate((1, .42, .2, .11, .05), 1):
        if f * k > 9000:
            break
        out += amp * bright ** (k - 1) * np.sin(
            2 * np.pi * f * k * (1 + .0004 * k * k) * t
        ) * np.exp(-t * (1.1 + .7 * k + f / 900))
    out *= np.minimum(1, t / .006)
    rel = int(SR * dur)
    if rel < n:
        out[rel:] *= np.exp(-np.arange(n - rel) / SR * 4)
    return out * vel


def bell(f, dur, vel):
    n = int(SR * 2.6)
    t = np.arange(n) / SR
    out = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * d)
              for r, a, d in ((1, 1, 2.2), (2.76, .35, 4), (5.4, .15, 7)))
    return out * np.minimum(1, t / .003) * vel


def pad(f, dur, vel, dark=1.0):
    n = int(SR * (dur + 1.2))
    t = np.arange(n) / SR
    out = np.zeros(n)
    for cents in (-6, 0, 7):
        g = f * 2 ** (cents / 1200)
        for k in range(1, 6):
            out += np.sin(2 * np.pi * g * k * t + cents + k) / k ** (1.7 * dark)
    env = np.minimum(1, t / .9) * np.minimum(1, (n / SR - t) / 1.2)
    return out * env * vel / 3


def bass(f, dur, vel):
    n = int(SR * dur)
    t = np.arange(n) / SR
    out = np.sin(2 * np.pi * f * t) + .3 * np.sin(4 * np.pi * f * t)
    env = np.minimum(1, t / .02) * np.exp(-t * .9) * np.minimum(
        1, (n / SR - t) / .05)
    return out * env * vel


def brush(vel, rng, long=.09):
    n = int(SR * .2)
    t = np.arange(n) / SR
    noise = np.diff(rng.standard_normal(n + 1))
    return noise * np.exp(-t / long * 3) * vel


def thump(vel):
    n = int(SR * .3)
    t = np.arange(n) / SR
    return np.sin(2 * np.pi * (48 * t + 14 * (1 - np.exp(-t * 28)))
                  ) * np.exp(-t * 11) * vel


def room(x):
    """A simple hall."""
    out = x.copy()
    for ms, g in ((31, .3), (47, .25), (71, .2), (113, .16), (179, .12),
                  (263, .08), (367, .05)):
        d = int(SR * ms / 1000)
        out[d:] += x[:-d] * g
    return out


def save(name, x, peak=.72, quality='2.5'):
    x = x / max(1e-6, np.abs(x).max()) * peak
    raw = OUT / f'{name}.wav'
    with wave.open(str(raw), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(raw),
                    '-c:a', 'libvorbis', '-q:a', quality,
                    str(OUT / f'{name}.ogg')], check=True)
    raw.unlink()


def drone(f, dur, vel):
    """Something large and low, not quite in tune with itself."""
    n = int(SR * (dur + 1.5))
    t = np.arange(n) / SR
    slow = .7 + .3 * np.sin(2 * np.pi * t / 7.3)
    out = sum(a * np.sin(2 * np.pi * f * m * t + m) for m, a in (
        (1, 1), (1.006, .8), (2.01, .4), (3.02, .16), (1.06, .22)))
    env = np.minimum(1, t / 1.5) * np.minimum(1, (n / SR - t) / 1.5)
    return out * slow * env * vel


def strings(f, dur, vel):
    """High strings, trembling."""
    n = int(SR * (dur + .8))
    t = np.arange(n) / SR
    shake = .62 + .38 * np.sin(2 * np.pi * 11 * t)
    out = sum(np.sin(2 * np.pi * f * d * k * t + k * d) / k ** 1.5
              for d in (.997, 1, 1.004) for k in range(1, 5))
    env = np.minimum(1, t / 1.2) * np.minimum(1, (n / SR - t) / .8)
    return out * shake * env * vel / 3


def knock(rng, vel=.9):
    """A fist on a wooden door."""
    n = int(SR * .28)
    t = np.arange(n) / SR
    wood = sum(np.sin(2 * np.pi * f * t) * np.exp(-t * d) * a
               for f, d, a in ((112, 26, 1), (197, 34, .6), (341, 52, .35)))
    return (wood + rng.standard_normal(n) * np.exp(-t * 160) * .4) * vel


def hit(rng, vel=.34):
    """A fright: low brass and a scrape, over at once."""
    n = int(SR * 2.4)
    t = np.arange(n) / SR
    out = sum(np.sin(2 * np.pi * f * t + f) * a for f, a in (
        (49, 1), (69.3, .7), (98, .5), (103.8, .5), (415, .16), (440, .16),
        (466, .16)))
    return out * np.minimum(1, t / .008) * np.exp(-t * 2.2) * vel


def boom(vel=.8):
    n = int(SR * 2.2)
    t = np.arange(n) / SR
    return np.sin(2 * np.pi * (34 * t + 9 * (1 - np.exp(-t * 9)))) * np.exp(
        -t * 2.4) * np.minimum(1, t / .004) * vel


def rise(dur, rng, vel=.12):
    """Climbs toward whatever happens next, and stops short."""
    n = int(SR * dur)
    t = np.arange(n) / SR
    k = t / dur
    out = sum(np.sin(2 * np.pi * np.cumsum(f * (1 + .9 * k ** 2)) / SR)
              for f in (164, 174, 247))
    return out * k ** 2 * np.minimum(1, (dur - t) / .03) * vel


# A section: seconds, chords, beats a minute, what plays, and sometimes sounds
# at certain moments of it.
#   m melody, a broken chords, p pad, b bass, d drums, l bells, x tremor,
#   r drone, t trembling strings, h heartbeat, c clock
#   {'knock': [3.2], 'hit': [7], 'boom': [9], 'rise': [(from, to)]}
# One section for each shot of the film, in order: test/film_test.dart checks
# that they are exactly as long as the shots.
HOME = ['C', 'Am7', 'Fmaj7', 'G']
SCORES = {
    # Key, melody shape (steps above the chord root's scale), sections.
    'film_house': (-3, [4, 3, 2, 0, 2, 3, 4, 2], [
        (27, ['Am', 'Dm', 'Am', 'E'], 60, 'pl'),
        (24, ['Am', 'F', 'Dm', 'E'], 60, 'pl'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 60, 'pl'),
        (26, ['Am', 'Em', 'F', 'E'], 60, 'pl'),
        (26, ['Am', 'Dm', 'Am', 'E'], 60, 'pl'),
        (25, ['Am', 'F', 'Dm', 'E'], 60, 'pl'),
        (25, ['Dm', 'Am', 'Bdim', 'E'], 60, 'pm'),
        (25, ['Am', 'Em', 'F', 'E'], 60, 'pm'),
        (27, ['Am', 'Dm', 'Am', 'E'], 56, 'prc'),
        (25, ['Am', 'F', 'Dm', 'E'], 56, 'prc'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 60, 'pl'),
        (26, ['Am', 'Em', 'F', 'E'], 60, 'pl'),
        (26, ['Am', 'Dm', 'Am', 'E'], 56, 'prc'),
        (25, ['Am', 'F', 'Dm', 'E'], 60, 'prl'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 60, 'prl'),
        (26, ['Am', 'Em', 'F', 'E'], 60, 'prl'),
        (27, ['Am', 'Dm', 'Am', 'E'], 54, 'prth'),
        (27, ['Am', 'F', 'Dm', 'E'], 60, 'prl'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 60, 'prl'),
        (25, ['Am', 'Em', 'F', 'E'], 60, 'pl'),
        (25, ['Am', 'Dm', 'Am', 'E'], 60, 'pl'),
        (26, ['Am', 'F', 'Dm', 'E'], 54, 'prth'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 54, 'prth'),
        (26, ['Am', 'Em', 'F', 'E'], 60, 'prl'),
        (28, ['Am', 'Dm', 'Am', 'E'], 58, 'pml'),
        (26, ['Am', 'F', 'Dm', 'E'], 58, 'pml'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 58, 'pml'),
        (27, ['Am', 'Em', 'F', 'E'], 56, 'prc'),
        (28, ['Am', 'Dm', 'Am', 'E'], 56, 'prc'),
        (26, ['Am', 'F', 'Dm', 'E'], 54, 'prth'),
        (25, ['Dm', 'Am', 'Bdim', 'E'], 54, 'prth'),
        (25, ['Am', 'Em', 'F', 'E'], 60, 'rl'),
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),
    ]),
    'film_distance': (2, [4, 5, 7, 4, 2, 4, 1, 0], [
        (25, ['Cadd9', 'Am7', 'Fmaj7', 'G'], 66, 'pal'),  # two places
        (26, ['C', 'Em7', 'Fmaj7', 'Gsus'], 72, 'pa'),  # wrong number
        (24, ['C', 'Am7', 'Fmaj7', 'G'], 72, 'pab'),  # until dark
        (25, ['Cadd9', 'G', 'Am7', 'F'], 80, 'pmab'),  # the hills
        (25, ['Fmaj7', 'G', 'Em7', 'Am7'], 80, 'pmabl'),  # the harbor, seven
        (24, ['C', 'F', 'Dm7', 'G'], 80, 'pab'),  # meals
        (24, ['Am7', 'Fmaj7', 'C', 'G'], 76, 'pma'),  # childhood
        (24, ['Am', 'Em', 'F', 'G'], 66, 'pm'),  # fears
        (24, ['Fmaj7', 'Em7', 'Dm7', 'Gsus'], 66, 'pal'),  # dreams
        (26, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmal'),  # if we ever meet
        (26, ['F', 'G', 'Em', 'Am'], 66, 'pml'),  # come and see it
        (24, ['C', 'G', 'F', 'G'], 76, 'pab'),  # muddy
        (26, ['Am7', 'Em7', 'Fmaj7', 'E'], 66, 'pa'),  # salt
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E7'], 72, 'pma'),  # a bakery
        (26, ['Fmaj7', 'Em7', 'Am7', 'Gsus'], 60, 'pl'),  # a bell far away
        (25, ['Am', 'F', 'Dm', 'E'], 60, 'pm'),  # where are you
        (23, ['Am', 'Dm', 'Am', 'E'], 56, 'prc'),  # no answer
        (22, ['Dm', 'Am', 'F', 'E'], 56, 'pm'),  # still walking
        (24, ['Am', 'Em', 'F', 'G'], 56, 'prh'),  # not yet
        (22, ['Am', 'F', 'Dm', 'E'], 54, 'pr'),  # the fourth evening
        (24, ['Dm7', 'Fmaj7', 'Am7', 'Gsus'], 66, 'pal'),  # close
        (24, ['F', 'G', 'Am', 'G'], 80, 'pmabd'),  # the sea
        (26, ['Fmaj7', 'G', 'Cmaj7', 'Gsus'], 60, 'plc'),  # seven
        (24, ['Fmaj7', 'Em7', 'Dm7', 'G'], 60, 'pl'),  # behind you
        (26, ['C', 'Em', 'F', 'G'], 66, 'pml'),  # late
        (26, ['Am7', 'Fmaj7', 'C', 'G'], 66, 'pm'),  # why
        (26, ['F', 'G', 'Em7', 'Am'], 72, 'pma'),  # the way here
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 66, 'pal'),  # the bench
        (26, ['Cadd9', 'G', 'Am7', 'F'], 80, 'pmabl'),  # one walk
        (22, ['Fmaj7', 'G', 'Cmaj7', 'Cmaj7'], 60, 'pl'),  # still connected
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),  # credits
    ]),
    'film_left': (-2, [2, 4, 7, 6, 4, 2, 4, 1], [
        (23, ['Fmaj7', 'C', 'Dm7', 'G'], 72, 'pal'),  # the station
        (23, ['C', 'Am7', 'Fmaj7', 'G'], 72, 'pab'),  # lost things
        (24, ['Am7', 'Fmaj7', 'C', 'Gsus'], 66, 'pm'),  # the first day
        (26, ['Dm7', 'G', 'Cmaj7', 'Am7'], 66, 'pml'),
        (24, ['Fmaj7', 'Em7', 'Dm7', 'G'], 72, 'pab'),
        (23, ['Am', 'Fmaj7', 'Dm', 'E'], 56, 'pmr'),  # the drawer
        (24, ['C', 'F', 'Am', 'G'], 84, 'pmab'),  # a glove
        (24, ['C', 'Am7', 'Dm7', 'G'], 84, 'pmab'),  # a scarf
        (26, ['Fmaj7', 'Cmaj7', 'Dm7', 'G'], 80, 'pmal'),
        (24, ['C', 'F', 'Dm', 'G'], 92, 'pmabd'),  # the record
        (24, ['C', 'F', 'Am', 'G'], 92, 'pmabd'),  # a shoe
        (26, ['Fmaj7', 'C', 'Dm7', 'G'], 72, 'pmab'),  # lunch
        (24, ['Am7', 'Fmaj7', 'Cmaj7', 'G'], 66, 'pml'),
        (24, ['C', 'Em', 'F', 'G'], 76, 'pmab'),  # the long way
        (24, ['Fmaj7', 'Em7', 'Dm7', 'Cmaj7'], 66, 'pmal'),  # the gift
        (23, ['Am', 'Dm', 'F', 'E'], 56, 'prc'),  # closing
        (23, ['Am', 'Em', 'F', 'E'], 56, 'pmr'),
        (24, ['Dm7', 'Am7', 'Fmaj7', 'Gsus'], 60, 'pm'),  # the last day
        (24, ['Am7', 'Fmaj7', 'Dm7', 'E7'], 56, 'pmh'),
        (24, ['C', 'Am7', 'Fmaj7', 'G'], 80, 'pab'),  # the trains
        (23, ['Dm7', 'G', 'Em7', 'Am7'], 76, 'pabm'),
        (26, ['Fmaj7', 'Em7', 'Dm7', 'Gsus'], 60, 'pml'),  # the drawer opens
        (24, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 60, 'pm'),
        (26, ['Am', 'Fmaj7', 'Dm7', 'E'], 58, 'pmab'),  # years ago
        (23, ['Am', 'F', 'C', 'G'], 58, 'pmt'),
        (27, ['Fmaj7', 'C', 'Dm7', 'G'], 60, 'pml'),  # not ready
        (28, ['C', 'F', 'Am', 'G'], 72, 'pmabl'),  # two under one
        (25, ['Fmaj7', 'Cmaj7', 'Dm7', 'C'], 56, 'pml'),  # found
        (14, ['C', 'Am7', 'Fmaj7', 'G'], 72, 'pmal'),  # the end
    ]),
    'film_show': (-5, [2, 4, 3, 1, 2, 0, 1, 4], [
        (28, ['Dm', 'Am', 'F', 'E'], 58, 'pml'),
        (24, ['Am', 'F', 'Dm', 'E'], 66, 'pab'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 62, 'pmc'),
        (26, ['Am', 'Em', 'F', 'E'], 62, 'pl'),
        (25, ['Am', 'Dm', 'Am', 'E'], 56, 'prc'),
        (26, ['Am', 'F', 'Dm', 'E'], 56, 'prl'),
        (25, ['Dm', 'Am', 'Bdim', 'E'], 56, 'prc'),
        (24, ['Am', 'Em', 'F', 'E'], 58, 'pl'),
        (25, ['Am', 'Dm', 'Am', 'E'], 54, 'prt'),
        (24, ['Am', 'F', 'Dm', 'E'], 58, 'prc'),
        (25, ['Dm', 'Am', 'Bdim', 'E'], 54, 'prth'),
        (24, ['Am', 'Em', 'F', 'E'], 54, 'prt'),
        (25, ['Am', 'Dm', 'Am', 'E'], 54, 'prth'),
        (24, ['Am', 'F', 'Dm', 'E'], 56, 'prh'),
        (25, ['Dm', 'Am', 'Bdim', 'E'], 56, 'prth'),
        (26, ['Am', 'Em', 'F', 'E'], 52, 'prth'),
        (24, ['Am', 'Dm', 'F', 'E'], 80, 'prbh'),
        (25, ['Dm', 'Am', 'Bdim', 'E'], 54, 'prt'),
        (25, ['Am', 'Em', 'F', 'E'], 54, 'prth'),
        (27, ['Am', 'F', 'Dm', 'E'], 60, 'pml'),
        (26, ['Dm', 'Am', 'F', 'E'], 60, 'pml'),
        (24, ['Am', 'Dm', 'F', 'E'], 100, 'prbdh'),
        (26, ['F', 'G', 'C', 'C'], 60, 'pml'),
        (25, ['C', 'F', 'Am', 'G'], 66, 'pal'),
        (26, ['Am', 'F', 'Dm', 'E'], 60, 'pmc'),
        (24, ['Am', 'Dm', 'Am', 'E'], 54, 'prlc'),
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),
    ]),
    'film_light': (2, [4, 6, 7, 4, 2, 4, 1, 0], [
        (27, ['Dm', 'Bb', 'F', 'C'], 66, 'pal'),
        (26, ['Dm', 'Gm', 'Bb', 'A'], 60, 'prl'),
        (27, ['F', 'C', 'Dm', 'Bb'], 72, 'pab'),
        (24, ['Dm', 'Gm', 'C', 'F'], 66, 'pa'),
        (25, ['F', 'Am', 'Bb', 'C'], 72, 'pab'),
        (25, ['Gm', 'Dm', 'A', 'Dm'], 72, 'pab'),
        (24, ['Bb', 'F', 'Gm', 'A'], 66, 'pa'),
        (22, ['Dm', 'Bb', 'F', 'C'], 60, 'prl'),
        (26, ['F', 'C', 'Dm', 'Bb'], 66, 'pal'),
        (27, ['Dm', 'Gm', 'Dm', 'A'], 60, 'prc'),
        (24, ['Gm', 'Dm', 'Bb', 'A'], 60, 'prc'),
        (26, ['Dm', 'Bb', 'Gm', 'A'], 66, 'pml'),
        (24, ['F', 'Am', 'Bb', 'C'], 63, 'pal'),
        (22, ['Dm', 'Am', 'Dm', 'A'], 54, 'prch'),
        (26, ['Gm', 'Dm', 'A', 'Dm'], 58, 'prc'),
        (23, ['F', 'C', 'Gm', 'C'], 72, 'pab'),
        (23, ['Bb', 'F', 'Gm', 'C'], 72, 'pab'),
        (26, ['F', 'Bb', 'C', 'F'], 72, 'pmab'),
        (26, ['Dm', 'Bb', 'F', 'C'], 60, 'pl'),
        (26, ['Bb', 'F', 'Gm', 'Dm'], 63, 'pml'),
        (27, ['Dm', 'Bb', 'Gm', 'A'], 84, 'trd'),
        (26, ['Gm', 'Dm', 'Bb', 'A'], 54, 'prl'),
        (25, ['F', 'C', 'Dm', 'Bb'], 63, 'pal'),
        (25, ['Dm', 'Bb', 'F', 'C'], 60, 'pml'),
        (23, ['F', 'Am', 'Bb', 'C'], 72, 'pab'),
        (27, ['Bb', 'F', 'Gm', 'C'], 63, 'pl'),
        (26, ['Dm', 'Gm', 'Bb', 'A'], 60, 'pml'),
        (24, ['Dm', 'Bb', 'F', 'C'], 60, 'prl'),
        (26, ['F', 'C', 'Bb', 'F'], 63, 'pml'),
        (25, ['Gm', 'Dm', 'A', 'Dm'], 52, 'prh'),
        (26, ['Bb', 'F', 'C', 'F'], 52, 'pl'),
        (27, ['F', 'C', 'Dm', 'Bb'], 60, 'pal'),
        (28, ['Bb', 'C', 'Am', 'Dm'], 63, 'pmal'),
        (28, ['Bb', 'F', 'C', 'F'], 60, 'pmal'),
        (14, ['F', 'C', 'Bb', 'F'], 80, 'pmabd'),
    ]),
    'film_passenger': (-2, [4, 7, 6, 4, 2, 3, 2, 0], [
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 60, 'pml'),
        (25, ['Am', 'Fmaj7', 'C', 'Em7'], 66, 'pab'),
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 60, 'pac'),
        (25, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 62, 'pam'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 60, 'pcl'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 66, 'pabc'),
        (24, ['Am7', 'Fmaj7', 'Dm7', 'E'], 58, 'pc'),
        (25, ['Am', 'Fmaj7', 'C', 'Em7'], 60, 'pal'),
        (24, ['Am', 'Fmaj7', 'C', 'Em7'], 66, 'pab'),
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 56, 'pa'),
        (25, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 66, 'pal'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 66, 'pal'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 56, 'prh'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 64, 'prth'),
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 54, 'prl'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 96, 'prbd'),
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 54, 'pm'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 72, 'prbc'),
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 60, 'pal'),
        (28, ['Am', 'Bdim', 'Dm', 'E'], 52, 'prh'),
        (25, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 56, 'pm'),
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 58, 'pa'),
        (28, ['Am7', 'Fmaj7', 'Dm7', 'E'], 52, 'pmr'),
        (27, ['Am', 'Fmaj7', 'C', 'Em7'], 56, 'pm'),
        (27, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 60, 'pam'),
        (26, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 58, 'pml'),
        (26, ['Am', 'Fmaj7', 'C', 'Em7'], 62, 'pab'),
        (28, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 56, 'pml'),
        (28, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 60, 'pmab'),
        (25, ['C', 'G', 'Am', 'F'], 58, 'pm'),
        (26, ['C', 'G', 'Am', 'F'], 66, 'pmal'),
        (28, ['Am7', 'Fmaj7', 'Dm7', 'E'], 54, 'pmlc'),
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),
    ]),
    'film_letters': (2, [4, 6, 7, 4, 2, 3, 1, 0], [
        (26, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 66, 'pal'),  # the ship sets out
        (25, ['Am7', 'Fmaj7', 'C', 'G'], 60, 'pal'),  # two pods
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmal'),  # the robot
        (27, ['C', 'F', 'Am', 'G'], 70, 'pmal'),  # the first waking
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmal'),  # the table
        (27, ['Fmaj7', 'G', 'Em', 'Am'], 66, 'pml'),  # the first note
        (27, ['C', 'F', 'Am', 'G'], 80, 'pmal'),  # ink on a hand
        (26, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmab'),  # the reply
        (23, ['Am7', 'Fmaj7', 'C', 'G'], 58, 'pal'),  # goodnight, pod two
        (22, ['Fmaj7', 'G', 'Em', 'Am'], 58, 'pal'),  # ten years, ten more
        (25, ['C', 'F', 'Am', 'G'], 84, 'mab'),  # an answer
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 80, 'mabc'),  # the slow game
        (26, ['Fmaj7', 'G', 'Em', 'Am'], 72, 'pmal'),  # two moons
        (27, ['Am7', 'Fmaj7', 'C', 'G'], 66, 'pmal'),  # the kettle
        (27, ['Am', 'Dm', 'Am', 'E'], 56, 'pml'),  # a door with nobody
        (27, ['C', 'F', 'Am', 'G'], 76, 'pmab'),  # the list
        (26, ['Fmaj7', 'G', 'Em', 'Am'], 66, 'pmal'),  # two of us
        (26, ['Am7', 'Fmaj7', 'C', 'G'], 60, 'pml'),  # at the glass
        (22, ['Dm', 'Am', 'Bdim', 'E'], 84, 'prth'),  # something broke
        (24, ['Am', 'Dm', 'Am', 'E'], 88, 'pbcth'),  # too early
        (27, ['Dm', 'Am', 'Bdim', 'E'], 60, 'prth'),  # never opened
        (26, ['Am', 'Dm', 'Am', 'E'], 62, 'pmr'),  # the letters on the table
        (27, ['Dm', 'Am', 'Bdim', 'E'], 56, 'prl'),  # who writes
        (28, ['Am7', 'Fmaj7', 'C', 'G'], 60, 'pal'),  # talking in sleep
        (27, ['Fmaj7', 'G', 'Em', 'Am'], 62, 'pml'),  # the words
        (26, ['C', 'F', 'Am', 'G'], 72, 'pmal'),  # the hand with the pen
        (27, ['Am', 'Dm', 'Am', 'E'], 58, 'pmr'),  # pod two
        (27, ['Fmaj7', 'G', 'Em', 'Am'], 62, 'pmal'),  # not alone
        (28, ['Am7', 'Fmaj7', 'C', 'G'], 58, 'pmalh'),  # the last letter
        (23, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmabl'),  # arrival
        (28, ['Fmaj7', 'G', 'Em', 'Am'], 66, 'pmal'),  # both awake
        (26, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 76, 'pmabl'),  # two moons
        (27, ['C', 'F', 'Am', 'G'], 72, 'pmabl'),  # the tree
        (28, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 66, 'pmal'),  # just live it
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),  # the end
    ]),
    'film_table': (5, [2, 4, 5, 6, 5, 4, 1, 2], [
        (25, ['F', 'Dm', 'Bb', 'C'], 66, 'pam'),
        (24, ['F', 'Dm', 'Bb', 'C'], 66, 'pab'),
        (24, ['Bb', 'F', 'Gm', 'C'], 64, 'pm'),
        (24, ['Bb', 'F', 'Gm', 'C'], 70, 'pab'),
        (26, ['Dm', 'Bb', 'Gm', 'A'], 58, 'pm'),
        (23, ['Dm', 'Bb', 'Gm', 'A'], 60, 'pac'),
        (24, ['Bb', 'F', 'Gm', 'C'], 62, 'pa'),
        (22, ['Dm', 'Am', 'Bb', 'F'], 52, 'pmr'),
        (24, ['F', 'Dm', 'Bb', 'C'], 80, 'pabm'),
        (26, ['Bb', 'F', 'Gm', 'C'], 62, 'pam'),
        (25, ['F', 'Dm', 'Bb', 'C'], 66, 'pml'),
        (24, ['Bb', 'F', 'Gm', 'C'], 68, 'pam'),
        (24, ['F', 'Bb', 'C', 'F'], 104, 'abmd'),
        (22, ['F', 'Dm', 'Bb', 'C'], 76, 'pam'),
        (24, ['F', 'C', 'Dm', 'Bb'], 96, 'abmd'),
        (24, ['F', 'Dm', 'Bb', 'C'], 64, 'pm'),
        (24, ['Bb', 'F', 'Gm', 'C'], 68, 'paml'),
        (24, ['F', 'Dm', 'Bb', 'C'], 66, 'pm'),
        (25, ['Dm', 'Am', 'Bb', 'F'], 56, 'pac'),
        (24, ['Dm', 'Bb', 'Gm', 'A'], 50, 'pl'),
        (24, ['Dm', 'Am', 'Bb', 'F'], 56, 'pm'),
        (26, ['Dm', 'Bb', 'Gm', 'A'], 52, 'pr'),
        (24, ['F', 'C', 'Dm', 'Bb'], 84, 'pabml'),
        (24, ['Dm', 'Am', 'Bb', 'F'], 54, 'pa'),
        (24, ['F', 'C', 'Dm', 'Bb'], 90, 'pabml'),
        (25, ['Dm', 'Bb', 'Gm', 'A'], 50, 'prc'),
        (25, ['Dm', 'Am', 'Bb', 'F'], 56, 'pam'),
        (24, ['Bb', 'F', 'Gm', 'C'], 58, 'pm'),
        (22, ['Dm', 'Am', 'Bb', 'F'], 52, 'pmr'),
        (27, ['Dm', 'Bb', 'Gm', 'A'], 54, 'pac'),
        (25, ['Bb', 'F', 'Gm', 'C'], 56, 'pm'),
        (25, ['Bb', 'F', 'Gm', 'C'], 60, 'pam'),
        (24, ['F', 'Dm', 'Bb', 'C'], 56, 'pml'),
        (26, ['F', 'C', 'Dm', 'Bb'], 62, 'pabm'),
        (24, ['F', 'Dm', 'Bb', 'C'], 60, 'pml'),
        (25, ['F', 'C', 'Dm', 'Bb'], 58, 'pabml'),
        (14, ['F', 'Bb', 'C', 'F'], 72, 'pabml'),
    ]),
    'film_percent': (2, [7, 6, 4, 2, 4, 1, 2, 0], [
        (26, ['Cadd9', 'Fmaj7', 'Am7', 'G'], 72, 'pal'),  # the ride up
        (24, ['C', 'F', 'Am7', 'G'], 76, 'pab'),
        (25, ['Am', 'F', 'Dm', 'E'], 60, 'prt'),  # it stops
        (25, ['Am', 'Em', 'F', 'E'], 56, 'prc'),  # eight percent
        (23, ['Dm', 'Am', 'Bdim', 'E'], 56, 'prc'),
        (25, ['Am', 'Bdim', 'Dm', 'E'], 84, 'prbtx'),  # the warning
        (25, ['Am', 'F', 'Dm', 'E'], 70, 'prth'),  # the ladder
        (27, ['Am7', 'Fmaj7', 'Dm7', 'Em7'], 58, 'pml'),  # the bent tree
        (24, ['Dm', 'Am', 'Bdim', 'E'], 60, 'prc'),
        (24, ['Am', 'Bdim', 'F', 'E'], 80, 'prtb'),  # white out
        (25, ['Am', 'F', 'Bdim', 'E'], 70, 'prth'),
        (23, ['Fmaj7', 'Am7', 'Dm7', 'Em7'], 56, 'pr'),
        (25, ['Am7', 'Fmaj7', 'C', 'Em7'], 58, 'pa'),  # the cave
        (24, ['Fmaj7', 'C', 'Am7', 'G'], 60, 'pm'),
        (26, ['Cadd9', 'Fmaj7', 'Cadd9', 'G'], 72, 'pab'),  # chocolate
        (26, ['Am7', 'Em7', 'Fmaj7', 'Cmaj7'], 58, 'pm'),
        (26, ['Fmaj7', 'Cmaj7', 'Dm7', 'Am7'], 60, 'pml'),
        (24, ['Fmaj7', 'Em7', 'Dm7', 'Cmaj7'], 60, 'pm'),
        (25, ['Am', 'Dm', 'F', 'E'], 50, 'prh'),  # stay awake
        (28, ['C', 'Am7', 'Fmaj7', 'G'], 66, 'pmabl'),  # their song
        (24, ['Am7', 'Fmaj7', 'Dm7', 'G'], 56, 'prc'),
        (24, ['Am', 'Em', 'F', 'E'], 60, 'prbh'),  # out again
        (24, ['F', 'G', 'Am', 'G'], 92, 'pabm'),  # a light
        (27, ['Am', 'Bdim', 'Dm', 'E'], 52, 'prth'),  # their own lamp
        (25, ['Am7', 'Fmaj7', 'Dm7', 'G'], 62, 'pl'),
        (25, ['F', 'G', 'C', 'Am'], 72, 'pabl'),  # the ring
        (26, ['C', 'G', 'Am', 'F'], 92, 'pabd'),
        (27, ['Am', 'F', 'Dm', 'E'], 56, 'prch'),  # one percent
        (27, ['Dm7', 'Am7', 'Bdim', 'E7'], 50, 'pr'),
        (26, ['Am7', 'Fmaj7', 'C', 'G'], 54, 'pml'),
        (26, ['F', 'C', 'G', 'Am'], 96, 'pmabd'),  # the helicopter
        (24, ['C', 'F', 'G', 'C'], 84, 'pmab'),
        (27, ['Cadd9', 'Am7', 'Fmaj7', 'G'], 66, 'pml'),  # home
        (27, ['Fmaj7', 'G', 'Am7', 'C'], 60, 'pm'),
        (22, ['F', 'G', 'C', 'C'], 68, 'pmal'),
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),
    ]),
    'film_treasure': (5, [0, 2, 4, 5, 4, 2, 3, 1], [
        (26, ['C', 'Am', 'F', 'G'], 76, 'pmab'),
        (23, ['C', 'Am', 'F', 'G'], 76, 'pmab'),
        (24, ['C', 'Am', 'F', 'G'], 76, 'pmab'),
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 76, 'pabl'),
        (24, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 76, 'pabl'),
        (27, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 76, 'pabl'),
        (26, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 76, 'pabl'),
        (26, ['Am', 'F', 'C', 'G'], 92, 'pmabd'),
        (24, ['Am', 'F', 'C', 'G'], 92, 'pmabd'),
        (25, ['Am', 'F', 'C', 'G'], 92, 'pmabd'),
        (24, ['Am', 'F', 'C', 'G'], 92, 'pmabd'),
        (26, ['C', 'Am', 'F', 'G'], 88, 'pmabd'),
        (26, ['C', 'Am', 'F', 'G'], 88, 'pmabd'),
        (23, ['C', 'Am', 'F', 'G'], 88, 'pmabd'),
        (24, ['Am', 'Em', 'F', 'E'], 84, 'ptbh'),
        (27, ['Am', 'Em', 'F', 'E'], 84, 'ptbh'),
        (23, ['Am', 'Em', 'F', 'E'], 84, 'ptbh'),
        (24, ['Am', 'Em', 'F', 'E'], 84, 'pmabd'),
        (25, ['Am', 'F', 'C', 'G'], 72, 'pml'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 66, 'prcl'),
        (25, ['Dm', 'Am', 'Bdim', 'E'], 66, 'prcl'),
        (26, ['Dm', 'Am', 'Bdim', 'E'], 66, 'prcl'),
        (27, ['Dm', 'Am', 'Bdim', 'E'], 66, 'prcl'),
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pal'),
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pal'),
        (27, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmal'),
        (25, ['Am', 'F', 'C', 'G'], 64, 'pl'),
        (27, ['Am', 'F', 'C', 'G'], 64, 'pl'),
        (28, ['Am', 'F', 'C', 'G'], 64, 'pl'),
        (26, ['Am', 'F', 'C', 'G'], 64, 'pl'),
        (27, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 68, 'pml'),
        (27, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 68, 'pml'),
        (26, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 68, 'pml'),
        (26, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 68, 'pml'),
        (27, ['C', 'Am', 'F', 'G'], 72, 'pmal'),
        (27, ['C', 'Am', 'F', 'G'], 72, 'pmal'),
        (28, ['C', 'Am', 'F', 'G'], 72, 'pmal'),
        (25, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 76, 'pmab'),
        (27, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 76, 'pmab'),
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),
    ]),
    'film_star': (0, [4, 2, 4, 7, 6, 4, 2, 1], [
        (22, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmal'),  # when there were many
        (17, ['Cmaj7', 'Am7', 'Fmaj7', 'Gsus'], 72, 'pal'),  # the last one
        (24, ['Am', 'Dm', 'Am', 'E'], 66, 'prc', {'boom': [13]}),  # watched
        (20, ['Am7', 'Fmaj7', 'C', 'G'], 72, 'pab'),
        (25, ['Am', 'F', 'Dm', 'E'], 76, 'prc', {'hit': [9]}),  # the note
        (25, ['Dm', 'Am', 'Bdim', 'E'], 84, 'pbct',
         {'rise': [(13, 18.3)], 'hit': [18.4]}),  # the chart
        (26, ['Am', 'Fmaj7', 'Dm', 'E7'], 60, 'prc'),  # Mr Grey calls
        (21, ['C', 'F', 'Am', 'G'], 104, 'mabd'),
        (24, ['Am', 'Dm', 'F', 'E'], 92, 'prbct',
         {'rise': [(10, 14.5)], 'hit': [14.7]}),  # the car outside
        (26, ['Am', 'F', 'Dm', 'E'], 152, 'abdx'),  # the chase
        (17, ['F', 'G', 'Am', 'G'], 120, 'pabdx'),
        (22, ['Fmaj7', 'Cmaj7', 'Dm7', 'Am7'], 66, 'plm'),
        (26, ['Am', 'Fmaj7', 'Bdim', 'E'], 70, 'prt',
         {'rise': [(4, 11)], 'boom': [11.2]}),  # the black ship
        (18, ['Dm', 'A#', 'Dm', 'A'], 138, 'abdx'),
        (26, ['Am', 'Bdim'], 56, 'rch'),  # not a word
        (25, ['Am7', 'Em7', 'Fmaj7', 'Cmaj7'], 60, 'pm'),
        (25, ['Am', 'Dm', 'F', 'E'], 72, 'prbt', {'boom': [1]}),  # a price
        (24, ['Dm7', 'Am7', 'Bdim', 'E7'], 88, 'pbc'),
        (26, ['Fmaj7', 'Am7', 'Dm7', 'Am'], 58, 'pal'),  # nine thousand jars
        (27, ['Am', 'Bdim', 'Dm', 'E'], 126, 'prbdx',
         {'rise': [(10, 16.2)], 'hit': [16.4], 'boom': [18]}),  # the plug
        (24, ['Am', 'Em', 'F', 'E'], 54, 'prh'),  # nobody can hear you
        (29, ['Am', 'F', 'Dm', 'Am'], 56, 'pmr', {'boom': [4.6, 9]}),  # his face
        (25, ['F', 'G', 'C', 'Am'], 84, 'pmabl'),
        (25, ['Fmaj7', 'C', 'Dm7', 'G'], 62, 'pml'),  # look up
        (25, ['Am7', 'Fmaj7', 'Dm7', 'E'], 50, 'prh'),  # one minute
        (24, ['Fmaj7', 'G', 'Am7', 'C'], 58, 'pa', {'boom': [1.8]}),
        (19, ['Cmaj7', 'Am7', 'Fmaj7', 'G'], 72, 'pmal'),
        (22, ['Fmaj7', 'Am7', 'Dm7', 'E'], 58, 'pl', {'boom': [16]}),  # a note
        (14, ['F', 'G', 'C', 'C'], 80, 'pmabd'),
    ]),
    'film_sea': (-5, [2, 4, 7, 4, 5, 4, 2, 0], [
        (25, ['Am7', 'Fmaj7', 'Dm7', 'G'], 62, 'pl'),  # nobody says why
        (17, ['Cadd9', 'Fmaj7', 'Cadd9', 'G'], 76, 'pa'),
        (24, ['Am7', 'Fmaj7', 'C', 'Em7'], 60, 'pa'),  # the other chair
        (20, ['Am7', 'F', 'C', 'G'], 76, 'pam'),
        (18, ['F', 'C', 'G', 'Am'], 80, 'pamb'),
        (21, ['Fmaj7', 'Em7', 'Dm7', 'Cmaj7'], 76, 'pal'),
        (23, ['Dm7', 'Am7', 'Fmaj7', 'G'], 64, 'pal'),  # seagulls
        (22, HOME, 100, 'mabd'),
        (24, ['Fmaj7', 'Am7', 'Dm7', 'Gsus'], 66, 'pml'),  # something easier
        (24, ['Am', 'Em', 'Fmaj7', 'E'], 56, 'pr'),  # no longer needed
        (22, ['Fmaj7', 'Em7', 'Am', 'Am'], 58, 'p'),  # do not come
        (23, ['Am', 'Em', 'F', 'Dm'], 54, 'pm'),  # only a bottle
        (18, ['Am', 'Em', 'F', 'Em'], 58, 'p'),
        (22, ['Dm', 'Am', 'F', 'E'], 58, 'pa'),  # only water
        (23, ['Dm', 'Bdim', 'Am', 'E'], 84, 'prbt', {'hit': [5.2]}),  # glass
        (24, ['Fmaj7', 'C', 'Am7', 'G'], 60, 'pml'),  # under the cork
        (19, ['C', 'G', 'Am', 'F'], 88, 'pab'),
        (21, ['Dm', 'Bdim', 'Am', 'E'], 126, 'pbdx'),
        (22, ['Dm', 'Bdim', 'Dm', 'E'], 118, 'prbdx', {'boom': [4.4]}),
        (22, ['Dm', 'F', 'Am', 'G'], 96, 'pabx'),
        (22, ['F', 'C', 'Dm', 'G'], 104, 'pmabd'),  # there you are
        (23, ['Dm', 'Am', 'Bdim', 'E'], 80, 'prbt', {'boom': [2.4]}),
        (25, ['Am', 'Em', 'Fmaj7', 'Am'], 48, 'p'),  # the wreck
        (25, ['F', 'G', 'C', 'Am7'], 70, 'pmal'),
        (24, ['Am7', 'Fmaj7', 'Cmaj7', 'G'], 62, 'pma'),  # the truth
        (26, ['Fmaj7', 'Em7', 'Am7', 'G'], 60, 'pmal'),  # every night
        (22, ['Fmaj7', 'G', 'Am7', 'Cadd9'], 60, 'pal'),  # on four
        (19, ['Cadd9', 'Fmaj7', 'Am7', 'G'], 76, 'pam'),  # a year later
        (17, ['Fmaj7', 'G', 'Cmaj7', 'Cmaj7'], 72, 'pma'),
        (14, ['F', 'G', 'C', 'C'], 80, 'pmab'),
    ]),
    'film_bolt': (2, [0, 4, 2, 4, 7, 4, 5, 2], [
        (25, ['Am', 'Dm', 'Bdim', 'E'], 58, 'prl', {'boom': [19]}),  # the town
        (26, ['Am', 'Bdim', 'Am', 'E'], 60, 'rcl', {'hit': [20.4]}),  # factory
        (18, ['C', 'F', 'C', 'G'], 108, 'abl'),
        (21, ['C', 'E7', 'Am', 'F'], 96, 'ab'),
        (21, ['C', 'A7', 'Dm', 'G7'], 126, 'mabd'),
        (22, ['Am7', 'Fmaj7', 'C', 'G'], 68, 'pam'),
        (22, ['F', 'C', 'G', 'C'], 116, 'mabdl'),
        (21, ['Am', 'Fmaj7', 'Bdim', 'E'], 62, 'prt',
         {'boom': [9], 'hit': [16.6]}),  # the scarecrow
        (25, ['Am', 'Bdim'], 50, 'rc',
         {'knock': [4.4, 5.1, 5.8], 'boom': [18.4]}),  # three knocks
        (24, ['Am', 'Dm', 'Bdim', 'E'], 58, 'rht',
         {'hit': [15.2], 'boom': [18.7]}),  # there are three
        (24, ['Am', 'E7', 'Dm', 'E'], 84, 'abc', {'boom': [17]}),  # nails
        (24, ['Dm', 'Bdim', 'Am', 'E'], 60, 'prc', {'boom': [6, 10]}),
        (20, ['Am', 'Em', 'F', 'G'], 72, 'pa'),
        (24, ['Am7', 'Fmaj7', 'Cmaj7', 'Em7'], 60, 'pl'),
        (26, ['Am', 'Bdim'], 54, 'rh',
         {'knock': [.7, 1.3, 1.9], 'rise': [(16.6, 20.3)],
          'boom': [20.5]}),  # hello, I am Bolt
        (23, ['Am', 'Bdim', 'Dm', 'E'], 66, 'rbt',
         {'rise': [(1.6, 4.9)], 'hit': [5], 'boom': [8.4, 11.4, 20.7]}),
        (24, ['Dm', 'Bdim', 'Am', 'E'], 156, 'rbdx'),  # the hallway
        (27, ['Am', 'Bdim'], 48, 'rh', {'hit': [21.8], 'boom': [23.4]}),
        (27, ['F', 'G', 'Am', 'F'], 74, 'pma'),
        (24, ['Am', 'Em', 'F', 'G'], 80, 'pab'),  # I will take it back
        (26, ['Am', 'Bdim', 'Dm', 'E'], 64, 'rct',
         {'boom': [10, 12.6]}),  # the shelves
        (24, ['Dm', 'Am', 'Bdim', 'Am'], 68, 'prb', {'hit': [1], 'boom': [11]}),
        (29, ['Am', 'F', 'Dm', 'E'], 56, 'pmh'),  # whose heart it was
        (27, ['Am', 'F', 'Dm7', 'C'], 58, 'pml'),  # enough for two
        (24, ['F', 'C', 'G', 'Am'], 76, 'pmal'),  # many
        (20, ['C', 'F', 'Am', 'G'], 112, 'mabdl'),
        (32, ['Cmaj7', 'Am7', 'Fmaj7', 'E'], 54, 'pl',
         {'boom': [25.4], 'knock': [29.4, 30.1, 30.8]}),  # one
        (14, ['F', 'G', 'C', 'C'], 100, 'mabd'),
    ]),
}
SCALE = (0, 2, 4, 5, 7, 9, 11)


def step(n):
    return 12 * (n // 7) + SCALE[n % 7]


def score(name):
    key, tune, sections = SCORES[name]
    rng = np.random.default_rng(len(name) + key)
    total = sum(s[0] for s in sections)
    x = np.zeros(int(SR * (total + 4)))

    def put(at, sound):
        i = int(SR * at)
        if i < len(x):
            n = min(len(sound), len(x) - i)
            x[i:i + n] += sound[:n]

    start = 0.0
    for long, chords, bpm, what, *more in sections:
        for kind, at in ((k, a) for k, v in (more[0] if more else {}).items()
                         for a in v):
            if kind == 'rise':
                put(start + at[0], rise(at[1] - at[0], rng))
            else:
                put(start + at, {'knock': knock, 'hit': hit}[kind](rng)
                    if kind != 'boom' else boom())
        beat = 60 / bpm
        bar = beat * 4
        # Whole bars that fill the shot exactly, so cuts land on a downbeat.
        bars = max(1, round(long / bar))
        bar = long / bars
        beat = bar / 4
        for b in range(bars):
            at = start + b * bar
            last = b == bars - 1
            root, notes = chord(chords[b % len(chords)])
            low = 36 + (root + key) % 12
            mid = 48 + (root + key) % 12
            if 'p' in what:
                for n in notes:
                    put(at, pad(hz(mid + n), bar, .05, 1.25 if 'x' in what else 1))
                put(at, pad(hz(low), bar, .06, 1.3))
            if 'r' in what:
                put(at, drone(hz(low - (12 if low > 42 else 0)), bar, .085))
            if 't' in what:
                put(at, strings(hz(mid + 24 + notes[b % 3]), bar, .02))
                put(at, strings(hz(mid + 25 + notes[b % 3]), bar, .012))
            if 'h' in what:
                for i in range(4):
                    put(at + i * beat, thump(.42))
                    put(at + i * beat + .24, thump(.26))
            if 'c' in what:
                for i in range(8):
                    put(at + i * beat / 2, brush(.05 if i % 2 else .032, rng, .02))
            if 'b' in what:
                put(at, bass(hz(low), beat * 1.9, .2))
                put(at + 2 * beat, bass(hz(low + (7 if b % 2 else 0)),
                                        beat * 1.9, .16))
            if 'a' in what:
                up = [0, 1, 2, len(notes), 2, 1, 2, 1]
                for i in range(8):
                    u = up[i]
                    n = notes[u % len(notes)] + 12 * (u // len(notes))
                    v = .1 if i % 4 else .13
                    put(at + i * beat / 2 + rng.uniform(0, .008),
                        keys(hz(mid + 12 + n), beat * .9,
                             v * rng.uniform(.85, 1.05), .8))
            if 'm' in what:
                # The film's own tune, two bars long, over whatever chord.
                half = tune[:4] if b % 2 == 0 else tune[4:]
                times = (0, 1.5, 2, 3) if b % 4 < 2 else (0, 1, 2, 2.5)
                for i, (n, q) in enumerate(zip(half, times)):
                    if last and i > 1:
                        break
                    note = 72 + key + step(n)
                    # Settle on the chord on the strong beats.
                    if i == 0:
                        tones = [72 + (root + key + c) % 12 + o
                                 for c in notes for o in (-12, 0, 12)]
                        note = min(tones, key=lambda c: abs(c - note))
                    put(at + q * beat, keys(hz(note), beat * 1.4, .24, .9))
            if 'l' in what:
                for i in (0, 5) if b % 2 else (3, 6):
                    n = notes[(i + b) % len(notes)]
                    put(at + i * beat / 2, bell(hz(mid + 36 + n), 1, .035))
            if 'd' in what:
                for i in (0, 2):
                    put(at + i * beat, thump(.3))
                for i in range(8):
                    put(at + i * beat / 2,
                        brush(.05 if i % 4 == 2 else .02, rng,
                              .12 if i % 4 == 2 else .05))
            if 'x' in what:
                for i in range(16):
                    put(at + i * beat / 4,
                        bass(hz(low + (0 if i % 8 < 6 else 1)), beat / 4, .07))
        start += long
    x = room(x)[:int(SR * total)]
    fade = int(SR * 2.5)
    x[-fade:] *= np.linspace(1, 0, fade)
    x[:SR // 2] *= np.linspace(0, 1, SR // 2)
    save(name, np.tanh(x * 1.1), quality='1')


def small():
    rng = np.random.default_rng(4)

    def mix(length, *parts):
        x = np.zeros(int(SR * length))
        for at, s in parts:
            i = int(SR * at)
            n = min(len(s), len(x) - i)
            x[i:i + n] += s[:n]
        x[-800:] *= np.linspace(1, 0, 800)
        return x

    save('coin', mix(.5, (0, bell(hz(88), 1, .5)), (.07, bell(hz(93), 1, .6))),
         .5)
    save('chime', mix(1.9, *[(i * .11, bell(hz(n), 1, .4))
                             for i, n in enumerate((72, 76, 79, 84, 88))]), .55)
    save('door', mix(.45, (0, thump(.7)), (.12, brush(.12, rng, .2))), .5)
    save('shutter', mix(.3, (0, brush(.6, rng, .05)), (.09, brush(.4, rng, .04)),
                        (.0, thump(.2))), .6)
    save('pop', mix(.2, (0, brush(.6, rng, .04)), (0, thump(.7))), .6)
    save('yum', mix(.6, (0, keys(hz(76), .1, .5)), (.12, keys(hz(81), .2, .5))),
         .45)


if __name__ == '__main__':
    with ThreadPoolExecutor() as pool:
        jobs = [pool.submit(score, n) for n in SCORES] + [pool.submit(small)]
        for j in jobs:
            j.result()
    print({p.name: p.stat().st_size // 1024 for p in OUT.glob('*.ogg')})
