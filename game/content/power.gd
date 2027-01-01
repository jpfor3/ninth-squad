class_name Power
## Draws no more than needed, so the phone stays cool and the battery lasts.
## Pictures a second: in a fight and under a finger as many as the screen shows (0 = no limit), 30 in resting menus, 15 in the pause.
## The battery saver fights at 30 and never goes above 60.
## Sharpness: at most 2 points for each point of the page, 1.5 with the saver (nsSharp in shell.html). Most phones have 3.
## Together the saver stays at 60: the phones step in time with each other 30 times a second and need a picture between.
const AWAKE := 1500
static var saving := false
static var touched := -AWAKE
static var rate := -1
static var sharp := 0.0
static var stale := true      # a finger came or went: show it at once
static var drawn := 0
static var page := ""
## the panels of a fight are drawn anew about 30 times a second, they hold text and bars; every other page each time
static func panels(g) -> bool:
	if g.sim or not (OS.has_feature("web") or OS.has_feature("mobile")): return true
	return due(g.state + str(g.paused), Time.get_ticks_msec())
static func due(where: String, now: int) -> bool:
	if where == "playfalse" and page == where and not stale and now - drawn < 24: return false
	page = where; drawn = now; stale = false; return true
static func wanted(g) -> int:
	var full := 60 if saving else 0
	if Team.stage != "": return full
	if g.state == "play" and not g.paused: return 30 if saving else full
	if Time.get_ticks_msec() - touched < AWAKE: return full
	return 15 if g.state == "play" else 30
static func step(g) -> void:
	if g.sim or not (OS.has_feature("web") or OS.has_feature("mobile")): return
	var n := wanted(g)
	if n != rate: rate = n; Engine.max_fps = n
	var s := 1.5 if saving else 2.0
	if s != sharp: sharp = s; if OS.has_feature("web"): JavaScriptBridge.eval("window.nsSharp && nsSharp(%.1f)" % s, true)
