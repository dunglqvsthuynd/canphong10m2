class_name CaseIcons
extends RefCounted
## Crisp original vector glyphs, rasterized at 2x for small phone interfaces.

static var cache: Dictionary = {}
const PATHS := {
	"moon": '<path d="M44 8a23 23 0 10 12 34A24 24 0 0144 8z"/>',
	"mountain": '<path d="M4 53l20-35 12 20 8-15 16 30zM16 32l8 6 7-6"/>',
	"river": '<path d="M8 19c12-12 24 12 48 0M8 32c12-12 24 12 48 0M8 45c12-12 24 12 48 0"/>',
	"star": '<path d="M32 5l8 18 20 2-15 14 4 20-17-10-17 10 4-20L4 25l20-2z"/>',
	"fire": '<path d="M31 5c11 15-1 18 9 27 3-6 2-10 1-13 26 25 9 40-9 40C8 59 5 37 19 25c-1 12 4 12 7 7 5-9-2-16 5-27z"/>',
	"bell": '<path d="M12 45h40c-8-8-6-13-6-23a14 14 0 00-28 0c0 10 2 15-6 23zM26 51a6 6 0 0012 0M29 7V3h6v4"/>',
	"name": '<circle cx="32" cy="19" r="11"/><path d="M12 57c0-29 40-29 40 0"/>',
	"thread": '<path d="M5 44c4-29 36-44 40-24s-30 35-33 15 39-20 44-6-9 29-20 15 10-16 21-9"/>',
	"key": '<circle cx="20" cy="23" r="10"/><path d="M27 30l23 23m-8-8l7-7m-14 0l7-7"/>',
	"cloth": '<path d="M12 14l38 4-4 36-34-4zM18 20l22 3m-23 5l22 3m-9 10l6 5 7-8"/>',
	"match": '<rect x="14" y="12" width="34" height="42" rx="3"/><path d="M14 22h34M23 46l16-19"/><circle cx="39" cy="27" r="3"/>',
	"handle": '<path d="M20 20h25v9H30v22H20z"/><circle cx="24" cy="14" r="5"/>',
	"scissors": '<circle cx="19" cy="46" r="8"/><circle cx="45" cy="46" r="8"/><path d="M24 40l23-29M40 40L17 11"/>',
	"bowl": '<path d="M10 28h44c-2 19-12 25-22 25S12 47 10 28z"/><ellipse cx="32" cy="28" rx="22" ry="7"/>',
	"water": '<path d="M10 35h44c-2 14-12 20-22 20S12 49 10 35zM32 7c0 0-10 12-10 18a10 10 0 0020 0C42 19 32 7 32 7z"/>',
	"rice": '<path d="M14 24l6-12h24l6 12-3 30H17zM20 24h24M26 32l-3 6m12-7l-3 7m10 0l-3 6m-11 0l-3 6"/>',
	"driver": '<path d="M45 10l8 7-7 9-5-5-18 20m-4-5l10 10-13 12L7 48z"/>',
	"fuse": '<rect x="22" y="9" width="20" height="46" rx="3"/><path d="M22 18h20M22 46h20M32 19l-5 12 10 1-5 13"/>',
	"locket": '<path d="M19 8c0 17 26 17 26 0M32 22v5"/><ellipse cx="32" cy="43" rx="16" ry="18"/><path d="M32 32v22M26 34l-3 5"/>',
	"map": '<path d="M9 15l15-5 16 6 15-5v40l-15 5-16-6-15 5zM24 10v40m16-34v40"/>',
	"journal": '<path d="M13 10h35v44H13zM20 10v44m7-31h14m-14 9h14m-14 9h9"/>',
	"hint": '<path d="M24 43c0-10-10-11-10-23a18 18 0 0136 0c0 12-10 13-10 23zM25 49h14m-12 6h10"/><path d="M32 4v5m-23 9H3m58 0h-6"/>',
	"eye": '<path d="M4 32s10-16 28-16 28 16 28 16-10 16-28 16S4 32 4 32z"/><circle cx="32" cy="32" r="8"/>',
	"pause": '<path d="M23 16v32m18-32v32"/>',
	"close": '<path d="M17 17l30 30M47 17L17 47"/>',
	"sound": '<path d="M10 25h10l14-12v38L20 39H10zM43 22c7 5 7 15 0 20m7-28c14 10 14 26 0 36"/>',
}

static func texture(id: String, pixels: int = 32) -> Texture2D:
	var cache_key := id + str(pixels)
	if cache.has(cache_key): return cache[cache_key]
	var path: String = PATHS.get(id, PATHS.key)
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 64 64"><g fill="none" stroke="#d5bd91" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">' % [pixels, pixels] + path + '</g></svg>'
	var image := Image.new()
	image.load_svg_from_string(svg)
	var tex := ImageTexture.create_from_image(image)
	cache[cache_key] = tex
	return tex
