"""The launcher icon: a small grid with a dot near the top (where a microphone sign could sit).
   python3 tools/icon.py SIZE OUT.png - no libraries beyond the standard one."""
import struct
import sys
import zlib

size, out = int(sys.argv[1]), sys.argv[2]
c = (size - 1) / 2
rows = []
for y in range(size):
    row = bytearray([0])
    for x in range(size):
        inside = (x - c) ** 2 + (y - c) ** 2 <= c * c
        line = any(abs(v - size * k / 4) < max(1, size / 40) for v in (x, y) for k in (1, 2, 3))
        dot = (x - c) ** 2 + (y - size * 0.16) ** 2 <= (size * 0.09) ** 2
        if not inside:
            row += bytes((0, 0, 0, 0))
        elif dot:
            row += bytes((255, 80, 60, 255))
        elif line:
            row += bytes((200, 200, 200, 255))
        else:
            row += bytes((20, 20, 20, 255))
    rows.append(bytes(row))


def chunk(kind: bytes, data: bytes) -> bytes:
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)


png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
png += chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) + chunk(b"IEND", b"")
open(out, "wb").write(png)
