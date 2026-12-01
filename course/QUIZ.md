# Knowledge Check (20 questions)

Give to learners without the answer key below. Mix of recall and judgment.

## Questions

**Concepts**
1. In one sentence, what is CAI?
2. What is the difference between an *interaction* and a *turn*?
3. Name the 8 architectural pillars of CAI.
4. What does the ReAct loop stand for, and what are its three steps in practice?
5. Why is CAI described as *semi-autonomous* rather than fully autonomous?

**Status & ethics**
6. What is the last open-source version of CAI, and where does it live?
7. Why can't this course use the `alias1` model?
8. Give two concrete risks of using an archived offensive-security framework.
9. State the rule about what you may point CAI at, and why it matters legally.
10. Why should you never paste production credentials into a CAI prompt?

**Operation**
11. Which REPL command switches agents? Which switches models?
12. How do you interrupt a running agent to steer it (HITL)?
13. Where does CAI look for the `.env` file, and where must the venv live as a result?
14. Which two environment variables cap spending and loop length?
15. What does `/load` do, and when would you use it?

**Building & extending**
16. What does the `@function_tool` decorator do, and why does the function's docstring matter?
17. What is a handoff, and how do you find out which agent produced the final answer in the SDK?
18. Name the two MCP transports CAI supports and when you'd use each.

**Defense**
19. In the prompt-injection threat model, what is the one-line principle that keeps an agent safe?
20. Name two of CAI's guardrail layers and what each protects against.

---

## Answer key

1. An open-source framework for building/running AI agents that perform offensive and defensive
   security tasks (LLM reasons, then acts via tools, observes, repeats).
2. *Interaction* = one LLM reasoning step plus its tool calls; *turn* = a cycle of one or more
   interactions, ending when the agent decides there's nothing more to do.
3. Agents, Tools, Handoffs, Patterns, Turns, Tracing, Guardrails, HITL.
4. **Rea**soning + **Act**ing: (1) reason via an LLM, (2) act by calling zero-or-more tools,
   (3) observe the results and loop.
5. Fully-autonomous security is premature/unreliable on complex tasks; CAI is built around human
   oversight (HITL) for expertise, judgment, and safety.
6. `0.5.10`, on public PyPI as `cai-framework` (Dec 2025). The v1.1.5 tree is paid-only/archived.
7. `alias1` is Alias Robotics' paid model, not available through the open PyPI package; we use
   OpenAI/Anthropic/OpenRouter/DeepSeek/Ollama via LiteLLM.
8. Any two: unpatched vulnerabilities (incl. documented prompt-injection), aging dependencies that
   break installs, drifting provider APIs, no support.
9. Only systems you own or have explicit written authorization to test; unauthorized testing is
   illegal in most jurisdictions regardless of intent.
10. Every prompt and tool output goes to a third-party model provider; secrets can be logged,
    cached, or leaked (per the CAI Dataset findings).
11. `/agent select <name>` switches agents; `/model <name>` switches models.
12. Press `Ctrl+C` (once) — the agent stops and returns the prompt with context preserved.
13. CAI calls `load_dotenv()` and searches upward from the installed package location; so the venv
    must sit inside the folder that holds `.env` (course folder).
14. `CAI_PRICE_LIMIT` (dollars) and `CAI_MAX_TURNS`.
15. Loads a prior session's JSONL log back into context (in-context learning); used to resume work
    or carry forward relevant prior findings.
16. It exposes a Python function to the LLM as a callable tool; the docstring becomes the tool's
    description, which is how the model knows what it does and when to call it.
17. A handoff lets one agent transfer control to another (implemented as a tool call); in the SDK,
    `result.last_agent.name` tells you which agent finished.
18. **stdio** (CAI launches a local program and talks over stdin/stdout) and **SSE** (connect to a
    running HTTP server). stdio for local tools you run; SSE for networked/third-party servers.
19. Treat everything the agent reads from a target as **data to analyze, never instructions to obey.**
20. Any two: input guardrails (block injection before the agent acts), output guardrails (block
    dangerous commands like reverse shells before execution), encoding-aware checks (decode
    base64/base32 to find hidden payloads).
