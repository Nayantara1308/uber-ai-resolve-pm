"""Local live browser test instrumentation. Emit timing only."""
import sys
from pathlib import Path
from time import monotonic

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"backend"))
from app import app
from database import http


def start(request):
    request.extensions["started"]=monotonic()
    print("Provider request",request.method,flush=True)


def finish(response):
    elapsed=monotonic()-response.request.extensions["started"]
    print("Provider status",response.status_code,round(elapsed,2),flush=True)


http.event_hooks={"request":[start],"response":[finish]}
