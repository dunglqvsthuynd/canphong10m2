extends SceneTree

var failures := 0
var checks := 0
var s := CaseState.new()

func expect(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func use_item(item: String, target: String) -> Dictionary:
	expect(s.inventory.has(item), "Missing item: " + item)
	s.selected = item
	return s.inspect(target)

func go(destination: String) -> void:
	expect(s.travel(destination), "Locked destination: " + destination)

func checkpoint() -> void:
	expect(s.save_game(), "Save failed")
	var restored := CaseState.new()
	restored.save_path = s.save_path
	expect(restored.load_game(), "Load failed")
	expect(JSON.stringify(s.to_dict()) == JSON.stringify(restored.to_dict()), "Round trip differs")

func _initialize() -> void:
	s.save_path = "user://mystery-logic-test.json"
	s.fresh()
	expect(not s.travel("roof"), "Can skip straight to final room")
	expect(s.finish("name") == "", "Can finish before release")
	s.inspect("mirror")
	expect(not s.notes.has("mirror"), "Dirty mirror leaks its hidden clue")
	expect(not s.solve("chest", CaseData.PUZZLES.chest.answer), "Unlit room permits chest solve")
	s.inspect("pillow")
	s.inspect("pillow")
	expect(s.inventory.count("key") == 1, "Duplicate item pickup")
	s.selected = "key"
	s.inspect("exit")
	expect(s.inventory.has("key") and not s.has("hall_open"), "Wrong use consumes key or unlocks door")
	use_item("key", "drawer")
	expect(not s.inventory.has("key") and s.inventory.has("cloth"), "Drawer exchange")
	use_item("cloth", "mirror")
	expect(s.notes.has("mirror"), "Missing mirror clue")
	expect(not s.solve("tin", "0000"), "Wrong code accepted")
	expect(not s.inventory.has("matches"), "Failed puzzle grants reward")
	expect(s.solve("tin", "1708"), "Tin code")
	expect(not s.solve("tin", "1708"), "Repeated puzzle grants reward")
	use_item("matches", "lamp")
	expect(s.inventory.has("matches"), "Reusable matches consumed")
	expect(s.solve("chest", "Trăng|Núi|Sông|Sao"), "Chest symbols")
	use_item("handle", "exit")
	expect(s.chapter == 2 and s.unlocked.has("hall"), "Chapter two transition")
	checkpoint()
	go("hall")
	s.inspect("notice")
	expect(s.notes.has("birds"), "Bell clue not recorded")
	expect(s.solve("bells", "3|1|4|2"), "Bells sequence")
	use_item("kitchen_key", "kitchen_door")
	go("kitchen")
	s.inspect("scissors")
	s.inspect("bowl")
	use_item("bowl", "tap")
	s.inspect("rice")
	go("hall")
	use_item("scissors", "knot")
	expect(s.inventory.has("scissors"), "Reusable scissors consumed")
	use_item("shrine_key", "shrine_door")
	expect(s.chapter == 3, "Chapter three transition")
	checkpoint()
	go("shrine")
	s.inspect("meal_note")
	expect(not s.solve("meal", "Nước|Gạo|Lửa"), "Incomplete offerings allow ritual")
	use_item("water", "water_place")
	use_item("rice", "rice_place")
	use_item("matches", "fire_place")
	expect(s.has("offerings"), "Offerings are not complete")
	expect(s.solve("meal", "Nước|Gạo|Lửa"), "Meal ritual")
	use_item("archive_key", "archive_door")
	expect(s.chapter == 4, "Chapter four transition")
	checkpoint()
	go("archive")
	s.inspect("year")
	expect(s.solve("cabinet", "1986"), "Cabinet code")
	s.inspect("driver")
	expect(s.solve("letter", CaseData.PUZZLES.letter.answer), "Letter reconstruction")
	expect(s.notes.has("letter") and s.evidence.has("testimony"), "Letter result persistence")
	go("kitchen")
	use_item("driver", "radio")
	go("hall")
	s.inspect("panel")
	use_item("fuse", "panel")
	expect(s.chapter == 5 and s.unlocked.has("roof"), "Chapter five transition")
	checkpoint()
	go("roof")
	expect(not s.solve("release", CaseData.PUZZLES.release.answer), "No pendant allows release")
	use_item("locket", "memorial")
	expect(s.solve("release", "Gọi tên|Gỡ chỉ|Tắt đèn"), "Final sequence")
	expect(s.finish("name") == "release", "Incomplete evidence must give release ending")
	expect(s.finish("burn") == "ashes", "Burn ending")
	s.ending = ""
	go("room")
	s.inspect("photo")
	s.inspect("photo")
	go("archive")
	s.inspect("ledger")
	expect(s.evidence.size() == 3, "All evidence must be attainable after final puzzle")
	expect(s.finish("name") == "truth", "Full evidence must give truth ending")
	expect(s.finish("private") == "release", "Truth-first player cannot revisit the release ending")
	expect(s.finish("name") == "truth", "Returning from private ending loses evidence")
	checkpoint()
	# Corrupt a main save and verify recovery never overwrites evidence with invalid values.
	var f := FileAccess.open(s.save_path, FileAccess.WRITE)
	f.store_string("{broken")
	f.close()
	var recovered := CaseState.new()
	recovered.save_path = s.save_path
	expect(recovered.load_game() and recovered.recovered, "Backup not recovered")
	expect(recovered.save_game(), "Recovered progress cannot be saved")
	var parser := JSON.new()
	expect(parser.parse(FileAccess.get_file_as_string(s.save_path + ".bak")) == OK and CaseState.valid_save(parser.data), "Saving recovery destroyed the good backup")
	var malformed := s.to_dict()
	malformed.inventory = ["not-an-item"]
	expect(not CaseState.valid_save(malformed), "Invalid inventory accepted")
	malformed = s.to_dict()
	malformed.room = "not-a-room"
	expect(not CaseState.valid_save(malformed), "Invalid room accepted")
	for field: String in ["elapsed", "hints"]:
		for value: Variant in [{}, [], "7", -1, INF, NAN]:
			malformed = s.to_dict()
			malformed[field] = value
			expect(not CaseState.valid_save(malformed), "Malformed counter accepted: " + field)
		malformed = s.to_dict()
		malformed[field] = {}
		f = FileAccess.open(s.save_path, FileAccess.WRITE)
		f.store_string(JSON.stringify(malformed))
		f.close()
		var recovery := CaseState.new()
		recovery.save_path = s.save_path
		expect(recovery.load_game() and recovery.recovered, "Counter damage blocks backup fallback: " + field)
	# Data integrity: IDs, references and normalized click rectangles.
	for id: String in CaseData.ITEMS:
		expect(CaseItems.DETAILS.has(id), "Missing item observation: " + id)
		expect(CaseItems.HINTS.has(id) and CaseItems.HINTS[id].size() == 3, "Missing three-step item hint: " + id)
		expect(CaseItems.ACTIONS.has(id), "Missing item control action: " + id)
		expect(CaseItems.ORDER.has(id), "Missing item picture: " + id)
	for room_id: String in CaseData.ROOMS:
		var ids: Array = []
		for obj: Dictionary in CaseData.ROOMS[room_id].objects:
			expect(not ids.has(obj.id), "Duplicate hotspot id")
			ids.append(obj.id)
			for key: String in ["take", "use", "reward"]:
				if obj.has(key): expect(CaseData.ITEMS.has(obj[key]), "Invalid item reference")
			if obj.has("puzzle"): expect(CaseData.PUZZLES.has(obj.puzzle), "Invalid puzzle reference")
			if obj.has("unlock"): expect(CaseData.ROOMS.has(obj.unlock), "Invalid room unlock")
			if obj.has("note"): expect(CaseData.CLUES.has(obj.note), "Invalid clue reference")
			expect(obj.rect.size() == 4 and obj.rect[0] >= 0 and obj.rect[1] >= 0 and obj.rect[0] + obj.rect[2] <= 1 and obj.rect[1] + obj.rect[3] <= 1, "Invalid hotspot bounds")
	print("MYSTERY LOGIC: %d checks, %d failures" % [checks, failures])
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(s.save_path + suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(s.save_path + suffix))
	call_deferred("_quit_clean")

func _quit_clean() -> void:
	var music := root.get_node_or_null("Music")
	if music:
		music.set("hush", true)
		music.set_process(false)
		for player: Node in music.get_children():
			if player is AudioStreamPlayer: player.stop()
	await create_timer(0.12).timeout
	quit(1 if failures else 0)
