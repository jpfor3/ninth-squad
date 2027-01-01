class_name Figure extends Node2D
## The picture of a cat or a rat, or the gun in its paws. A Sprite2D is tinted as a node, and the renderer begins a new draw step for every other tint:
## no two rats are equally bright, so each was a step of its own. Here the tint goes along with the picture, and a whole street of them is one step.
var texture: Texture2D
var offset := Vector2.ZERO
var tint := Color.WHITE: set = paint
func wear(x: Texture2D, o: Vector2) -> void:
	if x == texture and o == offset: return
	texture = x; offset = o; queue_redraw()
func paint(c: Color) -> void:
	if c == tint: return
	tint = c
	if get_child_count() > 0: modulate = c      # what it carries gets the tint too
	else: queue_redraw()
func _draw() -> void: if texture: draw_texture(texture, offset, tint if get_child_count() == 0 else Color.WHITE)
