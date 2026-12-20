class_name EnvironmentTextures
extends RefCounted
## Lightweight cached procedural textures for Nigerian urban architecture.
##
## Uses triplanar mapping on StandardMaterial3D so plaster walls, asphalt roads,
## sandy soil, zinc roofs, and timber surfaces gain authentic warmth and tactile
## depth on Intel Iris Xe with zero external texture packs.

const SIZE: int = 64
static var _cache: Dictionary = {}


static func apply_material_texture(mat: StandardMaterial3D, kind: StringName, base_color: Color, triplanar_scale: float = 0.5) -> void:
	if mat == null:
		return
	var tex := get_texture(kind, base_color)
	if tex == null:
		return
	mat.albedo_color = Color.WHITE
	mat.albedo_texture = tex
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(triplanar_scale, triplanar_scale, triplanar_scale)


static func get_texture(kind: StringName, base_color: Color) -> ImageTexture:
	var key := "%s_%s" % [kind, base_color.to_html(false)]
	if _cache.has(key):
		return _cache[key] as ImageTexture

	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)

	for y: int in range(SIZE):
		for x: int in range(SIZE):
			var c := base_color
			var n := rng.randf_range(-1.0, 1.0)
			match kind:
				&"plaster":
					# Exact integer cycles per SIZE tile -> 100% seamless triplanar plaster
					var u := float(x) / float(SIZE) * TAU
					var v := float(y) / float(SIZE) * TAU
					var blotch := (sin(u * 2.0 + v) * 0.5 + cos(v * 3.0 - u) * 0.5) * 0.028
					var grain := n * 0.020
					c = _shift(base_color, blotch + grain)
				&"asphalt":
					var u := float(x) / float(SIZE) * TAU
					var speckle := n * 0.042
					var wear := sin(u * 2.0) * 0.015
					c = _shift(base_color, speckle + wear)
				&"soil":
					# Seamless organic warm earth with zero tile-border seams
					var u := float(x) / float(SIZE) * TAU
					var v := float(y) / float(SIZE) * TAU
					var patch := (sin(u + v) * cos(u - v * 2.0)) * 0.024
					var grit := n * 0.032
					c = _shift(base_color, patch + grit)
				&"zinc_roof":
					var rib := sin(float(x) * TAU / 8.0) * 0.085
					var rust := -0.025 if (n > 0.72) else 0.0
					c = _shift(base_color, rib + rust)
				&"wood":
					var u := float(x) / float(SIZE) * TAU
					var v := float(y) / float(SIZE) * TAU
					var streak := sin(v * 6.0 + sin(u * 2.0) * 0.6) * 0.042
					c = _shift(base_color, streak + n * 0.015)
				&"tile_floor":
					var seam := (x % 16 == 0) or (y % 16 == 0)
					c = base_color.darkened(0.14) if seam else _shift(base_color, n * 0.014)
			img.set_pixel(x, y, c)

	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _shift(c: Color, delta: float) -> Color:
	return Color(
		clampf(c.r + delta, 0.0, 1.0),
		clampf(c.g + delta, 0.0, 1.0),
		clampf(c.b + delta, 0.0, 1.0),
		c.a
	)
