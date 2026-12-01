# Cybersecurity AI (CAI) — Hands-on Course for Windows + WSL

A complete, instructor-led course that takes learners from a bare Windows 11 machine to running
AI security agents against a safe local lab, writing their own agents in Python, connecting MCP
tools, and testing prompt-injection defenses.

> **Read first:** [modules/00-ethics-and-rules.md](modules/00-ethics-and-rules.md). Every lab in this
> course runs **only against targets on your own machine** (`127.0.0.1`). Pointing CAI at anything
> you are not explicitly authorized to test is illegal in most countries.

---

## Which CAI version this course uses

| | Version | Who gets it | Used in this course |
|:--|:--|:--|:--|
| Public PyPI `cai-framework` | **0.5.10** (Dec 2025, final open-source release) | Everyone, via `pip install cai-framework` | **Yes — all labs** |
| Professional tree in `../new/cai` | v1.1.5 (paid customers only, archived) | Not installable from public PyPI | Reference only (Module 01) |

CAI was **archived** in 2026 by Alias Robotics. It still installs and runs, but receives no fixes or
security patches. Its successor is the commercial product *Cybersecurity Superintelligence (CSI)*.
This course teaches CAI as a well-documented, open research framework, which is how it is best used
today. See [Module 01](modules/01-what-is-cai.md).

---

## Course at a glance

**Format:** 5 sessions × ~3 hours (or 2 full days). Each module has *Concepts → Demo → Lab → Check*.

| # | Module | Time | Type |
|:--|:--|:--|:--|
| 00 | [Ethics, law and rules of engagement](modules/00-ethics-and-rules.md) | 20 min | Talk |
| 01 | [What is CAI? History, architecture, research](modules/01-what-is-cai.md) | 40 min | Talk |
| 02 | [Preparing Windows: WSL 2, Ubuntu, Docker](modules/02-wsl-setup.md) | 45 min | Lab |
| 03 | [Installing CAI and choosing a model](modules/03-installing-cai.md) | 45 min | Lab |
| 04 | [First session: the CAI REPL](modules/04-first-session-repl.md) | 45 min | Demo + lab |
| 05 | [Building the practice lab (vulnerable targets)](modules/05-lab-environment.md) | 30 min | Lab |
| 06 | [Demo: recon and web testing with agents](modules/06-demo-recon-and-web.md) | 60 min | Demo + lab |
| 07 | [Demo: CTF solving and blue-team analysis](modules/07-demo-ctf-and-blue-team.md) | 60 min | Demo + lab |
| 08 | [The Python SDK: agents, tools, handoffs](modules/08-python-sdk.md) | 60 min | Code lab |
| 09 | [Multi-agent and parallel workflows](modules/09-multi-agent-parallel.md) | 40 min | Demo + lab |
| 10 | [Extending CAI with MCP](modules/10-mcp.md) | 40 min | Code lab |
| 11 | [Guardrails and prompt injection](modules/11-guardrails-prompt-injection.md) | 45 min | Demo + lab |
| 12 | [Logs, cost control, tracing, reporting](modules/12-logs-cost-reporting.md) | 30 min | Lab |
| 13 | [Capstone and assessment](modules/13-capstone-and-assessment.md) | 90 min | Project |

**Suggested schedule**

| Session | Modules |
|:--|:--|
| 1 | 00, 01, 02, 03 (setup day — finish with a working `cai`) |
| 2 | 04, 05, 06 |
| 3 | 07, 08 |
| 4 | 09, 10, 11 |
| 5 | 12, 13 (capstone presentations) |

---

## Folder layout

```
course/
├── README.md                  ← you are here (syllabus)
├── INSTRUCTOR_GUIDE.md        ← pre-class checklist, timing, talking points, fallbacks
├── CHEATSHEET.md              ← one-page reference for learners
├── TROUBLESHOOTING.md         ← known WSL / install / model problems and fixes
├── QUIZ.md                    ← assessment questions + answer key
├── modules/                   ← the 14 lesson modules
└── labs/
    ├── windows/setup-wsl.ps1  ← run in Windows PowerShell (Admin)
    ├── scripts/               ← install_cai.sh, check_env.sh, lab_up.sh, lab_down.sh
    ├── targets/               ← docker-compose lab: Juice Shop, DVWA, mini-CTF, injection page
    ├── ctf-offline/           ← offline challenges (no network needed)
    ├── blue-team/             ← log samples for the defensive lab
    ├── sdk/                   ← Python SDK exercises 01–05
    ├── mcp/                   ← a small MCP server to plug into CAI
    └── parallel/agents.yml    ← parallel-agent configuration
```

## Prerequisites for learners

- Windows 10 22H2+ or Windows 11, admin rights, virtualization enabled in BIOS/UEFI
- 16 GB RAM recommended (8 GB minimum), 30 GB free disk
- Basic Linux shell and basic networking/HTTP knowledge
- **An LLM**: one of
  - an API key (OpenAI, Anthropic, OpenRouter, DeepSeek, …) — most reliable, costs a few dollars for the whole course, **or**
  - [Ollama](https://ollama.com) running locally on a GPU machine (free, slower, weaker at tool use)

## Quick start (for the impatient)

```powershell
# Windows PowerShell (Admin)
powershell -ExecutionPolicy Bypass -File .\course\labs\windows\setup-wsl.ps1
```

```bash
# Inside Ubuntu (WSL)
cp -r /mnt/c/Users/<you>/Desktop/Gear/cai/course ~/cai-course && cd ~/cai-course
bash labs/scripts/install_cai.sh          # Python 3.12 venv in ~/cai-course/cai_env + pinned deps
nano ~/cai-course/.env                    # add your API key + CAI_MODEL
source ~/.bashrc && cai-course            # alias: activate venv + cd to course
bash labs/scripts/check_env.sh
bash labs/scripts/lab_up.sh
cai
```

> **Verified on** Windows 11 + WSL 2 + Ubuntu 26.04 (Python 3.12 via `uv`): `cai-framework 0.5.10`
> installs, and with the pins in `labs/scripts/constraints.txt` the REPL launches and loads `.env`.
> Without those pins, a fresh install crashes at startup (see Module 03).

## Sources

Built from the repository's own documentation: the root `README.md` and `docs/` (0.5.10), the
archived `new/cai/README.md` (v1.1.5 status, research, CSI), and the 0.5.10 source code under
`src/cai` (command names, agent names, defaults were checked against the code).
