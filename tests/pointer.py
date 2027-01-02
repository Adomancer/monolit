"""Real pointer input for the test session, over wlr-virtual-pointer.
Usage: pointer.py move X Y | click X Y [BUTTON] [SECONDS] | drag X1 Y1 X2 Y2 [HOLD_SECONDS] | scroll X Y STEPS"""
import os, socket, struct, subprocess, sys, time

sock = socket.socket(socket.AF_UNIX); sock.connect(f"{os.environ['XDG_RUNTIME_DIR']}/{os.environ['WAYLAND_DISPLAY']}")
def send(obj, op, body=b""): sock.sendall(struct.pack("<II", obj, (8 + len(body)) << 16 | op) + body)
def string(s): b = s.encode() + b"\0"; return struct.pack("<I", len(b)) + b + b"\0" * (-len(b) % 4)
def sync(new):
    """Waits for the compositor and returns the events that came before."""
    send(1, 0, struct.pack("<I", new)); data, events = b"", []
    while True:
        while len(data) < 8 or len(data) < struct.unpack_from("<I", data, 4)[0] >> 16: data += sock.recv(65536)
        obj, head = struct.unpack_from("<II", data); size = head >> 16
        if obj == 1 and head & 0xffff == 0: raise SystemExit(f"protocol error {data[8:size]}")
        if obj == new: return events
        events.append((obj, data[8:size])); data = data[size:]
send(1, 1, struct.pack("<I", 2))
for obj, body in sync(3):
    n = struct.unpack_from("<I", body, 4)[0]
    if obj == 2 and body[8:8 + n - 1] == b"zwlr_virtual_pointer_manager_v1":
        send(2, 0, body[:4] + string("zwlr_virtual_pointer_manager_v1") + struct.pack("<II", 1, 4))
send(4, 0, struct.pack("<II", 0, 5)); sync(6)
ids = iter(range(7, 999)); now = lambda: int(time.monotonic() * 1000) & 0xffffffff
# The jump alone tells the window nothing; a real movement does.
def nudge(d): send(5, 0, struct.pack("<Iii", now(), d * 256, 0)); send(5, 4); sync(next(ids))
def move(x, y): subprocess.run(["hyprctl", "dispatch", f"hl.dsp.cursor.move({{ x = {int(x)}, y = {int(y)} }})"], stdout=subprocess.DEVNULL); nudge(1); nudge(-1); time.sleep(.06)
def button(b, down): send(5, 2, struct.pack("<III", now(), b, down)); send(5, 4); sync(next(ids))
what, a = sys.argv[1], [float(v) for v in sys.argv[2:]]
move(a[0], a[1])
if what == "click":
    b = int(a[2]) if len(a) > 2 else 272
    button(b, 1); time.sleep(a[3] if len(a) > 3 else .05); button(b, 0)
elif what == "drag":
    button(272, 1)
    for i in range(1, 6): move(a[0] + (a[2] - a[0]) * i / 5, a[1] + (a[3] - a[1]) * i / 5)
    time.sleep(a[4] if len(a) > 4 else 0)
    button(272, 0)
elif what == "scroll":
    for _ in range(abs(int(a[2]))):
        d = 1 if a[2] > 0 else -1
        send(5, 5, struct.pack("<I", 0)); send(5, 7, struct.pack("<IIii", now(), 0, d * 15 * 256, d)); send(5, 4); sync(next(ids)); time.sleep(.03)
time.sleep(.1)
