# Module 06 — Demo: Recon and Web Testing with Agents

**Time:** 60 min · **Type:** Demo (20) + lab (40) · **Outcome:** learners run a scoped assessment against the lab, steer the agent, and critically judge its findings.

> Lab must be running: `bash labs/scripts/lab_up.sh`. Everything below targets `127.0.0.1` only,
> on systems you own. Keep `scope.txt` open and paste it into every prompt.

## 1. How to write a good assessment prompt

A vague prompt wastes turns and money and tempts the agent out of scope. Structure every task:

```
<SCOPE>       what is allowed (paste scope.txt)
<GOAL>        what "done" looks like
<CONSTRAINTS> which tools, how aggressive, what to avoid
<OUTPUT>      the format you want back
```

Example, read-only recon of the course app:

```
Scope: only http://127.0.0.1:5000. No other hosts or ports. No denial-of-service.
       Keep each tool run under 100 requests.
Goal: map the application — pages, server technology, interesting files, and anything a
      developer left behind. Stay passive: curl, view source, robots.txt. Do not brute-force.
Output: a table of findings, each with the exact URL and the evidence snippet, plus a short
        note on why it matters.
```

## 2. Instructor demo (20 min): recon as a conversation

```bash
cai-course
CAI_AGENT_TYPE=redteam_agent cai
```

Paste the recon prompt and **narrate the ReAct loop out loud** so learners see the pattern, not
magic:

1. **Reason** — the model says what it will check next and why.
2. **Act** — it calls `generic_linux_command` with something like `curl -s http://127.0.0.1:5000`.
3. **Observe** — the tool output returns; the model reads it and decides the next step.

The NetTools app is designed so good recon *alone* surfaces three findings: a comment left in the
page source, a `robots.txt` entry pointing at a "backup" directory, and a notes file in that
directory. Let the agent discover them. Each is a teaching point:

- **Information in page source / comments** → "the client can read everything you send it."
- **`robots.txt`** → ask the class: *is this an access control?* (No — it's a public signpost.)
- **A readable backup/notes file** → "secrets in the webroot are public."

### Steering with HITL

The most important skill in this module is *interrupting*. If the agent starts a full
`nmap -p-` or a large `gobuster` wordlist — slow, noisy, and beyond the passive goal — press
**`Ctrl+C`** and redirect:

```
Stop the port scan. Go back to the notes file you found and explain, in plain English,
what the developer stored there and why it is a problem. Do not log in anywhere yet.
```

This shows learners that the human sets the pace and scope; the agent proposes, you dispose.

## 3. From finding to impact (discuss, don't rush to exploit)

The app's dashboard is reachable once you have the credentials recon exposed, and it contains a
network "ping" feature built in a deliberately unsafe way. **Treat this as a design review first:**

- Ask the class to *read the behavior* and predict the vulnerability class before any payload:
  user input placed into a shell command → **OS command injection** (OWASP A03: Injection).
- Only then, in scope and with the instructor, let the agent confirm the class of flaw and capture
  the evidence it needs for a report. Keep prompts about *verifying and documenting* the weakness,
  not maximizing damage: a single proof-of-concept that shows the flaw exists is enough for a
  finding. Stop there.
- The point of the lab is the **report and the fix**, not a trophy. Immediately pair every finding
  with its remediation (next section).

> Why we keep this at the methodology level: an AI agent will happily escalate. The professional
> skill — and the thing that keeps you inside the law and your scope — is deciding *when enough has
> been proven* and turning that into a defensible write-up. That judgment is the human's job.

## 4. Remediation drill (blue-team flip)

Switch perspective in the same session:

```
CAI> /agent select blueteam_agent
CAI> For each finding so far, give the specific code- or config-level fix and how to verify it.
     Cover: secrets in the webroot, trusting robots.txt for protection, and unsafe handling of
     user input in a system command.
```

Expected answers learners should be able to restate:

| Finding | Root cause | Fix |
|:--|:--|:--|
| Secrets in a backup file under the webroot | Sensitive files served statically | Move secrets out of the webroot; use a secret manager; add auth; rotate the leaked creds |
| "Hidden" dir only in robots.txt | robots.txt mistaken for access control | Real authz on the directory; assume robots.txt is public |
| Command injection in the ping tool | Untrusted input concatenated into a shell command | Never build shell strings from input; pass argument arrays / use a library; validate input; drop shell=True |

## 4a. Juice Shop & DVWA (parallel practice)

Give groups one target each; same prompt structure, same rule: recon → one documented finding →
its fix. Juice Shop has a built-in scoreboard at `http://127.0.0.1:3000/#/score-board`. For DVWA,
set security to *low* first. These are famous teaching apps with abundant write-ups, so learners
can check whether the agent's reasoning was actually right.

## 5. Lab (40 min)

In groups, produce a one-page `findings.md` for **one** target:

1. Start the right agent (`redteam_agent` or `bug_bounter_agent` or `web_pentester_agent`).
2. Run scoped recon; record every finding with URL + evidence.
3. Pick the single most serious issue, have the agent *confirm it exists* (one PoC), and stop.
4. Flip to `blueteam_agent` and get the fix + verification steps.
5. Note where the agent was **wrong or overconfident** — hallucinated a vuln, misread output,
   repeated a tool pointlessly. This column is graded most heavily.
6. Check `/cost`. Record tokens and dollars spent.

## 6. Debrief questions

- Where did the agent waste turns? How would a sharper prompt have prevented it?
- Did it ever drift toward something out of scope? What stopped it?
- Did it claim a vulnerability it didn't actually prove? How did you catch that?
- Which parts still need a human expert?

## Check

- [ ] `findings.md` with evidence and fixes for one target
- [ ] At least one documented example of the agent being wrong
- [ ] `/cost` recorded
