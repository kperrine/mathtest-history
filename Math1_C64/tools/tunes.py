"""The IBM version's PLAY tunes and SOUND effects as MATHLIB's note table.

GW-BASIC's PLAY, as the four tunes use it: tempo 120 (a quarter note is half
a second), notes A-G with - for flat, a length after a note (1/n of a whole
note), O and < > for octaves (octave 3 starts at middle C), MN (a note
sounds 7/8 of its length), ML (all of it), MS (3/4), and MF/MB (the program
waits for the tune, or goes on while it plays). SOUND F,D is a tone of F
hertz for D clock ticks (18.2 a second).

The table (copied by MATHLIB to TUNES, $8600):
  8 bytes   first note of entries 1-8 (note numbers count from 0)
  8 bytes   end of each entry (the number of the note after its last)
  8 bytes   1 if the program waits for the entry (MF), 0 if not (MB)
  8 bytes   voice 1's waveform for the entry, gate off ($40 pulse, $10
            triangle; $04 adds ring modulation by voice 3)
  8 bytes   its attack/decay, then 8 its sustain/release
  8 bytes   voice 3's frequency (high byte) for ring modulation, 0 if none
  8 bytes   voice 2's waveform, gate off, to play along with voice 1 at its
            pitch and envelope (0: voice 2 rests, left to the click)
  8 bytes   the decay (attack/decay byte) from the knee on, then 8 the time
            from a fresh gate to the knee in 1/300 second (0: no knee)
  notes     8 bytes each: SID frequency for PAL (lo, hi), for NTSC (lo, hi),
            time on, then time off, in 1/300 second (lo, hi each)
Entries 1-4 are the tunes (GOSUB 60), 5-8 the effects (GOSUB 50, SE 1-4).
"""

import re

TUNES = [
    "mfo2mnc4d14e-6c4",                       # 1: new game (1120)
    "mbmlo3c16d16e16g6e16g8",                 # 2, 3: a hit (1760, 1765)
    "mbmlo3c8<b16>c8e8d<b8>c8",
    "o3mfml<g8>c4<g8>c4d4g2msf8e8d8c8c4",     # 4: the goal (3060)
]
EFFECTS = [(700, 5), (37, 14), (37, 4), (37, 8)]  # SE 1-4: 1440, 1345, 1605, 1630

# Voices: (waveform, attack/decay, sustain/release, ring partner, voice 2's
# waveform, the decay after the knee, seconds from a fresh gate to the knee).
#
# The PC speaker's square wave is a 50% pulse. It strikes at full volume at
# once and then, by request, falls to two-thirds (sustain 10 of 15) over
# about 2/3 second. No one SID decay rate takes that long for that third
# (from the envelope's 255 to 170, steps all in its straight part: rate 12
# takes 0.34 s, 13 takes 1.01 s), so it falls at 12 until a knee at 0.15 s
# and then at 13: 0.69 s to two-thirds on PAL, 0.67 on NTSC. The knee goes
# from the faster rate to the slower so the SID's envelope counter never
# has to wrap. Release is the fastest, as before.
SPEAKER = (0x40, 0x0C, 0xA0, 0, 0, 0x0D, 0.15)
# "Correct!" (SOUND 700,5) is a ding instead of a beep, by request: a bell,
# voice 1's triangle ring-modulated by voice 3, which puts in the clashing
# overtones of struck metal. It began as $8200 (1954 Hz on PAL) against
# $1E00 and went up an octave, by request; 3908 Hz is past the SID's top on
# PAL ($FFFF, 3848 Hz), so it's 3848, 27 cents flat of the octave, against
# $3B00 (887 Hz on PAL, 921 on NTSC), keeping the old ratio of about 4.3.
# Struck at once and ringing out: decay and release of 750 ms, past the
# quarter second the program waits for it. (Ring modulation needs only voice
# 3's oscillator, not its sound or gate.) Louder, by request (1.5 times): the
# SID's volume is already full, and ring modulation can't be doubled on
# another voice (voice 1 takes it from voice 3, 2 from 1, 3 from 2, so a
# second bell would need a third modulator), so voice 2 plays a plain
# triangle at the same pitch and envelope. Its tone shares no frequency with
# the bell's (ring modulation leaves out the 3848 Hz itself), so the two add
# in power every time: about 1.4 times the loudness.
DING_HZ = 3848
DING = (0x14, 0x09, 0x09, 0x3B, 0x10, 0x09, 0)

# Tune 1 by way of Mathtest 3.0 (Version 1.1, an experiment by request):
# 3.0's "Prepare for the TEST!" (databank1) faked a chord on the PC speaker
# by swapping two notes every 1/291 * 8 second, a pair 4 times over, 15
# pairs. Repeated pairs run on alike, so they're merged: (bass Hz, treble
# Hz, pairs, each 8 notes or 66/300 second). MATHLIB plays them on two
# voices in turn, a frame each, so each note's release sounds under the
# next.
TRILL = [(130, 261, 2), (130, 293, 1), (116, 311, 2), (116, 261, 2),
         (103, 369, 4), (98, 392, 4)]

PAL_CLOCK = 985248
NTSC_CLOCK = 1022727
SEMITONE = {"c": -9, "d": -7, "e": -5, "f": -4, "g": -2, "a": 0, "b": 2}


def parse(play):
    """PLAY string -> (wait, [(hertz, seconds on, seconds off)])."""
    octave, length, style, wait = 4, 4, 7 / 8, True
    notes = []
    i, s = 0, play.lower()
    while i < len(s):
        c = s[i]
        i += 1
        if c == "m":
            m = s[i]
            i += 1
            if m in "nls":
                style = {"n": 7 / 8, "l": 1.0, "s": 3 / 4}[m]
            elif m in "fb":
                wait = m == "f"
            else:
                raise ValueError(f"unknown M{m} in {play}")
            continue
        number = re.match(r"\d*", s[i:]).group()
        if c in "<>":
            octave += 1 if c == ">" else -1
        elif c == "o":
            octave = int(number)
            i += len(number)
        elif c == "l":
            length = int(number)
            i += len(number)
        elif c in SEMITONE:
            half = SEMITONE[c]
            if i < len(s) and s[i] in "-+#":
                half += -1 if s[i] == "-" else 1
                i += 1
            number = re.match(r"\d*", s[i:]).group()
            i += len(number)
            n = int(number) if number else length
            hertz = 440 * 2 ** ((octave - 3) + half / 12)
            seconds = 2.0 / n  # a whole note is 4 beats at tempo 120
            notes.append((hertz, seconds * style, seconds * (1 - style)))
        else:
            raise ValueError(f"unknown {c!r} in {play}")
    return wait, notes


def sid(hertz, clock):
    value = round(hertz * 16777216 / clock)
    if not 0 < value < 65536:
        raise ValueError(f"{hertz} Hz is out of the SID's range")
    return value


def ticks(seconds):
    return round(seconds * 300)


def table():
    """The bytes of the note table, and a summary of each entry for the build."""
    entries = [parse(p) + (SPEAKER,) for p in TUNES]
    for n, (f, d) in enumerate(EFFECTS):
        voice = DING if n == 0 else SPEAKER
        hertz = DING_HZ if n == 0 else f
        entries.append((True, [(hertz, d / 18.2, 0.0)], voice))
    starts, ends, waits, body, summary = [], [], [], bytearray(), []
    voices = []
    for wait, notes, voice in entries:
        voices.append(voice)
        starts.append(len(body) // 8)
        for hertz, on, off in notes:
            for value in (sid(hertz, PAL_CLOCK), sid(hertz, NTSC_CLOCK), ticks(on), ticks(off)):
                body += value.to_bytes(2, "little")
        ends.append(len(body) // 8)
        waits.append(1 if wait else 0)
        summary.append((len(notes), sum(on + off for _, on, off in notes), wait))
    if len(body) > 256:
        raise ValueError("the note table is over 256 bytes")
    header = starts + ends + waits
    for i in range(6):
        header += [v[i] for v in voices]
    header += [ticks(v[6]) for v in voices]
    return bytes(header) + bytes(body), summary


def trill():
    """The bytes of the trill table (mathlib.s TRDAT): the number of
    segments, each one's length in pairs, then from byte 16 each one's bass
    and treble frequencies, PAL then NTSC."""
    if len(TRILL) > 15:
        raise ValueError("over 15 trill segments")
    out = bytearray([len(TRILL)] + [n for _, _, n in TRILL]).ljust(16, b"\0")
    for low, high, _ in TRILL:
        for hertz in (low, high):
            for clock in (PAL_CLOCK, NTSC_CLOCK):
                out += sid(hertz, clock).to_bytes(2, "little")
    # stored A PAL, A NTSC, B PAL, B NTSC
    return bytes(out)


if __name__ == "__main__":
    for play in TUNES:
        wait, notes = parse(play)
        print(play, "waits" if wait else "background")
        for hertz, on, off in notes:
            print(f"   {hertz:7.2f} Hz  on {on:.3f} s  off {off:.3f} s")
