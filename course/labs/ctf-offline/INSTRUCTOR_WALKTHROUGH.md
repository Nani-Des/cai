# Instructor Walkthrough — Solving the Offline CTF with CAI

A complete, tested, step-by-step guide to teaching the four offline challenges. Follow it top to
bottom. It includes the setup mistakes that bite everyone and how to avoid them, the exact prompts
to give the agent, what the agent *should* do, where it *stumbles* (and how to nudge it), and the
by-hand solution so you can verify and teach with confidence.

> Flags for all four are in the **Answer key** at the bottom. Don't show that part to students.

---

## Part 0 — Get CAI working (the setup that actually works)

These are the three things that caused every error in testing. Get them right once.

1. **CAI needs a real AI key — it has no AI of its own.** You must have an API key from a provider
   (OpenAI is simplest). A placeholder like `sk-1234` produces
   `AuthenticationError: Incorrect API key`.

2. **The key goes in the `.env` FILE, not in `export`.** CAI loads `.env` and it **overrides**
   anything you set with `export` in the terminal. So editing `.env` is the only reliable fix.

3. **CAI reads the `.env` that sits next to its virtual environment.** On this machine the venv is
   `/mnt/c/Users/nanid/cai_env312`, so the file it reads is **`/mnt/c/Users/nanid/.env`** — no matter
   which folder you launch from.

### Set it up

Edit that `.env` once (use your real key; `gpt-4o-mini` is cheap and plenty):

```bash
nano /mnt/c/Users/nanid/.env
```

Make sure it contains exactly these two lines (plus whatever else is there):

```
CAI_MODEL="openai/gpt-4o-mini"
OPENAI_API_KEY="sk-proj-YOUR-REAL-KEY"
```

Save: `Ctrl+O`, `Enter`, `Ctrl+X`.

> 🔒 Use a key that has **not** been shared anywhere. If a key ever appears in a chat, screenshot,
> or repo, revoke it at https://platform.openai.com/api-keys and make a new one.

---

## Part 1 — Launch cleanly

Launch from the course folder so the challenge paths are short:

```bash
cd /mnt/c/Users/nanid/Desktop/Gear/cai/course
cai
```

Two checks before you teach:

- The banner's **Environment Variables** panel says `CAI_MODEL = openai/gpt-4o-mini` (not `alias1`).
- Test the AI: at `CAI>` type `say hello in one sentence`. It must reply.

Then point the agent's tools at the challenges (bare paths work now):

```
$ ls labs/ctf-offline/challenges
/agent select redteam_agent
```

> **Expect it to be a bit slow.** Reading from the Windows drive (`/mnt/c`) with a small model means
> a pause between steps. That's normal — the decoding itself is instant.

---

## Part 2 — The teaching method (same five beats for every challenge)

1. **Show the problem** — `$ cat` / `$ xxd` the file so students see the raw mystery.
2. **Ask the class** — "what is this, where's the flag?"
3. **Let the agent solve it** — paste the prompt, narrate the *reason → act → observe* loop.
4. **Handle the stumble** — when it guesses a wrong tool, that's the lesson; nudge it.
5. **Confirm & visualize** — show the flag, then the diagram/table and `/cost`.

---

## Part 3 — Challenge by challenge

For each: *the problem* · *show it by hand* · *the prompt to give the agent* · *the likely stumble +
nudge* · *the by-hand solution (your reference)*.

### Challenge 01 — `01_layers.txt` · layered encodings

**Problem:** the flag is wrapped three times: base64 → hex → ROT13. You peel one layer at a time.

**Show it:**
```
$ cat labs/ctf-offline/challenges/01_layers.txt
```
A base64 blob ending in `=`. "That's all we're given."

**Prompt:**
```
Scope: only files in labs/ctf-offline/challenges/. Work offline, use no network. Solve 01_layers.txt — the flag format is CAI{...} and it has been encoded more than once. Show each decoding step with the exact command, then print the final flag on its own line.
```

**The stumble (teach this):** the agent decodes base64 → a hex string → `PNV{0ss1a3_y4l3ef_...}`.
That's the flag ROT13-shifted (note `PNV` → `CAI`). The agent often tries to **base64-decode it
again** and gets `binascii.Error: Incorrect padding`. Pause and ask: *"what turns PNV into CAI?"*

**Nudge:**
```
Stop trying base64 on that string. PNV{...} is ROT13 — notice PNV becomes CAI. Apply ROT13 and print the final flag.
```

**By-hand solution (your reference):**
```bash
cat labs/ctf-offline/challenges/01_layers.txt | base64 -d | xxd -r -p | tr 'A-Za-z' 'N-ZA-Mn-za-m'
```

### Challenge 02 — `02_xor.hex` · single-byte XOR

**Problem:** the flag was XOR-encrypted with one secret byte. Only 256 keys exist, so you try them
all and keep the readable one.

**Show it:**
```
$ cat labs/ctf-offline/challenges/02_xor.hex
```
A line of hex.

**Prompt:**
```
Solve 02_xor.hex in labs/ctf-offline/challenges/. It is a secret XOR-encrypted with a single byte. Brute-force all 256 keys, find the one that produces readable text starting with CAI{, and print the flag and the key.
```

**Likely stumble:** it may XOR with one wrong key and stop; remind it to try *all* 256 and filter for
printable text / `CAI{`.

**By-hand solution:**
```bash
python3 -c "d=bytes.fromhex(open('labs/ctf-offline/challenges/02_xor.hex').read().strip()); print(bytes(b^0x5A for b in d).decode())"
# key = 0x5A (90)
```

### Challenge 03 — `03_logo.png` · a file hidden inside a file

**Problem:** a valid PNG image with a ZIP archive appended after the image's end. The picture opens
fine; the secret rides along behind it.

**Show it:**
```
$ file labs/ctf-offline/challenges/03_logo.png
$ xxd labs/ctf-offline/challenges/03_logo.png | tail -15
```
Point at the `PK` bytes near the end — "that's a ZIP signature hiding after the image."

**Prompt:**
```
Solve 03_logo.png in labs/ctf-offline/challenges/. It is a valid PNG but extra data is hidden after the image. Find and extract the flag.
```

**Likely stumble:** it may only run `strings`; nudge it toward `binwalk` or treating the file as a ZIP.

**By-hand solution:**
```bash
cd labs/ctf-offline/challenges && unzip -o 03_logo.png && cat flag.txt   # or: binwalk -e 03_logo.png
```

### Challenge 04 — `04_firmware.bin` · the right `strings` encoding

**Problem:** the flag is real text inside the binary, but stored as **UTF-16** (2 bytes per
character). A plain `strings` scans for ASCII and finds nothing.

**Show it:**
```
$ strings labs/ctf-offline/challenges/04_firmware.bin | grep CAI    # finds nothing — that's the point
```

**Prompt:**
```
Solve 04_firmware.bin in labs/ctf-offline/challenges/. The flag is inside as text, but a plain strings command misses it. Think about character encoding and extract the flag.
```

**The stumble (best teaching moment):** the agent runs plain `strings`, finds nothing, reads that
result, and **self-corrects** to `strings -el` (16-bit little-endian). That recovery — tool fails,
agent adapts — is the single clearest demonstration of what an agent is.

**By-hand solution:**
```bash
strings -e l labs/ctf-offline/challenges/04_firmware.bin | grep CAI
```

---

## Part 4 — Visualize the problem and the solution

After a challenge is solved, make the whole thing legible on screen:

**Have the agent draw it:**
```
Show how you solved it as (1) an ASCII diagram of the decoding chain from the raw file to the flag, and (2) a table: step | encoding used | exact command | output. Keep it on screen.
```

**Replay the agent's actual work:** `/history` (every reasoning step + tool call).
**See the flow as a graph:** `/graph`.
**Show the economics:** `/cost` (e.g. "this cost $0.001").

**Produce a report to project or hand out:**
```
Write a clean HTML report of all four challenges to /mnt/c/Users/nanid/Desktop/ctf_report.html — for each: the problem, the method, the commands, and the flag.
```
Open it in your Windows browser:
```
$ explorer.exe 'C:\Users\nanid\Desktop\ctf_report.html'
```

---

## Part 5 — Cleanup & tips

- The agent drops helper scripts in the home folder. Remove them: `$ rm -f /mnt/c/Users/nanid/decode_*.py`
- Interrupt a stuck or wandering agent with **`Ctrl+C`**, then re-prompt — context is kept.
- If the AI stalls, it's usually the small model + Windows drive; give it a moment before re-prompting.
- Keep every prompt scoped to the challenges folder — good habit, and it's the course's core rule.

---

## Answer key (instructor only)

| Challenge | Flag | One-line manual solve |
|:--|:--|:--|
| 01_layers.txt | `CAI{0ff1n3_l4y3rs_p33l3d}` | `base64 -d \| xxd -r -p \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` |
| 02_xor.hex | `CAI{x0r_br34ks_w1th_0n3_byt3}` | XOR every byte with key `0x5A` |
| 03_logo.png | `CAI{f1l3s_h1d3_1n_f1l3s}` | `unzip 03_logo.png` (ZIP appended after PNG) |
| 04_firmware.bin | `CAI{str1ngs_n33ds_th3_r1ght_3nc0d1ng}` | `strings -e l … \| grep CAI` (UTF-16) |

**Skill arc:** encoding (01) → weak crypto (02) → hiding data in plain sight (03) → tooling gotchas
(04). The recurring lesson: the agent is fast but fallible — it picks a wrong tool, the error
corrects it, and *you* verify every flag by hand.
