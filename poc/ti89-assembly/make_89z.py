"""Wrap position-independent 68000 code as a TI-89 native program variable."""
import struct
import sys
from pathlib import Path

def package(code):
    if not code or len(code) % 2 or len(code) + 3 > 0xFFEA:
        raise ValueError("Expected an even-length native code image within the TI variable limit")
    native = code + b"\0\0\xF3"  # Empty relocation list, ASM tag.
    data = struct.pack(">H", len(native)) + native
    header = struct.pack(
        "<8s2s8s40s6s8sB3xI6s",
        b"**TI89**", b"\x01", b"main", b"Neo-Fighters 68K POC",
        b"\x01\x00\x52", b"neofight", 0x21, 86 + len(data) + 2, b"\xA5\x5A",
    )
    return header + data + struct.pack("<H", sum(data) & 0xFFFF)

if __name__ == "__main__":
    binary, target = map(Path, sys.argv[1:])
    target.write_bytes(package(binary.read_bytes()))
