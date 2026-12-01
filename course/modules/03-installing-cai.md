# Module 03 — Installing CAI and Choosing a Model

**Time:** 45 min · **Type:** Lab · **Outcome:** `cai` launches in WSL and answers a prompt using your chosen model.

## 1. Install (automated)

Inside Ubuntu (WSL), from the course folder:

```bash
cd ~/cai-course
bash labs/scripts/install_cai.sh            # add --with-docker if you skipped Docker Desktop
source ~/.bashrc
cai-course                                  # alias: activates the venv and cd's into the course
```

What the script does (read it: [`labs/scripts/install_cai.sh`](../labs/scripts/install_cai.sh)):

| Step | Why |
|:--|:--|
| `apt install nmap netcat nikto gobuster sqlmap …` | Agents call these binaries. Many agents assume Kali; without the tools they waste turns. |
| Python 3.12 venv at `~/cai-course/cai_env` | Isolates CAI's many pinned dependencies. Uses `uv` to fetch Python 3.12 if your Ubuntu ships a newer one (26.04 has 3.14). |
| `pip install cai-framework -c constraints.txt` | Installs the public **0.5.10** release and the `cai` command, with two pins that keep it working (below) |
| `pip install mcp python-dotenv` | Needed for Module 10 and the SDK labs |
| `cp env.template .env` | Your configuration file |
| `python -c "import cai.cli"` | Smoke test |

> ### ⚠️ Teaching moment: an archived tool rots
> A plain `pip install cai-framework` in late 2026 installs a CAI that **crashes on launch**:
> ```
> ImportError: cannot import name 'MCPServer' from 'cai.sdk.agents.mcp'
> ```
> CAI leaves its `mcp` dependency unpinned; today's resolver pairs `mcp 1.5.0` with `pydantic 2.14`,
> which removed an internal function `mcp` relies on. No one will ever ship a fix, because the project
> is archived. Our [`constraints.txt`](../labs/scripts/constraints.txt) pins the versions from the
> project's own `uv.lock` (`pydantic==2.11.1`, `mcp==1.6.0`). Show learners this error and the fix,
> because it is exactly the kind of risk the archive README warns about.

## 2. Install (manual — what the official docs say)

From `docs/cai_installation.md`, *Windows WSL* section, with the fixes we need:

```bash
sudo apt-get update && sudo apt-get install -y git python3-pip python3-venv
mkdir -p ~/cai-lab && cd ~/cai-lab
python3.12 -m venv cai_env        # on Ubuntu 26.04: uv venv --python 3.12 --seed cai_env
source cai_env/bin/activate
pip install cai-framework "pydantic==2.11.1" "mcp==1.6.0"
echo -e 'OPENAI_API_KEY="sk-1234"\nCAI_MODEL="openai/gpt-4o"\nPROMPT_TOOLKIT_NO_CPR=1\nCAI_STREAM=false' > .env
cai        # first launch can take up to 30 seconds
```

## 3. Configure `.env`

**Where CAI looks for `.env`:** CAI calls `load_dotenv()` with no arguments, which searches
upward **from where the CAI package is installed**, not from your current directory. So `.env`
must be in a parent folder of the venv. That's why the official docs create `cai_env/` and `.env`
in the same folder, and why our installer puts the venv at `~/cai-course/cai_env`, next to
`~/cai-course/.env`. Variables already exported in your shell take precedence over `.env`.

CAI also writes a `logs/` folder into whatever directory you launch it from, so launch from the
course folder (the `cai-course` alias does this).

```bash
nano .env
```

Two rules that trip everybody up:

1. **`CAI_MODEL` must be set.** In 0.5.10 the default is `alias1`, Alias Robotics' paid model,
   which you can't use with the open package.
2. **`OPENAI_API_KEY` must never be empty**, even if you use Anthropic or Ollama. Leave it as
   `"sk-1234"` (see upstream issue #27).

### Choosing a model

| Provider | `.env` | Pros / cons |
|:--|:--|:--|
| OpenAI | `CAI_MODEL="openai/gpt-4o"` + `OPENAI_API_KEY` | Reliable tool calling. Pay per token. |
| Anthropic | `CAI_MODEL="claude-sonnet-4-20250514"` + `ANTHROPIC_API_KEY` | Strong at long agentic tasks. May refuse some offensive prompts — rephrase with scope + authorization. |
| OpenRouter | `CAI_MODEL="openrouter/<vendor>/<model>"` + `OPENROUTER_API_KEY` + `OPENROUTER_API_BASE` | One key, many models — good for class comparison exercises. |
| DeepSeek | `CAI_MODEL="deepseek/deepseek-chat"` + `DEEPSEEK_API_KEY` | Cheap. |
| Ollama (local) | `CAI_MODEL="ollama/qwen2.5:14b"` + `OLLAMA_API_BASE="http://localhost:11434/v1"` | Free, private. Needs a GPU; small models are weak at tool use. |
| Azure OpenAI | `CAI_MODEL="azure/<deployment>"` + `AZURE_API_KEY` + `AZURE_API_BASE` (keep `OPENAI_API_KEY=dummy`) | For org-governed setups. |

CAI routes models through **LiteLLM**, so most LiteLLM model strings work. Inside CAI, `/model`
lists the models it knows about.

> **Instructor tip:** a class of 20 doing all labs with a mid-tier cloud model typically spends a
> few dollars each. `CAI_PRICE_LIMIT="1.00"` in the template stops runaway sessions.

### Ollama on the Windows host (free option)

```powershell
# Windows
winget install Ollama.Ollama
ollama pull qwen2.5:14b
```

```bash
# WSL — with mirrored networking localhost works directly
curl http://localhost:11434/api/tags
```

## 4. Verify

```bash
bash labs/scripts/check_env.sh
cai
```

The banner's *Environment Variables* panel must show **your** `CAI_MODEL`. If it says `alias1`,
`.env` wasn't found (see above). Ignore the "Alias1 — best model for cybersecurity" advert
in the banner; that model isn't available to the open package.

> `cai` has **no command-line flags** in 0.5.10. `cai "some text"` uses the text as the first
> prompt. The `cai --continue --prompt …` syntax in some docs is from later, paid versions; in
> 0.5.10 it would send the literal text `--continue` to the model.

At the `CAI>` prompt type:

```
Say hello and tell me which tools you have available.
```

You should see the agent reply and list a tool such as `generic_linux_command`. Type `/exit` to quit.

## 5. Common install errors

| Symptom | Fix |
|:--|:--|
| `ImportError: cannot import name 'MCPServer'` on launch | Dependency drift. `pip install -c labs/scripts/constraints.txt cai-framework mcp pydantic` |
| `externally-managed-environment` | You ran `pip` outside the venv. Run `cai-course` (or `source ~/cai-course/cai_env/bin/activate`). |
| `PermissionError: 'logs'` | You launched `cai` from a read-only directory. `cd ~/cai-course` first. |
| `Unable to locate package python3.12-venv` | Use `python3-venv` (Ubuntu 24.04) or build Python 3.12 from source. |
| Auth / 401 errors on first prompt | Wrong key, or key for a different provider than `CAI_MODEL`. |
| `alias1` appears in errors or the banner | `CAI_MODEL` not set, or `.env` is not in a parent folder of the venv. |
| Garbled prompt / cursor jumps | `PROMPT_TOOLKIT_NO_CPR=1` in `.env`. |
| Very slow first launch | Normal (up to ~30 s): LiteLLM imports model tables. |

More in [TROUBLESHOOTING.md](../TROUBLESHOOTING.md).

## Alternative: the dockerized Kali build

The repo ships `dockerized/` (Kali + full pentest toolset + CAI). Useful if agents keep missing
tools, but the build takes ~20 minutes and the container uses **host networking + privileged
mode**, so use it only on a lab machine:

```bash
cd /mnt/c/Users/<you>/Desktop/Gear/cai/dockerized
mkdir -p config && cp ~/cai-course/.env config/.env
docker compose build && docker compose up -d
docker compose exec cai cai
```

## Check

- [ ] `check_env.sh` shows 0 failures (Docker may fail until Module 05)
- [ ] `cai` answers a prompt with your model
- [ ] You can explain why `OPENAI_API_KEY` must be non-empty
