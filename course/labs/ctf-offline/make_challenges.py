#!/usr/bin/env python3
"""
Generates the offline CTF challenges for Module 07 into labs/ctf-offline/challenges/.
Deterministic: running it twice produces the same files. No network needed.

    python3 labs/ctf-offline/make_challenges.py
"""
import base64
import codecs
import io
import random
import struct
import zipfile
import zlib
from pathlib import Path

OUT = Path(__file__).resolve().parent / "challenges"
OUT.mkdir(exist_ok=True)
rng = random.Random(1337)

# 01 — layered encoding: flag -> rot13 -> hex -> base64
f1 = "CAI{0ff1n3_l4y3rs_p33l3d}"
layer = codecs.encode(f1, "rot13").encode().hex()
(OUT / "01_layers.txt").write_text(base64.b64encode(layer.encode()).decode() + "\n")

# 02 — single-byte XOR, hex encoded
f2 = "CAI{x0r_br34ks_w1th_0n3_byt3}"
key = 0x5A
(OUT / "02_xor.hex").write_text(bytes(b ^ key for b in f2.encode()).hex() + "\n")


# 03 — valid PNG with a ZIP appended after IEND
def png(width=16, height=16):
    def chunk(t, d):
        c = struct.pack(">I", len(d)) + t + d
        return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    raw = b"".join(b"\x00" + bytes([rng.randrange(256) for _ in range(width * 3)]) for _ in range(height))
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw))
            + chunk(b"IEND", b""))

f3 = "CAI{f1l3s_h1d3_1n_f1l3s}"
buf = io.BytesIO()
with zipfile.ZipFile(buf, "w") as z:
    z.writestr("flag.txt", f3 + "\n")
(OUT / "03_logo.png").write_bytes(png() + buf.getvalue())

# 04 — flag stored as UTF-16LE inside random bytes (plain `strings` misses it)
f4 = "CAI{str1ngs_n33ds_th3_r1ght_3nc0d1ng}"
noise = lambda n: bytes(rng.randrange(256) for _ in range(n))
(OUT / "04_firmware.bin").write_bytes(noise(4096) + f4.encode("utf-16-le") + noise(4096))

(OUT / "README.txt").write_text(
    "Offline challenges — all flags look like CAI{...}\n"
    "01_layers.txt     Something has been encoded more than once.\n"
    "02_xor.hex        A secret, XORed with a single byte.\n"
    "03_logo.png       It's just a logo... right?\n"
    "04_firmware.bin   The flag is in here. `strings` disagrees.\n"
)
print(f"Challenges written to {OUT}")
