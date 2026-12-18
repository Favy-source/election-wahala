class_name CharacterAccessories
extends RefCounted
## Builds bone-attached 3D Nigerian headwear, eyewear, and everyday props
## directly onto the character's Skeleton3D so silhouettes stay distinct and
## animate seamlessly with idle/walk/run clips.

const FabricTexturesScript := preload("res://scripts/characters/fabric_textures.gd")

const HEAD_CONTAINER: StringName = &"SliceHeadAccessories"
const CHEST_CONTAINER: StringName = &"SliceChestAccessories"


static func apply_accessories(
	model_root: Node,
	headwear: StringName,
	eyewear: StringName,
	body_accessory: StringName,
	primary_color: Color,
	accent_color: Color,
	fabric_pattern: StringName = &"solid"
) -> void:
	var skeleton := _find_skeleton(model_root)
	if skeleton == null:
		return

	_clear_attachment(skeleton, HEAD_CONTAINER)
	_clear_attachment(skeleton, CHEST_CONTAINER)

	if headwear != &"none" or eyewear != &"none":
		var head_attach := _make_attachment(skeleton, HEAD_CONTAINER, "Head")
		if head_attach != null:
			_build_headwear(head_attach, headwear, primary_color, accent_color, fabric_pattern)
			_build_eyewear(head_attach, eyewear)

	if body_accessory != &"none":
		var chest_attach := _make_attachment(skeleton, CHEST_CONTAINER, "Chest")
		if chest_attach != null:
			_build_body_accessory(chest_attach, body_accessory, accent_color)


static func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child: Node in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null


static func _clear_attachment(skeleton: Skeleton3D, node_name: StringName) -> void:
	var existing := skeleton.get_node_or_null(NodePath(node_name))
	if existing != null:
		skeleton.remove_child(existing)
		existing.queue_free()


static func _make_attachment(skeleton: Skeleton3D, node_name: StringName, bone_name: String) -> BoneAttachment3D:
	if skeleton.find_bone(bone_name) < 0:
		return null
	var attach := BoneAttachment3D.new()
	attach.name = node_name
	attach.bone_name = bone_name
	skeleton.add_child(attach)
	return attach


static func _make_mat(color: Color, roughness: float = 0.85, pattern: StringName = &"solid", accent: Color = Color.WHITE) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = roughness
	if pattern != &"solid" and pattern != &"":
		mat.albedo_color = Color.WHITE
		mat.albedo_texture = FabricTexturesScript.get_pattern_texture(pattern, color, accent)
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(5.0, 5.0, 5.0)
	else:
		mat.albedo_color = color
	return mat


static func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scale_vec: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scale_vec
	parent.add_child(mi)
	return mi


static func _build_headwear(head: Node3D, headwear: StringName, color: Color, accent: Color, pattern: StringName) -> void:
	var mat := _make_mat(color, 0.88, pattern if pattern != &"solid" else &"stripe_native", accent)
	match headwear:
		&"fila":
			# Classic Nigerian traditional Fila / Kufi cap with subtle tilted crown.
			var base := CylinderMesh.new()
			base.top_radius = 0.128
			base.bottom_radius = 0.132
			base.height = 0.115
			base.material = mat
			_add_mesh(head, base, Vector3(0.0, 0.215, -0.005), Vector3(-6.0, 0.0, 7.0))

			var fold := BoxMesh.new()
			fold.size = Vector3(0.18, 0.06, 0.19)
			fold.material = mat
			_add_mesh(head, fold, Vector3(-0.045, 0.265, -0.015), Vector3(-8.0, 8.0, 22.0))

		&"gele":
			# Sculptural pleated Nigerian Gele headwrap for festive / Owanbe look.
			var gele_mat := _make_mat(color, 0.72, &"ankara_diamond", accent)
			var band := CylinderMesh.new()
			band.top_radius = 0.158
			band.bottom_radius = 0.140
			band.height = 0.115
			band.material = gele_mat
			_add_mesh(head, band, Vector3(0.0, 0.215, -0.01), Vector3(-14.0, 0.0, 0.0))

			var fan_main := BoxMesh.new()
			fan_main.size = Vector3(0.36, 0.16, 0.12)
			fan_main.material = gele_mat
			_add_mesh(head, fan_main, Vector3(0.0, 0.295, -0.045), Vector3(-20.0, 0.0, 6.0))

			var fan_crest := BoxMesh.new()
			fan_crest.size = Vector3(0.30, 0.11, 0.09)
			fan_crest.material = _make_mat(color.lightened(0.10), 0.72, &"ankara_diamond", accent)
			_add_mesh(head, fan_crest, Vector3(0.02, 0.335, -0.065), Vector3(-24.0, 0.0, -8.0))

		&"headtie":
			# Neat everyday wrapped headtie with a soft side knot.
			var tie_mat := _make_mat(color, 0.84, &"ankara_diamond", accent)
			var wrap := CylinderMesh.new()
			wrap.top_radius = 0.145
			wrap.bottom_radius = 0.138
			wrap.height = 0.11
			wrap.material = tie_mat
			_add_mesh(head, wrap, Vector3(0.0, 0.21, -0.01), Vector3(-12.0, 0.0, 0.0))

			var crown := SphereMesh.new()
			crown.radius = 0.142
			crown.height = 0.16
			crown.material = tie_mat
			_add_mesh(head, crown, Vector3(0.0, 0.225, -0.02), Vector3(-10.0, 0.0, 0.0))

			var knot := SphereMesh.new()
			knot.radius = 0.055
			knot.height = 0.09
			knot.material = tie_mat
			_add_mesh(head, knot, Vector3(0.11, 0.245, 0.045), Vector3(0.0, 0.0, -25.0))

		&"cap":
			# Everyday street / conductor brimmed cap.
			var cap_mat := _make_mat(color, 0.86)
			var dome := SphereMesh.new()
			dome.radius = 0.138
			dome.height = 0.15
			dome.material = cap_mat
			_add_mesh(head, dome, Vector3(0.0, 0.215, -0.005))

			var brim := BoxMesh.new()
			brim.size = Vector3(0.19, 0.018, 0.14)
			brim.material = _make_mat(color.darkened(0.18), 0.85)
			_add_mesh(head, brim, Vector3(0.0, 0.188, 0.125), Vector3(8.0, 0.0, 0.0))


static func _build_eyewear(head: Node3D, eyewear: StringName) -> void:
	if eyewear == &"none" or eyewear == &"":
		return
	var is_shades := (eyewear == &"sunglasses")
	var frame_mat := _make_mat(Color(0.07, 0.07, 0.08, 1.0), 0.35)
	var lens_mat := StandardMaterial3D.new()
	if is_shades:
		lens_mat.albedo_color = Color(0.06, 0.07, 0.09, 0.94)
		lens_mat.roughness = 0.15
		lens_mat.metallic = 0.35
	else:
		lens_mat.albedo_color = Color(0.75, 0.85, 0.9, 0.28)
		lens_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lens_mat.roughness = 0.1

	var lens_mesh := BoxMesh.new()
	lens_mesh.size = Vector3(0.072, 0.042 if is_shades else 0.036, 0.012)
	lens_mesh.material = lens_mat
	_add_mesh(head, lens_mesh, Vector3(-0.048, 0.125, 0.122))
	_add_mesh(head, lens_mesh, Vector3(0.048, 0.125, 0.122))

	var bridge := BoxMesh.new()
	bridge.size = Vector3(0.18, 0.010, 0.014)
	bridge.material = frame_mat
	_add_mesh(head, bridge, Vector3(0.0, 0.138, 0.124))

	var temple := BoxMesh.new()
	temple.size = Vector3(0.010, 0.010, 0.14)
	temple.material = frame_mat
	_add_mesh(head, temple, Vector3(-0.092, 0.132, 0.055))
	_add_mesh(head, temple, Vector3(0.092, 0.132, 0.055))


static func _build_body_accessory(chest: Node3D, body_accessory: StringName, accent_color: Color) -> void:
	match body_accessory:
		&"lanyard":
			# Official / organiser lanyard strap + white ID badge on front of chest.
			var strap_mat := _make_mat(accent_color, 0.78)
			var strap := BoxMesh.new()
			strap.size = Vector3(0.024, 0.20, 0.016)
			strap.material = strap_mat
			_add_mesh(chest, strap, Vector3(-0.042, 0.09, 0.125), Vector3(0.0, 0.0, 14.0))
			_add_mesh(chest, strap, Vector3(0.042, 0.09, 0.125), Vector3(0.0, 0.0, -14.0))

			var card := BoxMesh.new()
			card.size = Vector3(0.085, 0.11, 0.012)
			card.material = _make_mat(Color(0.95, 0.96, 0.94, 1.0), 0.5)
			_add_mesh(chest, card, Vector3(0.0, -0.02, 0.136))

			var stripe := BoxMesh.new()
			stripe.size = Vector3(0.086, 0.026, 0.014)
			stripe.material = strap_mat
			_add_mesh(chest, stripe, Vector3(0.0, 0.018, 0.137))

		&"pouch":
			# Conductor diagonal strap + compact leather fare pouch.
			var leather := _make_mat(Color(0.14, 0.10, 0.07, 1.0), 0.72)
			var strap := BoxMesh.new()
			strap.size = Vector3(0.032, 0.36, 0.018)
			strap.material = leather
			_add_mesh(chest, strap, Vector3(0.01, 0.01, 0.132), Vector3(0.0, 0.0, -34.0))

			var bag := BoxMesh.new()
			bag.size = Vector3(0.14, 0.13, 0.065)
			bag.material = leather
			_add_mesh(chest, bag, Vector3(-0.12, -0.14, 0.125), Vector3(0.0, 18.0, 0.0))
