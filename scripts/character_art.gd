class_name CharacterArt
## One illustrated cast, shared by the room, story scenes and dialogue portraits.
## Head coordinates are independent of screen size; gestures remain with the scene.

const INK := Color("3b3738")
const ATLAS_PATH := "res://assets/characters/cast-2d-v2.png"
const CAST := ["an_f", "an_m", "linh", "mom", "uncle", "granny", "sau", "cat"]
static var _atlas: Texture2D

static func atlas() -> Texture2D:
	if _atlas == null and ResourceLoader.exists(ATLAS_PATH): _atlas = load(ATLAS_PATH)
	return _atlas

static func cell(id: String, inset: float = 5.0) -> Rect2:
	var i := CAST.find(id)
	var texture := atlas()
	if texture == null or i < 0: return Rect2()
	var unit := texture.get_size() / Vector2(4, 2)
	return Rect2(Vector2(i % 4, i / 4) * unit + Vector2.ONE * inset, unit - Vector2.ONE * inset * 2.0)

static func face_region(id: String) -> Rect2:
	var bounds := cell(id, 0)
	var regions := {"an_f": Rect2(0.18, 0.015, 0.63, 0.46), "an_m": Rect2(0.24, 0.005, 0.54, 0.46),
		"linh": Rect2(0.23, 0.005, 0.61, 0.48), "mom": Rect2(0.14, 0.015, 0.61, 0.48),
		"uncle": Rect2(0.25, 0.02, 0.53, 0.46), "granny": Rect2(0.07, 0.01, 0.86, 0.54),
		"sau": Rect2(0.23, 0.015, 0.57, 0.47), "cat": Rect2(0.29, 0.04, 0.51, 0.49)}
	var region: Rect2 = regions.get(id, Rect2(0, 0, 1, 1))
	return Rect2(bounds.position + region.position * bounds.size, region.size * bounds.size)

static func portrait(ci: CanvasItem, rect: Rect2, id: String) -> bool:
	if atlas() == null or not id in CAST: return false
	var source := face_region(id)
	# Preserve anatomy: fit the head crop without stretching either axis.
	var scale := minf(rect.size.x / source.size.x, rect.size.y / source.size.y)
	var fitted := source.size * scale
	ci.draw_texture_rect_region(atlas(), Rect2(rect.get_center() - fitted / 2.0, fitted), source)
	return true

static func clothed_torso(ci: CanvasItem, neck: Vector2, hip: Vector2, id: String) -> bool:
	if atlas() == null: return false
	var bounds := cell(id, 0)
	var source := Rect2(bounds.position + bounds.size * Vector2(0.30, 0.43), bounds.size * Vector2(0.41, 0.44))
	var points := PackedVector2Array([neck + Vector2(-13, 3), neck + Vector2(13, 3), hip + Vector2(15, 4), hip + Vector2(-15, 4)])
	var uv := PackedVector2Array([source.position / atlas().get_size(), Vector2(source.end.x, source.position.y) / atlas().get_size(), source.end / atlas().get_size(), Vector2(source.position.x, source.end.y) / atlas().get_size()])
	ci.draw_polygon(points, PackedColorArray([Color.WHITE]), uv, atlas())
	return true

static func an_id() -> String:
	return "an_f" if GameState.s.style == "nu" else "an_m"


## A fitted garment for the articulated room body, never a stretched bust crop.
static func shirt(ci: CanvasItem, neck: Vector2, hip: Vector2, id: String, roll: float, back: bool) -> void:
	var p := profile(id)
	var cloth: Color = p.shirt
	var left := neck + Vector2(-13, 7 + roll)
	var right := neck + Vector2(13, 7 - roll)
	var outline := [neck + Vector2(-5, 2), left, left + Vector2(-1, 12), hip + Vector2(-12, 2), hip + Vector2(1, 4), hip + Vector2(13, 2), right + Vector2(1, 12), right, neck + Vector2(5, 2)]
	shape(ci, outline, cloth)
	shape(ci, [right, hip + Vector2(13, 2), hip + Vector2(8, 2), right + Vector2(-3, 11)], cloth.darkened(0.10))
	line(ci, [hip + Vector2(-11, 1), hip + Vector2(0, 3), hip + Vector2(12, 1)], cloth.darkened(0.20), 0.75)
	if back:
		line(ci, [left + Vector2(2, 5), neck + Vector2(0, 10), right + Vector2(-2, 5)], cloth.darkened(0.17), 0.8)
		line(ci, [neck + Vector2(0, 12), hip + Vector2(1, -5)], cloth.lightened(0.12), 0.7)
	else:
		shape(ci, [neck + Vector2(-4, 3), neck + Vector2(4, 3), hip + Vector2(5, 1), hip + Vector2(-4, 1)], p.inner, false)
		for side: float in [-1.0, 1.0]:
			shape(ci, [neck + Vector2(side * 5, 2), neck + Vector2(side * 10, 6), neck + Vector2(side * 6, 13), neck + Vector2(side * 3, 7)], cloth.lightened(0.16), false)
		line(ci, [neck + Vector2(5, 14), hip + Vector2(6, -1)], cloth.darkened(0.22), 0.8)
		line(ci, [neck + Vector2(-10, 18), hip + Vector2(-8, -5)], cloth.lightened(0.15), 0.7)
		for q: float in [0.43, 0.67, 0.88]: ci.draw_circle(neck.lerp(hip, q) + Vector2(6, 0), 0.75, cloth.darkened(0.35), true, -1.0, true)
		if id == "an_m": line(ci, [right + Vector2(-7, 12), right + Vector2(-2, 12), right + Vector2(-3, 18)], cloth.darkened(0.2), 0.7)

static func speaker_id(who: String) -> String:
	match who:
		"An": return an_id()
		"Mẹ": return "mom"
		"Chị Linh": return "linh"
		"Chú trông trọ": return "uncle"
		"Bà bán cây", "Bà": return "granny"
		"Bà Sáu": return "sau"
	return ""

static func profile(id: String) -> Dictionary:
	match id:
		"an_m": return {"skin": Color("e9b17e"), "hair": Color("4b372d"), "shirt": Color("75696b"), "inner": Color("e4dfcc"), "pants": Color("394e56"), "soft": Color("bacbc5")}
		"linh": return {"skin": Color("dfb293"), "hair": Color("423a33"), "shirt": Color("736b46"), "inner": Color("e7dfc9"), "pants": Color("3d4a43"), "soft": Color("bac9b1")}
		"mom": return {"skin": Color("dfb49c"), "hair": Color("55504b"), "shirt": Color("b5725c"), "inner": Color("ede0ca"), "pants": Color("514853"), "soft": Color("d9c0af")}
		"uncle": return {"skin": Color("c99878"), "hair": Color("4c4b45"), "shirt": Color("c49d6e"), "inner": Color("d8d7c1"), "pants": Color("4c554d"), "soft": Color("c6c8b6")}
		"granny": return {"skin": Color("d3aa89"), "hair": Color("a6a397"), "shirt": Color("ae8182"), "inner": Color("d7c4b5"), "pants": Color("494653"), "soft": Color("d1c6d2")}
		"sau": return {"skin": Color("cda084"), "hair": Color("79776c"), "shirt": Color("858776"), "inner": Color("d7ceae"), "pants": Color("4a5655"), "soft": Color("c7d0c5")}
		_: return {"skin": Color("f0b87f"), "hair": Color("493428"), "shirt": Color("c48c4f"), "inner": Color("f0e5d1"), "pants": Color("4a5660"), "soft": Color("d6c2a1")}

static func shape(ci: CanvasItem, points: Array, color: Color, smooth: bool = true) -> void:
	var path := PackedVector2Array()
	for i in points.size():
		var at: Vector2 = points[i]
		if not smooth:
			path.append(at)
			continue
		for j in 6:
			path.append(at.cubic_interpolate(points[(i + 1) % points.size()], points[posmod(i - 1, points.size())], points[(i + 2) % points.size()], j / 6.0))
	ci.draw_colored_polygon(path, color)

static func line(ci: CanvasItem, points: Array, color: Color, width: float = 1.5) -> void:
	ci.draw_polyline(PackedVector2Array(points), color, width, true)

static func face(ci: CanvasItem, at: Vector2, id: String, k: float = 1.0, t: float = 0.0, speaking: bool = false, view: String = "front") -> void:
	if atlas() != null and id in CAST and not view in ["back", "sleep"]:
		ci.draw_line(at + Vector2(0, 20) * k, at + Vector2(0, 60) * k, (profile(id).skin as Color).darkened(0.07), 14 * k, true)
		portrait(ci, Rect2(at + Vector2(-36, -45) * k, Vector2(72, 88) * k), id)
		return
	var p := profile(id)
	var skin: Color = p.skin
	var hair: Color = p.hair
	var older := id in ["mom", "uncle", "granny", "sau"]
	var bob := id == "an_f"
	var bun := id in ["linh", "mom", "granny", "sau"]
	var tone := Atmosphere.tone()
	var anxious := tone == "kinh_di" and id.begins_with("an_")
	var weary := tone == "buon" and id.begins_with("an_")
	var blink := view == "sleep" or (not Settings.reduce_motion and fmod(t + id.length() * 0.31, 5.2) > 5.03)
	var width := 1.07 if id in ["mom", "uncle"] else 0.96 if id == "linh" else 1.0
	ci.draw_set_transform(at, 0.0, Vector2(k * width, k))
	# The outer silhouette carries identity even at the small room scale.
	if bun:
		ci.draw_circle(Vector2(25, -25 if id == "linh" else -4), 17 if id == "linh" else 15, hair, true, -1.0, true)
		ci.draw_arc(Vector2(27, -25 if id == "linh" else -4), 11, -1.3, 1.4, 16, hair.lightened(0.13), 1.4, true)
	if bob:
		shape(ci, [Vector2(-31, -18), Vector2(-35, 12), Vector2(-31, 47), Vector2(-18, 52), Vector2(1, 42), Vector2(25, 50), Vector2(34, 40), Vector2(31, -20), Vector2(0, -43)], hair)
	shape(ci, [Vector2(-32, -4), Vector2(-29, -31), Vector2(-9, -46), Vector2(17, -43), Vector2(32, -23), Vector2(33, 8), Vector2(22, 25), Vector2(-22, 25)], hair)
	if view == "back":
		line(ci, [Vector2(-7, -38), Vector2(-13, -17), Vector2(-12, 8)], hair.lightened(0.13), 1.8)
		if bob: line(ci, [Vector2(14, 10), Vector2(15, 31), Vector2(11, 43)], hair.lightened(0.1), 1.5)
		ci.draw_set_transform(Vector2.ZERO)
		return
	# Ears, jaw and neck are separate shapes rather than a circular doll face.
	for side: float in [-1.0, 1.0]:
		ci.draw_circle(Vector2(side * 28, 5), 7, skin.darkened(0.035), true, -1.0, true)
		ci.draw_arc(Vector2(side * 29, 7), 3, -1.6, 1.6, 8, skin.darkened(0.17), 1.2, true)
	shape(ci, [Vector2(-10, 27), Vector2(10, 27), Vector2(12, 49), Vector2(-12, 49)], skin.darkened(0.045))
	var jaw := 25.0 if id in ["an_m", "uncle"] else 20.0
	shape(ci, [Vector2(-27, -17), Vector2(-23, 19), Vector2(-jaw, 29), Vector2(-9, 37), Vector2(6, 38), Vector2(jaw, 28), Vector2(27, 7), Vector2(23, -22), Vector2(-5, -32)], skin)
	shape(ci, [Vector2(18, -17), Vector2(24, 2), Vector2(20, 23), Vector2(7, 35), Vector2(20, 29), Vector2(28, 11), Vector2(25, -19)], Color(skin.darkened(0.17), 0.34))
	# Side part and swept fringe differ for each member of the cast.
	if bob:
		shape(ci, [Vector2(-29, 8), Vector2(-31, -23), Vector2(-12, -40), Vector2(18, -34), Vector2(29, -9), Vector2(15, -18), Vector2(4, -27), Vector2(-8, -12), Vector2(-21, -6)], hair)
		line(ci, [Vector2(7, -36), Vector2(-3, -27), Vector2(-12, -20)], hair.lightened(0.18), 1.8)
	elif id == "an_m":
		shape(ci, [Vector2(-29, 1), Vector2(-32, -25), Vector2(-13, -44), Vector2(22, -36), Vector2(31, -10), Vector2(15, -16), Vector2(4, -27), Vector2(-16, -10), Vector2(-25, -9)], hair)
		line(ci, [Vector2(12, -36), Vector2(0, -33), Vector2(-17, -21)], hair.lightened(0.15), 2)
	else:
		shape(ci, [Vector2(-29, 3), Vector2(-31, -25), Vector2(-7, -44), Vector2(18, -37), Vector2(30, -14), Vector2(27, 1), Vector2(18, -14), Vector2(1, -27), Vector2(-15, -17), Vector2(-25, -5)], hair)
		var strand := hair.lightened(0.4 if older else 0.17)
		line(ci, [Vector2(1, -35), Vector2(-13, -29), Vector2(-22, -17)], strand, 2.0)
		if older: line(ci, [Vector2(20, -27), Vector2(26, -14), Vector2(26, -3)], strand, 2.4)
	# Small almond eyes, eyebrows and a nose drawn with a few quiet ink strokes.
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(side * 12, 4 + (2 if view == "down" else 0))
		var brow_y := -7.0 + (2.0 if weary else -2.0 if anxious else 0.0)
		line(ci, [Vector2(side * 6, brow_y - (2 if weary else 0)), Vector2(side * 12, brow_y - 1), Vector2(side * 19, brow_y + 1)], hair.lightened(0.08), 1.9 if id in ["an_m", "uncle"] else 1.5)
		if blink:
			ci.draw_arc(eye + Vector2(0, -2), 5.0, 0.25, PI - 0.25, 10, INK, 1.5, true)
		else:
			shape(ci, [eye + Vector2(-5.5, 0), eye + Vector2(-1, -1.5), eye + Vector2(4, 0), eye + Vector2(5, 2), eye + Vector2(0, 4), eye + Vector2(-4, 2)], Color("f4ead9"))
			ci.draw_circle(eye + Vector2(0.5, 1.2 if not anxious else 2.0), 2.7 if not anxious else 3.2, Color("55493b"), true, -1.0, true)
			ci.draw_circle(eye + Vector2(0.5, 1.4), 1.5, INK, true, -1.0, true)
			line(ci, [eye + Vector2(-5.5, 0), eye + Vector2(-1, -1.5), eye + Vector2(4.7, 0)], INK, 1.3)
			ci.draw_circle(eye + Vector2(1, 0.8), 0.85, Color("f7ead5"), true, -1.0, true)
		if older or weary:
			ci.draw_arc(eye + Vector2(0, 2), 6, 0.2, PI - 0.3, 10, Color(skin.darkened(0.25), 0.48), 1, true)
		ci.draw_circle(Vector2(side * 20, 16), 4.5, Color(0.76, 0.39, 0.31, 0.13 if weary else 0.2), true, -1.0, true)
	line(ci, [Vector2(1, 6), Vector2(-1, 16), Vector2(3, 18)], skin.darkened(0.26), 1.2)
	var lip := Color("925d52")
	if speaking and not Settings.reduce_motion and fmod(t, 0.43) > 0.21:
		ci.draw_circle(Vector2(1, 27), 3.4, Color("83554d"), true, -1.0, true)
	elif anxious:
		line(ci, [Vector2(-5, 27), Vector2(2, 26), Vector2(7, 27)], lip, 1.4)
	elif weary:
		ci.draw_arc(Vector2(1, 31), 6, PI + 0.3, TAU - 0.3, 12, lip, 1.4, true)
	else:
		ci.draw_arc(Vector2(0, 23), 6.5, 0.25, PI - 0.25, 12, lip, 1.6, true)
	if id == "linh":
		for x: float in [-12, 12]: ci.draw_arc(Vector2(x, 6), 9, 0, TAU, 28, Color("635b4b"), 1.5, true)
		ci.draw_line(Vector2(-3, 5), Vector2(3, 5), Color("635b4b"), 1.4, true)
		ci.draw_line(Vector2(-27, 3), Vector2(-21, 5), Color("635b4b"), 1.5, true)
	if id == "an_f": ci.draw_line(Vector2(-27, -8), Vector2(-22, -14), Color("bba87e"), 2.0, true)
	if id == "uncle":
		line(ci, [Vector2(-7, 22), Vector2(-2, 21), Vector2(2, 22), Vector2(7, 22)], hair, 2.4)
		line(ci, [Vector2(-12, -13), Vector2(0, -15), Vector2(11, -13)], Color(skin.darkened(0.22), 0.5), 1)
	if id in ["mom", "granny", "sau"]:
		for side: float in [-1, 1]:
			ci.draw_circle(Vector2(side * 30, 14), 2.3, Color("d4ac67"), true, -1.0, true)
			line(ci, [Vector2(side * 17, 22), Vector2(side * 14, 28)], Color(skin.darkened(0.2), 0.45), 1)
	ci.draw_set_transform(Vector2.ZERO)

static func person(ci: CanvasItem, o: Vector2, id: String, t: float, speaking: bool = false) -> void:
	if atlas() != null and id in CAST:
		if Settings.reduce_motion:
			ci.draw_texture_rect_region(atlas(), Rect2(o + Vector2(-90, -225), Vector2(180, 225)), cell(id))
		else:
			_living_portrait(ci, o, id, t, speaking)
		return
	var p := profile(id)
	var shirt: Color = p.shirt
	var breath := 0.0 if Settings.reduce_motion else sin(t * 1.6 + o.x) * 1.1
	var head := o + Vector2(0, -172 - breath)
	if speaking and not Settings.reduce_motion: head.y += absf(sin(t * 3.8)) * 1.8
	var skin: Color = p.skin
	# Tapered shoulders and sleeve folds replace the old trapezoid body.
	shape(ci, [o + Vector2(-15, -127), o + Vector2(-40, -115), o + Vector2(-46, -74), o + Vector2(-43, 27), o + Vector2(44, 27), o + Vector2(45, -76), o + Vector2(37, -114), o + Vector2(14, -127)], shirt)
	if id.begins_with("an_"):
		shape(ci, [o + Vector2(-11, -128), o + Vector2(11, -128), o + Vector2(18, 24), o + Vector2(-17, 24)], p.inner)
	elif id in ["mom", "granny"]:
		shape(ci, [o + Vector2(-14, -127), o + Vector2(0, -108), o + Vector2(14, -127), o + Vector2(12, -132), o + Vector2(-12, -132)], p.inner)
		for q: Vector2 in [Vector2(-27, -82), Vector2(23, -51), Vector2(-19, -22), Vector2(25, 5)]:
			ci.draw_line(o + q, o + q + Vector2(-3, 11), shirt.lightened(0.35), 1.2, true)
			ci.draw_circle(o + q + Vector2(-3, -2), 2.4, p.soft, true, -1.0, true)
			ci.draw_circle(o + q + Vector2(2, 2), 2.1, p.soft, true, -1.0, true)
	elif id == "sau":
		for y in range(-94, 18, 16): ci.draw_line(o + Vector2(-37, y), o + Vector2(37, y), shirt.lightened(0.15), 2, true)
		shape(ci, [o + Vector2(-23, -85), o + Vector2(23, -85), o + Vector2(31, 24), o + Vector2(-31, 24)], p.inner)
		for side: float in [-1, 1]: ci.draw_line(o + Vector2(side * 17, -124), o + Vector2(side * 20, -83), p.inner, 7, true)
	for side: float in [-1, 1]:
		if id in ["an_f", "an_m", "linh", "uncle"]:
			shape(ci, [o + Vector2(side * 15, -127), o + Vector2(side * 32, -114), o + Vector2(side * 14, -97), o + Vector2(side * 10, -113)], shirt.lightened(0.14), false)
		shape(ci, [o + Vector2(side * 36, -115), o + Vector2(side * 50, -100), o + Vector2(side * 59, -35), o + Vector2(side * 50, -24), o + Vector2(side * 41, -32), o + Vector2(side * 31, -91)], shirt.darkened(0.11))
		var rolled := id in ["linh", "uncle"]
		ci.draw_line(o + Vector2(side * 50, -26), o + Vector2(side * 36, 10), skin if rolled else shirt.lightened(0.04), 15, true)
		ci.draw_circle(o + Vector2(side * 50, -26), 7.5, skin if rolled else shirt.lightened(0.04), true, -1.0, true)
		ci.draw_line(o + Vector2(side * 57, -29), o + Vector2(side * 43, -26), shirt.lightened(0.24), 6 if rolled else 3, true)
		ci.draw_circle(o + Vector2(side * 35, 11), 7.5, skin, true, -1.0, true)
		if id.begins_with("an_"): ci.draw_line(o + Vector2(side * 27, -51), o + Vector2(side * 30, 6), shirt.darkened(0.16), 1.5, true)
	if id == "uncle":
		ci.draw_rect(Rect2(o + Vector2(18, -83), Vector2(19, 22)), shirt.darkened(0.14))
		ci.draw_line(o + Vector2(27, -90), o + Vector2(27, -72), Color("3c5158"), 3, true)
	if id in ["an_f", "an_m", "linh", "uncle"]:
		var seam := 12.0 if id.begins_with("an_") else 0.0
		ci.draw_line(o + Vector2(seam, -88), o + Vector2(seam, 21), shirt.darkened(0.17), 1.1, true)
		for y: float in [-76, -46, -16, 14]: ci.draw_circle(o + Vector2(seam, y), 1.6, shirt.darkened(0.35), true, -1.0, true)
	face(ci, head, id, 1.0, t, speaking)


## Waist anchored: chest, shoulders and head have a little overlapping motion.
## A small mesh keeps the original drawing intact; no face or mouth replacement.
static func _living_portrait(ci: CanvasItem, at: Vector2, id: String, t: float, speaking: bool) -> void:
	var key := StringName("cast_mesh_" + id)
	var mesh: ArrayMesh
	if ci.has_meta(key): mesh = ci.get_meta(key)
	else:
		mesh = ArrayMesh.new()
		ci.set_meta(key, mesh)
	var source := cell(id)
	var dimensions := atlas().get_size()
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var seed_value := float(CAST.find(id)) * 0.73
	var breath := sin(t * 1.45 + seed_value)
	var shift := sin(t * 0.49 + seed_value) * 1.0
	var nod := maxf(0.0, sin(t * 2.0 + seed_value)) * 0.8 if speaking else sin(t * 0.7 + seed_value) * 0.2
	for row in 9:
		var v := row / 8.0
		var height_weight := 1.0 - v
		var head_weight := 1.0 - smoothstep(0.22, 0.48, v)
		for col in 5:
			var u := col / 4.0
			var x := (u - 0.5) * 180.0
			var y := (v - 1.0) * 225.0
			x += shift * height_weight + sin(t * 0.8 + seed_value - 0.4) * head_weight * 0.4
			y += breath * height_weight * 0.65 + nod * head_weight
			y += (u - 0.5) * sin(t * 0.65 + seed_value) * height_weight * 0.6
			vertices.append(Vector3(x, y, 0))
			uvs.append((source.position + Vector2(u, v) * source.size) / dimensions)
	for row in 8:
		for col in 4:
			var i := row * 5 + col
			indices.append_array(PackedInt32Array([i, i + 1, i + 5, i + 1, i + 6, i + 5]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	ci.draw_mesh(mesh, atlas(), Transform2D(0.0, at))
