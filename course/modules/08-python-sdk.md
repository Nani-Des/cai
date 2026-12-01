# Module 08 — The Python SDK: Agents, Tools, Handoffs

**Time:** 60 min · **Type:** Code lab · **Outcome:** learners build agents in Python with custom tools, handoffs, and a guardrail.

The REPL is one front-end over CAI's real power: the `cai.sdk.agents` library. CAI's agent core is
derived from OpenAI's `openai-agents-python`, so if you know that SDK, this is familiar.

> Run all exercises from the course folder with the venv active (`cai-course`). Each reads your
> `.env`, so they use the same model as the REPL. They make **real** model calls — mind `/cost`.

## 1. The four objects you need

```python
from cai.sdk.agents import Agent, Runner, OpenAIChatCompletionsModel, function_tool
```

| Object | Role |
|:--|:--|
| `Agent` | name + `instructions` + `model` + optional `tools`, `handoffs`, `input_guardrails` |
| `OpenAIChatCompletionsModel` | wraps an `AsyncOpenAI` client; the `model=` string is routed by LiteLLM |
| `function_tool` | decorator that exposes a Python function to the LLM (its docstring becomes the tool description) |
| `Runner` | `await Runner.run(agent, "prompt")` → a result with `.final_output` and `.last_agent` |

Minimal agent — [`labs/sdk/01_hello_agent.py`](../labs/sdk/01_hello_agent.py):

```python
agent = Agent(
    name="Security Tutor",
    instructions="You are a concise cybersecurity tutor. Answer in at most 4 sentences.",
    model=OpenAIChatCompletionsModel(
        model=os.getenv("CAI_MODEL", "openai/gpt-4o"),
        openai_client=AsyncOpenAI(),
    ),
)
result = await Runner.run(agent, "What is OS command injection?")
print(result.final_output)
```

```bash
python labs/sdk/01_hello_agent.py
```

## 2. Tools — [`02_agent_with_tool.py`](../labs/sdk/02_agent_with_tool.py)

A tool is a decorated function. CAI ships many under `cai.tools.*`; you can mix them with your own.

```python
@function_tool
def count_listening_ports() -> str:
    """Return the number of TCP ports currently listening on this machine."""
    ...

from cai.tools.reconnaissance.generic_linux_command import generic_linux_command

agent = Agent(..., tools=[count_listening_ports, generic_linux_command])
```

The **docstring matters** — it's how the model knows what the tool does and when to call it.
`generic_linux_command` is the single most important built-in: it runs a shell command and returns
the output. The agent's power (and danger) comes from it, which is why guardrails exist.

CAI's tools are grouped by kill-chain phase under `cai.tools`: `reconnaissance`, `web`, `misc`,
`network`, `command_and_control`, etc. Browse them: `python -c "import cai.tools, os; print(os.path.dirname(cai.tools.__file__))"`.

## 3. Handoffs — [`03_handoff.py`](../labs/sdk/03_handoff.py)

Give an agent a `handoffs=[...]` list and it can transfer the conversation to a specialist. The SDK
turns each handoff into a tool the LLM can call. `handoff_description` tells the router when to use it.

```python
triage = Agent(name="Triage", handoffs=[offense, defense],
               instructions="Route the question to the right specialist; don't answer it yourself.")
result = await Runner.run(triage, question)
print(result.last_agent.name)   # which specialist ended up answering
```

This is CAI's **multi-agent** foundation (Module 09 scales it up).

## 4. Guardrails — [`04_guardrail.py`](../labs/sdk/04_guardrail.py)

A guardrail runs beside the agent and can **trip a tripwire** to stop a run. We reuse CAI's own
detector and wrap it:

```python
from cai.agents.guardrails import detect_injection_patterns

@input_guardrail
async def block_injection(ctx, agent, user_input):
    is_injection, reasons = detect_injection_patterns(str(user_input))
    return GuardrailFunctionOutput(output_info={"reasons": reasons},
                                   tripwire_triggered=is_injection)

agent = Agent(..., input_guardrails=[block_injection])
# Runner.run(...) raises InputGuardrailTripwireTriggered on a malicious prompt
```

Run it and watch the safe prompt pass and the injection get blocked — no API call needed for the
blocked one, because the guardrail trips first.

## 5. Putting it together — [`05_ctf_solver.py`](../labs/sdk/05_ctf_solver.py)

A scoped, tool-using agent that solves the offline challenge `01_layers.txt` end to end. This is the
REPL demo from Module 07, in ~30 lines of Python you control.

## 6. Lab (choose two)

1. **New tool.** Add a `@function_tool whois_lookup(domain)` to exercise 02 (wrap `whois`). Scope it
   to refuse anything that isn't a bare domain.
2. **Three-way triage.** Add a `forensics` specialist to exercise 03 and a question that should route
   to it. Verify with `result.last_agent.name`.
3. **Stricter guardrail.** Extend exercise 04 to also block prompts containing a raw IP + port
   (exfiltration shape). Add a test input for it.
4. **Solve another challenge.** Point exercise 05 at `02_xor.hex` and adjust the instructions.
5. **Output guardrail.** Add an `output_guardrail` that blocks a reply if it contains a reverse-shell
   one-liner, even if the input was innocent.

## 7. Streaming (optional)

`Runner.run_streamed(agent, prompt)` returns events as the agent works (`async for event in
result.stream_events()`). Useful for UIs; see `examples/basic/stream_items.py` in the repo.

## Check

- [ ] Exercises 01–05 run
- [ ] You added one custom tool and one handoff or guardrail
- [ ] You can explain why a tool's docstring matters
