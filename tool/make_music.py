"""Writes the background songs that play after the HUSS theme.

    python tool/make_music.py assets/sounds [song ...]
    python tool/make_music.py assets/film moon_   # the love story in the cinema

Everything is made here from sine waves and noise, so there is nothing to
license. Every song is a whole number of bars and what rings past the end is
folded back onto the start. Needs numpy and ffmpeg.
"""
import json
import re
import subprocess
import sys
import wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

SR = 44100
NAMES = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
KINDS = {'': (0, 4, 7), 'm': (0, 3, 7), 'maj7': (0, 4, 7, 11),
         'm7': (0, 3, 7, 10), '7': (0, 4, 7, 10), 'add9': (0, 4, 7, 14),
         '6': (0, 4, 7, 9), 'm6': (0, 3, 7, 9), 'sus': (0, 5, 7)}

# As loud as the theme, so no song jumps out.
LOUDNESS = -20


def hz(midi):
    return 440 * 2 ** ((midi - 69) / 12)


def chord(name):
    root, rest = NAMES[name[0]], name[1:]
    if rest[:1] in ('#', 'b'):
        root += 1 if rest[0] == '#' else -1
        rest = rest[1:]
    return root % 12, KINDS[rest]


def note(name):
    """'F#5' -> 78."""
    letter, sharp, octave = re.fullmatch(r'([A-G])([#b]?)(\d)', name).groups()
    return NAMES[letter] + {'#': 1, 'b': -1, '': 0}[sharp] + 12 * (int(octave) + 1)


def clock(dur):
    return np.arange(int(SR * dur)) / SR


# --- instruments: (frequency, seconds held) -> samples -------------------------


def piano(f, dur):
    t = clock(min(dur + 1.4, 5))
    out = np.zeros(len(t))
    for k, amp in enumerate((1, .4, .18, .09, .04), 1):
        if f * k < 9000:
            out += amp * np.sin(2 * np.pi * f * k * (1 + .0004 * k * k) * t
                                ) * np.exp(-t * (1.1 + .7 * k + f / 900))
    held = np.where(t < dur, 1, np.exp(-(t - dur) * 5))
    return out * held * np.minimum(1, t / .005)


def rhodes(f, dur):
    """An electric piano: a bell on the attack, then round and warm."""
    t = clock(dur + .9)
    tine = 1.1 * np.exp(-t * 5) + .25
    out = np.sin(2 * np.pi * f * t + tine * np.sin(2 * np.pi * f * t))
    out += .12 * np.sin(2 * np.pi * f * 7 * t) * np.exp(-t * 16) * (f < 1200)
    held = np.where(t < dur, 1, np.exp(-(t - dur) * 6))
    wobble = 1 + .08 * np.sin(2 * np.pi * 4.6 * t)
    return out * np.exp(-t * 1.1) * held * wobble * np.minimum(1, t / .004)


def pluck(f, dur, ring=.996, soft=.5):
    """A nylon string (Karplus-Strong), tuned to the exact pitch."""
    t = clock(min(dur + .5, 2.6))
    n = len(t)
    period = SR / f
    size = int(period - .5)
    frac = period - .5 - size
    seed = np.random.default_rng(int(f * 10))
    line = seed.uniform(-1, 1, size + 1)
    for _ in range(3):
        line = (1 - soft) * line + soft * np.roll(line, 1)
    line -= line.mean()
    out = np.zeros(n + size + 2)
    out[:size + 1] = line
    # A whole period at a time: each sample needs only the period before it.
    i = size + 1
    while i < n:
        j = min(i + size - 1, n)
        k = np.arange(i, j)
        a, b = out[k - size], out[k - size - 1]
        c = out[k - size - 2] if i > size + 1 else np.roll(b, 1)
        late, later = (1 - frac) * a + frac * b, (1 - frac) * b + frac * c
        out[i:j] = ring * .5 * (late + later)
        i = j
    out = out[:n]
    held = np.where(t < dur, 1, np.exp(-(t - dur) * 9))
    return out * held * 1.6


def marimba(f, dur):
    t = clock(1.1)
    return (np.sin(2 * np.pi * f * t) * np.exp(-t * 6)
            + .35 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 17)
            + .1 * np.sin(2 * np.pi * f * 9.2 * t) * np.exp(-t * 40)
            ) * np.minimum(1, t / .002)


def bell(f, dur):
    t = clock(2.4)
    return sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * d)
               for r, a, d in ((1, 1, 2.2), (2.76, .3, 4), (5.4, .1, 7))
               if f * r < 15000) * np.minimum(1, t / .003)


def flute(f, dur):
    """A whistle that leans into long notes."""
    t = clock(dur + .12)
    depth = .006 * np.clip((t - .18) / .3, 0, 1)
    phase = 2 * np.pi * f * np.cumsum(1 + depth * np.sin(2 * np.pi * 5.2 * t)) / SR
    out = np.sin(phase) + .22 * np.sin(2 * phase) + .07 * np.sin(3 * phase)
    return out * np.minimum(1, t / .04) * np.clip((dur + .12 - t) / .12, 0, 1)


def chip(f, dur):
    """A rounded square wave, like an old handheld."""
    t = clock(dur + .05)
    out = sum(np.sin(2 * np.pi * f * k * t) / k ** 1.25
              for k in (1, 3, 5, 7) if f * k < 9000)
    return out * np.exp(-t * 2.4) * np.minimum(1, t / .004) * np.clip(
        (dur + .05 - t) / .05, 0, 1)


def pad(f, dur):
    t = clock(dur + 1)
    out = np.zeros(len(t))
    for cents in (-7, 0, 6):
        g = f * 2 ** (cents / 1200)
        out += sum(np.sin(2 * np.pi * g * k * t + cents + k) / k ** 1.9
                   for k in range(1, 6))
    return out / 3 * np.minimum(1, t / .7) * np.minimum(1, (dur + 1 - t) / 1)


def bass(f, dur):
    t = clock(dur + .06)
    out = np.tanh(1.3 * np.sin(2 * np.pi * f * t)) + .25 * np.sin(4 * np.pi * f * t)
    return out * np.exp(-t * 1.2) * np.minimum(1, t / .008) * np.clip(
        (dur + .06 - t) / .06, 0, 1)


def organ(f, dur):
    """Fairground pipes: bright, a little out of tune with themselves."""
    t = clock(dur + .08)
    out = np.zeros(len(t))
    for cents in (-6, 5):
        g = f * 2 ** (cents / 1200)
        out += sum(a * np.sin(2 * np.pi * g * k * t + k)
                   for k, a in ((1, 1), (2, .5), (3, .28), (4, .2), (6, .08))
                   if g * k < 9000)
    return out / 2 * (1 + .1 * np.sin(2 * np.pi * 6 * t)) * np.minimum(
        1, t / .012) * np.clip((dur + .08 - t) / .08, 0, 1)


VOICES = dict(organ=organ, piano=piano, rhodes=rhodes, pluck=pluck, marimba=marimba,
              bell=bell, flute=flute, chip=chip, pad=pad, bass=bass)


def drum(kind, rng):
    if kind == 'k':
        t = clock(.3)
        return np.sin(2 * np.pi * (50 * t + 5 * (1 - np.exp(-t * 30)))
                      ) * np.exp(-t * 12)
    if kind == 'r':  # a rim click
        t = clock(.08)
        return (np.sin(2 * np.pi * 1700 * t) + .6 * np.sin(2 * np.pi * 820 * t)
                ) * np.exp(-t * 75) * .5
    t = clock({'h': .07, 's': .22, 'o': .3, 'c': .2}[kind])
    noise = rng.standard_normal(len(t) + 1)
    if kind in 'ho':  # a hat, a shaker
        return np.diff(noise) * np.exp(-t * (60 if kind == 'h' else 16)) * .22
    body = np.convolve(noise, np.ones(4) / 4, 'same')[:len(t)]
    if kind == 's':  # a brushed snare
        return (body * np.exp(-t * 20) * .7
                + .4 * np.sin(2 * np.pi * 185 * t) * np.exp(-t * 28))
    return body * (np.exp(-t * 28) + .7 * np.exp(-np.abs(t - .012) * 220)) * .8


# --- songs ---------------------------------------------------------------------
#
# A tune is written note:beats, with - for a rest and | between bars. Chords are
# one a bar, or two with a slash. A groove is 16 steps for each drum. In a long
# song, dress says for each part of the form what is played differently in it;
# higher is by how many half tones.

SONGS = {
    # A slow walk home: electric piano, brushes, a lazy swing.
    'song_stroll': dict(
        bpm=82, swing=.6, lead='rhodes', gain=.2, echo=.22,
        comp=('rhodes', .055, 'stab'), low='walk', pads=.02,
        groove=dict(k='x.....x.x.......', s='....x.......x...',
                    h='x.x.x.x.x.x.x.x.'),
        form='ABAC',
        A=('Fmaj7 Em7 Dm7 Cmaj7 Fmaj7 Em7 Dm7/G7 Cmaj7',
           'A5:1.5 G5:.5 E5:1 C5:1 | D5:1.5 E5:.5 G5:2 | '
           'F5:1.5 E5:.5 D5:1 A4:1 | C5:3 -:1 | '
           'A5:1.5 G5:.5 E5:1 C5:1 | B4:1 D5:1 G5:2 | '
           'F5:1 E5:1 D5:1 B4:1 | C5:3 -:1'),
        B=('Am7 D7 Am7 D7 Fmaj7 Fm6 Cmaj7/A7 Dm7/G7',
           'E5:1 C5:1 A4:1 C5:1 | D5:3 -:1 | '
           'E5:1 G5:1 A5:1 G5:1 | F#5:3 -:1 | '
           'A5:2 G5:1 F5:1 | G#5:2 F5:1 D5:1 | '
           'E5:1 G5:1 C#5:2 | D5:1 F5:1 B4:2'),
        C=('Fmaj7 Em7 Dm7 Cmaj7 Fmaj7 Fm6 Cmaj7/A7 Dm7/G7',
           '-:2 A5:.5 C6:.5 A5:1 | G5:3 -:1 | -:2 F5:.5 A5:.5 F5:1 | '
           'E5:3 -:1 | A5:1.5 G5:.5 F5:1 E5:1 | F5:1.5 D5:.5 C5:2 | '
           'E5:1.5 D5:.5 C#5:1 E5:1 | D5:2 B4:2')),
    # Main Street on a sunny day: plucked strings and a whistle.
    'song_sunny': dict(
        bpm=116, lead='flute', gain=.12, echo=.16,
        comp=('pluck', .13, 'strum'), low='two', pads=.0,
        groove=dict(k='x.......x.......', c='....x.......x...',
                    h='x.xxx.xxx.xxx.xx'),
        form='ABACAB',
        A=('G D Em C G D C/D G',
           'B5:1 D6:.5 B5:.5 G5:1 A5:.5 B5:.5 | A5:1.5 F#5:.5 D5:2 | '
           'G5:1 B5:.5 G5:.5 E5:1 F#5:.5 G5:.5 | E5:3 -:1 | '
           'B5:1 D6:.5 B5:.5 G5:1 A5:.5 B5:.5 | A5:1 D6:1 A5:2 | '
           'G5:.5 E5:.5 C5:1 F#5:.5 A5:.5 F#5:1 | G5:3 -:1'),
        B=('C D G Em C D G G7',
           'E5:.5 G5:.5 C6:2 B5:1 | A5:.5 F#5:.5 D5:3 | '
           'D5:.5 G5:.5 B5:2 A5:1 | G5:3 -:1 | '
           'E5:.5 G5:.5 C6:2 D6:1 | A5:1.5 B5:.5 C6:1 A5:1 | '
           'B5:1 G5:1 D5:1 G5:1 | F5:2 -:2'),
        C=('Em Bm C G Am Em C D',
           'B5:2 G5:2 | F#5:3 -:1 | E5:1 G5:1 C6:1 G5:1 | B5:3 -:1 | '
           'C6:1 B5:1 A5:1 E5:1 | G5:3 -:1 | E5:1 G5:1 A5:1 G5:1 | '
           'F#5:2 A5:2')),
    # The beach: marimba on the off beats.
    'song_waves': dict(
        bpm=100, lead='marimba', gain=.26, echo=.24,
        comp=('pluck', .09, 'off'), low='bounce', pads=.022,
        groove=dict(k='x.....x...x.....', r='...x..x...x..x..',
                    o='..x...x...x...x.'),
        form='ABACAB',
        A=('D Bm7 G A7 D Bm7 G/A7 D',
           'F#5:.5 A5:1 F#5:.5 E5:.5 D5:1.5 | -:.5 D5:.5 E5:.5 F#5:1 D5:1.5 | '
           'B4:.5 D5:1 B4:.5 G5:1 F#5:1 | E5:1.5 C#5:.5 A4:2 | '
           'F#5:.5 A5:1 F#5:.5 B5:.5 A5:1.5 | -:.5 F#5:.5 E5:.5 D5:1 B4:1.5 | '
           'G5:.5 F#5:.5 D5:1 E5:.5 C#5:.5 A4:1 | D5:2.5 -:1.5'),
        B=('G A7 F#m7 Bm7 G A7 D D7',
           'B5:1 G5:.5 B5:1 G5:.5 D5:1 | C#6:1 A5:.5 C#6:1 A5:.5 E5:1 | '
           'A5:1.5 F#5:.5 C#5:2 | D5:1 F#5:1 B5:2 | '
           'B5:1 G5:.5 B5:1 G5:.5 D5:1 | E5:.5 G5:.5 A5:1 C#6:1 A5:1 | '
           'F#5:1.5 E5:.5 D5:2 | C5:1.5 D5:.5 F#5:2'),
        C=('Em7 A7 Dmaj7 Bm7 Em7 A7 Dmaj7 A7',
           'G5:.5 E5:.5 B4:1 -:2 | E5:.5 C#5:.5 A4:1 -:2 | '
           'F#5:.5 D5:.5 A4:1 -:.5 A5:.5 F#5:1 | D5:2 -:2 | '
           'G5:.5 E5:.5 B4:1 -:.5 B5:.5 G5:1 | A5:1 G5:1 E5:1 C#5:1 | '
           'D5:1.5 F#5:.5 A5:2 | G5:1 E5:1 C#5:1 -:1')),
    # Late, with the lamps on: a music box waltz.
    'song_lamps': dict(
        bpm=88, beats=3, lead='bell', gain=.17, echo=.34,
        comp=('piano', .1, 'waltz'), low='one', pads=.045, groove={},
        form='ABAC',
        A=('Bb F Gm Eb Bb F Eb/F7 Bb Bb F Gm Eb Cm7 F7 Bb Bb',
           'F5:2 D5:1 | C5:2 F5:1 | D5:1 G5:1 Bb5:1 | G5:3 | '
           'F5:2 D5:1 | C5:1 F5:1 A5:1 | G5:1.5 A5:1.5 | Bb5:3 | '
           'D6:2 Bb5:1 | A5:2 F5:1 | Bb5:1 G5:1 D5:1 | Eb5:3 | '
           'G5:1 Eb5:1 C5:1 | A4:1 C5:1 Eb5:1 | D5:3 | -:3'),
        B=('Gm Dm Eb Bb Gm Dm Cm7 F7',
           'Bb5:2 A5:1 | F5:3 | G5:1 Bb5:1 Eb6:1 | D6:3 | '
           'Bb5:2 A5:1 | F5:1 A5:1 D6:1 | C6:1 Bb5:1 G5:1 | A5:3'),
        C=('Ebmaj7 F7 Dm7 Gm7 Ebmaj7 F7 Bb Bb7 '
           'Ebmaj7 F7 Dm7 Gm7 Cm7 F7 Bb Bb',
           'G5:1 Bb5:1 D6:1 | C6:2 A5:1 | F5:1 A5:1 C6:1 | Bb5:3 | '
           'G5:1 F5:1 Eb5:1 | C5:1 Eb5:1 A5:1 | F5:3 | -:1 F5:1 Ab5:1 | '
           'G5:1 Bb5:1 D6:1 | C6:2 F6:1 | D6:1 C6:1 A5:1 | Bb5:2 G5:1 | '
           'Eb5:1 G5:1 C6:1 | A5:1 Eb5:1 C5:1 | Bb4:3 | -:3')),
    # The arcade: the fastest one, a handheld game with a heart.
    'song_arcade': dict(
        bpm=132, lead='chip', gain=.13, echo=.18,
        comp=('chip', .038, 'arp'), low='drive', pads=.018,
        groove=dict(k='x...x...x...x...', c='....x.......x...',
                    h='..x...x...x...x.'),
        form='AABBCCAB',
        A=('A F#m D E',
           'C#5:.5 E5:.5 A5:1 E5:.5 A5:.5 B5:1 | A5:1 F#5:.5 C#5:.5 F#5:2 | '
           'D5:.5 F#5:.5 A5:1 F#5:.5 A5:.5 D6:1 | B5:1 G#5:.5 E5:.5 B5:2'),
        B=('D E C#m F#m D E A A',
           'F#5:1 A5:.5 D6:1 A5:.5 F#5:1 | G#5:1 B5:.5 E6:1 B5:.5 G#5:1 | '
           'E5:1 G#5:.5 C#6:1 B5:.5 G#5:1 | A5:2 F#5:1 A5:1 | '
           'D6:.5 C#6:.5 A5:1 F#5:1 A5:1 | B5:.5 A5:.5 G#5:1 E5:1 G#5:1 | '
           'A5:1.5 E5:.5 C#5:1 E5:1 | A5:2 -:2'),
        C=('F#m D A E',
           'A5:1.5 G#5:.5 F#5:1 C#5:1 | D5:1.5 E5:.5 F#5:2 | '
           'E5:1 C#5:1 A5:1 E5:1 | G#5:3 -:1')),
    # Sunny Cafe: a small bossa, the kettle nearly boiling.
    'song_cafe': dict(
        bpm=104, lead='flute', gain=.1, echo=.2,
        comp=('pluck', .1, 'bossa'), low='bounce', pads=.014,
        groove=dict(k='x.....x.x.....x.', r='x..x..x...x..x..',
                    h='x.x.x.x.x.x.x.x.'),
        form='ABAC',
        A=('Cmaj7 Am7 Dm7 G7 Cmaj7 Am7 Dm7/G7 Cmaj7',
           'E5:1.5 G5:.5 B5:1 G5:1 | A5:1.5 G5:.5 E5:2 | '
           'F5:1 A5:.5 G5:1 F5:.5 D5:1 | B4:3 -:1 | '
           'E5:1.5 G5:.5 B5:1 C6:1 | A5:1.5 G5:.5 E5:2 | '
           'F5:.5 E5:.5 D5:1 B4:1 D5:1 | C5:3 -:1'),
        B=('Fmaj7 Fm6 Em7 A7 Dm7 G7 Cmaj7 A7',
           'A5:1 C6:1.5 A5:.5 F5:1 | G#5:1 C6:1.5 G#5:.5 F5:1 | '
           'G5:1.5 B5:.5 G5:1 E5:1 | C#5:3 -:1 | '
           'D5:.5 F5:.5 A5:1.5 G5:.5 F5:1 | E5:1 D5:1 B4:1 F5:1 | '
           'E5:2.5 -:1.5 | -:1 E5:1 C#5:1 A4:1'),
        C=('Dm7 G7 Em7 Am7 Dm7 G7 Cmaj7 Cmaj7',
           '-:1 D5:.5 F5:.5 A5:1 C6:1 | B5:2 G5:1 -:1 | '
           '-:1 E5:.5 G5:.5 B5:1 G5:1 | A5:2 E5:1 -:1 | '
           'F5:1.5 E5:.5 D5:1 A4:1 | B4:1 D5:1 F5:1 A5:1 | '
           'G5:2 E5:2 | C5:3 -:1')),
    # Hiromitsu: strings by the koi pond, in the scale of Sakura.
    'song_garden': dict(
        bpm=72, lead='pluck', gain=.34, echo=.4,
        comp=('bell', .028, 'stab'), low='one', pads=.034,
        groove=dict(r='x...............', o='........x.......'),
        form='ABAC',
        A=('Am Am Dm E Am F Dm Am',
           'A4:1 A4:1 B4:2 | A4:1 A4:1 B4:2 | A4:1 B4:1 C5:1 B4:1 | '
           'A4:1 B4:.5 A4:.5 F4:2 | E4:1 C5:1 E5:1.5 F5:.5 | '
           'E5:1 C5:1 A4:2 | F5:1 E5:1 C5:1 B4:1 | A4:3 -:1'),
        B=('F Am Dm Am F E Am Am',
           'C5:1 E5:1 F5:2 | E5:1 C5:.5 B4:.5 A4:2 | '
           'F5:1.5 E5:.5 F5:1 A5:1 | E5:3 -:1 | '
           'A5:1 F5:.5 E5:.5 C5:2 | B4:1 C5:.5 B4:.5 E4:2 | '
           'A4:.5 B4:.5 C5:1 E5:1 C5:1 | A4:3 -:1'),
        C=('Am Dm Am E F Dm E Am',
           'E5:2 -:2 | F5:1 E5:1 C5:2 | -:1 A4:1 C5:1 E5:1 | '
           'B4:3 -:1 | A5:1.5 F5:.5 E5:2 | F5:.5 E5:.5 C5:1 B4:2 | '
           'E5:1 C5:.5 B4:.5 G#4:2 | A4:3 -:1')),
    # The Starlight Fair: a fairground organ going round.
    'song_carousel': dict(
        bpm=152, beats=3, lead='organ', gain=.1, echo=.2,
        comp=('marimba', .1, 'waltz'), low='one', pads=.0,
        groove=dict(k='x...........', h='....x...x...'),
        form='ABACAB',
        A=('C C G7 G7 Dm G7 C C C C F F G7 G7 C C',
           'G5:1 E5:1 G5:1 | C6:2 G5:1 | F5:1 D5:1 F5:1 | B5:2 F5:1 | '
           'A5:1 F5:1 D5:1 | G5:1 F5:1 D5:1 | E5:1 G5:1 E5:1 | C5:2 -:1 | '
           'G5:1 E5:1 G5:1 | C6:1 D6:1 E6:1 | D6:1 C6:1 A5:1 | F5:3 | '
           'G5:1 B5:1 D6:1 | F6:1 D6:1 B5:1 | C6:2 G5:1 | C6:1 -:2'),
        B=('Am Am E7 E7 F F C G7',
           'A5:1 C6:1 E6:1 | D6:1 C6:1 A5:1 | G#5:1 B5:1 D6:1 | '
           'C6:1 B5:1 G#5:1 | A5:1 F5:1 A5:1 | C6:2 A5:1 | '
           'G5:1 A5:1 G5:1 | F5:1 D5:1 B4:1'),
        C=('F F C C D7 D7 G7 G7',
           'A5:1.5 C6:.5 F6:1 | E6:1 D6:1 C6:1 | G5:1.5 C6:.5 E6:1 | '
           'D6:1 C6:1 G5:1 | F#5:1 A5:1 D6:1 | C6:1 A5:1 F#5:1 | '
           'G5:1 B5:1 D6:1 | F6:3')),
    # A rainy evening in: slow, soft and a bit dusty.
    'song_rain': dict(
        bpm=74, swing=.58, lead='piano', gain=.15, echo=.3, rain=.02,
        comp=('rhodes', .06, 'stab'), low='two', pads=.022,
        groove=dict(k='x.......x.x.....', s='....x.......x...',
                    h='x.x.x.x.x.x.x.x.'),
        form='ABAC',
        A=('Dbmaj7 Cm7 Bbm7 Ab Dbmaj7 Cm7 Bbm7/Eb7 Ab',
           'F5:1.5 Eb5:.5 C5:2 | -:1 Eb5:1 G5:1 Eb5:1 | '
           'Db5:1.5 C5:.5 Bb4:1 F4:1 | Ab4:3 -:1 | '
           'F5:1.5 Ab5:.5 C6:2 | Bb5:1 G5:1 Eb5:2 | '
           'Db5:1 F5:1 Eb5:.5 Db5:.5 Bb4:1 | C5:3 -:1'),
        B=('Fm7 Cm7 Dbmaj7 Ab Fm7 Cm7 Bbm7 Eb7',
           'Ab5:2 G5:1 F5:1 | Eb5:3 -:1 | F5:1 Ab5:1 C6:1 Ab5:1 | '
           'Eb5:3 -:1 | C6:1.5 Bb5:.5 Ab5:1 F5:1 | G5:2 Eb5:2 | '
           'F5:1 Db5:1 Bb4:1 Db5:1 | Eb5:2 G5:2'),
        C=('Dbmaj7 Eb7 Cm7 Fm7 Bbm7 Eb7 Ab Ab',
           '-:2 F5:.5 Ab5:.5 F5:1 | G5:3 -:1 | -:2 Eb5:.5 G5:.5 Bb5:1 | '
           'Ab5:3 -:1 | F5:1 Db5:1 Bb4:2 | Db5:1 Bb4:1 G4:2 | '
           'Ab4:1 C5:1 Eb5:2 | Ab5:3 -:1')),
    # The park on a free afternoon: a tune to whistle on the swings.
    'song_picnic': dict(
        bpm=108, swing=.62, lead='marimba', gain=.24, echo=.18,
        comp=('pluck', .1, 'strum'), low='two', pads=.0,
        groove=dict(k='x.......x.......', c='....x.......x...',
                    o='x.x.x.x.x.x.x.x.'),
        form='ABACAB',
        A=('F C Dm Bb F C Bb/C7 F',
           'C5:.5 F5:.5 A5:1 G5:.5 F5:.5 A5:1 | G5:1 E5:1 C5:2 | '
           'D5:.5 F5:.5 A5:1 G5:.5 F5:.5 D5:1 | F5:3 -:1 | '
           'C5:.5 F5:.5 A5:1 C6:1 A5:1 | G5:1.5 A5:.5 G5:1 E5:1 | '
           'D5:1 F5:1 E5:.5 G5:.5 Bb5:1 | A5:1 F5:1 -:2'),
        B=('Bb F C Dm Bb F G7 C7',
           'D6:1 Bb5:1 F5:1 Bb5:1 | C6:1 A5:1 F5:2 | '
           'E5:.5 G5:.5 C6:1 Bb5:1 G5:1 | A5:3 -:1 | '
           'D6:1 Bb5:.5 D6:.5 F6:1 D6:1 | C6:1 A5:1 F5:1 A5:1 | '
           'B5:1 G5:1 D5:1 F5:1 | E5:1 G5:1 Bb5:2'),
        C=('Dm Am Bb F Gm C7 F F',
           'A5:1.5 F5:.5 D5:2 | C5:1 E5:1 A5:2 | Bb5:1.5 A5:.5 F5:1 D5:1 | '
           'C5:3 -:1 | D5:.5 G5:.5 Bb5:1 A5:1 G5:1 | '
           'E5:1 G5:1 C6:1 Bb5:1 | A5:1 G5:.5 F5:1.5 C5:1 | F5:2 -:2')),
    # The roof at night: hardly more than a few lights.
    'song_stars': dict(
        bpm=66, lead='rhodes', gain=.17, echo=.42,
        comp=('bell', .03, 'slow'), low='one', pads=.05, groove={},
        form='ABA',
        A=('Emaj7 C#m7 Amaj7 B Emaj7 C#m7 Amaj7/B Emaj7',
           'B4:1 E5:1 G#5:2 | F#5:1 E5:1 C#5:2 | E5:1 A5:1 G#5:1 E5:1 | '
           'F#5:3 -:1 | B4:1 E5:1 G#5:1 B5:1 | C#6:1.5 B5:.5 G#5:2 | '
           'A5:1 G#5:1 F#5:1 D#5:1 | E5:3 -:1'),
        B=('Amaj7 G#m7 C#m7 F#m7 Amaj7 G#m7 F#m7 B7',
           'C#6:2 B5:1 A5:1 | B5:2 G#5:1 D#5:1 | E5:1 G#5:1 B5:1 G#5:1 | '
           'A5:3 -:1 | E5:1 A5:1 C#6:2 | B5:1.5 G#5:.5 D#5:2 | '
           'C#5:1 E5:1 A5:1 G#5:1 | F#5:2 D#5:2')),
    # The first snow, seen from under a blanket.
    'song_snow': dict(
        bpm=84, beats=3, lead='bell', gain=.13, echo=.4,
        comp=('piano', .055, 'waltz'), low='one', pads=.045, groove={},
        form='ABAC',
        A=('D A/F# Bm G D Em7 A7 D',
           'F#5:1 A5:1 D6:1 | C#6:2 A5:1 | B5:1 D6:1 F#6:1 | D6:2 B5:1 | '
           'A5:1.5 F#5:.5 D5:1 | G5:1 B5:1 E5:1 | A5:1 G5:1 E5:1 | D5:2 -:1'),
        B=('G A F#m Bm G Em A A7',
           'B5:1 D6:1 G6:1 | E6:2 C#6:1 | A5:1 C#6:1 F#6:1 | D6:2 B5:1 | '
           'G5:1 B5:1 D6:1 | E6:1 B5:1 G5:1 | A5:1.5 B5:.5 C#6:1 | E6:2 -:1'),
        C=('Bm G D A Bm G Em/A7 D',
           'D6:2 C#6:1 | B5:2 G5:1 | F#5:1 A5:1 D6:1 | C#6:2 -:1 | '
           'D6:1 F#6:1 E6:1 | D6:2 B5:1 | G5:1 E5:1 C#5:1 | D5:2 -:1')),
    # Five minutes to midnight, everybody is dancing.
    'song_party': dict(
        bpm=118, lead='marimba', gain=.2, echo=.16,
        comp=('rhodes', .06, 'off'), low='bounce', pads=.02,
        groove=dict(k='x...x...x...x...', c='....x.......x...',
                    h='..x...x...x...x.'),
        form='ABACAB',
        A=('C G Am F C G F/G C',
           'E5:.5 G5:.5 C6:1 B5:.5 G5:.5 E5:1 | D5:.5 G5:.5 B5:1 D6:1 B5:1 | '
           'C6:.5 B5:.5 A5:1 E5:1 A5:1 | A5:1 G5:.5 F5:.5 C5:2 | '
           'E5:.5 G5:.5 C6:1 E6:1 C6:1 | D6:.5 C6:.5 B5:1 G5:1 D5:1 | '
           'F5:.5 A5:.5 C6:1 B5:.5 D6:.5 G5:1 | C6:2 -:2'),
        B=('F G Em Am F G C C7',
           'A5:1 C6:1 F6:1 C6:1 | B5:1 D6:1 G6:1 D6:1 | '
           'E6:1.5 D6:.5 B5:1 G5:1 | C6:1 A5:1 E5:2 | '
           'F5:.5 A5:.5 C6:1 A5:.5 C6:.5 F6:1 | D6:1 B5:1 G5:1 B5:1 | '
           'C6:1 E6:1 G6:1 E6:1 | C6:2 -:2'),
        C=('Am F C G Am F G G7',
           'A5:.5 A5:.5 C6:1 E6:1 C6:1 | A5:1 F5:1 A5:1 C6:1 | '
           'G5:.5 G5:.5 C6:1 E6:1 G6:1 | D6:3 -:1 | '
           'E6:1 C6:.5 A5:.5 E5:1 A5:1 | F5:.5 A5:.5 C6:1 F6:2 | '
           'D6:1 B5:.5 D6:.5 G6:1 D6:1 | F6:1 D6:1 B5:1 G5:1')),
    # Feet in the sand while the sky turns pink.
    'song_sunset': dict(
        bpm=88, lead='flute', gain=.13, echo=.3,
        comp=('pluck', .085, 'bossa'), low='bounce', pads=.025,
        groove=dict(r='x..x..x...x..x..', h='x.x.x.x.x.x.x.x.'),
        form='ABAC',
        A=('Fmaj7 Em7 Dm7 G7 Cmaj7 Am7 Dm7/G7 C',
           'A5:1.5 C6:.5 E6:2 | D6:1 B5:1 G5:2 | F5:1 A5:1 C6:1 A5:1 | '
           'B5:3 -:1 | E5:1.5 G5:.5 B5:2 | A5:1 G5:.5 E5:.5 C5:2 | '
           'D5:1 F5:1 A5:1 G5:1 | E5:3 -:1'),
        B=('Am7 D7 Gmaj7 Em7 Am7 D7 G G7',
           'C6:1.5 B5:.5 A5:2 | F#5:1 A5:1 D6:2 | B5:1.5 A5:.5 G5:1 D5:1 | '
           'E5:3 -:1 | C6:1 E6:1 D6:1 C6:1 | A5:1 F#5:1 A5:2 | '
           'G5:2 B5:1 D6:1 | F6:2 -:2'),
        C=('Fmaj7 G Em7 Am7 Dm7 G7 C C',
           'E6:2 C6:1 A5:1 | D6:2 B5:1 G5:1 | G5:1 B5:1 D6:1 B5:1 | '
           'C6:3 -:1 | F5:1 A5:1 C6:1 D6:1 | B5:1.5 A5:.5 G5:1 F5:1 | '
           'E5:2 G5:2 | C5:3 -:1')),
    # Waking up slowly, the curtains already gold.
    'song_morning': dict(
        bpm=92, swing=.58, lead='piano', gain=.19, echo=.22,
        comp=('pluck', .08, 'strum'), low='two', pads=.03,
        groove=dict(o='x.x.x.x.x.x.x.x.', r='....x.......x...'),
        form='ABAC',
        A=('G Em C D G Em C/D G',
           'D5:.5 G5:.5 B5:1 A5:.5 G5:.5 D5:1 | E5:1 G5:1 B5:2 | '
           'C6:1 B5:.5 A5:.5 G5:1 E5:1 | F#5:1 A5:1 D5:2 | '
           'D5:.5 G5:.5 B5:1 D6:1 B5:1 | G5:1.5 E5:.5 B4:2 | '
           'C5:1 E5:1 F#5:1 A5:1 | G5:3 -:1'),
        B=('C D Bm Em C D G G7',
           'E5:1 G5:1 C6:2 | A5:1 F#5:1 D5:2 | F#5:1 B5:1 D6:1 B5:1 | '
           'G5:3 -:1 | E5:.5 G5:.5 C6:1 B5:1 G5:1 | '
           'A5:1 C6:.5 B5:.5 A5:1 F#5:1 | B5:2 G5:2 | F5:2 D5:2'),
        C=('Em C G D Em C D G',
           'B5:1.5 A5:.5 G5:2 | E5:1 G5:1 C6:2 | B5:1 A5:.5 G5:.5 D5:2 | '
           'A5:3 -:1 | B5:1 D6:1 B5:1 G5:1 | C6:1.5 B5:.5 A5:1 G5:1 | '
           'F#5:1 A5:1 C6:1 F#5:1 | G5:3 -:1')),
    # Auld Lang Syne, the old Scottish tune, five minutes of it: alone at the
    # piano, then friend after friend joins in, and at the end the clock is
    # past twelve and it is quiet again.
    'song_auld': dict(
        bpm=76, lead='piano', gain=.2, echo=.3,
        comp=('piano', .05, 'slow'), low='one', pads=.03, groove={},
        form='IABABMACABBAO',
        dress=[
            dict(lead='bell', gain=.11),
            dict(pads=.0),
            dict(pads=.045),
            dict(lead='flute', gain=.14, comp=('pluck', .085, 'strum'),
                 low='two'),
            dict(lead='flute', gain=.14, comp=('pluck', .085, 'strum'),
                 low='two', pads=.04, groove=dict(o='x.x.x.x.x.x.x.x.')),
            dict(lead='bell', gain=.12, comp=('rhodes', .045, 'slow'),
                 pads=.06),
            dict(lead='rhodes', gain=.19, comp=('pluck', .075, 'bossa'),
                 low='two', groove=dict(o='x.x.x.x.x.x.x.x.',
                                        r='....x.......x...')),
            dict(lead='rhodes', gain=.19, comp=('pluck', .08, 'strum'),
                 low='bounce', pads=.045,
                 groove=dict(k='x.......x.......', o='x.x.x.x.x.x.x.x.',
                             s='....x.......x...')),
            dict(higher=2, gain=.21, comp=('pluck', .09, 'strum'), low='bounce',
                 pads=.05, groove=dict(k='x.......x.......', s='....x.......x...',
                                       h='x.x.x.x.x.x.x.x.')),
            dict(higher=2, lead='flute', gain=.15, comp=('pluck', .09, 'strum'),
                 low='bounce', pads=.06, bells=.05,
                 groove=dict(k='x.....x.x.......', s='....x.......x...',
                             h='x.x.x.x.x.x.x.x.')),
            dict(higher=2, gain=.22, comp=('pluck', .1, 'strum'), low='walk',
                 pads=.07, bells=.06,
                 groove=dict(k='x.....x.x.....x.', c='....x.......x...',
                             h='x.x.x.x.x.x.x.x.')),
            dict(higher=2, lead='bell', gain=.13, pads=.05),
            dict(higher=2, pads=.05, comp=('bell', .03, 'slow')),
        ],
        I=('F Bb C7 F',
           'A5:2 C6:2 | D6:2 C6:1 A5:1 | G5:2 E5:1 G5:1 | F5:3 C5:1'),
        A=('F C7 F/F7 Bb F C7 Bb/C7 F',
           'F5:1.5 F5:.5 F5:1 A5:1 | G5:1.5 F5:.5 G5:1 A5:1 | '
           'F5:1.5 F5:.5 A5:1 C6:1 | D6:3 D6:1 | '
           'C6:1.5 A5:.5 A5:1 F5:1 | G5:1.5 F5:.5 G5:1 A5:.5 G5:.5 | '
           'F5:1.5 D5:.5 D5:1 C5:1 | F5:3 D6:1'),
        B=('F/Dm Gm/C7 F/Am Bb F/Dm Gm/C7 Bb/C7 F',
           'C6:1.5 A5:.5 A5:1 F5:1 | G5:1.5 F5:.5 G5:1 D6:1 | '
           'C6:1.5 A5:.5 A5:1 C6:1 | D6:3 F6:1 | '
           'C6:1.5 A5:.5 A5:1 F5:1 | G5:1.5 F5:.5 G5:1 A5:.5 G5:.5 | '
           'F5:1.5 D5:.5 D5:1 C5:1 | F5:3 C5:1'),
        # The same, but it leads up to a higher key.
        C=('F/Dm Gm/C7 F/Am Bb F/Dm Gm/C7 Bb/C7 F/D7',
           'C6:1.5 A5:.5 A5:1 F5:1 | G5:1.5 F5:.5 G5:1 D6:1 | '
           'C6:1.5 A5:.5 A5:1 C6:1 | D6:3 F6:1 | '
           'C6:1.5 A5:.5 A5:1 F5:1 | G5:1.5 F5:.5 G5:1 A5:.5 G5:.5 | '
           'F5:1.5 D5:.5 D5:1 C5:1 | F5:3 D5:1'),
        M=('Dm Bb F C7 Dm Bb Gm/C7 F',
           'F5:1 A5:1 D6:2 | C6:1 Bb5:1 F5:2 | A5:1 C6:1 F6:2 | E6:3 -:1 | '
           'D6:1.5 C6:.5 A5:2 | Bb5:1 A5:1 F5:2 | '
           'G5:1 Bb5:1 E5:1 G5:1 | F5:3 C5:1'),
        O=('F Bb/C7 F F',
           'C6:2 A5:2 | F5:1.5 D5:.5 C5:2 | F5:4 | -:4')),
    # --- the love story in the cinema, one for each kind of chapter ---
    #
    # A letter by a pink lamp.
    'moon_letter': dict(
        bpm=70, lead='piano', gain=.17, echo=.36,
        comp=('piano', .05, 'slow'), low='one', pads=.045, groove={},
        form='ABAC',
        A=('Dbmaj7 Ab Bbm7 Gb Dbmaj7 Ab Gb/Ab Db',
           'F5:1.5 Eb5:.5 Ab4:2 | C5:1 Eb5:1 Ab5:2 | '
           'F5:1.5 Db5:.5 Bb4:2 | -:1 Bb4:1 Db5:1 F5:1 | '
           'Ab5:1.5 F5:.5 C5:2 | Eb5:1 C5:1 Ab4:2 | '
           'Bb4:1 Db5:1 Eb5:1 C5:1 | Db5:3 -:1'),
        B=('Gb Ab Fm7 Bbm7 Gb Ab Db Db',
           'Bb5:2 Ab5:1 F5:1 | Eb5:1 F5:1 Ab5:2 | Ab5:1 G5:.5 F5:.5 C5:2 | '
           'Db5:1 F5:1 Bb5:2 | Bb5:1 Ab5:1 Gb5:1 Db5:1 | '
           'C5:1 Eb5:1 Gb5:2 | F5:3 -:1 | -:4'),
        C=('Bbm7 Gb Db Ab Bbm7 Gb Ab Ab7',
           'Db5:2 F5:2 | Db5:1 Bb4:1 Gb4:2 | Ab4:1 Db5:1 F5:2 | Eb5:3 -:1 | '
           'Db5:1 F5:1 Ab5:2 | Bb5:1.5 Ab5:.5 Gb5:2 | '
           'Eb5:1 Ab5:1 C6:2 | Bb5:1 Gb5:1 Eb5:1 C5:1')),
    # The school hall: small steps, a smile, a skipped beat.
    'moon_school': dict(
        bpm=106, lead='bell', gain=.15, echo=.24,
        comp=('pluck', .1, 'arp'), low='two', pads=.03,
        groove=dict(k='x.......x.......', r='....x.......x..x',
                    h='x.x.x.x.x.x.x.x.'),
        form='ABAC',
        A=('G Em C D G Em C/D G',
           'D5:1 G5:1.5 A5:.5 B5:1 | G5:1.5 E5:.5 B4:2 | '
           'E5:.5 G5:.5 C6:1 B5:1 G5:1 | A5:3 -:1 | '
           'D5:1 G5:1.5 A5:.5 D6:1 | B5:1.5 G5:.5 E5:2 | '
           'G5:1 E5:1 A5:1 F#5:1 | G5:3 -:1'),
        B=('C G D Em C G Am7 D',
           'E5:1 G5:1 E6:2 | D6:1 B5:1 G5:2 | F#5:1 A5:1 D6:1 A5:1 | '
           'B5:3 -:1 | C6:1 B5:1 G5:1 E5:1 | D5:1 G5:1 B5:2 | '
           'C6:1.5 A5:.5 E5:2 | F#5:1 A5:1 D5:2'),
        C=('Em Bm C G Em Bm C D',
           '-:1 E5:1 G5:1 B5:1 | F#5:3 -:1 | -:1 G5:1 C6:1 G5:1 | B5:3 -:1 | '
           '-:1 B5:1 E6:1 D6:1 | B5:2 F#5:2 | E5:1 G5:1 B5:1 C6:1 | '
           'A5:3 -:1')),
    # Two phones in the dark, and a drum that is nearly asleep.
    'moon_message': dict(
        bpm=84, swing=.56, lead='rhodes', gain=.19, echo=.32,
        comp=('bell', .026, 'arp'), low='bounce', pads=.03,
        groove=dict(k='x.........x.....', r='....x.......x...',
                    h='..x...x...x...x.'),
        form='ABAC',
        A=('Amaj7 F#m7 Dmaj7 E Amaj7 F#m7 Dmaj7/E A',
           '-:.5 C#5:.5 E5:1 G#5:2 | -:.5 A5:.5 G#5:1 E5:2 | '
           '-:.5 F#5:.5 A5:1 C#6:1 A5:1 | B5:3 -:1 | '
           '-:.5 C#5:.5 E5:1 B5:2 | -:.5 A5:.5 E5:1 C#5:2 | '
           'D5:1 F#5:1 E5:1 G#4:1 | A4:3 -:1'),
        B=('Dmaj7 E C#m7 F#m7 Bm7 E A A7',
           'A5:1.5 F#5:.5 D5:2 | G#5:1.5 E5:.5 B4:2 | '
           'E5:1 G#5:1 B5:1 G#5:1 | A5:3 -:1 | D5:1 F#5:1 B5:1 A5:1 | '
           'G#5:1 F#5:1 E5:2 | C#5:3 -:1 | -:4'),
        C=('F#m7 Dmaj7 A E F#m7 Dmaj7 E E',
           'C#6:2 A5:2 | F#5:1 A5:1 C#6:2 | B5:1 A5:1 E5:2 | G#5:3 -:1 | '
           'A5:1 C#6:1 E6:2 | C#6:1.5 A5:.5 F#5:2 | '
           'E5:1 G#5:1 B5:2 | E5:3 -:1')),
    # Hand in hand down the street, laughing: bright pink guitar pop.
    'moon_dates': dict(
        bpm=118, lead='marimba', gain=.22, echo=.18,
        comp=('pluck', .12, 'strum'), low='two', pads=.022,
        groove=dict(k='x.....x.x.......', c='....x.......x...',
                    h='x.x.x.x.x.x.x.xx'),
        form='ABACAB',
        A=('D A Bm G D A G D',
           'F#5:.5 F#5:.5 A5:1 D6:1 A5:1 | E5:.5 E5:.5 A5:1 C#6:2 | '
           'D6:1 B5:.5 F#5:1 B5:.5 A5:1 | G5:1 B5:1 D5:2 | '
           'F#5:.5 F#5:.5 A5:1 D6:1 E6:1 | C#6:1 A5:1 E5:2 | '
           'G5:.5 A5:.5 B5:1 G5:1 E5:1 | D5:3 -:1'),
        B=('G A Bm F#m G A D D7',
           'B5:1 D6:1.5 B5:.5 G5:1 | C#6:1 E6:1.5 C#6:.5 A5:1 | '
           'F#5:.5 B5:.5 D6:1 C#6:1 B5:1 | A5:3 -:1 | '
           'B5:.5 A5:.5 G5:1 B5:1 D6:1 | E6:1 C#6:1 A5:2 | '
           'F#5:1 A5:1 D6:2 | C6:1 A5:1 F#5:2'),
        C=('Em7 G D A Em7 G A A',
           'G5:1.5 B5:.5 E5:2 | B5:1 G5:1 D5:2 | F#5:1.5 A5:.5 D5:2 | '
           'E5:3 -:1 | G5:1 B5:1 E6:2 | D6:1 B5:1 G5:1 B5:1 | '
           'A5:1 C#6:1 E6:1 C#6:1 | A5:2 -:2')),
    # Caps in the air: a march that cannot stop smiling.
    'moon_caps': dict(
        bpm=124, lead='flute', gain=.12, echo=.22,
        comp=('piano', .06, 'off'), low='drive', pads=.04,
        groove=dict(k='x...x...x...x...', c='....x.......x...',
                    h='..x...x...x...x.'),
        form='ABAC',
        A=('Eb Bb Cm Ab Eb Bb Ab/Bb Eb',
           'G5:1.5 F5:.5 Eb5:1 Bb4:1 | D5:1 F5:1 Bb5:2 | '
           'G5:1 Eb5:1 C5:1 G5:1 | Ab5:3 -:1 | '
           'Bb5:1.5 G5:.5 Eb5:1 G5:1 | F5:1 D5:1 Bb4:2 | '
           'C5:1 Eb5:1 F5:1 D5:1 | Eb5:3 -:1'),
        B=('Ab Bb Gm Cm Ab Bb Eb Eb',
           'C6:2 Ab5:1 Eb5:1 | D6:2 Bb5:1 F5:1 | Bb5:1 G5:1 D5:2 | '
           'Eb5:1 G5:1 C6:2 | C6:1 Bb5:1 Ab5:1 C6:1 | '
           'D6:1 F6:1 D6:1 Bb5:1 | G5:3 -:1 | -:1 Bb5:1 G5:1 Eb5:1'),
        C=('Cm Ab Eb Bb Cm Ab Bb Bb7',
           'Eb5:1 G5:1 C6:2 | C6:1 Ab5:1 Eb5:2 | G5:1 Bb5:1 Eb6:2 | '
           'D6:3 -:1 | C6:1 G5:1 Eb5:1 G5:1 | Ab5:1 C6:1 Eb6:2 | '
           'D6:1.5 C6:.5 Bb5:2 | Ab5:1 F5:1 D5:2')),
    # The moon smiled: a slow waltz on an empty street.
    'moon_love': dict(
        bpm=84, beats=3, lead='piano', gain=.17, echo=.38,
        comp=('bell', .04, 'waltz'), low='one', pads=.06, groove={},
        form='ABAC',
        A=('F Am Bb F Dm Am Bb/C7 F F Am Bb F Gm C7 F F',
           'A5:2 G5:1 | E5:3 | D5:1 F5:1 Bb5:1 | A5:3 | '
           'F5:2 E5:1 | C5:2 E5:1 | D5:1.5 E5:1.5 | F5:3 | '
           'A5:2 C6:1 | E6:2 C6:1 | D6:1 Bb5:1 F5:1 | A5:3 | '
           'Bb5:1 G5:1 D5:1 | E5:1 G5:1 C6:1 | F5:3 | -:3'),
        B=('Bb C Am Dm Bb C F F7',
           'D6:2 Bb5:1 | C6:2 G5:1 | C6:1 A5:1 E5:1 | F5:3 | '
           'Bb5:1 D6:1 F6:1 | E6:2 C6:1 | A5:3 | -:1 C6:1 A5:1'),
        C=('Bb Bbm F Dm Gm C7 F F',
           'F5:1 Bb5:1 D6:1 | Db6:2 Bb5:1 | C6:2 A5:1 | F5:3 | '
           'D5:1 G5:1 Bb5:1 | A5:1 G5:1 E5:1 | F5:3 | -:3')),
    # Tired: rain, and very few notes.
    'moon_tired': dict(
        bpm=60, lead='piano', gain=.17, echo=.42, rain=.013,
        comp=('rhodes', .045, 'slow'), low='one', pads=.05, groove={},
        form='ABAC',
        A=('Bm G D A Bm G Em F#m',
           'F#5:2 D5:1 B4:1 | -:1 D5:1 B4:2 | F#5:2 E5:1 D5:1 | C#5:3 -:1 | '
           'F#5:2 B5:1 A5:1 | G5:1 F#5:1 D5:2 | E5:1 G5:1 F#5:1 E5:1 | '
           'C#5:3 -:1'),
        B=('G D A Bm G D Em A',
           'B5:2 A5:1 G5:1 | F#5:3 -:1 | E5:1 A5:1 C#6:2 | B5:3 -:1 | '
           'B5:1 A5:1 G5:1 D5:1 | F#5:2 A5:2 | G5:1 F#5:1 E5:1 B4:1 | '
           'C#5:2 E5:2'),
        C=('Em Bm G A Em Bm G/A D',
           'G5:2 E5:2 | D5:1 F#5:1 B5:2 | A5:1 G5:1 D5:2 | E5:3 -:1 | '
           'G5:1 B5:1 E6:2 | D6:1 B5:1 F#5:2 | G5:1 B4:1 C#5:1 E5:1 | '
           'D5:3 -:1')),
    # The walk to where the ride waits, as slow as it can be walked.
    'moon_ride': dict(
        bpm=76, swing=.58, lead='pluck', gain=.3, echo=.34,
        comp=('rhodes', .05, 'stab'), low='walk', pads=.03,
        groove=dict(k='x.......x.......', r='....x.......x...',
                    h='x...x...x...x...'),
        form='ABAC',
        A=('C G Am F C G F/G C',
           'E5:1 G5:1 C5:2 | D5:1 G5:1 B4:2 | C5:1 E5:1 A5:1.5 G5:.5 | '
           'F5:1 E5:1 C5:2 | E5:1 G5:1 C6:2 | B5:1 G5:1 D5:2 | '
           'A4:1 C5:1 D5:1 B4:1 | C5:3 -:1'),
        B=('F G Em Am F Fm C G7',
           'A5:1.5 G5:.5 F5:2 | B5:1.5 A5:.5 G5:2 | G5:1 E5:1 B4:2 | '
           'C5:1 E5:1 A5:2 | A5:1 C6:1 A5:1 F5:1 | Ab5:1 C6:1 Ab5:1 F5:1 | '
           'G5:2 E5:2 | D5:1 F5:1 B4:2'),
        C=('Am Em F C Dm7 Am F G',
           'C5:2 E5:2 | B4:1 E5:1 G5:2 | A5:1 G5:1 F5:1 A4:1 | G4:3 -:1 | '
           'D5:1 F5:1 A5:2 | C6:1 A5:1 E5:2 | F5:1 E5:1 C5:1 A4:1 | '
           'B4:1 D5:1 G5:2')),
    # 2026: the whole city out walking, and one face in it.
    'moon_crowd': dict(
        bpm=96, lead='bell', gain=.13, echo=.32,
        comp=('piano', .045, 'arp'), low='drive', pads=.055,
        groove=dict(k='x.......x.......', h='x.x.x.x.x.x.x.x.',
                    r='......x.......x.'),
        form='ABAC',
        A=('Am F C G Am F C/G C',
           'E5:1.5 D5:.5 C5:1 A4:1 | C5:1 F5:1 A5:2 | '
           'G5:1.5 E5:.5 C5:1 E5:1 | D5:3 -:1 | '
           'E5:1 A5:1 C6:1 B5:1 | A5:1 F5:1 C5:2 | '
           'E5:1 G5:1 D5:1 B4:1 | C5:3 -:1'),
        B=('F G Am Em F G C C',
           'A5:1 C6:1 F6:2 | D6:1 B5:1 G5:2 | C6:1 E6:1 C6:1 A5:1 | '
           'B5:3 -:1 | A5:1 C6:1 F6:1 E6:1 | D6:1 G6:1 D6:2 | '
           'E6:3 -:1 | -:1 G5:1 C6:1 E6:1'),
        C=('F Fm C Am F G Am G',
           'A5:2 C6:2 | Ab5:2 F5:2 | G5:1 C6:1 E6:2 | C6:3 -:1 | '
           'A5:1 F5:1 C6:1 A5:1 | B5:1 G5:1 D6:2 | '
           'E6:1.5 D6:.5 C6:2 | B5:1 D6:1 G5:2')),
    # The last minute: a heart, and strings that hold their breath.
    'moon_heart': dict(
        bpm=92, lead='bell', gain=.07, echo=.3,
        comp=('pad', .03, 'slow'), low='drive', pads=.09,
        groove=dict(k='x.x.....x.x.....'),
        form='AB',
        A=('Am Am F F Dm Dm E E',
           'A5:1 -:3 | -:4 | A5:1 -:3 | -:4 | '
           'A5:1 D6:1 -:2 | -:4 | B5:1 E6:1 -:2 | -:4'),
        B=('F F G G Am Am E E7',
           'C6:1 F6:1 -:2 | C6:1 -:3 | D6:1 G6:1 -:2 | D6:1 -:3 | '
           'E6:1 A6:1 -:2 | E6:1 C6:1 -:2 | E6:1 B5:1 E6:1 B5:1 | '
           'E6:.5 E6:.5 E6:.5 E6:.5 E6:.5 E6:.5 E6:.5 E6:.5')),
}


def bars_of(tune, beats):
    out = []
    for text in tune.split('|'):
        at, notes = 0.0, []
        for word in text.split():
            name, long = word.split(':')
            if name != '-':
                notes.append((at, note(name), float(long)))
            at += float(long)
        assert abs(at - beats) < 1e-6, f'{at} beats in "{text.strip()}"'
        out.append(notes)
    return out


def compose(name):
    song = SONGS[name]
    beats = song.get('beats', 4)
    beat = 60 / song['bpm']
    swing = song.get('swing', .5)
    parts = {}
    dress = song.get('dress', [{}] * len(song['form']))
    assert len(dress) == len(song['form']), name
    for p in set(song['form']):
        chords = [[chord(c) for c in bar.split('/')] for bar in song[p][0].split()]
        tune = bars_of(song[p][1], beats)
        assert len(chords) == len(tune), f'{name} {p}: {len(chords)} {len(tune)}'
        parts[p] = list(zip(chords, tune))
    plan = [({**song, **look}, p, *bar)
            for p, look in zip(song['form'], dress) for bar in parts[p]]
    size = round(len(plan) * beats * beat * SR)
    rng = np.random.default_rng(len(name))
    left, right = np.zeros(size), np.zeros(size)
    cache = {}

    def put(at, sound, gain, pan=0.0):
        # Past the end comes round to the start: that is what makes it seamless.
        i = np.arange(len(sound)) + round(at * SR)
        i %= size
        np.add.at(left, i, sound * gain * np.sqrt(1 - pan))
        np.add.at(right, i, sound * gain * np.sqrt(1 + pan))

    def play(at, voice, midi, long, gain, pan=0.0):
        key = (voice, midi, round(long, 4))
        if key not in cache:
            cache[key] = VOICES[voice](hz(midi), long)
        put(at, cache[key], gain, pan)

    def when(b):
        """Beats to seconds, with the off beats leaning back."""
        whole, part = divmod(b, 1)
        late = part * 2 * swing if part <= .5 else swing + (part - .5) * 2 * (1 - swing)
        return (whole + late) * beat

    for n, (look, part, chords, tune) in enumerate(plan):
        voice, level, style = look['comp']
        higher = look.get('higher', 0)
        chords = [((root + higher) % 12, kind) for root, kind in chords]
        start = n * beats * beat
        quiet = n < 2
        share = beats / len(chords)
        for c, (root, kind) in enumerate(chords):
            at = c * share
            low = 36 + root if root < 8 else 24 + root
            tones = sorted(52 + (root + k - 52) % 12 for k in kind)
            if look['pads']:
                for j, k in enumerate(tones):
                    play(start + at * beat, 'pad', k, share * beat,
                         look['pads'], (-.5, .5, -.2, .3)[j % 4])
            # The chords.
            if style == 'stab':
                hits = [(0, 1.6), (2.5, .5)] if share > 2 else [(0, 1.4)]
                for b, long in hits:
                    for j, k in enumerate(tones):
                        play(start + when(at + b) + j * .008, voice, k,
                             long * beat, level, -.2)
            elif style == 'strum':
                for b in np.arange(0, share, .5):
                    up = b % 1 > 0
                    if b % 2 == .5:
                        continue
                    for j, k in enumerate(tones[::-1] if up else tones):
                        play(start + when(at + b) + j * .013, voice, k,
                             .45 * beat, level * (.6 if up else 1), -.3)
            elif style == 'off':
                for b in np.arange(.5, share, 1):
                    for j, k in enumerate(tones):
                        play(start + when(at + b) + j * .006, voice, k,
                             .35 * beat, level, .3)
            elif style == 'bossa':
                for b in (0, 1.5, 3) if share > 2 else (0, 1.5):
                    for j, k in enumerate(tones):
                        play(start + when(at + b) + j * .007, voice, k,
                             .8 * beat, level, .25)
            elif style == 'slow':  # one tone after another
                for q in range(int(share)):
                    play(start + (at + q) * beat, voice,
                         tones[(0, 2, 1, 3)[q % 4] % len(tones)] + 12,
                         1, level, (-.4, .4)[q % 2])
            elif style == 'waltz':
                for b in range(int(share) if share >= 1 else 1):
                    if b or share < 3:
                        for j, k in enumerate(tones):
                            play(start + (at + b) * beat + j * .012, voice, k,
                                 .8 * beat, level * (.8 if b == 2 else 1), -.25)
            elif style == 'arp':
                for q in range(int(share * 4)):
                    k = tones[(0, 1, 2, 1)[q % 4] % len(tones)] + 12
                    play(start + (at + q / 4) * beat, voice, k, .2 * beat,
                         level * (1.3 if q % 4 == 0 else 1),
                         .45 if q % 2 else -.45)
            # The bass.
            fifth = low + 7
            line = {
                'walk': [(0, low, 1.4), (1.5, low, .4), (2, fifth, .9),
                         (3, low + 12, .8)],
                'two': [(0, low, .9), (2, fifth if fifth < 48 else low, .9)],
                'bounce': [(0, low, 1.2), (1.5, low, .4), (2.5, fifth, .9)],
                'one': [(0, low, 1.6)],
                'drive': [(b / 2, low + (12 if b % 4 == 3 else 0), .4)
                          for b in range(8)],
            }[look['low']]
            for b, k, long in line:
                if b < share:
                    play(start + when(at + b), 'bass', k,
                         min(long, share - b) * beat, .17)
        for b, k, long in tune:
            soft = rng.uniform(.88, 1.04) * (1 if b % 2 == 0 else .9)
            play(start + when(b), look['lead'], k + higher, long * beat * .95,
                 look['gain'] * soft, .12)
            bells = look.get('bells', .02 if part == 'B' and look['lead']
                             not in ('bell', 'flute') else 0)
            if bells:
                play(start + when(b), 'bell', k + higher + 12, 1, bells, -.3)
        for kind, steps in look['groove'].items():
            if quiet and kind in 'ksc':
                continue
            for q, hit in enumerate(steps):
                if hit == 'x':
                    loud = {'k': .34, 's': .13, 'c': .13, 'h': .1, 'o': .09,
                            'r': .1}[kind]
                    accent = 1 if q % 4 == 0 else .7
                    put(start + when(q / 4), drum(kind, rng),
                        loud * (accent if kind in 'ho' else 1)
                        * rng.uniform(.9, 1.05),
                        {'h': .25, 'o': -.25, 'r': .35}.get(kind, 0))
    if song.get('rain'):
        # Rain on the window: soft noise with a drop here and there.
        for side in (left, right):
            hiss = np.convolve(rng.standard_normal(size), np.ones(9) / 9, 'same')
            side += hiss * song['rain']
            for i in rng.integers(0, size - 900, size // 4000):
                n = np.arange(900) / SR
                side[i:i + 900] += np.sin(
                    2 * np.pi * rng.uniform(1800, 4200) * n) * np.exp(
                    -n * 420) * song['rain'] * rng.uniform(.2, 1)
    # A small hall and one echo, both going round the loop.
    x = np.stack([left, right])
    wet = np.zeros_like(x)
    for ms, g in ((31, .2), (47, .17), (71, .14), (113, .11), (179, .08),
                  (263, .05)):
        wet += np.roll(x[::-1], int(SR * ms / 1000), axis=1) * g
    wet += np.roll(x[::-1], int(.75 * beat * SR), axis=1) * song['echo'] * .6
    x = x + wet
    return x - x.mean(axis=1, keepdims=True)


def loudness(path):
    said = subprocess.run(
        ['ffmpeg', '-hide_banner', '-nostats', '-i', str(path), '-af',
         f'loudnorm=I={LOUDNESS}:TP=-2:print_format=json', '-f', 'null', '-'],
        capture_output=True, text=True, check=True).stderr
    said = said[said.rindex('{'):said.rindex('}') + 1]
    return float(json.loads(said)['input_i'])


def write(name, out):
    x = compose(name)
    x = np.tanh(x / np.abs(x).max() * 1.2)
    raw = out / f'{name}.wav'

    def dump(y):
        with wave.open(str(raw), 'wb') as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes((y.T * 32767).astype('<i2').tobytes())

    dump(x * .7)
    gain = .7 * 10 ** ((LOUDNESS - loudness(raw)) / 20)
    assert np.abs(x).max() * gain < .9, name
    dump(x * gain)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(raw),
                    '-c:a', 'libvorbis', '-q:a', '3', str(out / f'{name}.ogg')],
                   check=True)
    raw.unlink()
    return name, round(x.shape[1] / SR, 1), (out / f'{name}.ogg').stat().st_size // 1024


if __name__ == '__main__':
    folder = Path(sys.argv[1])
    wanted = [n for n in SONGS if n.startswith(tuple(sys.argv[2:] or ['song_']))]
    with ProcessPoolExecutor(3) as pool:
        for made in pool.map(write, wanted, [folder] * len(wanted)):
            print(*made)
