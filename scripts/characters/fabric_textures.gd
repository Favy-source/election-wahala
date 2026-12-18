class_name FabricTextures
extends RefCounted
## Generates lightweight, cached procedural Nigerian fabric textures.
##
## Uses triplanar mapping on StandardMaterial3D so patterns wrap cleanly across
## low-poly character meshes without UV seams or heavy asset packs.

const SIZE: int = 64
static var _cache: Dictionary = {}


static func get_pattern_texture(pattern_id: StringName, base_color: Color, accent_color: Color) -> ImageTexture:
	if pattern_id == &"solid" or pattern_id == &"":
		return null
	var key := "%s_%s_%s" % [pattern_id, base_color.to_html(false), accent_color.to_html(false)]
	if _cache.has(key):
		return _cache[key] as ImageTexture

	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var deep := base_color.darkened(0.28)
	var highlight := accent_color.lightened(0.18)

	for y: int in range(SIZE):
		for x: int in range(SIZE):
			var c := base_color
			match pattern_id:
				&"ankara_diamond":
					# Geometric West African wax-print diamonds with rhythmic dots.
					var cx := absi((x % 32) - 16)
					var cy := absi((y % 32) - 16)
					var manhattan := cx + cy
					if manhattan >= 12 and manhattan <= 15:
						c = accent_color
					elif manhattan >= 5 and manhattan <= 7:
						c = highlight
					elif (cx <= 2 and cy <= 2) or (x % 16 == 0 and y % 16 == 0):
						c = deep
					elif ((x + y) % 8 == 0) and manhattan > 15:
						c = base_color.darkened(0.12)
				&"adire_indigo":
					# Starch-resist / tie-dye wave bands & fine cross-stitch lines.
					var wave := int(sin(float(x) * TAU / 32.0) * 4.0)
					var band := posmod(y + wave, 16)
					if band <= 2:
						c = highlight
					elif band == 3 or band == 15:
						c = accent_color
					elif (x % 8 == 0) and (band >= 7 and band <= 9):
						c = deep
				&"stripe_native":
					# Crisp vertical woven senator / native tunic pinstripes.
					var col := x % 12
					if col == 0:
						c = accent_color
					elif col == 1 or col == 6:
						c = base_color.lightened(0.10)
					elif col == 11:
						c = deep
				&"checked_casual":
					# Everyday woven gingham / checkered shirt.
					var bx := (x / 8) % 2
					var by := (y / 8) % 2
					if bx == 1 and by == 1:
						c = deep
					elif bx != by:
						c = base_color.lerp(accent_color, 0.35)
					else:
						c = base_color.lightened(0.08)
			img.set_pixel(x, y, c)

	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex
