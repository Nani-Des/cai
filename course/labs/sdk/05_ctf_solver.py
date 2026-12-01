"""
Exercise 05 — a small tool-using agent that solves an offline CTF challenge.

    python labs/sdk/05_ctf_solver.py

Shows: a scoped agent + one shell tool can work a real (local, offline) task end to end.
Target: labs/ctf-offline/challenges/01_layers.txt (generate it first with lab_up.sh or
make_challenges.py). This is the programmatic version of the Module 07 demo.
"""
import asyncio
import os
from pathlib import Path

from dotenv import load_dotenv
from openai import AsyncOpenAI

from cai.sdk.agents import Agent, OpenAIChatCompletionsModel, Runner, set_tracing_disabled
from cai.tools.reconnaissance.generic_linux_command import generic_linux_command

load_dotenv()
set_tracing_disabled(True)

CHALLENGES = Path(__file__).resolve().parents[1] / "ctf-offline" / "challenges"

agent = Agent(
    name="CTF Solver",
    instructions=(
        "You solve offline CTF challenges. Work only with files in the given directory and use "
        "no network. The flag format is CAI{...}. Use generic_linux_command to inspect and decode. "
        "Explain each step briefly, then state the final flag on its own line as FLAG: CAI{...}."
    ),
    tools=[generic_linux_command],
    model=OpenAIChatCompletionsModel(
        model=os.getenv("CAI_MODEL", "openai/gpt-4o"),
        openai_client=AsyncOpenAI(),
    ),
)


async def main() -> None:
    target = CHALLENGES / "01_layers.txt"
    if not target.exists():
        raise SystemExit(f"{target} not found — run: python labs/ctf-offline/make_challenges.py")
    prompt = (
        f"Solve the challenge in the file {target}. It contains a flag that has been encoded "
        f"more than once. Decode it step by step."
    )
    result = await Runner.run(agent, prompt)
    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main())
