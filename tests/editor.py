"""The soldier editor in QM Engine's plugin host: a new soldier in an empty mod, recoloured, posed, saved, read back.

    python tests/editor.py        needs QuarterMaster's source beside this mod's folder or above it, and a LOVE 11 to run it
                                  (MnB-Creatures/tools/love.py there, or the variable LOVE)
"""
import io, json, os, queue, re, shutil, struct, subprocess, sys, tempfile, threading, time, zipfile, zlib

OWN = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def above(*parts):
    at = OWN
    while os.path.dirname(at) != at:
        at = os.path.dirname(at)
        if os.path.exists(os.path.join(at, *parts)):
            return os.path.join(at, *parts)
    sys.exit("not found above this folder: " + "/".join(parts))


def love():
    if os.environ.get("LOVE"):
        return os.environ["LOVE"]
    sys.path.insert(0, os.path.dirname(above("MnB-Creatures", "tools", "love.py")))
    import love
    return love.runtime()


class Editor:
    def __init__(self, project, work):
        exe = love()
        self.p = subprocess.Popen([exe, above("Quartermaster", "crates", "qm-launcher", "plugin-host"), "--own=" + OWN, "--project=" + project,
            "--game=" + above("game_1.0a"), "--main=tools/soldierViewer/plugin.lua"], cwd=os.path.dirname(exe), env=dict(os.environ, APPDATA=work),
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8")
        self.lines, self.panels, self.state, self.done = queue.Queue(), {}, {}, {}
        threading.Thread(target=lambda: [self.lines.put(l) for l in self.p.stdout], daemon=True).start()
        self.until(lambda: "ready" in self.done, "the start")
        self.tell("hello", theme={k: [.5, .5, .5] for k in "canvas panel raised border text dim info set bad".split()}, scale=1)
        self.tell("seen", value=True)

    def tell(self, what, **more):
        self.p.stdin.write(json.dumps({"type": what, **more}) + "\n")
        self.p.stdin.flush()

    def until(self, ready, what):
        end = time.time() + 20
        while not ready():
            try:
                m = json.loads(self.lines.get(timeout=max(.01, end - time.time())))
            except ValueError:
                continue
            except queue.Empty:
                sys.exit(f"FAIL editor: waited in vain for {what}")
            if m["type"] == "panel":
                self.panels[m["name"]] = [x for r in m["rows"] for x in [r, *r.get("items", [])]]
            elif m["type"] == "state":
                self.state = m["state"]
            elif m["type"] == "died":
                sys.exit("FAIL editor: " + m["text"])
            else:
                self.done[m["type"]] = m

    def row(self, name):
        return next(((p, r) for p, rows in self.panels.items() for r in rows if name in (r.get("label"), r.get("text"))), None)

    def on(self, name, value=None):
        self.until(lambda: self.row(name), name)
        panel, r = self.row(name)
        if value is None:
            self.tell("press", panel=panel, id=r["id"], button=1)
        else:
            self.tell("set", panel=panel, id=r["id"], value=str(value))


def chunks(png):
    """Where the picture's data lie in a PNG: (place, length) of each IDAT."""
    at = 8
    while at < len(png):
        n = struct.unpack(">I", png[at:at + 4])[0]
        if png[at + 4:at + 8] == b"IDAT":
            yield at, n
        at += 12 + n


work = tempfile.mkdtemp(prefix="soldier-editor-")
q = None
try:
    mod = os.path.join(work, "mod")
    os.makedirs(mod)
    with open(os.path.join(mod, "mod.json"), "w") as f:
        f.write('{ "id": "try", "name": "Try", "version": "1.0.0" }')
    q = Editor(mod, work)
    q.tell("new", kind="sheet")
    q.on("Name", "Marsh Guard")
    q.on("Make him")
    q.until(lambda: q.state.get("title") == "Marsh Guard", "the new soldier")
    read = lambda name: open(os.path.join(mod, "soldiers", "marsh_guard", name), encoding="utf-8", newline="").read()
    was = read("parts.svg")
    q.on("Left upper arm")
    q.on("Sleeve")
    q.on("Colour", "#aa2211")
    q.until(lambda: q.state.get("dirty"), "the colour")
    q.on("Poses")
    q.on("Head x", 5)
    q.until(lambda: (q.row("Head x") or (0, {}))[1].get("value") in (5, "5"), "the pose")
    q.tell("save", turn=1)
    q.until(lambda: "saved" in q.done, "the save")
    assert q.done["saved"]["ok"], q.done["saved"]
    groups = lambda text: dict(re.findall(r'(<g id="\w+"[^>]*>)(.*?)(?=<g id="\w+"[^>]*>|\Z)', text, re.S))
    a, b = groups(was), groups(read("parts.svg"))
    changed = [k for k in a if a[k] != b.get(k)]
    assert len(a) == len(b) and len(changed) == 1 and "upperArmLeft" in changed[0] and "aa2211" in b[changed[0]], changed
    assert re.search(r"idle = \{ helmet = \{ 5\b", read("poses.lua")), read("poses.lua")
    assert "marsh_guard" in open(os.path.join(mod, "qm", "soldiers.lua"), encoding="utf-8").read()

    # A part of his own with a number its shape is worked out from: a field for it, and all of it moves when it is nudged.
    with open(os.path.join(mod, "soldiers", "marsh_guard", "parts.svg"), encoding="utf-8", newline="") as f:
        text = f.read()
    plate = ('<g id="plate" data-on="leftArm" data-values="skirt:8" transform="translate(300 300)"><g data-name="shell" transform="translate(1 0)" data-transform="translate({out / 30} 0)">'
             '<path d="M-5 0H5V8H-5Z" data-d="M-5 0H5V{skirt}H-5Z" fill="#336699"/></g></g>')
    with open(os.path.join(mod, "soldiers", "marsh_guard", "parts.svg"), "w", encoding="utf-8", newline="") as f:
        f.write(text.replace("</svg>", plate + "</svg>"))
    q.on("Drawing")
    q.on("plate")
    q.on("Skirt", 21)
    q.on("Shell")
    q.until(lambda: q.row("Its code"), "the shell")
    q.tell("key", key="right", down=True)
    q.until(lambda: "0.2" in str((q.row("SVG") or (0, {}))[1].get("value")), "the nudge")
    q.done.clear()
    q.tell("save", turn=3)
    q.until(lambda: "saved" in q.done, "the save with the plate")
    now = re.search(r'<g id="plate".*?</g></g>', read("parts.svg"), re.S).group()
    assert 'data-values="skirt:21"' in now and 'd="M-5 0H5V21H-5Z" data-d="M-5 0H5V{skirt}H-5Z"' in now, now
    assert 'transform="translate(1.2 0)" data-transform="translate(0.2 0) translate({out / 30} 0)"' in now, now
    q.done.clear()

    # Layers: a hand and a thing are moved among the others, each by itself, and poses.lua says so.
    q.on("Poses")
    q.on("mortar1")
    q.until(lambda: any(r.get("id") == "layer prop 2" for r in q.panels["inspector"]), "the layers")
    for what in ("layer prop 2", "lower", "layer rightHand", "higher"):
        q.tell("press", panel="inspector", id=what, button=1)
        time.sleep(.3)
    q.done.clear()
    q.tell("save", turn=4)
    q.until(lambda: "saved" in q.done, "the save with the layers")
    now = read("poses.lua").partition("mortar1 = ")[2]
    shell, hand = re.search(r'"shell", [^}]*layer = ([\d.]+)', now), re.search(r"order = \{ rightHand = ([\d.]+)", now)
    assert shell and 20 < float(shell[1]) < 36 and hand and 15.5 < float(hand[1]) < 20.1, now
    q.done.clear()

    # The fallen man is posed like the others.
    q.on("dead")
    q.until(lambda: q.row("Hips turned"), "his joints")
    q.on("Hips turned", 12)
    q.until(lambda: (q.row("Hips turned") or (0, {}))[1].get("value") in (12, "12"), "his hips")
    q.done.clear()
    q.tell("save", turn=5)
    q.until(lambda: "saved" in q.done, "the save with the fallen man")
    assert re.search(r"dead = \{ waist = 12 \}", read("poses.lua")), read("poses.lua")
    q.done.clear()

    # Live mode: he stops between two frames, and what he looks like there becomes a pose between them.
    q.on("Sets")
    q.on("Speed", 5)
    q.on("Live (cursed)", "on")
    q.on("Pause")
    q.until(lambda: q.row("Play") and q.row("Keep as a frame"), "the pause")
    q.tell("key", key="home", down=True)
    q.tell("key", key="right", down=True)
    q.tell("key", key="left", down=True)
    time.sleep(.3)
    q.on("Play")
    time.sleep(1.5)
    q.on("Pause")
    q.on("Keep as a frame")
    q.until(lambda: q.row("load1") and q.row("Elbow bent"), "the new pose, open in Poses")
    q.done.clear()
    q.tell("save", turn=2)
    q.until(lambda: "saved" in q.done, "the save with it")
    now = read("poses.lua")
    chain, times = re.search(r"reload = \{ (.*?), times = \{ (.*?) \} \}", now).groups()
    chain, times = [n.strip('"') for n in chain.split(", ")], [float(t) for t in times.split(", ")]
    at = chain.index("load1")
    assert len(chain) == 11 and chain[at - 1:at + 2:2] == [f"reload{at}", f"reload{at + 1}"], chain
    assert abs(sum(times) - 5.7) < .01 and "load1 = {" in now and "exact = true" in now, now

    # Other programs: a drawing opens in one for drawings, a sheet in one for pictures, or in the file with its layers.
    q.on("Drawing")
    q.until(lambda: q.row("Open in another program"), "the button for the drawing")
    q.tell("hello", theme={}, scale=1, painter="Krita", drawer="Inkscape")
    q.on("Open in Inkscape")
    q.until(lambda: "outside" in q.done, "the drawing outside")
    assert q.done.pop("outside")["path"] == "soldiers/marsh_guard/parts.svg"
    q.on("Other program...")
    q.until(lambda: "painter" in q.done, "the question for the program")
    assert q.done.pop("painter")["path"].endswith(".svg")
    q.tell("new", kind="sheet")
    q.until(lambda: q.row("A new soldier"), "the form")
    q.on("Name", "Reed Guard")
    q.on("Drawn from", "sheet")
    q.on("Make him")
    q.until(lambda: q.state.get("title") == "Reed Guard" and q.row("Paint in Krita"), "a soldier from a sheet")
    at = os.path.join(mod, "soldiers", "reed_guard")
    data = lambda name: open(os.path.join(at, name), "rb").read()
    before = data("parts.png")
    chunk = lambda kind, body: struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))
    w, h = struct.unpack(">II", before[16:24])
    red = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress((b"\0" + b"\xc8\x20\x10\xff" * w) * h)) + chunk(b"IEND", b"")
    whole = io.BytesIO()
    with zipfile.ZipFile(whole, "w") as z:
        z.writestr("mimetype", "image/openraster")
        z.writestr("mergedimage.png", red)
    with open(os.path.join(at, "parts.ora"), "wb") as f:  # as a program writes it: not all at once
        f.write(whole.getvalue()[:60])
        f.flush()
        time.sleep(1)
        assert data("parts.png") == before, "half a file changes nothing"
        f.write(whole.getvalue()[60:])
    q.until(lambda: q.row("Paint parts.ora"), "the button for the file with layers")
    for _ in range(50):
        if data("parts.png") != before:
            break
        time.sleep(.1)
    now = data("parts.png")
    pixels = zlib.decompress(b"".join(now[i + 8:i + 8 + n] for i, n in chunks(now)))
    # of one colour alone, it may stand in a palette
    assert now[16:24] == before[16:24] and b"\xc8\x20\x10" in (now if b"PLTE" in now else pixels[:5]) and data("parts.png.bak") == before
    q.on("Paint parts.ora")
    q.until(lambda: "outside" in q.done, "the file with layers outside")
    assert q.done.pop("outside")["path"] == "soldiers/reed_guard/parts.ora"
    print("PASS editor")
finally:
    if q:
        q.p.kill()
        q.p.wait()
    shutil.rmtree(work, ignore_errors=True)
