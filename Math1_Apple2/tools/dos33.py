"""Build and list 140K Apple DOS 3.3 disk images (.dsk, DOS sector order)."""

TRACKS, SECTORS, SECTOR_SIZE = 35, 16, 256
CATALOG_TRACK = 17
TYPES = {"T": 0x00, "I": 0x01, "A": 0x02, "B": 0x04}
TYPE_NAMES = {v: k for k, v in TYPES.items()}


class Disk:
    def __init__(self, boot_tracks=None, volume=254):
        """boot_tracks: optional bytes of tracks 0-2 (DOS itself), copied
        from a DOS 3.3 disk image you supply, to make the disk bootable."""
        self.image = bytearray(TRACKS * SECTORS * SECTOR_SIZE)
        if boot_tracks:
            self.image[:len(boot_tracks)] = boot_tracks
        self.free = {(t, s) for t in range(3, TRACKS) if t != CATALOG_TRACK
                     for s in range(SECTORS)}
        self.entries = []
        self.volume = volume

    def _sector(self, t, s):
        off = (t * SECTORS + s) * SECTOR_SIZE
        return memoryview(self.image)[off:off + SECTOR_SIZE]

    def _alloc(self):
        # Like DOS: work outward from the catalog track, high sectors first.
        for t in list(range(CATALOG_TRACK + 1, TRACKS)) + list(range(CATALOG_TRACK - 1, 2, -1)):
            for s in range(SECTORS - 1, -1, -1):
                if (t, s) in self.free:
                    self.free.remove((t, s))
                    return t, s
        raise RuntimeError("disk full")

    def add_file(self, name, ftype, data):
        """Add a file. data is the file's full contents as DOS stores them
        (for A and B files, including the address/length header)."""
        chunks = [data[i:i + SECTOR_SIZE] for i in range(0, len(data), SECTOR_SIZE)] or [b""]
        if len(chunks) > 122:
            raise RuntimeError("file too big for one track/sector list")
        ts_list = self._alloc()
        pairs = []
        for chunk in chunks:
            t, s = self._alloc()
            self._sector(t, s)[:len(chunk)] = chunk
            pairs.append((t, s))
        sec = self._sector(*ts_list)
        for i, (t, s) in enumerate(pairs):
            sec[0x0C + 2 * i] = t
            sec[0x0D + 2 * i] = s
        self.entries.append((ts_list, TYPES[ftype], name, len(pairs) + 1))

    def add_applesoft(self, name, program):
        self.add_file(name, "A", len(program).to_bytes(2, "little") + program)

    def add_binary(self, name, address, data):
        header = address.to_bytes(2, "little") + len(data).to_bytes(2, "little")
        self.add_file(name, "B", header + data)

    def build(self):
        # Catalog: sectors 15 down to 1 on track 17, linked in that order.
        for s in range(SECTORS - 1, 0, -1):
            sec = self._sector(CATALOG_TRACK, s)
            if s > 1:
                sec[1], sec[2] = CATALOG_TRACK, s - 1
        for n, ((t, s), ftype, name, length) in enumerate(self.entries):
            sec = self._sector(CATALOG_TRACK, SECTORS - 1 - n // 7)
            e = 0x0B + 35 * (n % 7)
            sec[e], sec[e + 1], sec[e + 2] = t, s, ftype
            sec[e + 3:e + 33] = name.upper().ljust(30).encode("ascii")[:30].translate(
                bytes((b | 0x80) for b in range(256)))
            sec[e + 33:e + 35] = length.to_bytes(2, "little")

        vtoc = self._sector(CATALOG_TRACK, 0)
        vtoc[0x01], vtoc[0x02], vtoc[0x03] = CATALOG_TRACK, SECTORS - 1, 3
        vtoc[0x06] = self.volume
        vtoc[0x27] = 122
        vtoc[0x30], vtoc[0x31] = CATALOG_TRACK + 1, 1
        vtoc[0x34], vtoc[0x35] = TRACKS, SECTORS
        vtoc[0x36:0x38] = SECTOR_SIZE.to_bytes(2, "little")
        for t in range(TRACKS):
            bits = sum(1 << s for s in range(SECTORS) if (t, s) in self.free)
            vtoc[0x38 + 4 * t] = bits >> 8
            vtoc[0x39 + 4 * t] = bits & 0xFF
        return bytes(self.image)


def catalog(image):
    """Return [(type letter, sectors, name, contents)] read back from an image."""
    def sector(t, s):
        off = (t * SECTORS + s) * SECTOR_SIZE
        return image[off:off + SECTOR_SIZE]

    files = []
    t, s = sector(CATALOG_TRACK, 0)[1:3]
    while t:
        sec = sector(t, s)
        for e in range(0x0B, 0x0B + 7 * 35, 35):
            if sec[e] in (0, 0xFF):
                continue
            name = bytes(b & 0x7F for b in sec[e + 3:e + 33]).decode().rstrip()
            ts = sector(sec[e], sec[e + 1])
            data = b"".join(sector(ts[i], ts[i + 1]) for i in range(0x0C, 0x100, 2) if ts[i])
            files.append((TYPE_NAMES.get(sec[e + 2] & 0x7F, "?"),
                          int.from_bytes(sec[e + 33:e + 35], "little"), name, data))
        t, s = sec[1], sec[2]
    return files
