class_name Shop
## Đồ cũ trong tờ rao. Chỉ trừ xu khi giao dịch thành công.

static func for_sale() -> Array[String]:
	var out: Array[String] = []
	var items := Content.items()
	for id: String in items:
		if items[id].has("price") and not GameState.s.items.has(id) \
				and int(items[id].get("from", 1)) <= int(GameState.s.day) and GameState.check(items[id].get("if")):
			out.append(id)
	return out


static func buy(id: String, pos: String) -> bool:
	if not id in for_sale(): return false
	var it: Dictionary = Content.items()[id]
	if not it.places.has(pos) or int(GameState.s.coins) < int(it.price): return false
	GameState.apply([["coins", -int(it.price)], ["item", id, pos], ["stress", -2],
		["mem", id, "%s mang về từ tờ rao cuối xóm." % it.name]])
	SaveManager.save()
	return true
