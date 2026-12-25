extends Node

var game: Control
var failures := 0
var shots := "res://export/mystery-review"
var screenshot_index := 0
var touch_mode := false

func _ready() -> void:
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
		get_tree().quit(1)

func frame() -> void:
	await get_tree().process_frame
	await get_tree().process_frame

func shot(label: String) -> void:
	await get_tree().create_timer(0.6).timeout
	await frame()
	await RenderingServer.frame_post_draw
	if label == "kitchen": print("HUD BOUNDS: ", game.subtitle_label.get_rect(), " / ", game.status_label.get_rect())
	get_viewport().get_texture().get_image().save_png(shots + "/%02d-%s.png" % [screenshot_index, label])
	screenshot_index += 1

func tap(position: Vector2) -> void:
	position = get_viewport().get_screen_transform() * position
	if touch_mode:
		for down: bool in [true, false]:
			var touch := InputEventScreenTouch.new()
			touch.position = position
			touch.pressed = down
			Input.parse_input_event(touch)
			await get_tree().process_frame
		await frame()
		return
	var down := InputEventMouseButton.new()
	down.position = position
	down.global_position = position
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	Input.parse_input_event(down)
	await get_tree().process_frame
	var up := InputEventMouseButton.new()
	up.position = position
	up.global_position = position
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	Input.parse_input_event(up)
	await frame()

func pointer(position: Vector2, pressed: bool) -> void:
	var physical := get_viewport().get_screen_transform() * position
	if touch_mode:
		var e := InputEventScreenTouch.new()
		e.position = physical
		e.pressed = pressed
		Input.parse_input_event(e)
	else:
		var e := InputEventMouseButton.new()
		e.position = physical
		e.global_position = physical
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		Input.parse_input_event(e)
	await get_tree().process_frame

func key_press(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
	await frame()

func focus_button(prefix: String) -> void:
	for i in 35:
		var focused := get_viewport().gui_get_focus_owner()
		if focused is Button and focused.text.begins_with(prefix): return
		await key_press(KEY_TAB)
	check(false, "Keyboard cannot focus action: " + prefix)

func motion(position: Vector2, previous: Vector2) -> void:
	var transform := get_viewport().get_screen_transform()
	var physical := transform * position
	var relative := physical - transform * previous
	if touch_mode:
		var e := InputEventScreenDrag.new()
		e.position = physical
		e.relative = relative
		Input.parse_input_event(e)
	else:
		var e := InputEventMouseMotion.new()
		e.position = physical
		e.global_position = physical
		e.relative = relative
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(e)
	await get_tree().process_frame

func drag(from: Vector2, to: Vector2, count: int = 14) -> void:
	await pointer(from, true)
	var previous := from
	for i in range(1, count + 1):
		var point := from.lerp(to, i / float(count))
		await motion(point, previous)
		previous = point
	await pointer(to, false)
	await frame()

func manipulate() -> void:
	var ctrl: CaseInteraction = game.interaction
	check(is_instance_valid(ctrl), "No focused object view")
	check(game.modal.find_children("*", "CaseSheetFrame", true, false).is_empty(), "Object view still uses a full paper popup")
	if not ctrl.playing:
		await tap(ctrl.global_position + ctrl.activation_rect().get_center())
	var item: String = game.active_interaction
	if not Settings.reduce_motion and ctrl.mode in ["key", "cut", "fill", "driver", "fuse", "pour", "locket"]:
		await get_tree().create_timer(ctrl.duration() * 0.38).timeout
		await shot("auto-" + ctrl.mode)
	var elapsed := 0.0
	while game.active_interaction != "" and elapsed < 4.5:
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1
	check(game.active_interaction == "", "Automatic animation did not finish: " + item)
	check(not game.sound._flow.playing, "Water sound survived the animation")
	await frame()

func press(prefix: String) -> void:
	var root: Node = game.modal if is_instance_valid(game.modal) else game.screen
	for node: Node in root.find_children("*", "Button", true, false):
		var b := node as Button
		if b.text.begins_with(prefix) and b.is_visible_in_tree() and not b.disabled:
			var ancestor: Node = b.get_parent()
			while ancestor:
				if ancestor is ScrollContainer: ancestor.ensure_control_visible(b)
				ancestor = ancestor.get_parent()
			await frame()
			await tap(b.get_global_rect().get_center())
			return
	check(false, "Button not found: " + prefix)

func close() -> void:
	game._close_sheet()
	await frame()

func inspect(id: String) -> void:
	await close()
	var obj := CaseData.object_by_id(game.state.room, id)
	var rect: Rect2 = game.art.visible_rect(obj)
	var uv: Vector2 = {"bells": Vector2(0.15, 0.75), "scissors": Vector2(0.29, 0.78), "driver": Vector2(0.75, 0.25), "knot": Vector2(0.68, 0.72), "release": Vector2(0.68, 0.72)}.get(id, Vector2(0.5, 0.5))
	await tap(game.art.global_position + rect.position + rect.size * uv)
	if game.active_interaction != "":
		if id in ["pillow", "mirror", "lamp"]: await shot("gesture-" + id)
		await manipulate()

func use_item(item: String, id: String) -> void:
	await close()
	if item == "cloth":
		# The tool can be chosen within the focused view, without opening another popup.
		await inspect(id)
		var focused_view: Control = game.modal
		await press(str(CaseData.ITEMS[item][0]))
		check(game.modal == focused_view and game.state.selected == item, "Choosing a close-up tool opens a second popup")
		var ctrl: CaseInteraction = game.interaction
		await tap(ctrl.global_position + ctrl.activation_rect().get_center())
		await shot("auto-wipe")
		await manipulate()
		check(game.state.has("mirror_clean"), "Close-up tool selection failed")
		return
	# Select the visible inventory button, including scrolling horizontally to it.
	await press(str(CaseData.ITEMS[item][0]))
	if item == "key":
		await shot("item-key")
		await press("Quan sát kỹ")
		await shot("item-hint")
		await press("Gợi ý rõ hơn")
		await press("Gợi ý rõ hơn")
		await press("Trở lại vật phẩm")
	await press(str(CaseItems.ACTIONS[item]))
	check(game.state.selected == item, "Inventory selection failed: " + item)
	await inspect(id)
	check(game.state.selected == "", "Item action failed: " + id)

func travel(id: String) -> void:
	await close()
	await press("Địa điểm")
	await press("↗  " + str(CaseData.ROOMS[id].name))
	check(game.state.room == id, "Map travel failed: " + id)
	await frame()

func solve(id: String) -> void:
	check(game.active_puzzle == id, "Puzzle did not open: " + id)
	var p: Dictionary = CaseData.PUZZLES[id]
	if p.type == "digits":
		for digit: String in str(p.answer): await press(digit)
	elif p.type == "fragments":
		var desired := str(p.answer).split("|")
		for i in desired.size():
			var j: int = game.puzzle_input.find(desired[i])
			if i != j:
				await tap(game.fragment_buttons[i].get_global_rect().get_center())
				await tap(game.fragment_buttons[j].get_global_rect().get_center())
	else:
		for value: String in str(p.answer).split("|"): await press(value)
	await press("Kiểm tra")
	check(game.state.solved.has(id), "Puzzle did not solve: " + id)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: shots = args[0]
	if args.size() > 1 and args[1] == "accessible":
		touch_mode = true
		Input.emulate_mouse_from_touch = true
		Settings.font_size = 32
		Settings.reduce_motion = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shots))
	game = load("res://scenes/mystery.tscn").instantiate()
	var test_tag := str(OS.get_process_id())
	game.state.save_path = "user://mystery-ui-" + test_tag + ".json"
	game.collection_path = "user://mystery-ui-collection-" + test_tag + ".json"
	add_child(game)
	await frame()
	game.seen_endings.clear()
	await shot("menu")
	game._start_fresh()
	await shot("opening")
	await press("Bước vào đêm")
	await shot("room")
	check(absf(game.art.size.x / game.art.size.y - 1.0) < 0.01, "World painting is stretched on this display ratio")
	# Practice is fully playable by keyboard and never changes actual inventory.
	await press("Cách dùng đồ")
	await focus_button("Thử dùng chìa")
	await key_press(KEY_ENTER)
	await manipulate()
	check(game.active_interaction == "" and game.state.inventory.is_empty(), "Keyboard practice failed or changed real inventory")
	await close()
	# Keyboard navigation is opt-in and must reach a pickup without revealing default markers.
	game.art.grab_focus()
	var keyboard_objects: Array = game.art.ordered_objects()
	for obj: Dictionary in keyboard_objects:
		await key_press(KEY_RIGHT)
		if obj.id == "pillow": break
	await key_press(KEY_ENTER)
	check(game.active_interaction == "key", "Keyboard cannot open a scene object")
	await close()
	# Finding an object opens manipulation; canceling before completion must not grant it.
	var pillow := CaseData.object_by_id("room", "pillow")
	await tap(game.art.global_position + game.art.object_rect(pillow).get_center())
	check(game.active_interaction == "key" and not game.state.inventory.has("key"), "Pickup grants its reward before manipulation")
	await close()
	check(not game.state.has("taken_pillow"), "Canceled pickup changed world progress")
	# Blank scenery must not activate a painted object.
	check(game.art._pick(Vector2(0.98, 0.98) * game.art.size) == "", "Scenery is an invisible hotspot")
	# Use real viewport taps through every mandatory hotspot and automatic animation.
	await inspect("pillow")
	check(game.state.inventory.has("key"), "Pillow hotspot did not pick up key")
	game._handle_back()
	game._notification(Control.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not is_instance_valid(game.modal), "One Android Back gesture closed the sheet and reopened pause")
	# Cancel an animation halfway: inventory and world must remain unchanged.
	await press(str(CaseData.ITEMS.key[0]))
	await press(CaseItems.ACTIONS.key)
	var drawer := CaseData.object_by_id("room", "drawer")
	await tap(game.art.global_position + game.art.object_rect(drawer).get_center())
	var partial: CaseInteraction = game.interaction
	await get_tree().create_timer(0.15).timeout
	check(partial.playing and game.state.inventory.has("key") and not game.state.has("drawer_open"), "Animation committed its reward early")
	var before := partial.progress
	await tap(partial.global_position + partial.activation_rect().get_center())
	check(game.interaction == partial and partial.progress < before + 0.25, "Repeated taps restarted or skipped the animation")
	await close()
	check(game.state.inventory.has("key") and not game.state.has("drawer_open"), "Canceled animation changed progress")
	# Choosing an unrelated target also leaves inventory untouched.
	await tap(game.art.global_position + game.art.object_rect(CaseData.object_by_id("room", "exit")).get_center())
	check(game.state.inventory.has("key") and not game.state.has("hall_open"), "Wrong target consumed key")
	game._put_away()
	await use_item("key", "drawer")
	await use_item("cloth", "mirror")
	await inspect("tin")
	await shot("digits")
	await solve("tin")
	await use_item("matches", "lamp")
	await inspect("chest")
	await shot("symbols")
	await solve("chest")
	await use_item("handle", "exit")
	await press("Bước tiếp")
	await close()
	check(game.state.room == "hall", "Chapter travel did not reach hall")
	await shot("hall")
	await inspect("notice")
	await inspect("bells")
	await solve("bells")
	await use_item("kitchen_key", "kitchen_door")
	await press("Đi tới")
	await shot("kitchen")
	await inspect("scissors")
	await inspect("bowl")
	await use_item("bowl", "tap")
	await inspect("rice")
	await travel("hall")
	await use_item("scissors", "knot")
	await use_item("shrine_key", "shrine_door")
	await press("Bước tiếp")
	await close()
	await shot("shrine")
	await inspect("meal_note")
	await use_item("water", "water_place")
	await use_item("rice", "rice_place")
	await use_item("matches", "fire_place")
	await inspect("meal")
	await solve("meal")
	await use_item("archive_key", "archive_door")
	await press("Bước tiếp")
	await close()
	await shot("archive")
	await inspect("year")
	await inspect("cabinet")
	await solve("cabinet")
	await inspect("driver")
	await inspect("letter")
	await shot("letter")
	await solve("letter")
	await travel("kitchen")
	await use_item("driver", "radio")
	await travel("hall")
	await inspect("panel")
	await use_item("fuse", "panel")
	await press("Bước tiếp")
	await close()
	await shot("roof")
	await use_item("locket", "memorial")
	await inspect("release")
	await solve("release")
	await inspect("dawn")
	await shot("choice")
	await close()
	# Exercise real choices and collection callbacks using isolated test paths.
	await inspect("dawn")
	await press("Gọi chị bằng tên")
	check(game.state.ending == "release", "Normal ending failed")
	await shot("ending-release")
	await press("Trở lại trước")
	await travel("room")
	await inspect("photo")
	await travel("archive")
	await inspect("ledger")
	await close()
	await press("Sổ tay")
	await shot("journal")
	await close()
	game._settings()
	await shot("settings")
	# Focus must remain inside the modal for both forward and reverse keyboard travel.
	for reverse: bool in [false, true]:
		for i in 18:
			for down: bool in [true, false]:
				var key := InputEventKey.new()
				key.keycode = KEY_TAB
				key.shift_pressed = reverse
				key.pressed = down
				Input.parse_input_event(key)
				await get_tree().process_frame
			var owner := get_viewport().gui_get_focus_owner()
			check(is_instance_valid(owner) and game.modal.is_ancestor_of(owner), "Keyboard focus escaped the modal")
	await close()
	await travel("roof")
	await inspect("dawn")
	await press("Gọi chị bằng tên")
	check(game.state.ending == "truth", "Truth ending failed")
	await shot("ending-truth")
	game._request_close()
	check(is_instance_valid(game.modal), "Ending can be dismissed without a rewind choice")
	await press("Trở lại trước")
	await inspect("dawn")
	await press("Chỉ đón chị về")
	check(game.state.ending == "release", "Truth-first checkpoint cannot reach release ending")
	await press("Trở lại trước")
	await inspect("dawn")
	await press("Đốt hồ sơ")
	await press("Đốt hồ sơ")
	check(game.state.ending == "ashes", "Ashes ending failed")
	await shot("ending-ashes")
	check(game.seen_endings.size() == 3, "Collection did not remember all endings")
	check(game.state.last_save_ok, "Final progress save failed")
	var restored := CaseState.new()
	restored.save_path = game.state.save_path
	check(restored.load_game() and restored.evidence.size() == 3 and restored.ending == "ashes", "Final UI progress did not survive reload")
	var collection: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.collection_path))
	check(collection is Array and collection.size() == 3, "Ending collection did not survive save")
	await press("Trở lại trước")
	# Integrity and responsive layout: root and scene stay inside the viewport.
	await close()
	check(game.screen.get_global_rect().end.y <= get_viewport().get_visible_rect().end.y + 1, "Root overflow")
	check(game.art.get_global_rect().end.y < get_viewport().get_visible_rect().end.y - 120, "Scene covers toolbar")
	for button: Node in game.screen.find_children("*", "Button", true, false):
		if button.text in ["Địa điểm", "Sổ tay", "Gợi ý"]:
			check(button.get_global_rect().end.y <= get_viewport().get_visible_rect().end.y, "Toolbar is outside viewport")
	print("MYSTERY UI: %d screenshots, %d failures" % [screenshot_index, failures])
	game._loaded = false
	for suffix: String in ["", ".bak", ".tmp"]:
		var path: String = game.state.save_path + suffix
		if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for suffix: String in ["", ".tmp"]:
		var path: String = game.collection_path + suffix
		if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.queue_free()
	await frame()
	get_tree().quit(1 if failures else 0)
