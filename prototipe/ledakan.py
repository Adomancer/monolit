# Membaca log WAYLAND_DEBUG: kelompokkan commit jadi "ledakan" animasi, cari frame meleset di dalamnya.
# Animasi terpanjang di prototipe 220 ms, jadi ledakan yang jauh lebih lama atau berlubang berarti macet.
import re, sys
v, att = {}, set()
for l in open(sys.argv[1], errors="replace"):
    x = re.search(r"\[\s*([\d.:]+)\].*-> wl_surface[#@](\d+)\.(attach|commit)\((.*)\)", l)
    if not x: continue
    p = x[1].split(":"); ms = (int(p[0])*3600 + int(p[1])*60 + float(p[2]))*1000 if ":" in x[1] else float(x[1])
    if x[3] == "attach":
        if "nil" not in x[4]: att.add(x[2])
    elif x[2] in att: att.discard(x[2]); v.setdefault(x[2], []).append(ms)
for s, t in v.items():
    b = [[t[0]]]
    for a, c in zip(t, t[1:]):
        if c - a > 45: b.append([])
        b[-1].append(c)
    g = [round(d - c, 1) for k in b for c, d in zip(k, k[1:])]
    print(f"surface {s}: ledakan={len(b)} frame={len(t)} lama_ms={sorted(round(k[-1]-k[0]) for k in b)} meleset={[x for x in g if x > 10.4]}")
