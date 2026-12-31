class_name Maps
## All maps are 1600 x 1000. rects = solid ground areas, props = [sprite, x, y] with FOOT sizes, gates = [centre, spread] where rats enter; gates[1] must be the east one (the boss enters there).
## Each map has its own shape: open street, three long lanes, a yard of containers, three courts, two platforms.
const FOOT := {"car_red": Vector2(118, 28), "car_teal": Vector2(118, 28), "barrier": Vector2(74, 14), "crate": Vector2(34, 20), "crates": Vector2(68, 24),
	"wagon_rust": Vector2(190, 26), "wagon_green": Vector2(190, 26), "wagon_flat": Vector2(160, 24), "cont_red": Vector2(130, 30), "cont_teal": Vector2(130, 30), "cont_ochre": Vector2(130, 30), "bollard": Vector2(16, 10), "barrel": Vector2(24, 12),
	"barrels": Vector2(51, 20), "crane": Vector2(64, 34), "sandbags": Vector2(88, 14), "cage": Vector2(52, 20), "pillar": Vector2(58, 34), "spikes": Vector2(70, 12), "buffer": Vector2(36, 10), "metro": Vector2(210, 26), "column": Vector2(30, 24), "bench": Vector2(60, 10)}
static var LIST: Array[Dictionary] = [
	{"name": "Crossroads", "image": "res://art/street.png", "start": Vector2(740, 520), "centre": Vector2(780, 520),
	"gates": [[Vector2(-14, 520), Vector2(0, 90)], [Vector2(1614, 520), Vector2(0, 90)], [Vector2(800, -14), Vector2(80, 0)], [Vector2(800, 1014), Vector2(80, 0)]],
	"rects": [Rect2(-200, -200, 820, 436), Rect2(980, -200, 820, 438), Rect2(-200, 836, 760, 400), Rect2(1040, 836, 760, 400)],
	"props": [["car_red", 400, 480], ["car_teal", 1090, 612], ["barrier", 590, 352], ["barrier", 960, 716], ["barrier", 610, 716], ["crates", 1180, 340], ["crate", 1290, 470], ["crate", 268, 620], ["crates", 330, 742], ["crate", 1010, 330], ["barrier", 1330, 700]]},
	{"name": "Rail yard", "image": "res://art/map_railyard.png", "start": Vector2(760, 525), "centre": Vector2(800, 525),
	"gates": [[Vector2(-14, 525), Vector2(0, 60)], [Vector2(1614, 525), Vector2(0, 60)], [Vector2(800, -14), Vector2(70, 0)], [Vector2(800, 1014), Vector2(80, 0)]],
	"rects": [Rect2(-200, -200, 650, 434), Rect2(450, -200, 220, 428), Rect2(930, -200, 300, 436), Rect2(1230, -200, 570, 430), Rect2(-200, 848, 840, 352), Rect2(960, 848, 840, 352)],
	"props": [["wagon_rust", 90, 478], ["wagon_green", 450, 478], ["wagon_rust", 645, 478], ["wagon_green", 840, 478], ["wagon_rust", 1230, 478], ["wagon_green", 1425, 478],
		["wagon_green", 90, 738], ["wagon_rust", 285, 738], ["wagon_rust", 680, 738], ["wagon_green", 1090, 738], ["wagon_rust", 1285, 738], ["buffer", 30, 736], ["buffer", 1540, 346], ["barrels", 560, 252], ["crates", 1250, 262], ["crate", 620, 654], ["barrel", 1300, 664], ["barrel", 180, 262], ["crate", 250, 846], ["sandbags", 1010, 352], ["sandbags", 470, 366]]},
	{"name": "Harbour", "image": "res://art/map_harbour.png", "start": Vector2(760, 515), "centre": Vector2(800, 515),
	"gates": [[Vector2(-14, 515), Vector2(0, 70)], [Vector2(1614, 515), Vector2(0, 70)], [Vector2(800, -14), Vector2(70, 0)], [Vector2(800, 1014), Vector2(60, 0)]],
	"rects": [Rect2(-200, -200, 540, 426), Rect2(340, -200, 330, 420), Rect2(930, -200, 380, 418), Rect2(1310, -200, 490, 432), Rect2(-200, 800, 900, 400), Rect2(900, 800, 900, 400), Rect2(300, 660, 220, 140)],
	"props": [["cont_red", 180, 430], ["cont_ochre", 312, 430], ["cont_teal", 690, 430], ["cont_red", 822, 430], ["cont_ochre", 1220, 430], ["cont_teal", 1352, 430], ["cont_teal", 390, 612], ["cont_red", 522, 612], ["cont_ochre", 960, 612], ["cont_teal", 1092, 612],
		["crane", 590, 784], ["crane", 1180, 784], ["bollard", 40, 797], ["bollard", 200, 797], ["bollard", 940, 797], ["bollard", 1060, 797], ["bollard", 1350, 797], ["bollard", 1520, 797], ["barrels", 1330, 650], ["crates", 560, 262], ["barrel", 640, 250], ["crate", 220, 640], ["crate", 1330, 262]]},
	{"name": "Rat citadel", "image": "res://art/map_citadel.png", "start": Vector2(760, 500), "centre": Vector2(800, 500),
	"gates": [[Vector2(-14, 500), Vector2(0, 80)], [Vector2(1614, 500), Vector2(0, 80)], [Vector2(800, -14), Vector2(70, 0)], [Vector2(800, 1014), Vector2(80, 0)]],
	"rects": [Rect2(-200, -200, 320, 436), Rect2(120, -200, 450, 420), Rect2(570, -200, 120, 436), Rect2(910, -200, 120, 436), Rect2(1030, -200, 450, 420), Rect2(1480, -200, 320, 436), Rect2(426, 431, 178, 128), Rect2(1006, 431, 178, 128), Rect2(-200, 830, 840, 370), Rect2(960, 830, 840, 370)],
	"props": [["pillar", 486, 270], ["pillar", 486, 306], ["pillar", 486, 738], ["pillar", 486, 774], ["pillar", 486, 810], ["pillar", 1066, 270], ["pillar", 1066, 306], ["pillar", 1066, 738], ["pillar", 1066, 774], ["pillar", 1066, 810], ["pillar", 160, 400], ["pillar", 1382, 690],
		["cage", 300, 242], ["cage", 1242, 242], ["cage", 1298, 242], ["spikes", 700, 340], ["spikes", 830, 700], ["sandbags", 640, 690], ["sandbags", 940, 330], ["barrels", 300, 828], ["barrels", 1200, 826], ["crates", 60, 828], ["barrel", 1440, 242]]},
	{"name": "Line Nine", "image": "res://art/map_deepline.png", "start": Vector2(770, 530), "centre": Vector2(800, 530),
	"gates": [[Vector2(-14, 530), Vector2(0, 80)], [Vector2(1614, 530), Vector2(0, 80)], [Vector2(800, -14), Vector2(70, 0)], [Vector2(800, 1014), Vector2(80, 0)]],
	"rects": [Rect2(-200, -200, 770, 426), Rect2(570, -200, 120, 436), Rect2(910, -200, 120, 436), Rect2(1030, -200, 770, 426), Rect2(-200, 836, 840, 364), Rect2(960, 836, 840, 364)],
	"props": [["metro", 110, 486], ["metro", 322, 486], ["metro", 1062, 486], ["metro", 1274, 486], ["metro", 110, 606], ["metro", 322, 606], ["metro", 1062, 606], ["metro", 1274, 606], ["column", 250, 360], ["column", 600, 380], ["column", 970, 380], ["column", 1320, 360], ["column", 250, 740], ["column", 600, 720], ["column", 970, 720], ["column", 1320, 740],
		["bench", 390, 262], ["bench", 1130, 262], ["bench", 390, 812], ["bench", 1160, 812], ["crates", 120, 262], ["crate", 1470, 270], ["barrels", 60, 700]],
	## the Conductor needs his tracks to himself
	"open": [["metro", 330, 486], ["metro", 1050, 606], ["column", 250, 380], ["column", 560, 380], ["column", 1010, 380], ["column", 1320, 380], ["column", 250, 706], ["column", 560, 706], ["column", 1010, 706], ["column", 1320, 706], ["bench", 390, 262], ["bench", 1130, 262], ["bench", 390, 812], ["bench", 1160, 812], ["sandbags", 600, 640], ["sandbags", 910, 430], ["crates", 120, 262], ["crate", 1470, 270], ["barrel", 1230, 480], ["barrels", 90, 640]]}]
static func props(i: int) -> Array: return LIST[i].open if LIST[i].has("open") and Story.now.get("boss", 0) is int and Story.now.get("boss", 0) == 4 else LIST[i].props
## Harbour: the crane carries these containers down and back again
const CRANE := [[2, 3], Vector2(0, 182)]
