class_name Motion
## Chuyển động giao diện dùng chung. "Giảm bớt chuyển động" thì tất cả hiện ngay.
## Chỉ đổi scale/modulate nên không làm lệch bố cục hay vùng chạm.

static func off() -> bool: return Settings.reduce_motion


## Một tween cho mỗi control: thao tác mới tiếp tục từ trạng thái đang thấy.
static func _stop(c: Control) -> void:
	if not c.has_meta(&"ui_motion"): return
	var previous: Tween = c.get_meta(&"ui_motion")
	if previous != null and previous.is_valid(): previous.kill()
	if c.has_meta(&"ui_motion"): c.remove_meta(&"ui_motion")


static func _start(c: Control) -> Tween:
	_stop(c)
	var tw := c.create_tween()
	c.set_meta(&"ui_motion", tw)
	return tw


static func settle(c: Control) -> void:
	_stop(c)
	c.scale = Vector2.ONE
	c.modulate.a = 1.0


## Hiện dần từng cái một.
static func cascade(list: Array, step: float = 0.05, from_scale: float = 0.97) -> void:
	for i in list.size():
		var c: Control = list[i]
		settle(c)
		if off():
			continue
		c.modulate.a = 0.0
		c.pivot_offset = c.size / 2.0
		var delay := minf(i * step, 0.12)
		var tw := _start(c).set_parallel()
		tw.tween_property(c, "modulate:a", 1.0, 0.16).set_delay(delay)
		tw.tween_property(c, "scale", Vector2.ONE, 0.18).from(Vector2.ONE * from_scale).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Bảng trồi lên từ mép dưới.
static func rise(c: Control, foot: bool = true) -> void:
	if off():
		settle(c)
		return
	c.pivot_offset = Vector2(c.size.x / 2.0, c.size.y if foot else c.size.y / 2.0)
	var tw := _start(c).set_parallel()
	tw.tween_property(c, "modulate:a", 1.0, 0.16).from(0.0)
	tw.tween_property(c, "scale", Vector2.ONE, 0.28).from(Vector2(0.995, 0.98)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


static func pop(c: Control, big: float = 1.04) -> void:
	if off():
		settle(c)
		return
	c.pivot_offset = c.size / 2.0
	var tw := _start(c)
	tw.tween_property(c, "scale", Vector2.ONE * minf(big, 1.04), 0.10).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Phản hồi nhẹ; hủy tween cũ khi nhấn/thả hoặc kéo tay ra khỏi nút.
static func springy(b: BaseButton) -> void:
	if b.has_meta(&"ui_press_connected"): return
	b.set_meta(&"ui_press_connected", true)
	b.button_down.connect(func() -> void:
		if off() or Input.is_action_pressed("ui_accept"):
			settle(b)
			return
		b.pivot_offset = b.size / 2.0
		b.modulate.a = 1.0
		_start(b).tween_property(b, "scale", Vector2.ONE * 0.98, 0.10).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT))
	b.button_up.connect(func() -> void:
		_release(b))
	b.mouse_exited.connect(func() -> void: _release(b))
	b.focus_exited.connect(func() -> void: _release(b))
	b.visibility_changed.connect(func() -> void:
		if not b.is_visible_in_tree(): settle(b))


static func _release(b: BaseButton) -> void:
	if not b.is_inside_tree(): return
	if off() or Input.is_action_pressed("ui_accept"):
		settle(b)
		return
	if b.scale.is_equal_approx(Vector2.ONE):
		_stop(b)
		b.modulate.a = 1.0
		return
	_start(b).tween_property(b, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
