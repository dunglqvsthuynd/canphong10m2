class_name CharacterPortrait
extends Control

var identity := ""
var speaking := false
var _t := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(72, 72)
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	if not Settings.reduce_motion: _t += delta
	queue_redraw()

func _draw() -> void:
	if identity == "": return
	var p := CharacterArt.profile(identity)
	var middle := size.x / 2.0
	draw_style_box(UiKit.box(p.soft, 16, 0), Rect2(Vector2.ZERO, size))
	if CharacterArt.portrait(self, Rect2(Vector2(3, 2), size - Vector2(6, 2)), identity): return
	draw_circle(Vector2(middle, size.y + 13), size.x * 0.47, p.shirt, true, -1.0, true)
	CharacterArt.face(self, Vector2(middle, size.y * 0.43), identity, 0.59, _t, speaking)
	if identity == "granny":
		CharacterArt.shape(self, [Vector2(5, 21), Vector2(middle, 2), Vector2(size.x - 5, 21)], Color("e2c791"), false)
		draw_line(Vector2(5, 21), Vector2(size.x - 5, 21), Color("ad936a"), 1.4, true)
