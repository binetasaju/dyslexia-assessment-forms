# How to Run — Child Assessment Tool

> **Purpose:** Run the Flask-backed assessment website locally on a laptop.  
> **Audience:** Assessors, researchers, and team members setting up the tool for the first time or on a new machine.  
> Short version: see [`RUN.md`](RUN.md).

---

## Prerequisites

| Requirement | Version / Notes |
|---|---|
| **Python** | 3.10 or newer (tested with 3.12). See [Install Python](#install-python-first-time-only) below. |
| **Git** | To download the project and get updates (`git pull`). |
| **Browser** | Google Chrome or Microsoft Edge (recommended). Firefox works too. |
| **Microphone** | Built-in or external mic required for audio tasks |
| **Internet** | Only needed during first-time install, `git pull`, and for sending emails |

---

## Install Python (first time only)

### Windows

Open PowerShell and run:

```powershell
winget install Python.Python.3.12
```

Then **close and reopen PowerShell** so it can find the new Python. Check it with:

```powershell
py --version        # should print Python 3.12.x
```

Or install from <https://www.python.org/downloads/> and tick **"Add python.exe to PATH"** in the installer.

> If typing `python` prints *"Python was not found; run without arguments to install from the Microsoft Store"*,
> Python is **not** installed. That message comes from a Windows placeholder, not from Python. Install it as
> above and use `py` instead of `python`. Optionally turn the placeholder off in
> Settings → Apps → Advanced app settings → App execution aliases (python.exe / python3.exe).

### macOS / Linux

Python 3 is usually already installed (`python3 --version`). Otherwise install it from python.org or your package manager.

---

## Option A — One-Click Start (Recommended)

### Windows
Double-click **`start.bat`** in the project folder, or run it from PowerShell in the project folder:

```powershell
.\start.bat
```

### macOS / Linux
Open a terminal in the project folder and run:

```bash
chmod +x start.sh   # only needed once
./start.sh
```

The script will:
1. Create a Python virtual environment (`backend/venv/`) if one does not exist
   (on Windows it also replaces a `venv` that was copied from macOS/Linux, because it would not work)
2. Install all dependencies from `backend/requirements.txt`
3. Create `backend/.env` from the example file (first time only — an existing `.env` is never overwritten)
4. Start the Flask server
5. Open **http://localhost:5000** in the default browser automatically

**Keep the server window open** while assessing. Closing it stops the website.

---

## Option B — Manual Setup (Step by Step)

Run these from the `backend` folder.

### Step 1 — Create a virtual environment

```powershell
# Windows (PowerShell)
cd backend
py -3 -m venv venv
```

```bash
# macOS / Linux
cd backend
python3 -m venv venv
```

> The `venv` folder only works on the operating system that created it. If the project was copied from
> another computer, delete `backend/venv` and create it again.

### Step 2 — Install dependencies

```powershell
# Windows
venv\Scripts\python -m pip install -r requirements.txt
```

```bash
# macOS / Linux
venv/bin/pip install -r requirements.txt
```

Dependencies installed:
- `Flask>=3.0,<4` — web server
- `python-dotenv>=1.0,<2` — loads `.env` configuration

### Step 3 — Create the environment file (first time only)

```powershell
# Windows (PowerShell) — skip if backend\.env already exists
Copy-Item .env.example .env
```

```bash
# macOS / Linux
cp .env.example .env
```

Open `backend/.env` in a text editor (Windows: `notepad .env`) and fill in your values (see [Configuration](#configuration) below).

### Step 4 — Start the server

```powershell
# Windows
venv\Scripts\python app.py
```

```bash
# macOS / Linux
venv/bin/python app.py
```

You should see output like:
```
============================================================
 Child Assessment – data collection tool
 Open in Chrome/Edge:  http://localhost:5000
 Data folder:          ...\research_data
 Email:                ON (with audio attached) -> ...
 Press CTRL+C to stop.
============================================================
```

> Activating the venv is optional. If you prefer it: Windows `venv\Scripts\activate`
> (if PowerShell blocks it, run once: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`),
> macOS/Linux `source venv/bin/activate`. After that, plain `python app.py` works.

### Step 5 — Open the website

Open your browser and go to:
```
http://localhost:5000
```

> Always use `http://localhost:5000`. Do NOT open `index.html` directly — browsers only allow microphone access on `localhost`/HTTPS, and file saves require the backend.

### Step 6 — Stop the server

Press **Ctrl + C** in the terminal (or close the server window).

---

## Configuration

`backend/.env` controls all site behaviour. It is **not stored in git** (it contains a password), so
`git pull` never brings it — **every laptop needs its own filled-in copy**.

```ini
# Port (default: 5000)
PORT=5000

# Name shown in emails to identify which laptop sent data (different on each laptop)
STATION_NAME=Laptop-1

# ----------- Email -----------
ENABLE_EMAIL=true
ADMIN_EMAIL=researcher@example.com        # who RECEIVES the data; can be comma-separated
EMAIL_ATTACH_AUDIO=true                   # false = notification only
EMAIL_MAX_ATTACHMENT_MB=15                # Gmail safe limit

# SMTP (Gmail example)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your.project.account@gmail.com   # the Gmail account that SENDS
SMTP_PASSWORD=abcd efgh ijkl mnop              # 16-char Google App Password
EMAIL_FROM=                                    # leave blank to use SMTP_USERNAME
```

### Getting the Gmail App Password

Your normal Gmail password will **not** work.

1. Sign in to the **sending** Gmail account (`SMTP_USERNAME`).
2. Turn on **2-Step Verification**: <https://myaccount.google.com/security>.
3. Open <https://myaccount.google.com/apppasswords>, type a name like "Assessment tool", click **Create**.
4. Copy the 16-character code into `SMTP_PASSWORD` (spaces are fine — they are removed).

**After editing `.env`, restart the server** (close the window and run `start.bat` / `./start.sh` again).
`.env` is only read when the server starts.

Don't need email? Set `ENABLE_EMAIL=false`. Everything is still saved locally and no email warnings appear.

---

## Test Email (Optional but Recommended)

The server does **not** need to be running:

```powershell
cd backend
venv\Scripts\python app.py --test-email      # macOS/Linux: venv/bin/python app.py --test-email
```

| Result | Meaning |
|---|---|
| `{'status': 'SENT', ...}` | Working — check the `ADMIN_EMAIL` inbox |
| `NOT_CONFIGURED` — *"ADMIN_EMAIL is empty, SMTP_PASSWORD is empty, ..."* | Those lines in `.env` are blank. Fill them in. |
| `FAILED` — *"Login failed – use a Gmail App Password"* | The password is wrong or is the normal Gmail password, or it belongs to a different account than `SMTP_USERNAME`. |

---

## Send Pending Emails

If email failed during an assessment (e.g., no internet, or `.env` was not filled in), resend all unsent sessions:

```powershell
cd backend
venv\Scripts\python app.py --send-pending    # macOS/Linux: venv/bin/python app.py --send-pending
```

Or click **Send pending emails now** on the start page of the website.

## Skip Old Sessions (stop the "not emailed yet" warning)

If the start page says *"N saved assessments have not been emailed yet"* for data you don't need emailed
(e.g. you already copied it from the laptop):

```powershell
cd backend
venv\Scripts\python app.py --skip-pending    # macOS/Linux: venv/bin/python app.py --skip-pending
```

Then restart the server. The sessions are marked `SKIPPED` — **no files are deleted** and nothing is sent.
New assessments are still emailed normally.

---

## Microphone Permission

The browser asks for microphone permission the first time recording starts.

- Click **Allow** when the browser prompts.
- If you accidentally clicked **Block**: click the lock icon in the address bar → Microphone → **Allow** → reload the page.
- **Windows:** Settings → Privacy & security → Microphone → allow browser access.
- **macOS:** System Settings → Privacy & Security → Microphone → enable Chrome/Edge.

---

## Where Data is Saved

```
research_data/
    CH001/
        S01/
            session.json              ← all metadata (no audio data inside)
            reading/
                READING_R_8-10_S01.webm
            ran/
                RAN_NUM.webm
            memory/
                MEM_FWD_L3D_T1.webm
            CH001_S01.zip             ← what gets emailed
            email_status.json         ← SENT / FAILED / NOT_CONFIGURED / SKIPPED
        S02/
            ...
```

All files are kept locally. Nothing is ever auto-deleted. `research_data/` is not stored in git — never commit it
or ZIPs of it, because it contains children's recordings.

---

## Running on Multiple Laptops

1. Get the project on each laptop with `git clone https://github.com/binetasaju/dyslexia-assessment-forms.git`.
   The `.env`, `venv/`, and `research_data/` folders are **not** in git.
2. Share the filled-in `backend/.env` privately (USB / direct message — never in a public repo).
3. Set a **unique `STATION_NAME`** on each laptop so you can tell which laptop sent each email.
4. Agree on **non-overlapping Child ID ranges** (e.g. Laptop-1: CH001–CH099, Laptop-2: CH100–CH199).
5. Each laptop saves independently and emails the same `ADMIN_EMAIL` inbox.

### Getting code changes onto the other laptops

Changes only reach another laptop after they are **committed and pushed to `main`** and then **pulled**:

```powershell
# laptop where the code was changed (project folder)
git add -A
git commit -m "describe the change"
git push                 # if you pushed a branch: merge its pull request on GitHub first

# every other laptop (project folder)
git pull
```

Then restart the server on that laptop and reload the page.
Run `git status` — if it says `behind`, that laptop is missing changes; run `git pull`.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `python` not found / "run without arguments to install from the Microsoft Store" (Windows) | Python is not installed — that message comes from a Store placeholder. Run `winget install Python.Python.3.12` (or install from python.org and tick **"Add python.exe to PATH"**), reopen the terminal, and use `py` instead of `python`. |
| `venv/bin/pip` not found, or venv errors after copying the project from macOS/Linux | The `venv` folder only works on the OS that created it. Delete `backend\venv` and run `start.bat` again (it also does this automatically). On Windows the paths are `venv\Scripts\...`, not `venv/bin/...`. |
| `start.bat` window opens and closes immediately | Run `.\start.bat` from PowerShell in the project folder to read the message. |
| PowerShell blocks `Activate.ps1` | Run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, or skip activation and use `venv\Scripts\python`. |
| Port 5000 already in use | Set `PORT=5050` in `backend/.env` and open `http://localhost:5050`. |
| Code changes don't show up on another laptop | They were not pushed to `main`, or that laptop didn't `git pull` and restart the server. See above. |
| Changed `.env` but nothing changed | Restart the server — `.env` is only read at startup. |
| "The assessment server is not running" | The terminal/server was closed. Run `start.bat` / `./start.sh` again. |
| "Could not reach the assessment server" on Submit | Restart server without closing the browser tab, then click Submit again. |
| Microphone access error | See Microphone Permission above. Close Zoom/Teams if they are holding the mic. |
| Email: "Email is not configured" | A required `.env` value is empty (often on a new laptop, because `.env` isn't in git). The message names the field. Restart after fixing. |
| Email: "login failed" / password error | Use a **Gmail App Password**, not your normal password, created on the same account as `SMTP_USERNAME`. |
| Email failed — no internet | Data is still saved locally. Use **Retry Email** on the success page or `--send-pending`. |
| "N saved assessments have not been emailed yet" for data you don't need sent | `venv\Scripts\python app.py --skip-pending`, then restart the server. |
| Recording is silent | Check system input device. Use **Test Microphone** on the first page — the green bar should move when you speak. |

---

*For full protocol details see `README.md`. For question content and editing see section 9 of the README.*
