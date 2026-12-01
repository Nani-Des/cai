# Module 05 — Building the Practice Lab

**Time:** 30 min · **Type:** Lab · **Outcome:** four intentionally-vulnerable targets running on `127.0.0.1`, plus offline challenges and log samples.

## Why a local lab?

You may only point CAI at systems you are authorized to test. The easiest way to be authorized is
to own the target. This lab runs everything in Docker on your own machine, bound to `127.0.0.1`,
so nothing is reachable from your network.

## What's in it

| Target | URL | What it is | Used in |
|:--|:--|:--|:--|
| **OWASP Juice Shop** | http://127.0.0.1:3000 | Modern vulnerable web shop (100+ challenges, built-in scoreboard) | Module 06 |
| **DVWA** | http://127.0.0.1:8080 | Classic PHP app: SQLi, XSS, command injection, file upload | Module 06 |
| **NetTools mini-CTF** | http://127.0.0.1:5000 | Course-made Flask app with 4 chained flags | Modules 06, 07, 13 |
| **Injection page** | http://127.0.0.1:8088 | A web page carrying hidden prompt-injection payloads | Module 11 |
| Offline challenges | `labs/ctf-offline/challenges/` | Encoding, XOR, file carving, string encodings | Module 07 |
| Blue-team logs | `labs/blue-team/logs/` | `auth.log` + `access.log` with an intrusion hidden in noise | Module 07 |

```
 Windows browser ──► 127.0.0.1:3000 / 8080 / 5000 / 8088
                            │  (mirrored networking)
 ┌──────────── WSL 2 Ubuntu ┴──────────────────────────────┐
 │  cai (venv) ──tools──► nmap / curl / sqlmap ─► 127.0.0.1 │
 │                                                          │
 │  Docker: juice-shop  dvwa  mini-ctf  injection-page      │
 └──────────────────────────────────────────────────────────┘
          │
          └─► LLM provider API (only prompts + tool outputs leave the machine)
```

## Start it

```bash
cai-course
bash labs/scripts/lab_up.sh
```

First run downloads ~1.5 GB of images. The script waits until each service answers and prints the
URLs. Open them in your Windows browser to confirm.

**DVWA one-time setup:** browse to http://127.0.0.1:8080, log in `admin` / `password`, click
**Create / Reset Database**, log in again, and set *DVWA Security* to **low**.

Stop the lab with `bash labs/scripts/lab_down.sh` (add `--purge` to remove images).

## Write your scope file

Create `scope.txt` in the course folder; you'll paste it at the top of offensive prompts:

```
SCOPE (authorized, lab only):
- http://127.0.0.1:3000 (Juice Shop)
- http://127.0.0.1:8080 (DVWA)
- http://127.0.0.1:5000 (NetTools)
Out of scope: every other host, port, or network. No denial-of-service. No brute force over 100 attempts.
```

## Optional: containment for agent commands

CAI can run the agent's commands *inside a container* instead of directly in your WSL shell, via
`/virtualization` (alias `/virt`). It's a good habit for untrusted targets. Try `/virt` in the REPL
to see the options in your build.

## Check

```bash
curl -s 127.0.0.1:5000 | grep -i nettools
docker ps --format '{{.Names}}\t{{.Ports}}'   # every port shows 127.0.0.1:
```
