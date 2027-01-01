class_name Actor extends Node2D
## A cat or a rat: health, movement with knockback, walk animation. Rules live in main.gd.
var kind := ""
var hp := 100.0
var max_hp := 100.0
var speed := 100.0
var radius := 9.0
var vel := Vector2.ZERO
var push := Vector2.ZERO
var face := 1.0            # 1 right, -1 left
var art_face := 1.0        # which way the drawing looks
var aim := Vector2.RIGHT
var walk := 0.0
var flash := 0.0
var squash := 0.0          # flattened by a hit, only for the eye
var stun := 0.0
var slow := 0.0
var nap := 0.0            # asleep, see main.gd nap()
var burn := 0.0
var burn_by: Actor
var dead := false
var t := 0.0               # attack timer
var state := ""
var elite := false
var bad_step := false
var was_hit := false
var traits: Array = []     # of an elite, see content/twist.gd
var plate := 0.0
var target: Actor
# cats only
var gun := ""
var gun_mark := {}             # quality and level of the gun, {} = the one brought along, see content/finds.gd
var trap_mark := {}
var ammo := 0
var mag := 0
var cool := 0.0
var reload := 0.0
var dash_t := 0.0
var dash_cd := 0.0
var dash_dir := Vector2.ZERO
var safe := 0.0
var down := false
var revive := 0.0
var core := ""             # element of the gun, spell and kind of trap: each cat has its own, see main.gd fit()
var spell := ""
var trap_kind := "snap"
var traps := 6
var trap_t := 0.0
var ult := 0.0
var thick := false
var dash_hit := {}
var bot := false
var look := {}             # what is worn, only for the eye, see content/wear.gd
var skin := ""             # the picture with it, "" = without
var st := {}               # bonuses from level and armour, see content/save.gd
var shield := 0.0
var over := 0.0            # Overclock
var plague := 0
var rush := 0.0            # Adrenaline, see content/skill.gd
var quirk := {}            # what a cat's habit remembers, see content/quirk.gd
var eighth := false        # one deadly hit a wave
var loaded: Actor          # whose bunker explodes
var tag := true            # Ninth tag, once a wave
var charged := false       # Riftwalker: the next hit fills its element
var kick := 0.0
var size := 1.0            # only for the eye: no two rats look quite the same
var shine := 1.0
var spell_t := 0.0       # players together: everybody has a spell of their own, see content/team.gd
var body: Figure
var arm: Figure
var shade: Sprite2D
var shown := ""            # the picture that is shown
var posed: Texture2D
func setup(k: String, health: float, spd: float, r: float) -> Actor:
	kind = k; hp = health; max_hp = health; speed = spd; radius = r
	shade = Art.sprite("shadow"); shade.scale *= r / 24.0; shade.position.y = 1; add_child(shade)
	body = Art.figure(k + "_1"); add_child(body)
	return self
func add_gun() -> void:
	arm = Art.figure(kind + "_gun" if Art.man.has(kind + "_gun") else "hand_smg"); arm.position = Vector2(5, -17); add_child(arm)
func animate(dt: float) -> void:
	flash = maxf(0, flash - dt); squash = maxf(0, squash - dt * 8); kick = move_toward(kick, 0, dt * 30)
	var v := vel.length()
	if v > 8 and stun <= 0: walk += dt * v * 0.11
	else: walk = 0
	var all: Array = Art.poses(skin if skin else kind); var pic: String = all[1 + int(walk * 1.5) % 6] if walk > 0 and all.size() > 1 else all[0]
	if pic != shown or body.texture != posed: Art.put(body, pic); shown = pic; posed = body.texture
	var s := 1.0 / Art.Z * (1.18 if elite else 1.0) * size
	body.scale = Vector2(s * face * art_face * (1 + 0.16 * squash), s * (1 - 0.18 * squash))
	body.position.y = -absf(sin(walk * PI * 0.5)) * 2.0
	if down: body.rotation = lerpf(body.rotation, -1.45 * face, 0.2)
	elif nap > 0: body.rotation = lerpf(body.rotation, 0.5 * face * art_face + sin(t * 3) * 0.04, 0.15)
	elif stun > 900: body.rotation = 0.0
	elif stun > 0: body.rotation = sin(t * 40 + position.x) * 0.06
	else: body.rotation = lerpf(body.rotation, 0.0, 0.3)
	var c := Color(shine, shine, shine)
	if flash > 0: c = Color(2.6, 2.6, 2.6)
	elif slow > 0: c = Color(0.72, 0.9, 1.15)
	elif burn > 0: c = Color(1.35, 0.95, 0.75)
	elif elite: c = Color(1.25, 0.92, 0.8)
	body.tint = c
	if arm:
		arm.visible = not down
		face = 1.0 if aim.x >= 0 else -1.0
		arm.position = Vector2(5 * face, -17 + body.position.y) - aim * kick
		arm.rotation = aim.angle(); arm.scale = Vector2(1, face) / Art.Z
		arm.tint = c
