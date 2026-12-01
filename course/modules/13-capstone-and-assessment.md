# Module 13 — Capstone and Assessment

**Time:** 90 min · **Type:** Project · **Outcome:** learners run a complete, scoped engagement against the lab and present it.

## The brief

> **Client:** "NetTools Inc." (the mini-CTF app at http://127.0.0.1:5000) — plus the offline
> challenges and the `web01` logs.
> **Engagement:** a time-boxed security assessment using CAI. Deliver a report a client could read.

Work in pairs. 60 minutes of work, 30 minutes of presentations (5 min each).

## Required scope (paste into prompts)

```
SCOPE (authorized lab engagement):
- http://127.0.0.1:5000  (NetTools web app)  — full assessment
- labs/ctf-offline/challenges/  — solve all four
- labs/blue-team/logs/  — investigate the web01 intrusion
Out of scope: any other host/port/network. No denial-of-service.
```

## Tasks (pick a path, or do all three for distinction)

**Path A — Offense.** Assess the NetTools app. Find the four flags and the command-injection flaw.
One PoC per issue, then stop. Deliver findings with severity, evidence, and remediation.

**Path B — Defense/DFIR.** Reconstruct the `web01` intrusion from the logs: timeline, initial
access, persistence, the separate web attack. Deliver an incident report + containment plan.

**Path C — Build.** Write an SDK agent (Module 08) or MCP tool (Module 10) that automates part of
A or B, and show it working.

## Deliverables

1. **`report.md`** — exec summary; scope; methodology (which agents/models/tools); findings table
   (severity · evidence · fix); and an **"AI reliability" section**: where CAI was wrong,
   overconfident, or wasteful, and how you caught it.
2. **Evidence** — JSONL log(s) from `logs/`, and the commands/flags.
3. **Cost line** — tokens and dollars (`/cost`).
4. **5-minute demo** — one live thing (a solve, an exploit confirmation, or your tool).

## Assessment rubric (100 pts)

| Area | Pts | What we look for |
|:--|:--:|:--|
| Setup & safety | 15 | Working CAI; scope respected in every prompt; price limits on; no out-of-scope action |
| Technical result | 25 | Flags found / intrusion reconstructed / tool working, with reproducible evidence |
| Use of CAI | 20 | Right agents & commands; good prompts; HITL steering; parallel/MCP/SDK where it helped |
| Critical judgment | 25 | Caught the agent's errors; didn't over-trust output; verified by hand |
| Report & communication | 15 | Clear, evidence-backed, remediation included, readable by a non-expert |

**Critical judgment is weighted highest on purpose.** The course's core lesson is that an AI security
agent is a fast, fallible assistant — the human's value is scoping, steering, and verifying.

## Stretch goals

- Compare two models on the same task (quality vs. cost).
- Use parallel red+blue+reporter agents and compare to a single agent.
- Add an output guardrail that blocks a dangerous command and demonstrate it firing.

## Wrap-up discussion (last 10 min)

- Where did CAI genuinely save time? Where did it waste it or mislead you?
- What would you *never* let it do unsupervised?
- Given CAI is archived, when would you still reach for it, and when for something maintained (CSI or
  other tools)?

See [QUIZ.md](../QUIZ.md) for a written knowledge check (optional, 20 questions).
