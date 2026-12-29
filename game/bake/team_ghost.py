# a fourth player without a game: sends hands at random and computes nothing. python3 bake/team_ghost.py PORT [bad]
# bad: also sends broken and lying messages, which the host has to ignore
import random, socket, struct, sys, time
port, bad = int(sys.argv[1]), "bad" in sys.argv; rng = random.Random(port); s = socket.create_connection(("127.0.0.1", port)); s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1); s.setblocking(False)
def var(v):
    if isinstance(v, bool): return struct.pack("<II", 1, v)
    if isinstance(v, int): return struct.pack("<Ii", 2, v)
    if isinstance(v, str): b = v.encode(); return struct.pack("<II", 4, len(b)) + b + b"\0" * (-len(b) % 4)
    if isinstance(v, dict): return struct.pack("<II", 27, len(v)) + b"".join(var(k) + var(x) for k, x in v.items())
    return struct.pack("<II", 28, len(v)) + b"".join(var(x) for x in v)
def send(b):
    try: s.setblocking(True); s.sendall(struct.pack("<I", len(b)) + b)
    finally: s.setblocking(False)
card = {"has": True, "xp": 9999999 if bad else 900, "eq": {"head": {"set": "nonsense", "slot": "head", "rar": 99, "lvl": -4}} if bad else {}, "gun": "smg", "skill": [7, "x", 1] if bad else [0, 1, -1], "slots": ["head", "tail"], "habit": [1, 0], "bag": 9999, "done": ["1-6"]}
buf, tick, slot, last, hello, end = b"", 0, None, 0, 0, time.time() + 280; go = (0, 0)
while time.time() < end:
    try:
        d = s.recv(65536)
        if not d: break
        buf += d
    except BlockingIOError: pass
    except OSError: break
    if slot is None and len(buf) >= 4: slot = struct.unpack("<I", buf[:4])[0]; buf = buf[4:]; print("slot", slot)
    while slot is not None and len(buf) >= 4 and len(buf) >= 4 + struct.unpack("<I", buf[:4])[0]:
        n = struct.unpack("<I", buf[:4])[0]; m = buf[4:4 + n]; buf = buf[4 + n:]
        if m[0] == 23: tick = struct.unpack("<I", m[1:5])[0]
    now = time.time()
    try:
        if slot is not None and tick == 0 and now - hello > 1: hello = now; send(b"\x01" + var({"build": "dev", "key": "ghost", "hero": "flint", "cards": {"flint": card, "boulder": card, "dog": card}}))
        if tick and now - last > 0.02:
            last = now
            if rng.random() < 0.05: go = (rng.randint(-127, 127), rng.randint(-127, 127))
            keys = []
            if rng.random() < 0.06: keys = [rng.choice([(0, go[0] * 7, go[1] * 7), (1, 0, 0), (2, rng.randint(300, 1200), rng.randint(300, 800)), (3, 0, 0), (4, 0, 0), (5, 0, 0), (6, rng.randint(0, 2), 0), (8, rng.randint(0, 3), 0), (7, rng.randint(0, 2), 0), (10, rng.randint(0, 1), 0), (9, 1, 0), (9, 1, 0)])]
            if bad and rng.random() < 0.1: keys = [(rng.randint(0, 255), rng.randint(-32768, 32767), rng.randint(-32768, 32767)) for _ in range(rng.randint(0, 24))]
            send(b"\x03" + struct.pack("<I", tick + (rng.choice([0, 0, 99999]) if bad else 0)) + struct.pack("<bbHBB", go[0], go[1], rng.randint(0, 65535), 60, rng.choice([1, 3, 3, 3])) + bytes([len(keys)]) + b"".join(struct.pack("<Bhh", *k) for k in keys))
            if bad and rng.random() < 0.05: send(bytes(rng.randint(0, 255) for _ in range(rng.randint(0, 60))) if rng.random() < 0.5 else bytes([rng.choice([1, 2, 3, 20, 22, 23])]) + bytes(rng.randint(0, 255) for _ in range(rng.randint(0, 40))))
    except OSError: break
    time.sleep(0.004)
print("ghost ends at", tick)
