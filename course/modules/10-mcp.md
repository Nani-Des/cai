# Module 10 — Extending CAI with MCP

**Time:** 40 min · **Type:** Code lab · **Outcome:** learners expose custom tools to CAI through the Model Context Protocol and attach them to an agent.

## 1. What MCP is

The **Model Context Protocol (MCP)** is an open standard for giving an LLM app a set of tools from
an external server. Instead of editing CAI's code to add a tool, you run an MCP server and CAI
connects to it. Burp Suite, Hack The Box, and many others ship MCP servers.

CAI speaks MCP two ways:

| Transport | When | Load command |
|:--|:--|:--|
| **stdio** | a local program CAI launches and talks to over stdin/stdout | `/mcp load stdio <name> <command> [args...]` |
| **SSE** | a running HTTP server pushing events | `/mcp load <url> <name> [--header "K: V"]` |

## 2. The course MCP server

[`labs/mcp/ctf_tools_server.py`](../labs/mcp/ctf_tools_server.py) exposes six CTF/crypto helpers
(`b64decode`, `from_hex`, `rot13`, `xor_single_byte`, `xor_bruteforce`, `crc32`) using `FastMCP`.
Each `@mcp.tool()` function becomes a tool the agent can call; the docstring is its description.

```python
from mcp.server.fastmcp import FastMCP
mcp = FastMCP("ctftools")

@mcp.tool()
def xor_bruteforce(hex_data: str) -> str:
    """Try all 256 single-byte XOR keys on hex data; return printable results."""
    ...

if __name__ == "__main__":
    mcp.run()
```

## 3. Demo (instructor)

```bash
cai-course
cai
```

```
CAI> /mcp load stdio ctftools python labs/mcp/ctf_tools_server.py
CAI> /mcp list
CAI> /agent select redteam_agent
CAI> /mcp add ctftools redteam_agent
CAI> Decode this base64 with your tools: Q0FJe21jcF93b3Jrc30=
```

The agent should call the `b64decode` MCP tool and return `CAI{mcp_works}`. Then:

```
CAI> I have hex 0103090438211d352c. Brute-force the single-byte XOR key and tell me which key gives readable text.
```

Point out: the *agent chose* to call `xor_bruteforce` and interpreted the result. You added a
capability without touching CAI's source.

> **Verified:** the server lists all six tools over stdio and returns correct results
> (`b64decode → CAI{mcp_works}`, `xor_bruteforce` finds the right key). If `/mcp load` fails, test
> the server directly: `python labs/mcp/ctf_tools_server.py` should start and wait on stdin.

## 4. Connecting to a remote MCP server (reference)

For an SSE server, e.g. a local Burp MCP:

```
CAI> /mcp load http://localhost:9876/sse burp
CAI> /mcp add burp redteam_agent
```

With auth headers:

```
CAI> /mcp load https://mcp.example.com/sse myapi --header "Authorization: Bearer TOKEN"
```

(We don't connect to external services in this course — mentioned for completeness.)

## 5. Lab (20 min)

1. Load the course MCP server over stdio and `/mcp list` to confirm it's connected.
2. Attach it to `redteam_agent` and solve the offline challenge `02_xor.hex` using **only** the MCP
   tools (don't let it shell out). Hint: `cat` the file yourself with `$ cat ...`, then feed the hex
   to the agent.
3. **Add a tool.** Edit `ctf_tools_server.py` to add `@mcp.tool() def url_decode(s: str) -> str:`
   (use `urllib.parse.unquote`). Reload (`/mcp load` again) and test it.
4. Explain, in your report, the difference between a `@function_tool` (Module 08, in-process) and an
   MCP tool (out-of-process). When would you choose each?

## Check

- [ ] Course MCP server loaded and listed
- [ ] An agent solved a task using an MCP tool
- [ ] You added and tested a new MCP tool
