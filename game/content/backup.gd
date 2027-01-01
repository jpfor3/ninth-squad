class_name Backup
## Keeps the player's progress safe: a spare of the save file that steps in when the main one is broken, and a text code to carry the
## progress to another phone or browser. The code is NS1[...]: letters and digits only, so messengers leave it alone. Inside: a checksum and
## the packed save. What a code says is never trusted: tidy() lets only known ids, right types and sane numbers through.
## The page is drawn over the title screen. On the web page/backup.js adds what only real HTML can do: the clipboard and the text field.
const MAIN := "save.cfg"
const SPARE := "spare.cfg"        # the last good save before the present one
const BEFORE := "before.cfg"      # what a code has replaced, for the way back
const VERSION := 1
const MOST := 400000              # bytes a code may unpack to
const ABC := "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
const TAIL := [0, 2, 3, 5, 6, 7]  # letters for 0 to 5 bytes
const MATS := ["scrap", "leather", "powder", "plate"]
const WHY := {
	"empty": "There is no text yet. Paste the code first.",
	"foreign": "This is not a progress code. A code starts with NS1.",
	"short": "The end of the code is missing. Copy all of it, up to the last bracket.",
	"broken": "This code is damaged. Copy it again from where you kept it.",
	"newer": "This code is from a newer version of the game. Restart the game, then try again."}
static var root := "user://"      # tests use another folder
static var last := ""             # the save file as it was read or written last
static var spare_n := -1          # missions in the spare, -1: there is none
static var when := 0              # time of the last save
static var rescued := false       # the spare had to step in at the start
static var lost := 0              # what tidy() had to leave out
# ---------------------------------------------------------------- the save file and its spare
static func at_disk(n: String) -> ConfigFile: var cf := ConfigFile.new(); return cf if FileAccess.file_exists(root + n) and cf.load(root + n) == OK else null
static func done_in(cf: ConfigFile) -> int:
	var s = cf.get_value("story", "data", {}); return s.done.size() if s is Dictionary and s.get("done") is Dictionary else 0
static func good(cf: ConfigFile) -> bool: return cf != null and cf.has_section_key("run", "best") and cf.get_value("run", "best") is int and cf.get_value("story", "data", {}) is Dictionary
## reads the save, or the spare if the save is broken, gone or empty. False on a first start
static func read(cf: ConfigFile) -> bool:
	var a := at_disk(MAIN); var b := at_disk(SPARE); var n := done_in(b) if good(b) else -1; rescued = false; spare_n = n
	if n >= 0 and (not good(a) or (done_in(a) == 0 and n > 0)): a = b; rescued = true
	if a == null or a.get_sections().is_empty() or not a.get_value("story", "data", {}) is Dictionary: last = ""; return false
	last = a.encode_to_text(); cf.parse(last); var t = a.get_value("run", "when", 0); when = t if t is int else 0
	if rescued: put_file(MAIN, last)
	elif good(a) and done_in(a) >= spare_n: spare_n = done_in(a); put_file(SPARE, last)
	return true
static func store(cf: ConfigFile) -> void:
	when = int(Time.get_unix_time_from_system()); cf.set_value("run", "when", when); var was := last; last = cf.encode_to_text()
	if was:
		var old := ConfigFile.new()
		if old.parse(was) == OK and done_in(old) >= spare_n: spare_n = done_in(old); put_file(SPARE, was)      # never swaps a full spare for an empty one
	put_file(MAIN, last)
static func put_file(n: String, s: String) -> void:
	var f := FileAccess.open(root + n, FileAccess.WRITE)
	if f: f.store_string(s); f.close()
# ---------------------------------------------------------------- the code
static func make(g) -> String: return code({"d": Save.d, "best": g.best, "at": int(Time.get_unix_time_from_system())})
static func code(q: Dictionary) -> String:
	var raw := var_to_bytes(q); var z := PackedByteArray([raw.size() >> 16 & 255, raw.size() >> 8 & 255, raw.size() & 255]); z.append_array(raw.compress(FileAccess.COMPRESSION_DEFLATE))
	var all := digest(z); all.append_array(z); return "NS%d[%s]" % [VERSION, letters(all)]
static func digest(b: PackedByteArray) -> PackedByteArray: var h := HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(b); return h.finish().slice(0, 6)
## five bytes become seven letters or digits
static func letters(b: PackedByteArray) -> String:
	var s := PackedByteArray(); var abc := ABC.to_ascii_buffer()
	for i in range(0, b.size(), 5):
		var v := 0; var n := mini(5, b.size() - i)
		for k in n: v = v << 8 | b[i + k]
		var part := PackedByteArray(); part.resize(TAIL[n])
		for k in range(TAIL[n] - 1, -1, -1): part[k] = abc[v % 62]; v /= 62
		s.append_array(part)
	return s.get_string_from_ascii()
static func bytes(s: String) -> PackedByteArray:      # empty if the length or a value cannot be right
	var out := PackedByteArray(); var a := s.to_ascii_buffer()
	for i in range(0, a.size(), 7):
		var m := mini(7, a.size() - i); var n := TAIL.find(m); var v := 0
		if n < 1: return PackedByteArray()
		for k in m: var c := a[i + k]; v = v * 62 + (c - 48 if c < 58 else c - 55 if c < 91 else c - 61)
		if v >= 1 << 8 * n: return PackedByteArray()
		for k in range(n - 1, -1, -1): out.append(v >> 8 * k & 255)
	return out
## what is in a pasted text: {"why": a key of WHY} or {"d": save, "best": wave, "at": time, "lost": unknown things}
static func open(text: String, g) -> Dictionary:
	text = RegEx.create_from_string("[^0-9A-Za-z\\[\\]]").sub(text.left(MOST * 2), "", true)      # line breaks, spaces, quote marks and hidden signs of messengers
	if text == "": return {"why": "empty"}
	var m := RegEx.create_from_string("NS([0-9]{1,4})\\[([0-9A-Za-z]*)(\\]?)").search(text)
	if m == null: return {"why": "foreign"}
	if m.get_string(1).to_int() > VERSION: return {"why": "newer"}
	if m.get_string(1).to_int() != VERSION: return {"why": "foreign"}
	if m.get_string(3) == "": return {"why": "short"}
	var b := bytes(m.get_string(2)); if b.size() < 12 or digest(b.slice(6)) != b.slice(0, 6): return {"why": "broken"}
	var n := b[6] << 16 | b[7] << 8 | b[8]; if n < 8 or n > MOST: return {"why": "broken"}
	var raw := b.slice(9).decompress(n, FileAccess.COMPRESSION_DEFLATE); if raw.size() != n: return {"why": "broken"}
	var q = plain(bytes_to_var(raw))      # numbers, texts, lists; objects are refused
	if not q is Dictionary or not q.get("d") is Dictionary: return {"why": "broken"}
	lost = 0; var d := tidy(q.d, g); return {"d": d, "best": whole(q.get("best"), 0, 999), "at": whole(q.get("at"), 0, 9999999999), "lost": lost}
# ---------------------------------------------------------------- nothing but what the game knows
## some keys are saved as StringName (crate.core = ...), the checks below want text
static func plain(v, deep := 0):
	if v is StringName: return str(v)
	if deep > 12: return null
	if v is Array: return Array(v).map(func(x): return plain(x, deep + 1))
	if not v is Dictionary: return v
	var o := {}
	for k in v: o[plain(k, deep + 1)] = plain(v[k], deep + 1)
	return o
static func whole(v, a: int, b: int, or_else := 0) -> int:
	if v is int: return clampi(v, a, b)
	return clampi(int(v), a, b) if v is float and is_finite(v) and absf(v) < 1e15 else or_else
static func real(v, a: float, b: float, or_else := 0.0) -> float: return clampf(v, a, b) if (v is int or v is float) and is_finite(v) else or_else
static func pick(v, ok: Array, or_else: String) -> String: return v if v is String and v in ok else or_else
static func ids(v, ok: Array, must: Array = []) -> Array:      # known ids, each once
	var a := []
	if v is Array: for k in v: if k is String and k in ok: if k not in a: a.append(k)
	if v is Array: lost += maxi(0, v.size() - a.size())
	for i in must.size(): if must[i] not in a: a.insert(mini(i, a.size()), must[i])
	return a
static func by(v, ok: Array, f: Callable) -> Dictionary:       # known keys, values through f, null leaves one out
	var o := {}
	if not v is Dictionary: return o
	for k in v:
		var x = f.call(v[k]) if k is String and k in ok else null
		if x == null: lost += 1
		else: o[k] = x
	return o
static func word(k) -> bool:      # a short plain id
	if not k is String or k.length() > 32 or k == "": return false
	for c in k.to_utf8_buffer(): if not (c >= 97 and c <= 122 or c >= 48 and c <= 57 or c in [95, 43, 45]): return false
	return true
static func counts(v) -> Dictionary:      # counters under plain ids
	var o := {}
	if v is Dictionary: for k in v: if word(k) and o.size() < 300: o[k] = whole(v[k], 0, 9999999)
	return o
static func mats(v) -> Dictionary:
	var o := {}
	for k in MATS: o[k] = whole(v.get(k) if v is Dictionary else 0, 0, 999999)
	return o
static func piece(v):      # of armour, or null
	if not v is Dictionary or not v.get("set") is String or not v.get("slot") is String or not Save.SETS.has(v.set) or not Save.SLOTS.has(v.slot): return null
	var o := {"set": v.set, "slot": v.slot, "rar": whole(v.get("rar"), 0, Save.RAR.size() - 1), "lvl": whole(v.get("lvl"), 0, 5)}
	if v.get("new") is bool and v.new: o["new"] = true
	return o
static func pieces(v, most: int) -> Array:
	var a := []
	if not v is Array: return a
	for x in v:
		var it = piece(x)
		if it == null or a.size() >= most: lost += 1
		else: a.append(it)
	return a
## for save data without a line in value(): the same shape as its default, plain values only. Ids and limits are not checked
static func loose(v, like = null, deep := 0):
	if like is Dictionary and not like.is_empty():
		var o := {}
		for k in like: o[k] = loose(v.get(k, like[k]) if v is Dictionary else like[k], like[k], deep + 1)
		return o
	if like != null and typeof(v) != typeof(like): return like
	if v is bool: return v
	if v is int: return clampi(v, -1000000000, 1000000000)
	if v is float: return real(v, -1e9, 1e9)
	if v is String: return v.left(80)
	if deep > 5: return null
	if v is Array:
		var a := []
		for x in v.slice(0, 300): var y = loose(x, null, deep + 1); if y != null: a.append(y)
		return a
	if v is Dictionary:
		var o := {}
		for k in v: var y = loose(v[k], null, deep + 1) if o.size() < 300 and (k is int or word(k)) else null; if y != null: o[k] = y
		return o
	return null
## the save data of a code. New keys of Save.fresh() get a line in value() if the game looks things up with what is in them
static func tidy(s: Dictionary, g) -> Dictionary:
	var o := Save.fresh()
	for k in s:
		if o.has(k) and typeof(s[k]) == typeof(o[k]): o[k] = value(k, s[k], o[k], g)
		else: lost += 1
	return o
static func value(k: String, v, like, g):
	var cats: Array = Save.HEROES.keys(); var guns: Array = Arsenal.GUNS.keys(); var traps: Array = Arsenal.TRAPS.keys(); var els: Array = Arsenal.TINT.keys(); var slots: Array = Save.SLOTS.keys(); var collars: Array = Gear.COLLARS.keys()
	match k:
		"done": return by(v, missions() + side_jobs(), func(x): return whole(x, 1, 2, 1))
		"heroes": return ids(v, cats, like)
		"guns": return ids(v, guns, like)
		"traps": return ids(v, traps, like)
		"els": return ids(v, els)
		"slots": return ids(v, slots)
		"collars": return ids(v, collars)
		"own": return ids(v, cats)
		"bag": return whole(v, 0, 40)
		"xp": return by(v, cats, func(x): return whole(x, 0, 999999))
		"eq": return by(v, cats, func(x): return worn(x))
		"gun": return by(v, cats, func(x): return x if x is String and x in guns else null)
		"kit": return by(v, cats, func(x):
			var o := {}
			if x is Dictionary: for q in [["trap", traps], ["core", els], ["spell", els]]: if x.get(q[0]) is String and x[q[0]] in q[1]: o[q[0]] = x[q[0]]
			return o if o else null)
		"collar": return by(v, cats, func(x): return x if x is String and x in collars else null)
		"skill": return by(v, cats, func(x): return [whole(x[0], -1, 1, -1), whole(x[1], -1, 1, -1), whole(x[2], -1, 1, -1)] if x is Array and x.size() == 3 else null)
		"trap": return pick(v, traps, like)
		"core", "spell": return pick(v, els, "")
		"stash": return pieces(v, Save.STASH)
		"bank": return mats(v)
		"pair": var p := ids(v, cats).slice(0, 2); return p if p else like
		"taught": return v.filter(word).slice(0, 300)
		"stock": return stock(v)
		"rooms": return Rooms.clean(v)
		"habit": return by(v, cats, func(x): return [whole(x[0], 0, 2, 1), whole(x[1], 0, 1)] if x is Array and x.size() == 2 else null)
		"run": return run(v, g)
		"team": return {} if v.is_empty() else {"open": Purse.clean(v.get("open")), "paid": Purse.clean(v.get("paid"))}
		"marks": return marks(v)
		"rank", "at": return whole(v, 1, Rank.LIST.size())
		"show": return whole(v, 0, 2)
		"heat": return whole(v, 0, Heat.LIST.size() - 1, 1)
		"book": return counts(v)
		"found": return by(v, Save.SETS.keys(), func(x): return ids(x, slots) if x is Array else null)
		"paid": return ids(v, Book.PAY.keys().reduce(func(a, s): return a + Book.pages(s).map(func(p): return p[0]), []))
	return loose(v, like)
static func missions() -> Array:
	var a := []
	for c in Story.CH.size(): for m in Story.CH[c].missions.size(): a.append(Story.id(c, m))
	return a
static func side_jobs() -> Array:
	var a := []
	for k in Jobs.LIST: for i in Jobs.LIST[k].missions.size(): a.append(Jobs.id(k, i))
	return a
static func worn(v):
	if not v is Dictionary: return null
	var o := {}
	for s in v:
		var it = piece(v[s])
		if it == null or not s is String or it.slot != s: lost += 1
		else: o[s] = it
	return o
static func stock(v: Dictionary) -> Dictionary:
	if v.is_empty(): return {}
	if not v.get("armour") is Array or v.armour.size() != 3 or not v.get("mats") is Array or v.mats.size() != 2: return {}
	var a := []
	for x in v.armour: a.append({} if x is Dictionary and x.is_empty() else piece(x))
	return {} if null in a else {"armour": a, "mats": v.mats.map(func(x): return pick(x, MATS.slice(1), "")), "new": v.get("new") is bool and v.new}
static func marks(v: Dictionary) -> Dictionary:
	var o := {}
	for m in ["day", "week"]:
		var x = v.get(m); if not x is Dictionary: continue
		var key := whole(x.get("key"), 0, 9999999); if key <= (Watch.day() if m == "day" else Watch.week()) + 1: o[m] = {"key": key, "best": whole(x.get("best"), 0, 999), "got": whole(x.get("got"), 0, 2)}
	return o
## a saved endless run, or {} if anything important is wrong
static func run(v: Dictionary, g) -> Dictionary:
	if v.is_empty(): return {}
	lost += 1; var o := {}; var els: Array = Arsenal.TINT.keys(); var traps: Array = Arsenal.TRAPS.keys(); var guns: Array = Arsenal.GUNS.keys(); var s = v.get("street")
	if not v.get("cats") is Array or v.cats.is_empty() or v.cats.size() > 2 or not v.get("at") is String or v.at not in ["break", "street", "won"]: return {}
	if not s is Dictionary or not v.get("mode") is String or v.mode not in ["", "day", "week"] or not v.get("wave") is int or v.wave < 1 or v.wave > 300: return {}
	if v.at == "street" and v.wave % 5: return {}
	var team := []
	for c in v.cats:
		if not c is Dictionary or not c.get("kind") is String or not Save.HEROES.has(c.kind) or c.kind in team.map(func(q): return q.kind): return {}
		team.append({"kind": c.kind, "gun": pick(c.get("gun"), guns, Save.HEROES[c.kind].gun), "hp": real(c.get("hp"), 1, 5000, 1), "max": real(c.get("max"), 1, 5000, 1), "ult": real(c.get("ult"), 0, 1)})
	o = {"cats": team, "at": v.at, "day": v.mode == "day"}
	for k in Watch.KEEP:
		if not v.has(k) or typeof(v[k]) != typeof(g.get(k)): continue      # resume() copes with missing ones
		var x = v[k]
		match k:
			"mode", "wave": o[k] = x
			"asked": o[k] = whole(x, 0, 300) / 5 * 5
			"edition": o[k] = whole(x, 0, 1)
			"heat": o[k] = whole(x, 0, Heat.LIST.size() - 1, 1)
			"run_key": o[k] = whole(x, 0, 9999999)
			"run_seed": o[k] = x
			"street": o[k] = {"map": whole(s.get("map"), 0, Maps.LIST.size() - 1), "rule": pick(s.get("rule"), Watch.RULES.keys(), ""), "gift": pick(s.get("gift"), Watch.GIFTS.keys(), ""), "boss": whole(s.get("boss"), 0, Watch.NAMES.size() - 1)}
			"pouch": o[k] = mats(x)
			"up": o[k] = {"gun": whole(x.get("gun"), 0, 99), "vest": whole(x.get("vest"), 0, 99), "trap": whole(x.get("trap"), 0, 99)}
			"owned": o[k] = by(x, g.perks.keys() + ["Night Shift"], func(n): return whole(n, 1, Habits.TOP, 1))
			"offer": o[k] = ids(x, g.perks.keys() + ["Night Shift"]).slice(0, 3)
			"core", "spell": o[k] = pick(x, els, "")
			"trap_kind": o[k] = pick(x, traps, "snap")
			"bag": o[k] = pieces(x, 60)
			"haven": o[k] = {"pouch": mats(x.get("pouch")), "bag": pieces(x.get("bag"), 60), "bags": []}
			"crate":
				o[k] = {}
				for q in [["gun", guns], ["trap", traps], ["core", els], ["spell", els]]: if x.get(q[0]) is String and x[q[0]] in q[1]: o[k][q[0]] = x[q[0]]
			"seen", "met": o[k] = counts(x)
			"rank": o[k] = whole(x, 1, Rank.LIST.size())
			"cleared", "best_was", "xp_more": o[k] = whole(x, 0, 999)
			"kills", "trap_kills": o[k] = whole(x, 0, 9999999)
			"run_time": o[k] = real(x, 0, 1e6)
			"prize": o[k] = x.left(80)
			"picked": o[k] = x
			_: o[k] = loose(x, g.get(k))
	for k in ["run_key", "pouch", "up", "owned", "offer", "picked", "bag", "cleared", "crate", "kills"]: if not o.has(k): return {}
	if o.picked not in o.offer: o.picked = ""
	lost -= 1; return o
# ---------------------------------------------------------------- replacing, and the way back
static var back: ConfigFile       # what a code has replaced
static func snap(g) -> ConfigFile: var cf := ConfigFile.new(); Save.write(cf); cf.set_value("run", "best", g.best); cf.set_value("run", "when", when); cf.parse(cf.encode_to_text()); return cf
static func keep_back(g, cf: ConfigFile) -> void:
	back = cf
	if not g.sim and not Save.mute: put_file(BEFORE, cf.encode_to_text())
static func put(g, q: Dictionary) -> void: keep_back(g, snap(g)); take(g, q.d, q.best)
static func undo(g) -> void:
	if back == null: return
	var cf := back; keep_back(g, snap(g)); Save.open(cf); take(g, Save.d, cf.get_value("run", "best", 0))
static func take(g, d: Dictionary, best: int) -> void:
	Save.d = d; g.best = best; Story.catch_up(); Story.fresh.clear(); Book.catch_up(best); Stall.enter(); Station.pick = {}; Watch.set_side(""); last = ""; spare_n = -1
	g.save(); if last: put_file(SPARE, last); spare_n = Save.d.done.size()
	if g.sim or Save.mute: when = int(Time.get_unix_time_from_system())
# ---------------------------------------------------------------- the page
static var on := false
static var found := {}            # an opened code, waiting for an answer
static var note := ""
static var warn := false
static var text := ""             # the code of the present progress
static var laid := ""
static var share := false
static var look_t := 0
static var newer := false
static func web() -> bool: return OS.has_feature("web")
static func js(s: String) -> String: return str(JavaScriptBridge.eval("String(%s)" % s, true)) if web() else ""
static func enter(g) -> void:
	on = true; found = {}; note = ""; text = make(g); share = js("nsBack.canShare()") == "true"
	if back == null: var cf := at_disk(BEFORE); if good(cf): back = cf
static func leave() -> void:
	if found: found = {}; note = "Nothing was changed."; warn = false; return
	on = false; js("nsBack.close()"); lids(null, [])
static func say(s: String, bad := false) -> void: note = s; warn = bad
static func copy() -> void:      # on the web only if the tap missed the clear button above it
	if web(): js("nsBack.show()"); return
	DisplayServer.clipboard_set(text); say("Copied. Paste it into a note or a message to yourself.")
static func file(k: String) -> void: js("nsBack.%s()" % k)      # only if the tap missed the clear button above it
static func ask(g) -> void:
	if web(): js("nsBack.ask()")
	else: got(g, DisplayServer.clipboard_get())
static func got(g, s: String) -> void:
	var q := open(s, g)
	if q.has("why"): say(WHY[q.why], true); js("nsBack.say(%s, true)" % JSON.stringify(WHY[q.why]))
	else: found = q; note = ""; js("nsBack.close()")
static func use(g) -> void: put(g, found); found = {}; text = make(g); say("Done. What was here before is kept on the right, one tap brings it back.")
static func revert(g) -> void: undo(g); text = make(g); say("Your earlier progress is back.")
static func hear(g) -> void:      # what happened in the HTML parts
	if not web(): return
	for i in 8:
		var s := js("nsBack.next()"); if s == "": return
		var q = JSON.parse_string(s); if not q is Array or q.size() < 2: return
		match q[0]:
			"copied": say("Copied. Paste it into a note or a message to yourself.")
			"filed": say("Saved as %s. Open it here to get your progress back." % str(q[1]).left(60))
			"shared": say("Sent. Keep that message.")
			"text": got(g, str(q[1]))
static func lids(h, list: Array) -> void:
	if not web(): return
	var a := []
	for q in list: var r: Rect2 = h.get_transform() * q[1]; var v: Vector2 = h.get_viewport_rect().size; a.append([q[0], r.position.x / v.x, r.position.y / v.y, r.size.x / v.x, r.size.y / v.y])
	var s := "nsBack.lay(%s, %s)" % [JSON.stringify(a), JSON.stringify(text if a else "")]
	if s != laid: laid = s; js(s)
static func date(t: int) -> String:
	if t <= 0: return ""
	var q := Time.get_datetime_dict_from_unix_time(t + int(Time.get_time_zone_from_system().bias) * 60); return "%d %s %d" % [q.day, ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][q.month - 1], q.year]
static func wave_of(n: int) -> String: return "none yet" if n < 1 else "1 wave" if n == 1 else "%d waves" % n
static func among(d: Dictionary, a: Array) -> int: return a.filter(func(k): return d.done.has(k)).size()
static func rows(d: Dictionary, best: int) -> Array:
	return [["Missions", "%d of %d" % [among(d, missions()), missions().size()]], ["Side jobs", "%d of %d" % [among(d, side_jobs()), side_jobs().size()]], ["Cats", "%d of %d" % [d.heroes.size(), Save.HEROES.size()]],
		["Best watch", wave_of(best)], ["Saved run", "after wave %d" % d.run.wave if d.run else "none"]]
static func table(h, p: Vector2, w: float, list: Array, other: Array = []) -> void:
	for i in list.size():
		var y := p.y + i * 25; h.label(h, Vector2(p.x, y), list[i][0], 15, Kit.SOFT, 0, false, h.semi); h.label(h, Vector2(p.x + w, y), list[i][1], 16, Kit.AMB if other and other[i][1] != list[i][1] else Kit.BONE, 2)
		if i < list.size() - 1: Kit.rule(h, Vector2(p.x, y + 7), w)
static func draw(h) -> void:
	var g = h.g; hear(g); Kit.backdrop(h, 0.72); var o := Kit.origin(h); var more := Kit.room(h); Kit.band(h, o.y); var b := Rect2(o + Vector2(12, 6), Vector2(44, 34)); Kit.act(h, b, "back", "", leave, "steel", 14, true, 6)
	var c := b.get_center(); h.draw_polyline(PackedVector2Array([c + Vector2(4, -8), c + Vector2(-5, 0), c + Vector2(4, 8)]), Kit.BONE, 3, true); h.label(h, o + Vector2(70, 31), "Backup", 23, Kit.BONE, 0, false, h.stencil); Kit.slide(h, "backup" if found.is_empty() else "backup2")
	var l := o + Vector2(12, 58); var r := o + Vector2(424, 58); var foot := o.y + 376 + more
	if found: compare(h, l, r, more); lids(h, [])
	else:
		h.label(h, o + Vector2(828, 30), "Without a copy, your progress is only in this browser." if web() else "Without a copy, your progress is only on this device.", 14, Kit.SOFT, 2, false, h.semi)
		var tall := 292 + more; Kit.plate(h, Rect2(l, Vector2(404, tall))); Kit.head(h, l + Vector2(18, 30), "Your progress", "saved " + date(when) if when else ""); table(h, l + Vector2(20, 58), 364, rows(Save.d, g.best))
		h.para(l + Vector2(20, 190 + more * 0.5), "Save it as a file on this device, or copy it as text and send it to yourself." if web() else "Copies it as a text code. Keep the code in a note or send it to yourself.", 14, 364, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		var y := tall - 70; var list := []; var at := {}
		if web():
			Kit.big(h, l + Vector2(20, y), 172 if share else 230, "file", "Save as file", file.bind("file")); list.append(["file", Rect2(l + Vector2(20, y), Vector2(172 if share else 230, 48))])
			at = {"copy": Rect2(l + Vector2(200, y + 1), Vector2(88, 44)), "share": Rect2(l + Vector2(296, y + 1), Vector2(88, 44))} if share else {"copy": Rect2(l + Vector2(258, y + 1), Vector2(126, 44))}
			for k in at: Kit.act(h, at[k], k, "Copy text" if k == "copy" else "Share", copy, "steel", 16); list.append([k, at[k]])
		else: Kit.big(h, l + Vector2(20, y), 364, "copy", "Copy my progress", copy)
		var up := 128.0 if back else tall; Kit.plate(h, Rect2(r, Vector2(408, up))); Kit.head(h, r + Vector2(18, 30), "Get progress back" if web() else "From another phone or browser"); h.para(r + Vector2(20, 52), "You see what is in it before anything changes." if web() else "Paste a code. You see what is in it before anything changes.", 14, 368, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		if web(): var f := Rect2(r + Vector2(20, 72), Vector2(180, 44)); Kit.act(h, f, "load", "Open a file", file.bind("load"), "green", 17); list.append(["load", f]); Kit.act(h, Rect2(r + Vector2(208, 72), Vector2(180, 44)), "restore", "Paste a code", ask.bind(g), "steel", 17)
		else: Kit.act(h, Rect2(r + Vector2(20, 68), Vector2(368, 44)), "restore", "Put progress back", ask.bind(g), "green", 17)
		lids(h, list)
		if not back: h.para(r + Vector2(20, 146), "Sound, music, shake and battery saver are not part of a copy. What a copy replaces is kept, so you can bring it back.", 14, 368, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 4)
		else:
			var q := r + Vector2(0, 136); var d: Dictionary = back.get_value("story", "data", {}); Kit.plate(h, Rect2(q, Vector2(408, tall - 136))); Kit.head(h, q + Vector2(18, 30), "Replaced progress", "saved " + date(back.get_value("run", "when", 0)) if back.get_value("run", "when", 0) else "")
			h.para(q + Vector2(20, 54), "%d missions, %d of %d cats, best watch: %s. Bringing it back swaps it with what you have now." % [among(d, missions()) if d.get("done") is Dictionary else 0, d.get("heroes", ["rook"]).size(), Save.HEROES.size(), wave_of(back.get_value("run", "best", 0))], 14, 368, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2); Kit.act(h, Rect2(q + Vector2(20, tall - 136 - 62), Vector2(368, 44)), "undo", "Bring it back", revert.bind(g), "steel", 17)
	if note: h.label(h, Vector2(o.x + 422, foot), note, 15, Kit.DOWN if warn else Kit.RIFT, 1, true)
	h.draw_set_transform(Vector2.ZERO)
static func compare(h, l: Vector2, r: Vector2, more: float) -> void:
	var g = h.g; var a := rows(Save.d, g.best); var b := rows(found.d, found.best); var tall := 194 + more
	Kit.plate(h, Rect2(l, Vector2(404, tall))); Kit.head(h, l + Vector2(18, 30), "Here now", "saved " + date(when) if when else ""); table(h, l + Vector2(20, 62), 364, a)
	Kit.plate(h, Rect2(r, Vector2(408, tall))); Kit.head(h, r + Vector2(18, 30), "In the copy", "made " + date(found.at) if found.at else ""); table(h, r + Vector2(20, 62), 368, b, a)
	var y := l.y + tall + 24; var few: bool = found.d.done.size() < Save.d.done.size(); var s := "The copy has fewer missions than you have here." if few else "The copy takes the place of what is here. You can undo it."
	if found.lost: s += " Some things in it are unknown and stay out."
	h.label(h, Vector2(l.x + 410, y), s, 15, Kit.AMB if few or found.lost else Kit.SOFT, 1, true)
	Kit.act(h, Rect2(Vector2(l.x, y + 16), Vector2(404, 46)), "keep", "Keep what is here", leave, "steel", 17); Kit.big(h, Vector2(r.x, y + 14), 408, "use", "Use this copy", use.bind(g))
## the button on the title screen, and one quiet line beside it
static func button(h) -> void:
	Kit.act(h, Rect2(h.size.x - 98, 52, 86, 34), "backup", "Backup", enter.bind(h.g), "steel", 14, true, 6); var now := Time.get_ticks_msec()
	if web() and now > look_t: look_t = now + 3000; newer = js("NSO.isNew()") == "true"
	var s := "New version.
Restart to get it." if newer else "Your save was damaged.
A spare copy was used." if rescued else ""
	if s: h.para(Vector2(h.size.x - 262, 26), s, 14, 154, Kit.RIFT, HORIZONTAL_ALIGNMENT_RIGHT, 2)
