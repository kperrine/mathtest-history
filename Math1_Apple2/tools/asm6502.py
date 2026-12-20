"""A small two-pass 6502 assembler, enough for this project's sources.

Supports labels (NAME:), equates (NAME = expr), .org, .byte, .incbin,
all documented 6502 instructions and addressing modes, and expressions
made of numbers ($hex, %binary, decimal), symbols, + and -, with an
optional leading < (low byte) or > (high byte).
"""

import os
import re

OPCODES = {
    "ADC": {"imm": 0x69, "zp": 0x65, "zpx": 0x75, "abs": 0x6D, "absx": 0x7D, "absy": 0x79, "indx": 0x61, "indy": 0x71},
    "AND": {"imm": 0x29, "zp": 0x25, "zpx": 0x35, "abs": 0x2D, "absx": 0x3D, "absy": 0x39, "indx": 0x21, "indy": 0x31},
    "ASL": {"acc": 0x0A, "zp": 0x06, "zpx": 0x16, "abs": 0x0E, "absx": 0x1E},
    "BIT": {"zp": 0x24, "abs": 0x2C},
    "BRK": {"imp": 0x00},
    "CLC": {"imp": 0x18}, "CLD": {"imp": 0xD8}, "CLI": {"imp": 0x58}, "CLV": {"imp": 0xB8},
    "CMP": {"imm": 0xC9, "zp": 0xC5, "zpx": 0xD5, "abs": 0xCD, "absx": 0xDD, "absy": 0xD9, "indx": 0xC1, "indy": 0xD1},
    "CPX": {"imm": 0xE0, "zp": 0xE4, "abs": 0xEC},
    "CPY": {"imm": 0xC0, "zp": 0xC4, "abs": 0xCC},
    "DEC": {"zp": 0xC6, "zpx": 0xD6, "abs": 0xCE, "absx": 0xDE},
    "DEX": {"imp": 0xCA}, "DEY": {"imp": 0x88},
    "EOR": {"imm": 0x49, "zp": 0x45, "zpx": 0x55, "abs": 0x4D, "absx": 0x5D, "absy": 0x59, "indx": 0x41, "indy": 0x51},
    "INC": {"zp": 0xE6, "zpx": 0xF6, "abs": 0xEE, "absx": 0xFE},
    "INX": {"imp": 0xE8}, "INY": {"imp": 0xC8},
    "JMP": {"abs": 0x4C, "ind": 0x6C},
    "JSR": {"abs": 0x20},
    "LDA": {"imm": 0xA9, "zp": 0xA5, "zpx": 0xB5, "abs": 0xAD, "absx": 0xBD, "absy": 0xB9, "indx": 0xA1, "indy": 0xB1},
    "LDX": {"imm": 0xA2, "zp": 0xA6, "zpy": 0xB6, "abs": 0xAE, "absy": 0xBE},
    "LDY": {"imm": 0xA0, "zp": 0xA4, "zpx": 0xB4, "abs": 0xAC, "absx": 0xBC},
    "LSR": {"acc": 0x4A, "zp": 0x46, "zpx": 0x56, "abs": 0x4E, "absx": 0x5E},
    "NOP": {"imp": 0xEA},
    "ORA": {"imm": 0x09, "zp": 0x05, "zpx": 0x15, "abs": 0x0D, "absx": 0x1D, "absy": 0x19, "indx": 0x01, "indy": 0x11},
    "PHA": {"imp": 0x48}, "PHP": {"imp": 0x08}, "PLA": {"imp": 0x68}, "PLP": {"imp": 0x28},
    "ROL": {"acc": 0x2A, "zp": 0x26, "zpx": 0x36, "abs": 0x2E, "absx": 0x3E},
    "ROR": {"acc": 0x6A, "zp": 0x66, "zpx": 0x76, "abs": 0x6E, "absx": 0x7E},
    "RTI": {"imp": 0x40}, "RTS": {"imp": 0x60},
    "SBC": {"imm": 0xE9, "zp": 0xE5, "zpx": 0xF5, "abs": 0xED, "absx": 0xFD, "absy": 0xF9, "indx": 0xE1, "indy": 0xF1},
    "SEC": {"imp": 0x38}, "SED": {"imp": 0xF8}, "SEI": {"imp": 0x78},
    "STA": {"zp": 0x85, "zpx": 0x95, "abs": 0x8D, "absx": 0x9D, "absy": 0x99, "indx": 0x81, "indy": 0x91},
    "STX": {"zp": 0x86, "zpy": 0x96, "abs": 0x8E},
    "STY": {"zp": 0x84, "zpx": 0x94, "abs": 0x8C},
    "TAX": {"imp": 0xAA}, "TAY": {"imp": 0xA8}, "TSX": {"imp": 0xBA},
    "TXA": {"imp": 0x8A}, "TXS": {"imp": 0x9A}, "TYA": {"imp": 0x98},
}
BRANCHES = {"BCC": 0x90, "BCS": 0xB0, "BEQ": 0xF0, "BMI": 0x30,
            "BNE": 0xD0, "BPL": 0x10, "BVC": 0x50, "BVS": 0x70}
SIZES = {"imp": 1, "acc": 1, "imm": 2, "zp": 2, "zpx": 2, "zpy": 2, "indx": 2,
         "indy": 2, "rel": 2, "abs": 3, "absx": 3, "absy": 3, "ind": 3}


class AsmError(Exception):
    pass


def _strip_comment(line):
    out, quoted = [], False
    for ch in line:
        if ch == '"':
            quoted = not quoted
        elif ch == ";" and not quoted:
            break
        out.append(ch)
    return "".join(out).rstrip()


def _eval(expr, symbols, required):
    """Evaluate expr; return None if it names an unknown symbol and not required."""
    expr = expr.strip()
    part = None
    if expr[:1] in "<>":
        part, expr = expr[0], expr[1:].strip()
    total = 0
    for sign, term in re.findall(r"([+-]?)\s*([^+\-\s]+)", expr):
        if term.startswith("$"):
            value = int(term[1:], 16)
        elif term.startswith("%"):
            value = int(term[1:], 2)
        elif term.isdigit():
            value = int(term)
        elif term in symbols:
            value = symbols[term]
        elif required:
            raise AsmError(f"undefined symbol {term}")
        else:
            return None
        total += -value if sign == "-" else value
    if part == "<":
        total &= 0xFF
    elif part == ">":
        total = (total >> 8) & 0xFF
    return total


def _mode(mnem, operand):
    """Return (mode family, expression) for an operand."""
    op = operand.replace(" ", "")
    upper = op.upper()
    if mnem in BRANCHES:
        return "rel", op
    if op == "" or upper == "A":
        return ("acc" if "acc" in OPCODES[mnem] else "imp"), ""
    if op.startswith("#"):
        return "imm", op[1:]
    if upper.startswith("(") and upper.endswith(",X)"):
        return "indx", op[1:-3]
    if upper.startswith("(") and upper.endswith("),Y"):
        return "indy", op[1:-3]
    if op.startswith("(") and op.endswith(")"):
        return "ind", op[1:-1]
    if upper.endswith(",X"):
        return "x", op[:-2]
    if upper.endswith(",Y"):
        return "y", op[:-2]
    return "plain", op


def assemble(path):
    """Assemble a source file. Returns (origin, bytes, symbols)."""
    base = os.path.dirname(os.path.abspath(path))
    with open(path) as f:
        lines = [_strip_comment(l) for l in f]

    symbols = {}
    chosen = {}  # line index -> addressing mode chosen in pass 1
    for pass_no in (1, 2):
        required = pass_no == 2
        pc = origin = None
        out = bytearray()
        for i, line in enumerate(lines):
            if not line.strip():
                continue
            where = f"{path}:{i + 1}"
            try:
                m = re.match(r"^\s*([A-Za-z_]\w*)\s*=\s*(.+)$", line)
                if m:
                    value = _eval(m.group(2), symbols, required)
                    if value is not None:
                        symbols[m.group(1)] = value
                    continue
                m = re.match(r"^\s*([A-Za-z_]\w*):(.*)$", line)
                if m:
                    if pc is None:
                        raise AsmError("label before .org")
                    symbols[m.group(1)] = pc
                    line = m.group(2)
                    if not line.strip():
                        continue
                parts = line.strip().split(None, 1)
                word = parts[0].upper()
                operand = parts[1].strip() if len(parts) > 1 else ""

                if word == ".ORG":
                    pc = _eval(operand, symbols, True)
                    if origin is None:
                        origin = pc
                    continue
                if pc is None:
                    raise AsmError("code before .org")
                if word == ".BYTE":
                    for item in operand.split(","):
                        value = _eval(item, symbols, required) or 0
                        if not 0 <= value <= 0xFF:
                            raise AsmError(f"byte out of range: {item}")
                        out.append(value)
                        pc += 1
                    continue
                if word == ".INCBIN":
                    with open(os.path.join(base, operand.strip('"')), "rb") as fb:
                        data = fb.read()
                    out += data
                    pc += len(data)
                    continue

                if word in BRANCHES:
                    target = _eval(operand, symbols, required)
                    if target is None:
                        offset = 0
                    else:
                        offset = target - (pc + 2)
                        if required and not -128 <= offset <= 127:
                            raise AsmError("branch out of range")
                    out += bytes([BRANCHES[word], offset & 0xFF])
                    pc += 2
                    continue
                if word not in OPCODES:
                    raise AsmError(f"unknown instruction {word}")
                modes = OPCODES[word]
                family, expr = _mode(word, operand)
                if family in ("x", "y", "plain"):
                    if i not in chosen:
                        value = _eval(expr, symbols, False)
                        zp = {"x": "zpx", "y": "zpy", "plain": "zp"}[family]
                        ab = {"x": "absx", "y": "absy", "plain": "abs"}[family]
                        small = value is not None and value < 0x100
                        chosen[i] = zp if (small and zp in modes) else ab
                    mode = chosen[i]
                else:
                    mode = family
                if mode not in modes:
                    raise AsmError(f"{word} has no {mode} mode")
                out.append(modes[mode])
                size = SIZES[mode]
                if size > 1:
                    value = _eval(expr, symbols, required) or 0
                    if size == 2 and not 0 <= value <= 0xFF:
                        raise AsmError(f"operand out of range: {expr}")
                    out.append(value & 0xFF)
                    if size == 3:
                        out.append((value >> 8) & 0xFF)
                pc += size
            except AsmError as e:
                raise AsmError(f"{where}: {e}") from None
    return origin, bytes(out), symbols
