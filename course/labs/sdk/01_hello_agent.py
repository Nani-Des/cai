"""
Exercise 01 — your first CAI agent (no tools yet).

Run from the course folder with the venv active:
    python labs/sdk/01_hello_agent.py

Shows: an Agent is just instructions + a model. Runner.run() executes one turn.
"""
import asyncio
import os

from dotenv import load_dotenv
from openai import AsyncOpenAI

from cai.sdk.agents import Agent, OpenAIChatCompletionsModel, Runner, set_tracing_disabled

load_dotenv()                 # reads CAI_MODEL and the API key from ../../.env
set_tracing_disabled(True)    # no Phoenix collector in this course by default

agent = Agent(
    name="Security Tutor",
    instructions=(
        "You are a concise cybersecurity tutor. Answer in at most 4 sentences. "
        "If you are unsure, say so instead of guessing."
    ),
    model=OpenAIChatCompletionsModel(
        model=os.getenv("CAI_MODEL", "openai/gpt-4o"),
        openai_client=AsyncOpenAI(),   # picks up OPENAI_API_KEY / base URL from env
    ),
)


async def main() -> None:
    result = await Runner.run(agent, "In one paragraph, what is OS command injection?")
    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main())
