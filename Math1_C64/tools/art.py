"""The line art of each screen, drawn from MATH.BAS's own LINE commands and
cut into C64 characters for charset A.

Each screen is a list of steps, in the order the IBM drew them. A step is
replayed on a 320x200 model of the IBM screen (colors 0-3), then every
8x8 cell it changed becomes a character:

- black only: code 0, the space;
- black and one color: a hi-res character in that color, so a 1-pixel line
  keeps its exact place;
- two or more colors: a multicolor character (patterns: green 01, white 10,
  red 11; color RAM 10). Each pair of pixels becomes one double-wide pixel;
  where the pair differs, the rarer color in the cell wins (a thin line over
  a fill), then white, red, green.

Identical characters share one code. MATHLIB's art routine replays a step
as runs of cells, across a row or down a column (see encode()).
"""

FONT_CODES = 95          # codes 0-94: ASCII 32-126
SOLID = 95               # hi-res $FF: solid blocks, colored by color RAM
FIRST_ART = 96

C64_HIRES = {1: 5, 2: 2, 3: 1}      # IBM color -> C64 color RAM, hi-res cell
MC_PATTERN = {0: 0, 1: 1, 3: 2, 2: 3}  # IBM color -> multicolor bit pair
MC_COLOR = 8 | 2         # multicolor cell, pattern 11 red
PRIORITY = {3: 3, 2: 2, 1: 1, 0: 0}  # white, red, green, black

# The MATHTEST logo, lines 190-270, drawn at y 2-13 (title and demo).
LOGO = [
    [(96, 13), (100, 2), (103, 9), (106, 2), (110, 13)],
    [(113, 13), (119, 2), (125, 13)], [(116, 7), (122, 7)],
    [(135, 13), (135, 2)], [(130, 2), (140, 2)],
    [(145, 2), (145, 13)], [(156, 2), (156, 13)], [(145, 7), (156, 7)],
    [(162, 2), (172, 2)], [(167, 13), (167, 2)],
    [(187, 2), (177, 2), (177, 13), (187, 13)], [(177, 7), (185, 7)],
    [(205, 4), (202, 2), (196, 2), (193, 4), (196, 7), (202, 7), (205, 10),
     (202, 13), (196, 13), (193, 11)],
    [(210, 2), (220, 2)], [(215, 2), (215, 13)],
]


# Drawing commands: ("line", points, color), ("box", x1, y1, x2, y2, color),
# ("fill", x1, y1, x2, y2, color), ("thick", x1, y1, x2, y2) for GOSUB 740
# (black inside an 8-pixel red border), ("logo", dy).

def logo(dy=0, put=False):
    """The logo's lines, dy pixels down, each drawn again a pixel to the
    right so its strokes are two pixels wide. put: as PUT ... LG,PSET drew it,
    over the black of its GET rectangle (95,2)-(223,13), which cuts a gap
    in any border it lands on."""
    cmds = [("fill", 95, 2 + dy, 223, 13 + dy, 0)] if put else []
    for sx in (0, 1):   # drawn twice, the second a pixel right: double-wide
        cmds += [("line", [(x + sx, y + dy) for x, y in pts], 3) for pts in LOGO]
    return cmds


def thick(x1, y1, x2, y2):
    """GOSUB 740: black box with eight nested red outlines."""
    cmds = [("fill", x1, y1, x2, y2, 0)]
    for i in range(8):
        cmds.append(("box", x1 + i, y1 + i, x2 - i, y2 - i, 2))
    return cmds


# Screens and their steps. Coordinates are MATH.BAS's, except where noted
# "snapped": moved a pixel or so onto the 8-pixel grid (README.md, "The screen").
SCREENS = {
    "TITLE": [  # 150-180, 190-270, 390
        [("fill", 0, 0, 79, 15, 1), ("fill", 239, 0, 319, 15, 1),
         ("fill", 79, 0, 87, 7, 1), ("fill", 231, 0, 239, 7, 1),
         ("fill", 311, 15, 319, 199, 1), ("fill", 0, 15, 7, 199, 1),
         ("fill", 7, 175, 311, 180, 1), ("fill", 7, 194, 311, 199, 1)]
        + logo() + [("line", [(63, 136), (255, 136)], 1)],  # pad: green (1.1)
    ],
    "OPTIONS": [
        # 640-830. Boxes from GOSUB 740 snapped: (87,0) to (88,0),
        # (47,47) to (48,48). The red outline (650) and the black below it
        # (830) come down a pixel, from y=190 to 191, to meet the bottom of
        # the level box (1020, snapped the same way). Logo snapped from y=9
        # to y=10, to share the title's characters.
        [("fill", 0, 0, 319, 199, 1), ("box", 0, 0, 319, 191, 2),
         ("box", 30, 6, 64, 40, 3), ("box", 254, 6, 288, 40, 3),
         ("fill", 31, 7, 63, 39, 0), ("fill", 255, 7, 287, 39, 0)]
        + thick(88, 0, 231, 39) + logo(8, put=True)
        + [("line", [(97, 27), (221, 27)], 3)]
        + thick(48, 48, 279, 87) + [("fill", 0, 192, 319, 199, 0)],
        [("fill", 256, 64, 262, 70, 3)],   # 860: sound? marker
        [("fill", 256, 64, 262, 70, 0)],   # 900
        thick(8, 96, 311, 135),            # 930, snapped from (7,95)
        [("fill", 288, 112, 294, 118, 3)], # 950: M/D marker
        [("fill", 288, 112, 294, 118, 0)], # 990
        thick(64, 144, 255, 191)           # 1020, snapped from (63,143)-(255,190)
        + [("line", [(168, 162), (244, 162)], 3),
           ("line", [(168, 164), (244, 164)], 3)],  # 1050
        [("fill", 232, 168, 238, 174, 3)], # 1060: F/S marker
    ],
    "QUESTION": [  # 1190-1210; the demo's game frame (4260-4280) too
        [("box", 0, 0, 319, 199, 3), ("box", 1, 1, 318, 198, 3),
         ("box", 6, 6, 313, 193, 2)],
    ],
    "GROUND": [  # 1470, 4470
        [("fill", 0, 184, 319, 199, 1)],
    ],
    "PASSED": [  # 1770
        [("box", 0, 0, 319, 199, 2), ("box", 2, 2, 317, 197, 1)],
    ],
    "GOAL": [  # 3040-3050. The inner box cycles through $D023 (3150)
        [("fill", 0, 0, 319, 199, 2), ("fill", 5, 5, 314, 194, 0),
         ("box", 6, 6, 313, 193, 1), ("box", 7, 7, 312, 192, 3)],
    ],
    "DEMO": [  # 4010-4050
        [("box", 0, 0, 319, 199, 2), ("box", 2, 2, 317, 197, 1),
         ("box", 4, 4, 315, 195, 3)] + logo(put=True)
        + [("line", [(16, 24), (118, 24)], 3)],
    ],
    "QUIT": [  # 8010-8030
        [("fill", 0, 0, 319, 199, 2), ("fill", 7, 7, 312, 192, 1),
         ("fill", 8, 8, 311, 191, 0), ("line", [(15, 24), (47, 24)], 3)],
    ],
}


class Canvas:
    """The IBM's 320x200 CGA screen, colors 0-3."""

    def __init__(self):
        self.px = [[0] * 320 for _ in range(200)]

    def plot(self, x, y, c):
        if 0 <= x < 320 and 0 <= y < 200:
            self.px[y][x] = c

    def line(self, x0, y0, x1, y1, c):
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            self.plot(x0, y0, c)
            if (x0, y0) == (x1, y1):
                return
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def run(self, cmd):
        kind = cmd[0]
        if kind == "line":
            pts, c = cmd[1], cmd[2]
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                self.line(x0, y0, x1, y1, c)
        elif kind == "box":
            _, x1, y1, x2, y2, c = cmd
            for a, b in (((x1, y1), (x2, y1)), ((x2, y1), (x2, y2)),
                         ((x2, y2), (x1, y2)), ((x1, y2), (x1, y1))):
                self.line(*a, *b, c)
        elif kind == "fill":
            _, x1, y1, x2, y2, c = cmd
            for y in range(max(y1, 0), min(y2, 199) + 1):
                for x in range(max(x1, 0), min(x2, 319) + 1):
                    self.px[y][x] = c
        else:
            raise ValueError(kind)

    def cell(self, row, col):
        return tuple(tuple(self.px[row * 8 + r][col * 8:col * 8 + 8]) for r in range(8))


def cell_glyph(pixels):
    """(mode, 8 glyph bytes, color RAM) for an 8x8 cell of IBM colors."""
    colors = {c for row in pixels for c in row} - {0}
    if not colors:
        return "space", None, None
    if len(colors) == 1:
        (c,) = colors
        glyph = bytes(sum(0x80 >> x for x in range(8) if row[x]) for row in pixels)
        return "hires", glyph, C64_HIRES[c]
    count = {c: sum(row.count(c) for row in pixels) for c in colors}
    glyph = bytearray()
    for row in pixels:
        byte = 0
        for f in range(4):
            a, b = row[2 * f], row[2 * f + 1]
            if a == b or not b:
                pick = a
            elif not a:
                pick = b
            else:
                pick = min((a, b), key=lambda c: (count[c], -PRIORITY[c]))
            byte |= MC_PATTERN[pick] << (6 - 2 * f)
        glyph.append(byte)
    return "multi", bytes(glyph), MC_COLOR


def build(font):
    """Make charset A and the art steps. font: 8 * 95 bytes for codes 0-94.
    Returns (charset bytes, {screen: [step numbers]}, [steps]), where each
    step is a list of runs (offset, length, code, color)."""
    codes = {}
    charset = bytearray(2048)
    charset[:len(font)] = font
    charset[SOLID * 8:SOLID * 8 + 8] = b"\xFF" * 8
    for code in range(FONT_CODES):
        codes.setdefault(("hires", bytes(font[code * 8:code * 8 + 8])), code)
    codes[("hires", b"\xFF" * 8)] = SOLID
    next_code = FIRST_ART

    screens, steps = {}, []
    for name, screen_steps in SCREENS.items():
        canvas = Canvas()
        screens[name] = []
        for step in screen_steps:
            before = [[canvas.cell(r, c) for c in range(40)] for r in range(25)]
            for cmd in step:
                canvas.run(cmd)
            cells = []
            for r in range(25):
                for c in range(40):
                    now = canvas.cell(r, c)
                    if now == before[r][c]:
                        continue
                    mode, glyph, color = cell_glyph(now)
                    if mode == "space":
                        code, color = 0, 1
                    else:
                        code = codes.get((mode, glyph))
                        if code is None:
                            code = codes[(mode, glyph)] = next_code
                            if next_code > 255:
                                raise SystemExit("charset A is full")
                            charset[code * 8:code * 8 + 8] = glyph
                            next_code += 1
                    cells.append((r * 40 + c, code, color))
            screens[name].append(len(steps))
            steps.append(runs_of(cells))
    return bytes(charset), screens, steps, next_code


def runs_of(cells):
    """Cover a step's cells with runs of one code and color: across a row
    where it can (screen memory runs on from one row to the next), else
    down a column (the sides of a border). Returns [(offset, length,
    vertical, code, color)]."""
    left = {off: (code, color) for off, code, color in cells}
    runs = []
    for off in sorted(left):
        if off not in left:
            continue
        value = left.pop(off)
        length = 1
        while length < 127 and left.get(off + length) == value:
            del left[off + length]
            length += 1
        vertical = False
        if length == 1:
            while length < 25 and left.get(off + 40 * length) == value:
                del left[off + 40 * length]
                length += 1
            vertical = length > 1
        runs.append((off, length, vertical) + value)
    return runs


def encode(steps):
    """Steps as MATHLIB reads them: a table of 2-byte offsets (from the start
    of the data) to each step, then the steps, each a list of 5-byte runs
    ending with $80: offset high (0-3, plus $40 for a run down a column),
    offset low, length (1-127), code, color RAM."""
    table = bytearray()
    body = bytearray()
    base = 2 * len(steps)
    for runs in steps:
        table += (base + len(body)).to_bytes(2, "little")
        for off, length, vertical, code, color in runs:
            body += bytes([off >> 8 | (0x40 if vertical else 0), off & 0xFF, length, code, color])
        body.append(0x80)
    return bytes(table + body)
