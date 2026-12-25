class_name DialogueRunner
## Chạy hội thoại từ dữ liệu. Vị trí nằm trong GameState.s.dialogue nên tải lại
## giữa chừng quay về đúng câu, và hiệu ứng (gắn với lúc RỜI câu/chọn) chỉ chạy một lần.


static func active() -> bool: return not GameState.s.dialogue.is_empty()


static func start(ref: String, node: String = "start") -> void:
	GameState.s.dialogue = {"ref": ref, "node": node}
	SaveManager.save()


## {speaker, text, bg, pose, choices:[{index,text,enabled,note}]}
static func current() -> Dictionary:
	var n := _node()
	var out := {"speaker": n.get("speaker", ""), "bg": n.get("bg", ""), "pose": n.get("pose", ""), "tone": n.get("tone", ""),
		"text": GameState.pick(n.get("variants"), "text", n.get("text", "…")), "choices": []}
	if n.has("light"): out["light"] = n.light
	if n.has("mini"): out["mini"] = n.mini
	if GameState.s.dialogue.get("hard", false): out.text = ("An gõ, xóa, gõ lại. Lần thứ ba mới gửi được.\n\n" if out.pose == "phone" else "An mở miệng, khép lại, rồi mới nói ra được.\n\n") + str(out.text)
	var list: Array = n.get("choices", [])
	for i in list.size():
		var c: Dictionary = list[i]
		if not GameState.check(c.get("if")):
			continue
		var price := int(c.get("price", 0))
		var enough: bool = price <= int(GameState.s.coins)
		out.choices.append({"index": i, "text": c.text, "enabled": enough,
			"note": "khó nói, tốn 1 sức" if Withdrawal.hard(GameState.s, c) else c.get("why", "") if price == 0 else ("%d xu" % price if enough else "%d xu, chưa đủ" % price)})
	return out


static func advance() -> void:
	var n := _node()
	if not (n.get("choices", []) as Array).is_empty():
		return
	_leave(n)


static func choose(index: int) -> bool:
	var list: Array = _node().get("choices", [])
	if index < 0 or index >= list.size():
		return false
	var c: Dictionary = list[index]
	var price := int(c.get("price", 0))
	if not GameState.check(c.get("if")) or price > int(GameState.s.coins):
		return false
	GameState.s.coins = int(GameState.s.coins) - price
	var hard := Withdrawal.hard(GameState.s, c)
	if hard: GameState.s.turns = maxi(0, int(GameState.s.turns) - 1)
	_leave(c, hard)
	return true


static func _leave(from: Dictionary, hard: bool = false) -> void:
	var ref: String = GameState.s.dialogue.ref
	var next: Variant = from.get("next", "")
	# "next" có thể rẽ nhánh theo trạng thái trước khi áp dụng hiệu ứng.
	if next is Array:
		next = GameState.pick(next, "to", "")
	if next == "":
		GameState.s.dialogue = {}
		if GameState.s.phase == "scene":
			GameState.s.phase = "free"
			GameState.s.events.append(ref)
	else:
		GameState.s.dialogue = {"ref": ref, "node": next}
		if hard: GameState.s.dialogue["hard"] = true
	GameState.apply(from.get("effects"))
	SaveManager.save()


static func _node() -> Dictionary:
	var d: Dictionary = GameState.s.dialogue
	if d.is_empty():
		return {}
	var nodes: Dictionary = Content.dialogue(d.ref).nodes
	if not nodes.has(d.node):
		push_error("Thiếu câu %s trong %s" % [d.node, d.ref])
		return {"text": "…"}
	return nodes[d.node]
