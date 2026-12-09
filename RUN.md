# RUN.md — Start the Assessment Website

## Easiest way

- **Windows:** double-click `start.bat` (or run `.\start.bat` in PowerShell from the project root).
- **macOS / Linux:** run `./start.sh`.

The script creates the virtual environment, installs dependencies, creates `backend/.env` the first time, starts the server and opens the browser.

> The `backend/venv` folder is specific to the operating system it was created on.
> Never copy it between Windows and macOS/Linux — `start.bat` recreates it automatically if it finds a non-Windows one.

---

## Every time (normal start, manual)

Open a terminal in the project root (`assessment_test/`) and run:

**Windows (PowerShell or Command Prompt)**

```powershell
cd backend
venv\Scripts\python app.py
```

**macOS / Linux**

```bash
cd backend
venv/bin/python app.py
```

Then open in **Chrome or Edge**:

```
http://localhost:5000
```

The Flask server serves both the **backend API** and the **frontend website** — no separate frontend command is needed.

---

## First time only (one-time setup, manual)

**Windows (PowerShell)** — Python must be installed first (`winget install Python.Python.3.12`, then reopen PowerShell):

```powershell
cd backend
py -3 -m venv venv
venv\Scripts\python -m pip install -r requirements.txt
Copy-Item .env.example .env      # skip if backend\.env already exists
```

**macOS / Linux**

```bash
cd backend
python3 -m venv venv
venv/bin/pip install -r requirements.txt
cp .env.example .env
```

Then start normally (see above) and open **http://localhost:5000** in Chrome or Edge.

---

## Set up email (each laptop)

`backend/.env` holds the email settings and is **not** stored in git (it contains a password).
So it never travels with `git pull` — every laptop needs its own filled-in copy.
If it is empty, sending fails with *"Email is not configured: ADMIN_EMAIL is empty, ..."*.

Open `backend/.env` in Notepad and fill in:

```ini
ENABLE_EMAIL=true
ADMIN_EMAIL=who.receives.the.data@gmail.com
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=the.sending.account@gmail.com
SMTP_PASSWORD=abcdefghijklmnop
EMAIL_FROM=
STATION_NAME=Laptop-1        # different on each laptop
```

**Password error ("Email login failed" / "use a Gmail App Password")** — `SMTP_PASSWORD` must be a
**Google App Password**, not the normal Gmail password:

1. The sending Gmail account must have **2-Step Verification** turned on.
2. Go to <https://myaccount.google.com/apppasswords>, create one named "Assessment tool".
3. Copy the 16-character code into `SMTP_PASSWORD` (spaces are fine, they are removed).
4. `SMTP_USERNAME` must be the same Gmail account that created the App Password.
5. Save `.env`, **restart the server**, then test:

```powershell
cd backend
venv\Scripts\python app.py --test-email      # should print 'status': 'SENT'
```

Share the finished `.env` with other laptops privately (USB / direct message) — never commit it.

---

## Getting code changes onto another laptop

Changes only reach another laptop after they are **committed and pushed** on yours and **pulled** on theirs:

```powershell
# on the laptop where you changed the code
git add -A
git commit -m "describe the change"
git push

# on the other laptop (project root)
git pull
```

Then restart the server there (close the window / Ctrl + C, run `start.bat` again) and reload the page.
`git status` shows `behind` if a laptop is missing changes from GitHub.

---

## Stop the server

Press **Ctrl + C** in the terminal.

---

## Useful extras

```powershell
# Windows
venv\Scripts\python app.py --test-email      # test email is working
venv\Scripts\python app.py --send-pending    # resend emails that failed
venv\Scripts\python app.py --skip-pending    # stop the "not emailed yet" warning for sessions
                                             # saved so far (files are kept, nothing is sent)
```

Don't need email at all? Set `ENABLE_EMAIL=false` in `backend\.env` and restart. Everything is
still saved in `research_data\` and the "not emailed" warning never appears.

```bash
# macOS / Linux
venv/bin/python app.py --test-email
venv/bin/python app.py --send-pending
```
