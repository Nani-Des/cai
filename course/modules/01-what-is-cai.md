# Module 01 — What is CAI?

**Time:** 40 min · **Type:** Talk · **Outcome:** learners can explain what CAI is, how it is built, and its current (archived) status.

## 1. One-sentence definition

**CAI (Cybersecurity AI)** is an open-source Python framework by Alias Robotics for building and
running AI agents that perform offensive and defensive security tasks: an LLM *reasons*, then
*acts* by calling tools (shell commands, web requests, code), observes results, and repeats.

## 2. Timeline and status

```
2023  PentestGPT        LLM *guides a human* pentester           (USENIX Security '24)
Apr 2025  CAI released  AI *acts*, human guides  — "bug bounty-ready"
Dec 2025  0.5.10        last open-source release on PyPI          ← what we install
Aug 2026  v1.1.5        last professional (paid) release          ← the ../new/cai tree
2026  Archived          successor: Cybersecurity Superintelligence (CSI), commercial
```

Key facts from the archive README (`new/cai/README.md`):

- ~9.8k GitHub stars, ~1.4k forks, 103 authors, 18 research papers, 30+ CVEs.
- #1 AI team at HTB "AI vs Humans", #1 at Neurogrid CTF (41/45 flags, $50k prize),
  rank #1 during hours 7–8 of the Dragos OT CTF 2025.
- The framework paper reports agents **3,600× faster** than human pentesters on some tasks and
  **156× cheaper**. (Discuss: faster on *which* tasks? CTF-style, well-bounded ones.)
- **No more releases, fixes or support.** Known weaknesses, including the prompt-injection classes
  the authors themselves documented, will not be fixed in CAI.
- `alias` models (alias0/1/2/3) are **not** available through the open package. We use other
  providers (OpenAI, Anthropic, OpenRouter, DeepSeek, Ollama…) via LiteLLM (300+ models).

**Teaching angle:** CAI is now best seen as a well-documented *research artifact* and a teaching
platform for agentic security, which is exactly what this course uses it for.

## 3. Architecture: the 8 pillars

```
                  ┌───────────────┐           ┌───────────┐
                  │      HITL     │◀─────────▶│   Turns   │
                  └───────┬───────┘           └───────────┘
                          ▼
┌───────────┐       ┌───────────┐       ┌───────────┐      ┌───────────┐
│  Patterns │◀─────▶│  Handoffs │◀─────▶│   Agents  │◀────▶│    LLMs   │
└───────────┘       └─────┬─────┘       └─────┬─────┘      └───────────┘
                          │                   ▼
┌────────────┐       ┌────┴──────┐       ┌───────────┐     ┌────────────┐
│ Extensions │◀────▶ │  Tracing  │       │   Tools   │◀──▶ │ Guardrails │
└────────────┘       └───────────┘       └───────────┘     └────────────┘
```

| Pillar | What it is | Where you'll see it |
|:--|:--|:--|
| **Agents** | An LLM + instructions + tools, running the **ReAct** loop (Reason → Act → Observe) | Modules 04, 08 |
| **Tools** | Python functions the LLM can call: `generic_linux_command`, `execute_code`, web search, `nmap`, `curl`… grouped by kill-chain phase (recon, exploitation, privesc, lateral, exfiltration, C2) | 06, 08 |
| **Handoffs** | One agent transferring control to a specialist (e.g., CTF agent → flag discriminator). Implemented as a tool call like `transfer_to_flag_discriminator` | 08 |
| **Patterns** | How agents are organized: swarm, hierarchical, chain-of-thought, auction-based, recursive | 09 |
| **Turns** | An *interaction* = one LLM step + its tool calls. A *turn* = interactions until the agent stops | 04, 12 |
| **Tracing** | OpenTelemetry / Phoenix traces + JSONL logs of every step | 12 |
| **Guardrails** | Input/output checks against prompt injection and dangerous commands | 11 |
| **HITL** | Human-in-the-loop: `Ctrl+C` interrupts the agent so you can steer it | 04 |

CAI's agent core is derived from OpenAI's `openai-agents-python` (MIT), with model routing from
LiteLLM, and is exposed in Python as `cai.sdk.agents`.

## 4. Built-in agents (0.5.10)

Select with `/agent` in the REPL or `CAI_AGENT_TYPE=<name>`:

| Agent key | Role |
|:--|:--|
| `one_tool_agent` | **Default.** Minimal CTF agent with a single Linux-command tool |
| `redteam_agent` | Offensive: recon → exploitation → privilege escalation |
| `blueteam_agent` | Defensive: hardening, monitoring, incident response |
| `bug_bounter_agent` | Bug-bounty style web/API vulnerability hunting |
| `web_pentester_agent` | Web application pentesting |
| `retester_agent` | Re-verifies reported vulnerabilities (inspired HackerOne's dedup agent) |
| `dfir_agent` | Digital forensics and incident response |
| `network_security_analyzer_agent` | Network/pcap analysis |
| `reverse_engineering_agent` | Binary analysis |
| `memory_analysis_agent` | Memory forensics |
| `wifi_security_agent`, `subghz_sdr_agent` | Wireless / radio (need hardware) |
| `reporting_agent` | Writes reports from findings |
| `thought_agent`, `use_case_agent`, `dns_smtp_agent`, `replay_attack_agent` | Specialized helpers |

## 5. The research (pick 2–3 to discuss)

| Paper | Takeaway for students |
|:--|:--|
| *CAI: An Open, Bug Bounty-Ready Cybersecurity AI* (arXiv:2504.06017) | The framework itself and its benchmarks |
| *The Dangerous Gap Between Automation and Autonomy* (2506.23592) | 6-level autonomy taxonomy — CAI is *semi*-autonomous by design |
| *Hacking the AI Hackers via Prompt Injection* (2508.21669) | Security tools that read attacker-controlled output are injectable → Module 11 |
| *Evaluating Agentic Cybersecurity in A/D CTFs* (2510.17521) | Agents patched 54% vs. got initial access 28% → defense is easier for agents today |
| *CAIBench* (2510.24317) | How to benchmark security agents |
| *The World's Top AI Agent for Security CTF* (2512.02654) | Argues Jeopardy CTFs are now "solved" for AI |
| *CAI Fluency* (2508.13588) | The educational framework this kind of course is based on |
| *CAI Dataset* (2605.28146) | 230k sessions: people paste secrets into cloud LLMs → privacy lesson |

Free video series ("CAI Fluency", YouTube) — Ep. 0 *What is CAI?* and Ep. 3 *Vibe-Hacking* are
good 10-minute pre-class viewing (links in `new/cai/README.md`).

## Check (3 questions)

1. What is the difference between an *interaction* and a *turn*?
2. Why can't we use the `alias1` model in this course?
3. Name two risks of using an archived offensive framework.
