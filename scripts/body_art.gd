class_name BodyArt
## Painted cutout components. Bones stay in room coordinates; paint follows joints.
const PATH := "res://assets/characters/an-body-parts-2d.png"
const META := "res://assets/characters/an-body-parts-2d.json"
static var _texture: Texture2D
static var _regions: Array = []
static var _anchors: Array = []
static var opacity := 1.0

static func ready() -> bool:
	if _texture == null and ResourceLoader.exists(PATH): _texture = load(PATH)
	if _regions.is_empty() and FileAccess.file_exists(META):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(META))
		if data is Dictionary:
			_regions = data.get("regions", [])
			_anchors = data.get("anchors", [])
	return _texture != null and _regions.size() == 24 and _anchors.size() == 24

static func region(id: String, part: int) -> Rect2:
	var r: Array = _regions[part + (12 if id == "an_m" else 0)]
	return Rect2(r[0], r[1], r[2], r[3])

static func limb(ci: CanvasItem, a: Vector2, b: Vector2, radius: float, id: String, part: int) -> bool:
	if not ready(): return false
	if opacity <= 0.001: return true
	var source := region(id, part)
	var length := a.distance_to(b)
	var width := clampf(length * source.size.x / source.size.y, radius * 1.6, radius * 2.35)
	ci.draw_set_transform(a, (b - a).angle() - PI / 2.0)
	ci.draw_texture_rect_region(_texture, Rect2(-width / 2.0, -1.3, width, length + 2.6), source, Color(1, 1, 1, opacity))
	ci.draw_set_transform(Vector2.ZERO)
	return true

static func shoe(ci: CanvasItem, at: Vector2, id: String, facing: float) -> bool:
	if not ready(): return false
	if opacity <= 0.001: return true
	var source := region(id, 9)
	ci.draw_set_transform(at, 0.0, Vector2(-1.0 if facing < -0.1 else 1.0, 1.0))
	ci.draw_texture_rect_region(_texture, Rect2(-4, -3, 11, 5.2), source, Color(1, 1, 1, opacity))
	ci.draw_set_transform(Vector2.ZERO)
	return true

static func torso(ci: CanvasItem, neck: Vector2, hip: Vector2, id: String, roll: float, back: bool, bend: float = 0.0, breath: float = 0.0) -> bool:
	if not ready(): return false
	if opacity <= 0.001: return true
	var source := region(id, 3 if back else 2)
	var texture_size := _texture.get_size()
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()
	for row in 9:
		var v := row / 8.0
		var center := (neck + Vector2(0, 2)).lerp(hip + Vector2(0, 4), v)
		center.x += sin(v * PI) * bend
		var width := lerpf(16, 14, v) * (1.0 + sin(v * PI) * breath * 0.012)
		for col in 5:
			var u := col / 4.0
			var point := center + Vector2((u - 0.5) * width * 2.0, (0.5 - u) * roll * 2.0 * (1.0 - v))
			vertices.append(Vector3(point.x, point.y, 0))
			uv.append((source.position + Vector2(u, v) * source.size) / texture_size)
			colors.append(Color(1, 1, 1, opacity))
	for row in 8:
		for col in 4:
			var i := row * 5 + col
			indices.append_array(PackedInt32Array([i, i + 1, i + 5, i + 1, i + 6, i + 5]))
	var key := StringName("body_mesh_" + id)
	var mesh: ArrayMesh
	if ci.has_meta(key): mesh = ci.get_meta(key)
	else:
		mesh = ArrayMesh.new()
		ci.set_meta(key, mesh)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_COLOR] = colors
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	ci.draw_mesh(mesh, _texture)
	return true

static func head(ci: CanvasItem, neck_base: Vector2, id: String, rotation: float, view: String, t: float, facing: float = 1.0) -> bool:
	if not ready(): return false
	if opacity <= 0.001: return true
	var blink := not Settings.reduce_motion and fposmod(t + (0.8 if id == "an_m" else 0.0), 5.1) > 4.94
	var part := 1 if view == "back" else 11 if view == "sleep" or blink else 10 if view == "down" else 0
	var source := region(id, part)
	var height := 27.5
	var width := minf(26.5, height * source.size.x / source.size.y)
	var anchor: Array = _anchors[part + (12 if id == "an_m" else 0)]
	var origin := -Vector2(anchor[0], anchor[1]) * Vector2(width, height) / source.size
	# Rotate around the neck attachment, keeping its overlap with the collar fixed.
	ci.draw_set_transform(neck_base, rotation, Vector2(-1.0 if facing < -0.1 else 1.0, 1.0))
	ci.draw_texture_rect_region(_texture, Rect2(origin, Vector2(width, height)), source, Color(1, 1, 1, opacity))
	ci.draw_set_transform(Vector2.ZERO)
	return true
