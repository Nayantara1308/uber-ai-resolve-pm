"""Check presence and accidental bundling without echoing paths or secrets."""
from pathlib import Path
from subprocess import run
from dotenv import dotenv_values

root = Path(__file__).resolve().parents[1]
secrets = dotenv_values(root/"backend/.env", interpolate=False)
keys = ("SUPABASE_URL","SUPABASE_PUBLISHABLE_KEY","SUPABASE_SECRET_KEY","GROQ_API_KEY")
assert all(secrets.get(key) for key in keys)
assert run(["git","check-ignore","-q","backend/.env"],cwd=root).returncode==0
assert run(["git","ls-files","--error-unmatch","backend/.env"],cwd=root,capture_output=True).returncode!=0
paths = [root/"frontend/.next/static",root/"frontend/app",root/"frontend/.next/server"]
needles=[secrets[k].rstrip("/").encode() for k in keys]
for folder in paths:
    assert folder.exists()
    for f in folder.rglob("*"):
        if f.is_file():
            binary=f.read_bytes()
            if any(value in binary for value in needles):
                raise RuntimeError("Credential detected in frontend artefact")
print("Four settings present, env ignored and untracked, no values in frontend sources or compiled static/server files.")
