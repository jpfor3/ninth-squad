class_name Switches
## Sound, music, shake and the battery saver as four small symbols in a row, on the title and in the pause. Off: dim with a line through it.
## After a tap the name stands below for a moment, so nobody has to guess what a symbol means.
const SHOWN := 1600
static var told := ""
static var since := -SHOWN
static func row(h, p: Vector2, size: Vector2, gap: float, id := "") -> void:
	var all := [["sound", "Sound", h.g.sound_on, h.toggle_sound], ["music", "Music", h.g.music_on, h.toggle_music], ["shake", "Shake", Feel.shaking, h.toggle_shake], ["saver", "Battery saver", Power.saving, h.toggle_saver]]
	for i in all.size():
		var q: Array = all[i]; var r := Rect2(p + Vector2(i * (size.x + gap), 0), size)
		var dn := Kit.act(h, r, id + q[0], "", tap.bind(q[1], q[2], q[3]), "steel", 14, true, gap / 2)
		sign_of(h, i, r.get_center() + Vector2(0, dn), q[2])
	var left := SHOWN - (Time.get_ticks_msec() - since)
	if told and left > 0: h.label(h, p + Vector2(size.x * 2 + gap * 1.5, size.y + 14), told, 14, Color(Kit.BONE, minf(1, left / 300.0)), 1)
static func tap(n: String, was: bool, f: Callable) -> void: told = n + (" off" if was else " on"); since = Time.get_ticks_msec(); f.call()
static func sign_of(h, i: int, c: Vector2, on: bool) -> void:
	var col := Kit.BONE if on else Kit.DIM
	match i:
		0:      # a loudspeaker with two waves
			h.draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -3.5), c + Vector2(-6, -3.5), c + Vector2(-0.5, -8.5), c + Vector2(-0.5, 8.5), c + Vector2(-6, 3.5), c + Vector2(-10, 3.5)]), col)
			for r in [5.0, 9.5]: h.draw_arc(c + Vector2(0.5, 0), r, -0.85, 0.85, 12, col, 2.0, true)
		1:      # two notes under one beam
			for x in [-5.5, 6.0]: h.draw_circle(c + Vector2(x - 2.3, 6.2 - x * 0.12), 3.3, col, true, -1, true); h.draw_line(c + Vector2(x, 6 - x * 0.12), c + Vector2(x, -7 - x * 0.12), col, 2.0, true)
			h.draw_colored_polygon(PackedVector2Array([c + Vector2(-6.5, -8.4), c + Vector2(7, -9.9), c + Vector2(7, -5.4), c + Vector2(-6.5, -3.9)]), col)
		2:      # a phone that trembles
			h.draw_rect(Rect2(c - Vector2(4.2, 8), Vector2(8.4, 16)), col, false, 2.0); h.draw_line(c + Vector2(-1.4, 5), c + Vector2(1.4, 5), col, 1.6)
			for s in [-1, 1]: h.draw_line(c + Vector2(8 * s, -4), c + Vector2(8 * s, 4), col, 2.0, true); h.draw_line(c + Vector2(11.5 * s, -2), c + Vector2(11.5 * s, 2), col, 2.0, true)
		3:      # a battery with a little left
			h.draw_rect(Rect2(c + Vector2(-10, -5.5), Vector2(18, 11)), col, false, 2.0); h.draw_rect(Rect2(c + Vector2(9.5, -2.5), Vector2(2.5, 5)), col); h.draw_rect(Rect2(c + Vector2(-7.5, -3), Vector2(6, 6)), col)
	if not on: h.draw_line(c + Vector2(-10, -9.5), c + Vector2(10, 9.5), Kit.INK, 5.0, true); h.draw_line(c + Vector2(-10, -9.5), c + Vector2(10, 9.5), Kit.DOWN, 2.2, true)
