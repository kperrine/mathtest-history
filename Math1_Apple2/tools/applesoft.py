"""Tokenize Applesoft BASIC text into the in-memory/on-disk program format."""

TOKENS = [
    "END", "FOR", "NEXT", "DATA", "INPUT", "DEL", "DIM", "READ", "GR", "TEXT",
    "PR#", "IN#", "CALL", "PLOT", "HLIN", "VLIN", "HGR2", "HGR", "HCOLOR=",
    "HPLOT", "DRAW", "XDRAW", "HTAB", "HOME", "ROT=", "SCALE=", "SHLOAD",
    "TRACE", "NOTRACE", "NORMAL", "INVERSE", "FLASH", "COLOR=", "POP", "VTAB",
    "HIMEM:", "LOMEM:", "ONERR", "RESUME", "RECALL", "STORE", "SPEED=", "LET",
    "GOTO", "RUN", "IF", "RESTORE", "&", "GOSUB", "RETURN", "REM", "STOP", "ON",
    "WAIT", "LOAD", "SAVE", "DEF", "POKE", "PRINT", "CONT", "LIST", "CLEAR",
    "GET", "NEW", "TAB(", "TO", "FN", "SPC(", "THEN", "AT", "NOT", "STEP", "+",
    "-", "*", "/", "^", "AND", "OR", ">", "=", "<", "SGN", "INT", "ABS", "USR",
    "FRE", "SCRN(", "PDL", "POS", "SQR", "RND", "LOG", "EXP", "COS", "SIN",
    "TAN", "ATN", "PEEK", "LEN", "STR$", "VAL", "ASC", "CHR$", "LEFT$",
    "RIGHT$", "MID$",
]
TOK_REM = 0x80 + TOKENS.index("REM")
TOK_DATA = 0x80 + TOKENS.index("DATA")
TOK_AT = 0x80 + TOKENS.index("AT")
TOK_ATN = 0x80 + TOKENS.index("ATN")


def _match(text, pos, word):
    """Match word at pos, skipping spaces in text as Applesoft does.
    Returns the position after the match, or None."""
    for ch in word:
        while pos < len(text) and text[pos] == " ":
            pos += 1
        if pos >= len(text) or text[pos].upper() != ch:
            return None
        pos += 1
    return pos


def _next_char(text, pos):
    while pos < len(text) and text[pos] == " ":
        pos += 1
    return text[pos].upper() if pos < len(text) else ""


def tokenize_line(text, strip_rems=False):
    """Crunch the body of one line (after the line number), following the
    Applesoft ROM's rules: spaces dropped, keywords found even inside names.
    strip_rems drops the text after REM (the REM itself stays, so the line
    can still be a GOTO or GOSUB target)."""
    out = bytearray()
    pos = 0
    in_data = False
    while pos < len(text):
        ch = text[pos]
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
        if ch == " ":
            pos += 1
            continue
        if ch == "?":
            out.append(0x80 + TOKENS.index("PRINT"))
            pos += 1
            continue
        if "0" <= ch <= ";":  # digits, colon and semicolon are never keywords
            out.append(ord(ch))
            pos += 1
            continue
        for i, word in enumerate(TOKENS):
            end = _match(text, pos, word)
            if end is None:
                continue
            token = 0x80 + i
            if token == TOK_AT:
                after = _next_char(text, end)
                if after == "N":
                    continue  # it is ATN, found later in the table
                if after == "O":
                    end = None  # "A TO" rather than "AT O"
                    break
            break
        else:
            end = None
        if end is None:
            out.append(ord(ch.upper()))
            pos += 1
            continue
        out.append(token)
        pos = end
        if token == TOK_REM:
            if not strip_rems:
                out += text[pos:].encode("ascii")
            break
        if token == TOK_DATA:
            in_data = True
    return bytes(out)


def tokenize(source, start=0x0801, strip_rems=False):
    """Tokenize a whole program. Returns the bytes stored from `start` on,
    ending with the two zero bytes of the end-of-program link."""
    lines = []
    for raw in source.splitlines():
        raw = raw.rstrip()
        if not raw.strip():
            continue
        number, _, body = raw.strip().partition(" ")
        lines.append((int(number), tokenize_line(body, strip_rems)))
    lines.sort()
    out = bytearray()
    addr = start
    for number, body in lines:
        addr += 4 + len(body) + 1
        out += addr.to_bytes(2, "little") + number.to_bytes(2, "little") + body + b"\0"
    out += b"\0\0"
    return bytes(out)


def detokenize(program):
    """List a tokenized program back as text, for checking."""
    lines, pos = [], 0
    while program[pos] or program[pos + 1]:
        number = int.from_bytes(program[pos + 2:pos + 4], "little")
        pos += 4
        text = []
        while program[pos]:
            b = program[pos]
            text.append(f" {TOKENS[b - 0x80]} " if b >= 0x80 else chr(b))
            pos += 1
        pos += 1
        lines.append(f"{number} " + "".join(text).strip())
    return "\n".join(lines)
