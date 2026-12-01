# Module 04 — First Session: the CAI REPL

**Time:** 45 min · **Type:** Demo + lab · **Outcome:** learners drive CAI interactively, switch agents and models, interrupt agents, and inspect state.

## 1. Launching

```bash
cai-course          # venv + course folder
cai                 # interactive REPL
cai "List the files in the current directory and summarize them"   # start with an initial prompt
```

You'll see the CAI banner and a `CAI>` prompt. Check the banner's *Environment Variables* panel
shows your `CAI_MODEL`. On first launch CAI also shows a data-collection notice; our `.env` sets
`CAI_TELEMETRY=false`. The bottom toolbar shows the active agent, model,
and session info. CAI prints the paths of the **JSONL log** for this run at startup — note it, we
use it in Module 12.

## 2. Demo script (instructor, ~10 min)

Run these live, explaining each:

```
CAI> /help
CAI> /help quick                  # the quick-start workflows panel
CAI> /agent list                  # list agents
CAI> /agent info redteam_agent    # what tools/instructions an agent has
CAI> /model                       # list/choose models
CAI> /config                      # show environment variables
CAI> What OS am I running on? Use a command to find out.
```

Point out the **ReAct loop** on screen: the agent *reasons*, emits a tool call
(`generic_linux_command` with `uname -a` / `cat /etc/os-release`), sees the output, then answers.

Then show **HITL** (human-in-the-loop):

```
CAI> Scope: only 127.0.0.1. Enumerate every listening TCP port on 127.0.0.1 and explain each one.
```

While it's working, press **`Ctrl+C`**. The agent stops and you get the prompt back *with context
kept*. Steer it:

```
CAI> Stop scanning. Just summarize what you found so far in a table.
```

## 3. Command reference (0.5.10)

| Command | Alias | What it does |
|:--|:--|:--|
| `/help [cmd]` · `/help quick` · `/help commands` | `/h`, `/?` | Help for all or one command |
| `/agent list` · `/agent select <name>` · `/agent info <name>` | `/a` | List / switch / inspect agents |
| `/model` · `/model <name or #>` | `/mod` | List / switch model at runtime |
| `/model-show` | `/mod-show` | Show all models incl. LiteLLM catalog |
| `/config` · `/config set <#> <value>` | `/cfg` | Show configurable env vars with numbers / change one |
| `/env` | `/e` | Show current `CAI_*` / `CTF_*` values |
| `/shell <cmd>` | `/s`, `$` | Run a shell command yourself (not via the LLM) |
| `/history` | `/his` | Show conversation history (`/history agent <name>`, `/history search <term>`) |
| `/compact` | `/cmp` | Summarize long history to free context window |
| `/flush` | `/clear` | Clear the conversation history |
| `/cost` | `/costs`, `/usage` | Tokens and dollars spent |
| `/graph` | `/g` | Visualize the conversation/agent graph |
| `/load [file]` | `/l` | Load a previous JSONL log into context (default `logs/last`) |
| `/memory …` | `/mem` | Save/apply/list memories (`/memory save <name>`, `/memory list`) |
| `/workspace set <name>` · `ls` | `/ws` | Set and inspect the working directory used by agents |
| `/parallel …` | `/par` | Configure multiple agents in parallel (Module 09) |
| `/run queue …` | `/r` | Queue prompts for parallel agents |
| `/merge` | `/mrg` | Merge histories from parallel agents |
| `/mcp …` | `/m` | Load MCP servers and attach their tools (Module 10) |
| `/virtualization` | `/virt` | Run agent commands inside a Docker container |
| `/kill` | `/k` | Kill background processes started by agents |
| `/quickstart` | `/qs` | Built-in quick tour |
| `/exit` | `/q`, `/quit` | Quit |

Keyboard: **`Esc` then `Enter`** for multi-line input. **`Ctrl+C`** interrupts the agent (HITL). **`Ctrl+C` twice** at the prompt to stop a
running turn completely. **Up-arrow** recalls prompts. **Tab** completes commands.

## 4. Lab (25 min)

Work through these in one CAI session. Write your answers in `notes.md`.

1. **Explore.** Run `/help`, `/agent`, `/config`. How many agents are listed? What is
   the number next to `CAI_PRICE_LIMIT`?
2. **Tool use.** Ask: *"Which Python version and which security tools (nmap, nikto, sqlmap) are
   installed? Check, don't guess."* Watch how many tool calls it makes.
3. **Your shell vs. the agent's shell.** Run `$ whoami` (you run it) and then ask the agent
   *"whoami?"* (the LLM runs it). What's the difference in cost? Check `/cost`.
4. **Switch agent.** `/agent select blueteam_agent`, then ask: *"Audit this machine's SSH configuration
   and list hardening recommendations. Read-only, do not change anything."*
5. **Interrupt.** Ask for something long (e.g. *"List every SUID binary and explain each"*),
   press `Ctrl+C` mid-way, and redirect it.
6. **Switch model** (if you have two providers): `/model`, pick another, ask the same question.
   Compare quality and `/cost`.
7. **Reset.** `/flush`, then `/history` — confirm it's empty.

## 5. Runtime configuration

Three ways to set variables, from the docs:

```bash
# 1. .env file (persistent)
CAI_PRICE_LIMIT="0.50"

# 2. Command line (one run)
CAI_AGENT_TYPE=redteam_agent CAI_MAX_TURNS=15 cai

# 3. Inside the REPL (0.5.10 syntax)
CAI> /config list                 # numbered table of variables
CAI> /config set <number> <value> # e.g. set CAI_PRICE_LIMIT by its row number
CAI> /config get <number>
```

> Newer CAI docs (v1.1.5, in `../new/cai/docs`) use `/env list` and `/env set`. In the PyPI
> 0.5.10 build we installed, `/env` only *shows* values and setting is done with `/config set`.

## Check

- What happens to the conversation when you press `Ctrl+C` once?
- When should you use `$ cmd` instead of asking the agent?
- Which command shows how much you've spent?
