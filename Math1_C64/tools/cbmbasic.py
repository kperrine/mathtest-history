"""Tokenize Commodore BASIC V2 (C64) text into the in-memory/PRG format.

Source is ASCII. Outside quotes, write keywords and variable names in
uppercase: ASCII A-Z are the C64's unshifted letters, the ones keywords are
made of. Text inside quotes, after REM and after DATA is stored byte for
byte, so a string keeps ASCII lowercase for MATHLIB's text routine, which
draws ASCII.
"""

TOKENS = [
    "END", "FOR", "NEXT", "DATA", "INPUT#", "INPUT", "DIM", "READ", "LET",
    "GOTO", "RUN", "IF", "RESTORE", "GOSUB", "RETURN", "REM", "STOP", "ON",
    "WAIT", "LOAD", "SAVE", "VERIFY", "DEF", "POKE", "PRINT#", "PRINT",
    "CONT", "LIST", "CLR", "CMD", "SYS", "OPEN", "CLOSE", "GET", "NEW",
    "TAB(", "TO", "FN", "SPC(", "THEN", "NOT", "STEP", "+", "-", "*", "/",
    "^", "AND", "OR", ">", "=", "<", "SGN", "INT", "ABS", "USR", "FRE",
    "POS", "SQR", "RND", "LOG", "EXP", "COS", "SIN", "TAN", "ATN", "PEEK",
    "LEN", "STR$", "VAL", "ASC", "CHR$", "LEFT$", "RIGHT$", "MID$", "GO",
]
assert 0x80 + TOKENS.index("GO") == 0xCB
TOK_REM = 0x80 + TOKENS.index("REM")
TOK_DATA = 0x80 + TOKENS.index("DATA")
TOK_PRINT = 0x80 + TOKENS.index("PRINT")


def tokenize_line(text, strip_rems=False):
    """Crunch the body of one line (after the line number), following the
    C64 ROM's rules (CRUNCH at $A579): spaces are kept, keywords are found
    even inside names (the first in table order wins), and quotes, REM and
    DATA stop it. strip_rems drops the text after REM; the REM itself stays,
    so the line can still be a GOTO or GOSUB target."""
    out = bytearray()
    pos = 0
    in_data = False
    while pos < len(text):
        ch = text[pos]
        if ord(ch) > 126:
            raise ValueError(f"not ASCII: {ch!r} in {text!r}")
        if ch == '"':
            end = text.find('"', pos + 1)
            end = len(text) if end < 0 else end + 1
            out += text[pos:end].encode("ascii")
            pos = end
            continue
        if in_data:
            if ch == ":":
                in_data = False
            out.append(ord(ch))
            pos += 1
            continue
        if ch == "?":
            out.append(TOK_PRINT)
            pos += 1
            continue
        if ch == " " or "0" <= ch <= ";":  # never the start of a keyword
            out.append(ord(ch))
            pos += 1
            continue
        for i, word in enumerate(TOKENS):
            if text.startswith(word, pos):
                break
        else:
            if ch.islower():
                raise ValueError(f"lowercase outside quotes: {text!r}")
            out.append(ord(ch))
            pos += 1
            continue
        token = 0x80 + i
        out.append(token)
        pos += len(word)
        if token == TOK_REM:
            if not strip_rems:
                out += text[pos:].encode("ascii")
            break
        if token == TOK_DATA:
            in_data = True
    if len(out) > 250:
        raise ValueError(f"line too long ({len(out)} bytes): {text[:40]!r}...")
    return bytes(out)


def tokenize(source, start=0x0801, strip_rems=False):
    """Tokenize a whole program. Returns the bytes stored from `start` on,
    ending with the two zero bytes of the end-of-program link (no load
    address: see prg())."""
    lines = {}
    for raw in source.splitlines():
        raw = raw.rstrip()
        if not raw.strip():
            continue
        number, _, body = raw.strip().partition(" ")
        number = int(number)
        if not 0 <= number <= 63999:
            raise ValueError(f"bad line number {number}")
        if number in lines:
            raise ValueError(f"line {number} appears twice")
        lines[number] = tokenize_line(body, strip_rems)
    out = bytearray()
    addr = start
    for number in sorted(lines):
        body = lines[number]
        addr += 4 + len(body) + 1
        out += addr.to_bytes(2, "little") + number.to_bytes(2, "little") + body + b"\0"
    out += b"\0\0"
    return bytes(out)


def prg(data, start):
    """A PRG file: the two-byte load address, then the data."""
    return start.to_bytes(2, "little") + data


def detokenize(program, start=0x0801):
    """List a tokenized program (without load address) back as text, and
    check its line links on the way."""
    lines, pos = [], 0
    while program[pos] or program[pos + 1]:
        link = int.from_bytes(program[pos:pos + 2], "little")
        number = int.from_bytes(program[pos + 2:pos + 4], "little")
        pos += 4
        text = []
        quoted = rem = data = False
        while program[pos]:
            b = program[pos]
            if b == 0x22:
                quoted = not quoted
            elif b == 0x3A and not quoted:
                data = False
            if b >= 0x80 and not (quoted or rem or data):
                text.append(TOKENS[b - 0x80])
                rem = b == TOK_REM
                data = b == TOK_DATA
            else:
                text.append(chr(b))
            pos += 1
        pos += 1
        if link != start + pos:
            raise ValueError(f"line {number}: link ${link:04X}, next line at ${start + pos:04X}")
        lines.append(f"{number} " + "".join(text))
    return "\n".join(lines)


def variables(program):
    """Find the variable names in a tokenized program (without load address)
    and the clashes BASIC would make of them. Only the first two letters of
    a name count, and each type (number, string $, integer %) and arrays
    have names of their own. Returns ({key: set of names}, [problems]),
    where key is the name BASIC sees, as first two letters + type + "(" for
    an array."""
    names = {}
    pos = 0
    while program[pos] or program[pos + 1]:
        number = int.from_bytes(program[pos + 2:pos + 4], "little")
        pos += 4
        end = program.index(0, pos)
        body = program[pos:end]
        pos = end + 1
        i, quoted, data = 0, False, False
        while i < len(body):
            b = body[i]
            if b == 0x22:
                quoted = not quoted
            elif quoted:
                pass
            elif b == TOK_REM:
                break
            elif b == TOK_DATA:
                data = True
            elif b == 0x3A:
                data = False
            elif data:
                pass
            elif 0x41 <= b <= 0x5A and not (i and (0x30 <= body[i - 1] <= 0x39 or body[i - 1] == 0x2E)):
                j = i
                while j < len(body) and (0x41 <= body[j] <= 0x5A or 0x30 <= body[j] <= 0x39):
                    j += 1
                name = body[i:j].decode("ascii")
                if j < len(body) and body[j] in b"$%":
                    name += chr(body[j])
                    j += 1
                array = j < len(body) and body[j] == 0x28
                key = name.rstrip("$%")[:2] + name[-1].strip("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789") \
                    + ("(" if array else "")
                names.setdefault(key, set()).add(name)
                i = j
                continue
            i += 1
    problems = []
    for key, found in sorted(names.items()):
        if len(found) > 1:
            problems.append(f"{' and '.join(sorted(found))} are the same variable, {key}")
        for name in found:
            stem = name.rstrip("$%")
            if stem[:2] in ("TI", "ST") and len(stem) > 2:
                problems.append(f"{name} is BASIC's reserved {stem[:2]}")
    return names, problems
