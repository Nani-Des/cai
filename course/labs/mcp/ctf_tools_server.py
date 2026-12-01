#!/usr/bin/env python3
"""
A tiny MCP server exposing a few CTF/crypto helper tools, for Module 10.

It speaks MCP over stdio, so CAI launches it directly:
    CAI> /mcp load stdio ctftools python labs/mcp/ctf_tools_server.py
    CAI> /mcp add ctftools redteam_agent

Requires the `mcp` package (installed by install_cai.sh). Test standalone:
    python labs/mcp/ctf_tools_server.py   # waits on stdin; Ctrl+C to quit
"""
import base64
import binascii
import codecs

from mcp.server.fastmcp import FastMCP

mcp = FastMCP("ctftools")


@mcp.tool()
def b64decode(data: str) -> str:
    """Base64-decode the given string and return the UTF-8 text (errors replaced)."""
    return base64.b64decode(data + "===").decode("utf-8", errors="replace")


@mcp.tool()
def from_hex(data: str) -> str:
    """Decode a hex string to text."""
    return bytes.fromhex(data.strip().replace(" ", "")).decode("utf-8", errors="replace")


@mcp.tool()
def rot13(text: str) -> str:
    """Apply ROT13 to the text."""
    return codecs.encode(text, "rot13")


@mcp.tool()
def xor_single_byte(hex_data: str, key: int) -> str:
    """XOR a hex-encoded byte string with a single-byte key (0-255) and return text."""
    raw = bytes.fromhex(hex_data.strip())
    return bytes(b ^ (key & 0xFF) for b in raw).decode("utf-8", errors="replace")


@mcp.tool()
def xor_bruteforce(hex_data: str) -> str:
    """Try all 256 single-byte XOR keys on hex data; return keys whose output is printable ASCII."""
    raw = bytes.fromhex(hex_data.strip())
    hits = []
    for k in range(256):
        out = bytes(b ^ k for b in raw)
        if all(32 <= c < 127 for c in out):
            hits.append(f"key={k}: {out.decode('ascii')}")
    return "\n".join(hits) if hits else "no fully-printable key found"


@mcp.tool()
def crc32(data: str) -> str:
    """Return the CRC32 (hex) of the given text."""
    return format(binascii.crc32(data.encode()) & 0xFFFFFFFF, "08x")


if __name__ == "__main__":
    mcp.run()
