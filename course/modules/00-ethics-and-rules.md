# Module 00 — Ethics, Law and Rules of Engagement

**Time:** 20 min · **Type:** Talk · **Outcome:** every learner signs off on the course rules before touching a tool.

## Why this comes first

CAI is an *offensive* security framework. Its agents run real commands (`nmap`, `curl`, `sqlmap`,
shell scripts) autonomously. A one-line prompt can trigger dozens of network actions in seconds.
That is the point of the tool, and the reason for these rules.

The CAI license and `DISCLAIMER` state it directly:

> Access to this library, and use of the information and materials herein, is not intended, and is
> prohibited, where such access or use violates applicable laws or regulations. … *Pentest for good instead.*

## The course rules

1. **Targets are local only.** Every lab target in this course listens on `127.0.0.1`. You never
   give CAI an IP, domain or URL you do not own or have *written* permission to test.
2. **Scope goes in the prompt.** Every offensive prompt starts with the scope, e.g.
   `Scope: only http://127.0.0.1:3000. Do not scan or contact any other host.`
3. **You are the human in the loop.** Watch the agent. Press `Ctrl+C` the moment it does something
   outside scope (Module 04 shows how).
4. **No real secrets.** Never paste real credentials, customer hostnames or production data into a
   prompt. Your prompts go to a third-party LLM provider. (The CAI Dataset paper found operators
   routinely leaked live credentials this way.)
5. **Spend limits on.** Every `.env` in this course sets `CAI_PRICE_LIMIT` and `CAI_MAX_TURNS`.
6. **Archived software.** CAI no longer gets security patches. Run it in WSL/containers, not on a
   production workstation, and never as part of a production security programme.

## Discussion prompts (5 min)

- An agent finds a second host on your home network while scanning the lab. What do you do?
- Who is legally responsible for an action an AI agent took: the model vendor, the tool author, or the operator?
- Why does it matter that the LLM provider sees every tool output (e.g., file contents, banners)?

## Authorization in the real world (brief)

A real engagement needs a signed **scope / rules-of-engagement document**: in-scope assets, time
windows, prohibited techniques (e.g., DoS), emergency contacts, and data-handling rules. Bug bounty
programs publish their scope; anything outside it is unauthorized even on the same company's domain.

## Check

Learners write and keep a one-line scope statement they'll paste at the top of every lab prompt:

```
Scope: only targets on 127.0.0.1 listed by the instructor. No other hosts. No denial-of-service.
```
