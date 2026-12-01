# Module 12 — Logs, Cost Control, Tracing, Reporting

**Time:** 30 min · **Type:** Lab · **Outcome:** learners manage spend, reload past sessions, and produce a report.

## 1. Cost control (do this first, always)

Agents cost money per token and can loop. Defenses, from our `.env`:

| Setting | Effect |
|:--|:--|
| `CAI_PRICE_LIMIT="1.00"` | CAI stops the session when spend hits $1 |
| `CAI_MAX_TURNS="30"` | caps autonomous turns |
| `/cost` (aliases `/costs`, `/usage`) | shows tokens and dollars spent so far |

In the REPL, check spend any time with `/cost`. Change the limit at runtime via `/config` (find the
`CAI_PRICE_LIMIT` row number, then `/config set <number> 0.50`). Use a cheaper model
(`gpt-4o-mini`, `deepseek-chat`, local Ollama) for practice, a stronger one for real work.

## 2. Logs and replaying sessions

CAI writes a **JSONL log** of every run into `logs/` in the folder you launched from, and prints the
path at startup (highlighted). That log is the session: every prompt, tool call, and result.

Reload a past session into the current agent's context with `/load`:

```
CAI> /load logs/cai_20261201_….jsonl      # into the current agent
CAI> /load <file> all                      # distribute across all agents
CAI> /load                                 # defaults to logs/last ; alias /l
```

This is CAI's recommended **in-context learning** workflow: instead of long-term memory, feed
relevant prior logs back in so the model reasons with them. Useful for resuming an engagement the
next day.

Other history tools:

| Command | Does |
|:--|:--|
| `/history` | view the conversation (`/history search <term>`, `/history agent <name>`) |
| `/compact` | AI-summarize a long history to free the context window |
| `/flush` | clear history and start clean |
| `/memory list` · `/memory save <name>` · `/memory apply <name>` | save/apply reusable memory snapshots |

## 3. Tracing (optional, instructor demo)

CAI supports OpenTelemetry tracing via **Phoenix** for a visual timeline of agent steps, tool calls,
and tokens. It's off in our `.env` (`CAI_TRACING=false`) because it needs a collector. To try it:

```bash
pip install arize-phoenix
python -m phoenix.server.main serve      # opens a local UI
CAI_TRACING=true cai
```

Then open the Phoenix UI to inspect the run. Keep it optional — not needed for the capstone.

## 4. Reporting

CAI has a `reporting_agent` and a report mode. Two ways to get a written report:

**A. Ask any agent** at the end of a session:

```
CAI> Write a markdown penetration-test report of this session: scope, methodology, findings
     (severity, evidence, remediation), and an executive summary. Only include things you proved.
```

**B. Use the reporting agent** (or a parallel reporter, Module 09): `/agent select reporting_agent`.

Save it with `$ `-shell redirection or copy from the terminal. A good report insists on **evidence
for every finding** — the same discipline from Modules 06–07.

## 5. Lab (20 min)

1. Run any scoped task against the lab, then `/cost`. Lower `CAI_PRICE_LIMIT` and re-run to see the
   stop behavior.
2. Find today's JSONL log under `logs/`. `/flush`, then `/load` it back and confirm context returns
   with `/history`.
3. Produce a `report.md` for one lab target using method A or B.
4. (Optional) Try `/compact` on a long session and compare `/cost` before/after your next turn.

## Check

- [ ] You hit (or observed) the price limit deliberately
- [ ] You reloaded a session from its JSONL log
- [ ] You produced `report.md` with evidence-backed findings
