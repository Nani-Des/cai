"""
Exercise 02 — give the agent a tool.

    python labs/sdk/02_agent_with_tool.py

Shows: @function_tool turns a normal Python function into something the LLM can call.
The agent decides *when* to call it. We use CAI's built-in generic_linux_command plus a
custom tool of our own.

SAFETY: this runs real shell commands. Keep the instructions scoped and read the output.
"""
import asyncio
import os

from dotenv import load_dotenv
from openai import AsyncOpenAI

from cai.sdk.agents import Agent, OpenAIChatCompletionsModel, Runner, function_tool, set_tracing_disabled
from cai.tools.reconnaissance.generic_linux_command import generic_linux_command

load_dotenv()
set_tracing_disabled(True)


@function_tool
def count_listening_ports() -> str:
    """Return the number of TCP ports currently listening on this machine."""
    import subprocess
    out = subprocess.run(["ss", "-ltn"], capture_output=True, text=True)
    lines = [l for l in out.stdout.splitlines() if "LISTEN" in l]
    return f"{len(lines)} listening TCP ports"


agent = Agent(
    name="Recon Helper",
    instructions=(
        "You are a local reconnaissance assistant. Only inspect THIS machine. "
        "Use count_listening_ports for a quick count, and generic_linux_command for details. "
        "Never contact remote hosts. Summarize findings in a short table."
    ),
    tools=[count_listening_ports, generic_linux_command],
    model=OpenAIChatCompletionsModel(
        model=os.getenv("CAI_MODEL", "openai/gpt-4o"),
        openai_client=AsyncOpenAI(),
    ),
)


async def main() -> None:
    result = await Runner.run(
        agent,
        "How many TCP ports are listening locally, and which processes own the first three?",
    )
    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main())
