class_name More
## The web game starts with the music of the station and the first district. All other tracks are in a second file (preset "More"),
## which shell.html fetches while the game already runs. Until then Sound plays the first district's track instead.
const FILE := "/more.pck"
static var ready := false
static var t := 0.0
static func step(dt: float) -> void:
	if ready: return
	if not OS.has_feature("web"): ready = true; return
	t -= dt; if t > 0: return
	t = 0.5; if str(JavaScriptBridge.eval("window.nsMore || 0", true)).to_int() != 1: return
	ready = ProjectSettings.load_resource_pack(FILE, false); if not ready: push_error("more.pck does not open"); t = 60
