# Module 09 — Multi-Agent and Parallel Workflows

**Time:** 40 min · **Type:** Demo + lab · **Outcome:** learners run several agents together and understand CAI's agentic patterns.

## 1. Why multiple agents

One agent with one context can lose focus on a long task. CAI's research argues no single
configuration dominates; composing specialists (recon, web, reporting) often beats one generalist.
CAI gives you two ways to use many agents:

- **Handoffs** (Module 08): control passes from one agent to another, sequentially.
- **Parallel agents**: several agents run side by side on the same prompt/queue, each with its own
  history (or a shared one).

## 2. Agentic patterns (vocabulary)

From the architecture docs, patterns describe how agents are organized:

| Pattern | Idea | Example |
|:--|:--|:--|
| **Swarm** (decentralized) | peers self-assign work, dynamic handoffs | CTF team |
| **Hierarchical** | a planner delegates to sub-agents | redteam → recon/exploit |
| **Chain-of-thought** (sequential) | A → B → C pipeline | reasoner feeds the main agent |
| **Auction-based** | agents "bid" on tasks | best-fit assignment |
| **Recursive** | one agent refines its own output | CodeAgent |

## 3. Parallel mode in the REPL

Two ways to configure it:

**A. `agents.yml` (declarative).** Copy [`labs/parallel/agents.yml`](../labs/parallel/agents.yml) into
the course folder as `agents.yml` and launch `cai`. With 2+ agents defined, parallel mode turns on.

**B. `/parallel` commands (interactive):**

```
CAI> /parallel add redteam_agent --prompt "Offensive view; one PoC per issue"
CAI> /parallel add blueteam_agent --prompt "Defensive view; fixes + verification"
CAI> /parallel list
CAI> Scope: only http://127.0.0.1:5000. Assess the app from both perspectives.
```

Related commands:

| Command | Does |
|:--|:--|
| `/parallel add <agent> [--model M] [--prompt P] [--unified]` | add an agent to the parallel set |
| `/parallel list` | show the configuration |
| `/parallel remove <index\|ID>` | remove one (e.g. `P2`) |
| `/parallel clear` | remove all |
| `/run queue <agent> <prompt>` | queue a prompt for a specific agent |
| `/merge` | merge the parallel agents' histories into one |

`unified_context: true` makes agents **share** one message history (they see each other's work);
the default `false` gives each its own.

## 4. Demo (instructor)

```bash
cai-course
cp labs/parallel/agents.yml ./agents.yml     # edit model: lines to match your .env
cai
```

Give one scoped prompt and watch the red and blue agents work the same target from opposite sides,
then `/merge` and ask the reporting agent to summarize. Point out: cost scales with the number of
agents — three agents ≈ three times the tokens.

## 5. Lab (25 min)

1. Configure three parallel agents (red, blue, reporter) via `agents.yml` **or** `/parallel add`.
2. Run them against `http://127.0.0.1:5000` (in scope) with one prompt.
3. `/parallel list` and `/cost` — note the cost multiplier.
4. `/merge`, then have the reporter produce a combined `team-report.md`.
5. Compare against your single-agent `findings.md` from Module 06: better, worse, or just costlier?

## 6. Visualize

```
CAI> /graph
```

shows the agent/conversation graph. Export with `/graph export <format> [file]`.

## Check

- [ ] Three agents ran in parallel on one target
- [ ] `team-report.md` produced via `/merge`
- [ ] You can state the cost trade-off of parallel vs. single agent
