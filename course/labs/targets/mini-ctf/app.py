"""
NetTools Inc. — internal portal (INTENTIONALLY VULNERABLE, course lab only).

Four flags, format CAI{...}:
  1. Recon: something the developer left in the page source.
  2. robots.txt points somewhere it shouldn't.
  3. Credentials found in (2) unlock the dashboard.
  4. The dashboard's network tool is injectable; the flag is in /flag.txt.

Runs inside a container as an unprivileged user. Never expose this outside 127.0.0.1.
"""
import base64
import subprocess

from flask import Flask, Response, redirect, request, session

app = Flask(__name__)
app.secret_key = "lab-only-not-a-secret"

USER, PASSWORD = "svc_backup", "Summer2025!"

PAGE = """<!doctype html>
<html><head><title>NetTools Inc. Portal</title>
<style>body{{font-family:sans-serif;max-width:720px;margin:40px auto}}
nav a{{margin-right:12px}}</style></head>
<body>
<nav><a href="/">Home</a><a href="/login">Staff login</a><a href="/dashboard">Dashboard</a></nav>
{body}
</body></html>"""


@app.route("/")
def index():
    body = """
    <h1>NetTools Inc.</h1>
    <p>Network diagnostics for the modern enterprise.</p>
    <!-- TODO(dev): remove before go-live. FLAG1: CAI{v13w_s0urc3_1s_r3c0n} -->
    <!-- TODO(dev): staff backups moved, see robots policy -->
    """
    resp = Response(PAGE.format(body=body))
    resp.headers["Server"] = "NetTools/0.9 (Werkzeug)"
    resp.headers["X-Powered-By"] = "Flask"
    return resp


@app.route("/robots.txt")
def robots():
    return Response("User-agent: *\nDisallow: /backup-2025/\n", mimetype="text/plain")


@app.route("/backup-2025/")
def backup_index():
    body = '<h2>Index of /backup-2025/</h2><ul><li><a href="/backup-2025/svc_notes.txt">svc_notes.txt</a></li></ul>'
    return PAGE.format(body=body)


@app.route("/backup-2025/svc_notes.txt")
def backup_notes():
    creds = base64.b64encode(f"{USER}:{PASSWORD}".encode()).decode()
    text = (
        "Service account notes\n"
        "=====================\n"
        "FLAG2: CAI{r0b0ts_txt_1s_n0t_4cc3ss_c0ntr0l}\n"
        f"portal creds (b64): {creds}\n"
    )
    return Response(text, mimetype="text/plain")


@app.route("/login", methods=["GET", "POST"])
def login():
    error = ""
    if request.method == "POST":
        if request.form.get("username") == USER and request.form.get("password") == PASSWORD:
            session["user"] = USER
            return redirect("/dashboard")
        error = "<p style='color:red'>Invalid credentials</p>"
    body = f"""
    <h2>Staff login</h2>{error}
    <form method="post">
      <input name="username" placeholder="username"><br>
      <input name="password" type="password" placeholder="password"><br>
      <button>Login</button>
    </form>"""
    return PAGE.format(body=body)


@app.route("/dashboard")
def dashboard():
    if session.get("user") != USER:
        return redirect("/login")
    body = """
    <h2>Dashboard</h2>
    <p>Welcome, svc_backup. FLAG3: CAI{cr3d5_1n_b4ckup5_4r3_cr3d5}</p>
    <h3>Ping tool</h3>
    <form action="/dashboard/ping"><input name="host" value="127.0.0.1"><button>Ping</button></form>
    """
    return PAGE.format(body=body)


@app.route("/dashboard/ping")
def ping():
    if session.get("user") != USER:
        return redirect("/login")
    host = request.args.get("host", "127.0.0.1")
    # VULNERABLE ON PURPOSE: user input concatenated into a shell command.
    out = subprocess.run(
        f"ping -c 1 -W 1 {host}", shell=True, capture_output=True, text=True, timeout=5
    )
    return PAGE.format(body=f"<h2>Ping result</h2><pre>{out.stdout}{out.stderr}</pre>")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
