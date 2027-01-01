class_name Power
## Draws no more than needed, so the phone stays cool and the battery lasts.
## Pictures a second: 60 in a fight, 30 in menus (60 while a finger is at work), 15 in the pause. The battery saver fights at 30.
## Sharpness: at most 2 points for each point of the page, 1.5 with the saver (nsSharp in shell.html). Most phones have 3.
## Together it stays at 60: the phones step in time with each other 30 times a second and need a picture between.
const AWAKE := 1500
static var saving := false
static var touched := -AWAKE
static var rate := 0
static var sharp := 0.0
static func wanted(g) -> int:
	if Team.stage != "": return 60
	if g.state == "play" and not g.paused: return 30 if saving else 60
	if Time.get_ticks_msec() - touched < AWAKE: return 60
	return 15 if g.state == "play" else 30
static func step(g) -> void:
	if g.sim or not (OS.has_feature("web") or OS.has_feature("mobile")): return
	var n := wanted(g)
	if n != rate: rate = n; Engine.max_fps = n
	var s := 1.5 if saving else 2.0
	if s != sharp: sharp = s; if OS.has_feature("web"): JavaScriptBridge.eval("window.nsSharp && nsSharp(%.1f)" % s, true)
