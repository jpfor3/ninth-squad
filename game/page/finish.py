"""Last step of build.sh: puts the scripts of this folder and the content hashes into index.html, writes sw.js and build.txt."""
import hashlib, json, os, sys
o = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); f = o + "/index.html"; s = open(f).read()
read = lambda n: open(os.path.join(here, n)).read()
names = ["index.wasm", "index.pck", "index.more.pck", "index.js", "index.audio.worklet.js", "index.audio.position.worklet.js", "load-title.ttf", "load-text.ttf", "app.webmanifest", "index.icon.png", "link.js", "jsqr.js"]
for n in names[-2:]: open(o + "/" + n, "w").write(read(n))      # loaded when somebody opens "Play together"
# the engine has no call to drop an unpacked sound: content/sound.gd does it itself through this name
e = open(o + "/index.js").read(); mark = "GodotAudio.sample_driver=GodotAudio.GodotSampleDriver(ctx,path);"
if "window.nsTunes=" not in e:
    if e.count(mark) != 1 or "removeStream(id){streams.delete(id)}" not in e: sys.exit("index.js of this Godot version keeps its sounds in another way, see forget() in content/sound.gd")
    open(o + "/index.js", "w").write(e.replace(mark, mark + "window.nsTunes=GodotAudio.sample_driver;"))
files = {}
for n in names:
    if os.path.exists(o + "/" + n): b = open(o + "/" + n, "rb").read(); files[n] = [hashlib.sha256(b).hexdigest()[:16], len(b)]
    else: sys.exit("missing in the build: " + n)
for mark, n in [("$OFFLINE_JS", "offline.js"), ("$BACKUP_JS", "backup.js")]:
    if mark not in s: sys.exit("shell.html has no " + mark)
    s = s.replace(mark, read(n).replace("</script", "<\\/script"))
for n, (h, _) in files.items():      # addresses in tags and styles; the big files get theirs in offline.js
    for a, z in [('"', '"'), ("'", "'"), ("(", ")")]: s = s.replace(a + n + z, a + n + "?v=" + h + z) if n not in names[:3] else s
s = s.replace("$FILES", json.dumps(files, separators=(",", ":")))
build = hashlib.sha256((s + read("sw.js")).encode()).hexdigest()[:16]
s = s.replace("$BUILD", build); open(f, "w").write(s); open(o + "/sw.js", "w").write(read("sw.js")); open(o + "/build.txt", "w").write(build + "\n")
print("build", build)
