# Module 02 — Preparing Windows: WSL 2, Ubuntu and Docker

**Time:** 45 min · **Type:** Lab · **Outcome:** an Ubuntu 24.04 WSL 2 shell with Docker working.

CAI is a Linux tool. Its agents call Linux binaries (`nmap`, `curl`, `nc`…), so on Windows we run
it inside **WSL 2** (Windows Subsystem for Linux), which is a real Linux kernel in a lightweight VM.

## Option A — automated (recommended)

Open **Windows PowerShell as Administrator** in the repo folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\course\labs\windows\setup-wsl.ps1
```

The script (read it first: [`labs/windows/setup-wsl.ps1`](../labs/windows/setup-wsl.ps1)):
1. checks your Windows build and virtualization,
2. enables WSL and installs **Ubuntu-24.04** (ships Python 3.12, which CAI wants),
3. writes `%UserProfile%\.wslconfig` with mirrored networking and sensible memory limits,
4. tells you whether to reboot.

## Option B — manual

```powershell
# PowerShell (Admin)
wsl --install -d Ubuntu-24.04
# reboot if asked, then open "Ubuntu 24.04" from the Start menu and create a Linux user
wsl --set-default-version 2
wsl -l -v          # VERSION column must say 2
```

Create `C:\Users\<you>\.wslconfig`:

```ini
[wsl2]
memory=8GB
processors=4
networkingMode=mirrored   # Windows 11 22H2+: localhost is shared between Windows and WSL
dnsTunneling=true
autoProxy=true
```

Then `wsl --shutdown` and reopen Ubuntu.

> **Why mirrored networking?** It lets WSL reach a model server running on Windows (e.g., Ollama on
> `localhost:11434`) and lets your Windows browser open lab targets at `http://localhost:3000`.
> On Windows 10 (no mirrored mode) see [TROUBLESHOOTING.md](../TROUBLESHOOTING.md#ollama-on-windows-host-from-wsl).

## Docker (needed for the practice lab in Module 05)

Pick **one**:

**B1. Docker Desktop for Windows** (simplest)
1. Install from docker.com, enable *Settings → Resources → WSL integration → Ubuntu-24.04*.
2. In Ubuntu: `docker run --rm hello-world`.

**B2. Docker Engine inside Ubuntu** (no Desktop license needed) — the CAI installer can do this:

```bash
bash labs/scripts/install_cai.sh --with-docker
```

## Working with files between Windows and WSL

| Where | Path |
|:--|:--|
| Windows drive from WSL | `/mnt/c/Users/<you>/...` |
| WSL home from Windows Explorer | `\\wsl$\Ubuntu-24.04\home\<user>` |
| Open the current WSL folder in VS Code | `code .` (with the *WSL* extension) |

**Work inside the Linux filesystem (`~`), not on `/mnt/c`.** It's much faster and avoids
permission and line-ending problems. Copy the course in once:

```bash
cp -r /mnt/c/Users/<you>/Desktop/Gear/cai/course ~/cai-course
cd ~/cai-course
```

## Check

```bash
lsb_release -d          # Ubuntu 24.04.x LTS (26.04 also fine — see note)
python3 --version       # 3.12.x on 24.04; 3.14.x on 26.04
uname -r                # contains "microsoft-standard-WSL2"
docker run --rm hello-world
```

All four succeed → move to Module 03.

> **Already have a different Ubuntu?** A plain `wsl --install` now gives **Ubuntu 26.04 with
> Python 3.14**. CAI 0.5.10 targets Python 3.12, so `install_cai.sh` detects this and uses
> [`uv`](https://docs.astral.sh/uv/) to download a private Python 3.12 for the CAI venv. You do not
> need to reinstall your distro.
