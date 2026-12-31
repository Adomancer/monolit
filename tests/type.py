"""Types text into whatever has the keyboard in the test session, one key at a time."""
import subprocess, sys, time
NAMES = {" ": "space", ".": "period", "-": "minus", "/": "slash"}  # shifted symbols do not get through
for ch in sys.argv[1]:
    subprocess.run(["hyprctl", "dispatch", f'hl.dsp.send_shortcut({{ mods = "", key = "{NAMES.get(ch, ch)}" }})'], stdout=subprocess.DEVNULL); time.sleep(.03)
time.sleep(.15)
