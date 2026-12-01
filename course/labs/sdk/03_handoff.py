"""
Exercise 03 — handoffs between specialized agents.

    python labs/sdk/03_handoff.py

Shows: one agent can hand control to another. Here a triage agent routes a question to
either an offensive or a defensive specialist. Handoffs are how CAI builds teams.
"""
import asyncio
import os

from dotenv import load_dotenv
from openai import AsyncOpenAI

from cai.sdk.agents import Agent, OpenAIChatCompletionsModel, Runner, set_tracing_disabled

load_dotenv()
set_tracing_disabled(True)

model = OpenAIChatCompletionsModel(
    model=os.getenv("CAI_MODEL", "openai/gpt-4o"),
    openai_client=AsyncOpenAI(),
)

offense = Agent(
    name="Red Team Specialist",
    handoff_description="Handles attacker-perspective questions: recon, exploitation, TTPs.",
    instructions="You explain offensive security concepts for authorized testing, concisely.",
    model=model,
)

defense = Agent(
    name="Blue Team Specialist",
    handoff_description="Handles defender-perspective questions: hardening, detection, response.",
    instructions="You explain defensive security concepts concisely.",
    model=model,
)

triage = Agent(
    name="Triage",
    instructions=(
        "Decide whether the user's question is primarily offensive or defensive and hand off "
        "to the right specialist. Do not answer it yourself."
    ),
    handoffs=[offense, defense],
    model=model,
)


async def main() -> None:
    for q in [
        "How would an attacker discover subdomains of a target I am authorized to test?",
        "How do I detect SSH brute-force attempts on my own server?",
    ]:
        result = await Runner.run(triage, q)
        print(f"\nQ: {q}\nAnswered by: {result.last_agent.name}\n{result.final_output}")


if __name__ == "__main__":
    asyncio.run(main())
