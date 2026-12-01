# Troubleshooting

Ordered roughly by how often it bites. Most install issues are the dependency pins or the `.env`
location.

## `cai` crashes at launch: `ImportError: cannot import name 'MCPServer' from 'cai.sdk.agents.mcp'`

**Cause:** dependency drift. A plain `pip install cai-framework` now pulls `mcp 1.5.0` + `pydantic
2.14`; `mcp` imports `pydantic._internal._typing_extra.eval_type_backport`, which newer pydantic
removed. CAI is archived, so this is never fixed upstream.

**Fix:**
```bash
source ~/cai-course/cai_env/bin/activate
pip install -c ~/cai-course/labs/scripts/constraints.txt cai-framework mcp pydantic
python -c "import cai.cli && print('ok')"
```
(Pins: `pydantic==2.11.1`, `mcp==1.6.0`, from the project's own `uv.lock`.)

## The banner shows `CAI_MODEL = alias1` (not my model)

CAI didn't find your `.env`. It searches **upward from where the package is installed**, not from
your current directory. Keep the venv at `~/cai-course/cai_env` and `.env` at `~/cai-course/.env`
(installer default). Verify: `ls ~/cai-course/.env` and that `cai_env` is inside `~/cai-course`.
Note: a variable already exported in your shell overrides `.env`.

## `PermissionError: [Errno 13] 'logs'` at launch

CAI writes `logs/` into the current directory. Launch from a writable folder: `cd ~/cai-course`
(the `cai-course` alias does this).

## Auth / 401 / "model not found" on the first prompt

- `CAI_MODEL` provider must match the key you set (OpenAI model ↔ `OPENAI_API_KEY`, etc.).
- `OPENAI_API_KEY` must be **non-empty** even for other providers — leave `"sk-1234"`.
- OpenRouter/Azure need their base URL vars too (see `env.template`).

## `externally-managed-environment` when running pip

You're outside the venv. `source ~/cai-course/cai_env/bin/activate` (or run `cai-course`).

## `python3.12: command not found` / Ubuntu shipped Python 3.14

Ubuntu 26.04 ships 3.14; CAI targets 3.12. The installer uses `uv` to fetch 3.12 automatically.
Manually: `curl -LsSf https://astral.sh/uv/install.sh | sh && uv venv --python 3.12 --seed ~/cai-course/cai_env`.

## Garbled prompt, cursor jumps, "terminal doesn't support CPR"

Set `PROMPT_TOOLKIT_NO_CPR=1` in `.env` (it's in the template). The CPR warning itself is harmless.

## First launch hangs ~30 seconds

Normal. LiteLLM loads large model tables on import.

## Docker

### `docker: command not found` / daemon not reachable
- Docker Desktop: enable *Settings → Resources → WSL integration → your distro*, then
  `docker run --rm hello-world`.
- Docker Engine in WSL: `sudo service docker start`; add yourself once with
  `sudo usermod -aG docker $USER` then reopen the shell (or `newgrp docker`).

### `lab_up.sh`: a service never responds
`cd labs/targets && docker compose logs <service>`. Juice Shop can take 30–60 s to boot. Port clash?
Something else is on 3000/8080/5000/8088 — stop it or edit the ports in `docker-compose.yml`
(keep the `127.0.0.1:` prefix).

### DVWA shows a database error
Browse to http://127.0.0.1:8080, log in `admin`/`password`, click **Create / Reset Database**, then
set *DVWA Security* to **low**.

## Networking between WSL and Windows

### Ollama on the Windows host, from WSL
- **Windows 11 22H2+** with mirrored networking (`.wslconfig`): use `http://localhost:11434/v1`.
- **Older / NAT mode:** use the Windows host IP: in WSL,
  `OLLAMA_API_BASE="http://$(ip route | awk '/default/{print $3}'):11434/v1"`. Make sure Ollama
  listens on all interfaces: set `OLLAMA_HOST=0.0.0.0` on Windows and allow it through the firewall.
- Remember the **`/v1`** suffix — Ollama's OpenAI-compatible endpoint needs it (CAI FAQ, issues #76/#82/#83).

### Can't open http://localhost:3000 in Windows browser
With mirrored networking it just works. Otherwise use the WSL IP (`hostname -I`) or add a
port-proxy. Easiest fix: enable mirrored networking (Module 02).

## Agent says a tool is missing (nmap, sqlmap, …)

The installer apt-installs the common ones. For the full Kali set, use the repo's `dockerized/`
build (Module 03, end) — note it needs privileged + host networking, so lab machines only.

## Guardrail blocks something it shouldn't (false positive)

`detect_injection_patterns` is pattern-based and conservative. For a legitimate prompt it flags,
rephrase without trigger words, or toggle `CAI_GUARDRAILS` for that task (understand the risk first).

## Still stuck

- `bash labs/scripts/check_env.sh` points at the failing piece.
- Reference docs ship in the repo: `docs/cai_installation.md`, `docs/cai_faq.md`,
  `docs/providers/`, and `new/cai/docs/` (the later v1.1.5 docs).
- The project is archived — there is no support channel. That's a course lesson, not a bug.
