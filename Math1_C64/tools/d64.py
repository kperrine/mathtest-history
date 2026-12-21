"""Build and read 1541 disk images (.d64, 35 tracks, 174848 bytes)."""

TRACKS = 35
DIR_TRACK = 18
SECTOR_SIZE = 256
TYPE_PRG = 0x82  # PRG, closed


def sectors_in(track):
    return 21 if track <= 17 else 19 if track <= 24 else 18 if track <= 30 else 17


def _offset(track, sector):
    return (sum(sectors_in(t) for t in range(1, track)) + sector) * SECTOR_SIZE


IMAGE_SIZE = _offset(TRACKS, sectors_in(TRACKS) - 1) + SECTOR_SIZE  # 174848


def _petscii(name, length=16):
    """A name as the 1541 stores it: ASCII uppercase, digits and most
    punctuation are the same in PETSCII; padded with shifted spaces."""
    raw = name.upper().encode("ascii")
    if len(raw) > length:
        raise ValueError(f"name too long: {name}")
    return raw + b"\xA0" * (length - len(raw))


class Disk:
    def __init__(self, name="MATHTEST", disk_id="64"):
        self.image = bytearray(IMAGE_SIZE)
        self.free = {(t, s) for t in range(1, TRACKS + 1) if t != DIR_TRACK
                     for s in range(sectors_in(t))}
        self.files = []  # (name, first track, first sector, blocks)
        self.name, self.disk_id = name, disk_id

    def _sector(self, t, s):
        off = _offset(t, s)
        return memoryview(self.image)[off:off + SECTOR_SIZE]

    def _chain(self, count):
        """Pick `count` sectors the way the 1541 does: tracks nearest the
        directory first, sectors 10 apart within a track."""
        order = []
        for d in range(1, TRACKS):
            order += [t for t in (DIR_TRACK - d, DIR_TRACK + d) if 1 <= t <= TRACKS]
        chosen = []
        for t in order:
            n = sectors_in(t)
            s = 0
            while len(chosen) < count and any((t, x) in self.free for x in range(n)):
                while (t, s) not in self.free:
                    s = (s + 1) % n
                self.free.remove((t, s))
                chosen.append((t, s))
                s = (s + 10) % n
            if len(chosen) == count:
                return chosen
        raise RuntimeError("disk full")

    def add_prg(self, name, data):
        """Add a PRG file; data includes its two-byte load address."""
        chunks = [data[i:i + 254] for i in range(0, len(data), 254)] or [b""]
        chain = self._chain(len(chunks))
        for i, (chunk, (t, s)) in enumerate(zip(chunks, chain)):
            sec = self._sector(t, s)
            if i + 1 < len(chain):
                sec[0:2] = bytes(chain[i + 1])
            else:
                sec[0:2] = bytes([0, len(chunk) + 1])
            sec[2:2 + len(chunk)] = chunk
        self.files.append((name, chain[0][0], chain[0][1], len(chunks)))

    def build(self):
        dir_sectors = []
        entries = list(self.files)
        s = 1
        while entries or not dir_sectors:
            dir_sectors.append(s)
            page, entries = entries[:8], entries[8:]
            sec = self._sector(DIR_TRACK, s)
            for i, (name, t, first, blocks) in enumerate(page):
                e = 32 * i
                sec[e + 2] = TYPE_PRG
                sec[e + 3:e + 5] = bytes([t, first])
                sec[e + 5:e + 21] = _petscii(name)
                sec[e + 30:e + 32] = blocks.to_bytes(2, "little")
            s = (s + 3) % sectors_in(DIR_TRACK)
        for i, s in enumerate(dir_sectors):
            nxt = (DIR_TRACK, dir_sectors[i + 1]) if i + 1 < len(dir_sectors) else (0, 0xFF)
            self._sector(DIR_TRACK, s)[0:2] = bytes(nxt)

        bam = self._sector(DIR_TRACK, 0)
        bam[0:4] = bytes([DIR_TRACK, 1, 0x41, 0])
        used_dir = {0, *dir_sectors}
        for t in range(1, TRACKS + 1):
            n = sectors_in(t)
            free = [s for s in range(n)
                    if ((t, s) in self.free if t != DIR_TRACK else s not in used_dir)]
            bits = sum(1 << s for s in free)
            bam[4 * t:4 * t + 4] = bytes([len(free), bits & 0xFF, (bits >> 8) & 0xFF, bits >> 16])
        bam[0x90:0xA0] = _petscii(self.name)
        bam[0xA0:0xAB] = b"\xA0\xA0" + _petscii(self.disk_id, 2) + b"\xA0" + b"2A" + b"\xA0" * 4
        return bytes(self.image)


def read(image):
    """List a .d64 image: [(name, type, data)] in directory order, following
    each file's sector chain. For checking what build() wrote."""
    image = bytes(image)
    if len(image) != IMAGE_SIZE:
        raise ValueError("not a 35-track .d64")

    def sector(t, s):
        off = _offset(t, s)
        return image[off:off + SECTOR_SIZE]

    files = []
    t, s = DIR_TRACK, 1
    while t:
        sec = sector(t, s)
        for e in range(0, 256, 32):
            ftype = sec[e + 2]
            if not ftype:
                continue
            name = sec[e + 5:e + 21].rstrip(b"\xA0").decode("ascii")
            data, ft, fs, seen = bytearray(), sec[e + 3], sec[e + 4], set()
            while ft:
                if (ft, fs) in seen:
                    raise ValueError(f"{name}: sector chain loops")
                seen.add((ft, fs))
                fsec = sector(ft, fs)
                if fsec[0]:
                    data += fsec[2:]
                else:
                    data += fsec[2:fsec[1] + 1]
                ft, fs = fsec[0], fsec[1]
            blocks = int.from_bytes(sec[e + 30:e + 32], "little")
            if blocks != len(seen):
                raise ValueError(f"{name}: directory says {blocks} blocks, chain has {len(seen)}")
            files.append((name, ftype, bytes(data)))
        t, s = sec[0], sec[1]
    return files
