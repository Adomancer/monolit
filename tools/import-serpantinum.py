"""Prints the screen time Serpantinum recorded, as Monolit stores it. Only reads. Usage: import-serpantinum.py [DATABASE]"""
import json, os, sqlite3, sys
from urllib.parse import quote

state = os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state")
path = sys.argv[1] if len(sys.argv) > 1 else f"{state}/serpantinum/focustime/focustime.db"
NOT_APPS = ("Desktop", "Locked", "Quickshell", "Unknown")
db = sqlite3.connect(f"file:{quote(path)}?mode=ro", uri=True)
days = {}
def day(key): return days.setdefault(key, {"apps": {}, "hours": [0] * 24})
for key, app, seconds in db.execute("SELECT log_date, app_class, seconds FROM focus_log"):
    if app and app not in NOT_APPS and seconds > 0: day(key)["apps"][app] = seconds
for key, hour, app, seconds in db.execute("SELECT log_date, hour, app_class, seconds FROM focus_hourly"):
    if app and app not in NOT_APPS and 0 <= hour < 24 and seconds > 0: day(key)["hours"][hour] += seconds
json.dump({k: v for k, v in days.items() if v["apps"]}, sys.stdout)
