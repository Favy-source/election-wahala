class_name NigerianCityKit
extends RefCounted
## Reusable Modular 3D Nigerian City Asset Kit for all 36 States + FCT Abuja.
##
## Builds Iris-Xe-friendly, richly detailed Nigerian urban architecture using
## cached triplanar EnvironmentTextures: skyscrapers, multi-storey commercial
## plazas, bustling market kiosks & umbrellas, roundabouts, palm/shade trees,
## streetlights, overhead billboards, and multi-unit polling canopies.

const EnvTex := preload("res://scripts/world/environment_textures.gd")
const TargetScript := preload("res://scripts/interaction/interaction_target.gd")


static func spawn_skyscraper(
	parent: Node3D,
	pos: Vector3,
	width: float,
	depth: float,
	floors: int,
	glass_color: Color,
	frame_color: Color,
	sign_text: String = ""
) -> StaticBody3D:
	var height := float(maxi(5, floors)) * 2.6
	var body := StaticBody3D.new()
	body.position = Vector3(pos.x, height * 0.5, pos.z)
	parent.add_child(body)

	var col := CollisionShape3D.new()
	var cshape := BoxShape3D.new()
	cshape.size = Vector3(width, height, depth)
	col.shape = cshape
	body.add_child(col)

	# Core structural concrete frame
	var core := MeshInstance3D.new()
	var core_mesh := BoxMesh.new()
	core_mesh.size = Vector3(width, height, depth)
	var frame_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(frame_mat, &"plaster", frame_color, 0.25)
	frame_mat.roughness = 0.85
	core_mesh.material = frame_mat
	core.mesh = core_mesh
	body.add_child(core)

	# Curtain-wall reflective glass bands slightly proud of the core
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = glass_color
	glass_mat.metallic = 0.35
	glass_mat.roughness = 0.22
	var band_count := mini(floors, 12)
	for f: int in range(1, band_count):
		var y_off := -height * 0.5 + float(f) * (height / float(band_count + 1)) + 1.1
		var band := MeshInstance3D.new()
		var bmesh := BoxMesh.new()
		bmesh.size = Vector3(width + 0.14, 1.15, depth + 0.14)
		bmesh.material = glass_mat
		band.mesh = bmesh
		band.position = Vector3(0.0, y_off, 0.0)
		body.add_child(band)

	# Ground-floor lobby entrance canopy
	var lobby := MeshInstance3D.new()
	var lmesh := BoxMesh.new()
	lmesh.size = Vector3(width * 0.52, 0.24, depth + 1.6)
	var lobby_mat := StandardMaterial3D.new()
	lobby_mat.albedo_color = Color(0.14, 0.18, 0.22, 1.0)
	lobby_mat.roughness = 0.65
	lmesh.material = lobby_mat
	lobby.mesh = lmesh
	lobby.position = Vector3(0.0, -height * 0.5 + 3.2, 0.0)
	body.add_child(lobby)

	# Rooftop penthouse & comms spire with red beacon
	var crown := MeshInstance3D.new()
	var crown_mesh := BoxMesh.new()
	crown_mesh.size = Vector3(width * 0.55, 2.2, depth * 0.55)
	crown_mesh.material = frame_mat
	crown.mesh = crown_mesh
	crown.position = Vector3(0.0, height * 0.5 + 1.1, 0.0)
	body.add_child(crown)

	var mast := MeshInstance3D.new()
	var mast_mesh := CylinderMesh.new()
	mast_mesh.top_radius = 0.08
	mast_mesh.bottom_radius = 0.16
	mast_mesh.height = 5.5
	mast_mesh.material = lobby_mat
	mast.mesh = mast_mesh
	mast.position = Vector3(0.0, height * 0.5 + 4.8, 0.0)
	body.add_child(mast)

	var beacon := MeshInstance3D.new()
	var beacon_mesh := SphereMesh.new()
	beacon_mesh.radius = 0.26
	beacon_mesh.height = 0.52
	var beacon_mat := StandardMaterial3D.new()
	beacon_mat.albedo_color = Color(0.98, 0.24, 0.18, 1.0)
	beacon_mat.emission_enabled = true
	beacon_mat.emission = Color(0.98, 0.24, 0.18, 1.0)
	beacon_mat.emission_energy_multiplier = 2.2
	beacon_mesh.material = beacon_mat
	beacon.mesh = beacon_mesh
	beacon.position = Vector3(0.0, height * 0.5 + 7.6, 0.0)
	body.add_child(beacon)

	if not sign_text.is_empty():
		for side: Array in [[Vector3(0.0, height * 0.5 - 1.4, depth * 0.5 + 0.12), 0.0], [Vector3(width * 0.5 + 0.12, height * 0.5 - 1.4, 0.0), PI * 0.5]]:
			var lbl := Label3D.new()
			lbl.position = side[0]
			lbl.rotation.y = float(side[1])
			lbl.text = sign_text
			lbl.font_size = 44
			lbl.outline_size = 8
			lbl.pixel_size = 0.011
			lbl.shaded = false
			lbl.modulate = Color(0.98, 0.92, 0.62, 1.0)
			body.add_child(lbl)

	return body


static func spawn_commercial_plaza(
	parent: Node3D,
	pos: Vector3,
	rot_y: float,
	width: float,
	depth: float,
	floors: int,
	wall_color: Color,
	sign_text: String,
	accent_color: Color = Color(0.14, 0.44, 0.30, 1.0)
) -> StaticBody3D:
	var height := float(maxi(2, floors)) * 3.1
	var body := StaticBody3D.new()
	body.position = Vector3(pos.x, height * 0.5, pos.z)
	body.rotation.y = rot_y
	parent.add_child(body)

	var col := CollisionShape3D.new()
	var cshape := BoxShape3D.new()
	cshape.size = Vector3(width, height, depth)
	col.shape = cshape
	body.add_child(col)

	var wall_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(wall_mat, &"plaster", wall_color, 0.35)
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(width, height, depth)
	box.material = wall_mat
	mesh_inst.mesh = box
	body.add_child(mesh_inst)

	# Corrugated zinc overhang above ground-floor shops
	var awning := MeshInstance3D.new()
	var amesh := BoxMesh.new()
	amesh.size = Vector3(width + 0.2, 0.12, 1.8)
	var zmat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(zmat, &"zinc_roof", Color(0.48, 0.51, 0.54, 1.0), 0.75)
	amesh.material = zmat
	awning.mesh = amesh
	awning.position = Vector3(0.0, -height * 0.5 + 3.0, depth * 0.5 + 0.85)
	awning.rotation.x = 0.14
	body.add_child(awning)

	# Ground-floor dark shutters/windows
	var shutter_mat := StandardMaterial3D.new()
	shutter_mat.albedo_color = Color(0.16, 0.22, 0.26, 1.0)
	shutter_mat.roughness = 0.75
	var bay_count := maxi(2, int(width / 3.4))
	for i: int in range(bay_count):
		var bx := -width * 0.5 + (float(i) + 0.5) * (width / float(bay_count))
		var sh := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(1.6, 2.2, 0.12)
		sm.material = shutter_mat
		sh.mesh = sm
		sh.position = Vector3(bx, -height * 0.5 + 1.15, depth * 0.5 + 0.04)
		body.add_child(sh)

		# Upper floor windows
		for f: int in range(1, floors):
			var win := MeshInstance3D.new()
			var wm := BoxMesh.new()
			wm.size = Vector3(1.5, 1.15, 0.12)
			wm.material = shutter_mat
			win.mesh = wm
			win.position = Vector3(bx, -height * 0.5 + float(f) * 3.1 + 1.4, depth * 0.5 + 0.04)
			body.add_child(win)

	# Bold Nigerian signboard strip
	var fascia := MeshInstance3D.new()
	var fmesh := BoxMesh.new()
	fmesh.size = Vector3(width * 0.86, 0.85, 0.14)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = accent_color
	fmat.roughness = 0.82
	fmesh.material = fmat
	fascia.mesh = fmesh
	fascia.position = Vector3(0.0, -height * 0.5 + 3.55, depth * 0.5 + 0.08)
	body.add_child(fascia)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, -height * 0.5 + 3.55, depth * 0.5 + 0.18)
	lbl.text = sign_text
	lbl.font_size = 34
	lbl.outline_size = 6
	lbl.pixel_size = 0.0065
	lbl.shaded = false
	body.add_child(lbl)

	return body


static func spawn_market_kiosk(
	parent: Node3D,
	pos: Vector3,
	rot_y: float,
	umbrella_color: Color,
	sign_text: String,
	has_cooler: bool = true
) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	# Timber kiosk counter with collision
	var counter := StaticBody3D.new()
	counter.position = Vector3(0.0, 0.45, 0.0)
	root.add_child(counter)

	var col := CollisionShape3D.new()
	var cs := BoxShape3D.new()
	cs.size = Vector3(2.6, 0.9, 1.3)
	col.shape = cs
	counter.add_child(col)

	var wood_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(wood_mat, &"wood", Color(0.46, 0.31, 0.18, 1.0), 0.7)
	var cmesh := MeshInstance3D.new()
	var cbox := BoxMesh.new()
	cbox.size = Vector3(2.6, 0.9, 1.3)
	cbox.material = wood_mat
	cmesh.mesh = cbox
	counter.add_child(cmesh)

	# 4 corner timber poles holding colourful canopy/umbrella roof
	for px: float in [-1.2, 1.2]:
		for pz: float in [-0.55, 0.55]:
			var pole := MeshInstance3D.new()
			var pm := BoxMesh.new()
			pm.size = Vector3(0.1, 2.35, 0.1)
			pm.material = wood_mat
			pole.mesh = pm
			pole.position = Vector3(px, 1.18, pz)
			root.add_child(pole)

	var roof := MeshInstance3D.new()
	var rmesh := BoxMesh.new()
	rmesh.size = Vector3(3.1, 0.12, 2.2)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = umbrella_color
	rmat.roughness = 0.85
	rmesh.material = rmat
	roof.mesh = rmesh
	roof.position = Vector3(0.0, 2.42, 0.1)
	roof.rotation.x = 0.12
	root.add_child(roof)

	# Goods crates on counter
	for i: int in range(3):
		var crate := MeshInstance3D.new()
		var crm := BoxMesh.new()
		crm.size = Vector3(0.42, 0.28, 0.36)
		var crmat := StandardMaterial3D.new()
		crmat.albedo_color = [Color(0.86, 0.28, 0.22, 1.0), Color(0.92, 0.74, 0.20, 1.0), Color(0.22, 0.56, 0.34, 1.0)][i]
		crm.material = crmat
		crate.mesh = crm
		crate.position = Vector3(-0.7 + float(i) * 0.65, 1.04, 0.05)
		root.add_child(crate)

	if has_cooler:
		var cooler := MeshInstance3D.new()
		var klm := BoxMesh.new()
		klm.size = Vector3(0.55, 0.44, 0.40)
		var klmat := StandardMaterial3D.new()
		klmat.albedo_color = Color(0.16, 0.44, 0.76, 1.0)
		klm.material = klmat
		cooler.mesh = klm
		cooler.position = Vector3(1.65, 0.22, 0.2)
		root.add_child(cooler)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 2.75, 1.15)
	lbl.text = sign_text
	lbl.font_size = 24
	lbl.outline_size = 5
	lbl.pixel_size = 0.0046
	lbl.shaded = false
	root.add_child(lbl)

	return root


static func spawn_roundabout(parent: Node3D, pos: Vector3, radius: float, monument_label: String) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)

	# Raised concrete curb ring
	var island := StaticBody3D.new()
	root.add_child(island)
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = radius
	cs.height = 0.55
	col.shape = cs
	col.position = Vector3(0.0, 0.27, 0.0)
	island.add_child(col)

	var curb := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius + 0.25
	cm.height = 0.38
	var curb_mat := StandardMaterial3D.new()
	curb_mat.albedo_color = Color(0.76, 0.75, 0.70, 1.0)
	cm.material = curb_mat
	curb.mesh = cm
	curb.position = Vector3(0.0, 0.19, 0.0)
	root.add_child(curb)

	var lawn := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = radius - 0.35
	lm.bottom_radius = radius - 0.35
	lm.height = 0.44
	var lawn_mat := StandardMaterial3D.new()
	lawn_mat.albedo_color = Color(0.22, 0.46, 0.24, 1.0)
	lm.material = lawn_mat
	lawn.mesh = lm
	lawn.position = Vector3(0.0, 0.22, 0.0)
	root.add_child(lawn)

	# Central Lagos / State Heritage Obelisk Monument
	var ped := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(2.4, 2.2, 2.4)
	pm.material = curb_mat
	ped.mesh = pm
	ped.position = Vector3(0.0, 1.4, 0.0)
	root.add_child(ped)

	var spire := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.25
	sm.bottom_radius = 0.85
	sm.height = 5.2
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.86, 0.68, 0.24, 1.0)
	gold_mat.metallic = 0.35
	gold_mat.roughness = 0.35
	sm.material = gold_mat
	spire.mesh = sm
	spire.position = Vector3(0.0, 5.0, 0.0)
	root.add_child(spire)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 8.2, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.text = monument_label
	lbl.font_size = 38
	lbl.outline_size = 8
	lbl.pixel_size = 0.008
	lbl.shaded = false
	lbl.modulate = Color(0.98, 0.90, 0.56, 1.0)
	root.add_child(lbl)

	return root


static func spawn_tree(parent: Node3D, pos: Vector3, is_palm: bool = true) -> Node3D:
	var t := Node3D.new()
	t.position = pos
	parent.add_child(t)

	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.32, 0.24, 0.16, 1.0)
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color(0.18, 0.44, 0.22, 1.0) if is_palm else Color(0.24, 0.40, 0.20, 1.0)

	var trunk := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.18 if is_palm else 0.26
	tm.bottom_radius = 0.28 if is_palm else 0.36
	tm.height = 5.4 if is_palm else 3.2
	tm.material = bark
	trunk.mesh = tm
	trunk.position = Vector3(0.0, tm.height * 0.5, 0.0)
	t.add_child(trunk)

	if is_palm:
		for i: int in range(6):
			var frond := MeshInstance3D.new()
			var fm := BoxMesh.new()
			fm.size = Vector3(0.42, 0.08, 2.4)
			fm.material = leaf
			frond.mesh = fm
			var ang := float(i) * TAU / 6.0
			frond.position = Vector3(sin(ang) * 1.05, 5.2, cos(ang) * 1.05)
			frond.rotation = Vector3(0.32, ang, 0.0)
			t.add_child(frond)
	else:
		var crown := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 2.1
		cm.height = 3.0
		cm.material = leaf
		crown.mesh = cm
		crown.position = Vector3(0.0, 4.1, 0.0)
		t.add_child(crown)
	return t


static func spawn_street_lamp(parent: Node3D, pos: Vector3) -> Node3D:
	var lamp := Node3D.new()
	lamp.position = pos
	parent.add_child(lamp)

	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.22, 0.25, 0.28, 1.0)
	metal.metallic = 0.4

	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.07
	pm.bottom_radius = 0.11
	pm.height = 6.2
	pm.material = metal
	pole.mesh = pm
	pole.position = Vector3(0.0, 3.1, 0.0)
	lamp.add_child(pole)

	var bulb := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.65, 0.14, 0.35)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(1.0, 0.94, 0.74, 1.0)
	bmat.emission_enabled = true
	bmat.emission = Color(1.0, 0.92, 0.68, 1.0)
	bmat.emission_energy_multiplier = 1.6
	bm.material = bmat
	bulb.mesh = bm
	bulb.position = Vector3(0.35, 6.15, 0.0)
	lamp.add_child(bulb)
	return lamp


static func spawn_billboard(parent: Node3D, pos: Vector3, rot_y: float, bg_color: Color, text: String) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.20, 0.22, 0.24, 1.0)
	var leg := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.22
	lm.bottom_radius = 0.28
	lm.height = 5.4
	lm.material = metal
	leg.mesh = lm
	leg.position = Vector3(0.0, 2.7, 0.0)
	root.add_child(leg)

	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(5.6, 2.4, 0.22)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = bg_color
	bm.material = bmat
	board.mesh = bm
	board.position = Vector3(0.0, 6.2, 0.0)
	root.add_child(board)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 6.2, 0.14)
	lbl.text = text
	lbl.font_size = 38
	lbl.outline_size = 7
	lbl.pixel_size = 0.008
	lbl.shaded = false
	lbl.modulate = Color(0.98, 0.96, 0.88, 1.0)
	root.add_child(lbl)
	return root


static func spawn_polling_venue_canopy(
	parent: Node3D,
	pos: Vector3,
	rot_y: float,
	unit_code: String,
	unit_title: String,
	conversation_id: StringName
) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	# Concrete pad
	var pad := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(9.5, 0.12, 7.5)
	var pmat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(pmat, &"tile_floor", Color(0.72, 0.70, 0.65, 1.0), 0.5)
	pm.material = pmat
	pad.mesh = pm
	pad.position = Vector3(0.0, 0.06, 0.0)
	root.add_child(pad)

	# Green civic canopy poles + roof
	var green_mat := StandardMaterial3D.new()
	green_mat.albedo_color = Color(0.12, 0.44, 0.28, 1.0)
	for px: float in [-4.2, 4.2]:
		for pz: float in [-3.1, 3.1]:
			var pole := MeshInstance3D.new()
			var plm := BoxMesh.new()
			plm.size = Vector3(0.18, 3.2, 0.18)
			plm.material = green_mat
			pole.mesh = plm
			pole.position = Vector3(px, 1.6, pz)
			root.add_child(pole)

	var roof := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(9.4, 0.16, 7.0)
	rm.material = green_mat
	roof.mesh = rm
	roof.position = Vector3(0.0, 3.28, 0.0)
	root.add_child(roof)

	# White fascia banner
	var banner := MeshInstance3D.new()
	var bnm := BoxMesh.new()
	bnm.size = Vector3(8.4, 0.72, 0.1)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.95, 0.96, 0.94, 1.0)
	bnm.material = wmat
	banner.mesh = bnm
	banner.position = Vector3(0.0, 2.9, 3.45)
	root.add_child(banner)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 2.9, 3.54)
	lbl.text = "%s — %s" % [unit_code, unit_title]
	lbl.font_size = 34
	lbl.outline_size = 6
	lbl.pixel_size = 0.0068
	lbl.shaded = false
	lbl.modulate = Color(0.10, 0.34, 0.22, 1.0)
	root.add_child(lbl)

	# Presiding desk & ballot box
	var desk := StaticBody3D.new()
	desk.position = Vector3(0.0, 0.42, -0.6)
	root.add_child(desk)
	var dcol := CollisionShape3D.new()
	var dcs := BoxShape3D.new()
	dcs.size = Vector3(3.4, 0.84, 1.0)
	dcol.shape = dcs
	desk.add_child(dcol)
	var dmesh := MeshInstance3D.new()
	var dbox := BoxMesh.new()
	dbox.size = Vector3(3.4, 0.84, 1.0)
	var wood_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(wood_mat, &"wood", Color(0.42, 0.28, 0.16, 1.0), 0.7)
	dbox.material = wood_mat
	dmesh.mesh = dbox
	desk.add_child(dmesh)

	var bbox := MeshInstance3D.new()
	var bbm := BoxMesh.new()
	bbm.size = Vector3(0.68, 0.74, 0.68)
	bbm.material = wmat
	bbox.mesh = bbm
	bbox.position = Vector3(2.8, 0.45, 0.4)
	root.add_child(bbox)

	var target := TargetScript.new()
	target.name = "PollingVenueTarget"
	target.target_id = StringName(unit_code.to_lower().replace(" ", "_"))
	target.conversation_id = conversation_id
	target.display_name = "%s (%s)" % [unit_code, unit_title]
	target.interaction_offset = Vector3(0.0, 1.2, 0.8)
	root.add_child(target)

	return root


static func spawn_rock_monolith(
	parent: Node3D,
	pos: Vector3,
	width: float,
	height: float,
	depth: float,
	rock_color: Color = Color(0.46, 0.37, 0.31, 1.0),
	label_text: String = ""
) -> Node3D:
	var root := Node3D.new()
	root.name = "RockMonolith"
	root.position = pos
	parent.add_child(root)

	var rock_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(rock_mat, &"plaster", rock_color, 0.08)
	rock_mat.roughness = 0.94

	var dark_rock_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(dark_rock_mat, &"plaster", rock_color.darkened(0.22), 0.10)
	dark_rock_mat.roughness = 0.96

	# Layered granite inselberg lobes for dramatic silhouette (e.g. Aso Rock, Zuma Rock, Olumo)
	var lobes: Array[Array] = [
		[Vector3(0.0, height * 0.42, 0.0), Vector3(width * 0.56, height * 0.86, depth * 0.52), rock_mat],
		[Vector3(-width * 0.28, height * 0.30, depth * 0.08), Vector3(width * 0.44, height * 0.62, depth * 0.44), dark_rock_mat],
		[Vector3(width * 0.30, height * 0.28, -depth * 0.06), Vector3(width * 0.42, height * 0.56, depth * 0.42), dark_rock_mat],
		[Vector3(-width * 0.08, height * 0.62, -depth * 0.06), Vector3(width * 0.32, height * 0.44, depth * 0.30), rock_mat],
		[Vector3(width * 0.14, height * 0.54, depth * 0.06), Vector3(width * 0.26, height * 0.38, depth * 0.28), rock_mat],
	]
	for lobe: Array in lobes:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 16
		sm.rings = 8
		sm.material = lobe[2]
		mi.mesh = sm
		mi.position = lobe[0]
		mi.scale = lobe[1]
		root.add_child(mi)

	# Lush savannah base ridge at the foot of the granite rock
	var base := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = width * 0.48
	bm.bottom_radius = width * 0.62
	bm.height = height * 0.14
	var grass_mat := StandardMaterial3D.new()
	grass_mat.albedo_color = Color(0.22, 0.40, 0.20, 1.0)
	grass_mat.roughness = 0.92
	bm.material = grass_mat
	base.mesh = bm
	base.position = Vector3(0.0, height * 0.06, 0.0)
	root.add_child(base)

	if not label_text.is_empty():
		var lbl := Label3D.new()
		lbl.position = Vector3(0.0, height * 0.94, depth * 0.22)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.text = label_text
		lbl.font_size = 56
		lbl.outline_size = 10
		lbl.pixel_size = 0.022
		lbl.shaded = false
		lbl.modulate = Color(0.98, 0.92, 0.68, 1.0)
		root.add_child(lbl)

	return root


static func spawn_monument_arch(
	parent: Node3D,
	pos: Vector3,
	rot_y: float,
	span_width: float,
	arch_height: float,
	primary_color: Color,
	accent_color: Color,
	sign_text: String
) -> Node3D:
	var root := Node3D.new()
	root.name = "MonumentArch"
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	var body := StaticBody3D.new()
	root.add_child(body)

	var pier_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(pier_mat, &"plaster", primary_color, 0.30)
	pier_mat.roughness = 0.78

	var accent_mat := StandardMaterial3D.new()
	accent_mat.albedo_color = accent_color
	accent_mat.roughness = 0.65

	var white_mat := StandardMaterial3D.new()
	white_mat.albedo_color = Color(0.95, 0.96, 0.94, 1.0)
	white_mat.roughness = 0.72

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.90, 0.74, 0.26, 1.0)
	gold_mat.metallic = 0.40
	gold_mat.roughness = 0.32

	var pier_w := 2.4
	var pier_d := 2.6
	var half_span := span_width * 0.5

	# Twin monumental piers with solid collision (roadway passes cleanly between them)
	for side_sign: float in [-1.0, 1.0]:
		var px := side_sign * half_span
		var pcol := CollisionShape3D.new()
		var pcs := BoxShape3D.new()
		pcs.size = Vector3(pier_w, arch_height, pier_d)
		pcol.shape = pcs
		pcol.position = Vector3(px, arch_height * 0.5, 0.0)
		body.add_child(pcol)

		var pier := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(pier_w, arch_height, pier_d)
		pm.material = pier_mat
		pier.mesh = pm
		pier.position = Vector3(px, arch_height * 0.5, 0.0)
		root.add_child(pier)

		# Vertical green civic accent rib on each pier
		var rib := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(0.45, arch_height + 0.6, pier_d + 0.22)
		rm.material = accent_mat
		rib.mesh = rm
		rib.position = Vector3(px, arch_height * 0.5 + 0.3, 0.0)
		root.add_child(rib)

		# Decorative finial atop each pier
		var fin := MeshInstance3D.new()
		var fm := SphereMesh.new()
		fm.radius = 0.65
		fm.height = 1.3
		fm.material = gold_mat
		fin.mesh = fm
		fin.position = Vector3(px, arch_height + 1.0, 0.0)
		root.add_child(fin)

	# Overhead spanning arch lintel + Nigerian green-white-green civic crest
	var lintel := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(span_width + pier_w + 1.2, 2.2, pier_d * 0.92)
	lm.material = pier_mat
	lintel.mesh = lm
	lintel.position = Vector3(0.0, arch_height - 0.9, 0.0)
	root.add_child(lintel)

	var stripe_w := (span_width + pier_w + 1.4) / 3.0
	for i: int in range(3):
		var stripe := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(stripe_w, 0.42, pier_d * 0.98)
		sm.material = accent_mat if i != 1 else white_mat
		stripe.mesh = sm
		stripe.position = Vector3((float(i) - 1.0) * stripe_w, arch_height + 0.42, 0.0)
		root.add_child(stripe)

	# Double-sided gateway fascia banner + crisp signage
	var fascia_mat := StandardMaterial3D.new()
	fascia_mat.albedo_color = accent_color.darkened(0.28)
	fascia_mat.roughness = 0.72
	for face_spec: Array in [[Vector3(0.0, arch_height - 0.9, pier_d * 0.48 + 0.08), 0.0, 1.0], [Vector3(0.0, arch_height - 0.9, -pier_d * 0.48 - 0.08), PI, -1.0]]:
		var fbanner := MeshInstance3D.new()
		var fbm := BoxMesh.new()
		fbm.size = Vector3(span_width * 0.88, 1.35, 0.08)
		fbm.material = fascia_mat
		fbanner.mesh = fbm
		fbanner.position = Vector3(0.0, arch_height - 0.9, float(face_spec[2]) * (pier_d * 0.48 + 0.04))
		root.add_child(fbanner)

		var lbl := Label3D.new()
		lbl.position = Vector3(0.0, arch_height - 0.9, float(face_spec[2]) * (pier_d * 0.48 + 0.14))
		lbl.rotation.y = float(face_spec[1])
		lbl.text = sign_text
		lbl.font_size = 44
		lbl.outline_size = 8
		lbl.pixel_size = 0.010
		lbl.shaded = false
		lbl.modulate = Color(0.98, 0.94, 0.72, 1.0)
		root.add_child(lbl)

	return root


static func spawn_civic_pavilion(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	title_text: String,
	accent_color: Color = Color(0.09, 0.46, 0.28, 1.0)
) -> Node3D:
	var root := Node3D.new()
	root.name = "CivicPavilion"
	root.position = pos
	parent.add_child(root)

	var island := StaticBody3D.new()
	root.add_child(island)
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = radius * 0.62
	cs.height = 1.6
	col.shape = cs
	col.position = Vector3(0.0, 0.8, 0.0)
	island.add_child(col)

	var stone_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(stone_mat, &"tile_floor", Color(0.84, 0.82, 0.76, 1.0), 0.45)

	var lawn_mat := StandardMaterial3D.new()
	lawn_mat.albedo_color = Color(0.18, 0.48, 0.24, 1.0)
	lawn_mat.roughness = 0.9

	var green_mat := StandardMaterial3D.new()
	green_mat.albedo_color = accent_color
	green_mat.roughness = 0.65

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.92, 0.76, 0.26, 1.0)
	gold_mat.metallic = 0.45
	gold_mat.roughness = 0.28

	# Outer landscaped ring & ceremonial marble plinth
	var outer_lawn := MeshInstance3D.new()
	var olm := CylinderMesh.new()
	olm.top_radius = radius
	olm.bottom_radius = radius + 0.35
	olm.height = 0.34
	olm.material = lawn_mat
	outer_lawn.mesh = olm
	outer_lawn.position = Vector3(0.0, 0.17, 0.0)
	root.add_child(outer_lawn)

	var plinth := MeshInstance3D.new()
	var plm := CylinderMesh.new()
	plm.top_radius = radius * 0.66
	plm.bottom_radius = radius * 0.74
	plm.height = 0.95
	plm.material = stone_mat
	plinth.mesh = plm
	plinth.position = Vector3(0.0, 0.56, 0.0)
	root.add_child(plinth)

	# 8 classical pavilion columns supporting a ceremonial ring & golden dome
	var col_ring_r := radius * 0.50
	for i: int in range(8):
		var ang := float(i) * TAU / 8.0
		var pillar := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.28
		pm.bottom_radius = 0.34
		pm.height = 4.6
		pm.material = stone_mat
		pillar.mesh = pm
		pillar.position = Vector3(cos(ang) * col_ring_r, 3.25, sin(ang) * col_ring_r)
		root.add_child(pillar)

	var cornice := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = col_ring_r + 0.65
	cm.bottom_radius = col_ring_r + 0.55
	cm.height = 0.72
	cm.material = green_mat
	cornice.mesh = cm
	cornice.position = Vector3(0.0, 5.75, 0.0)
	root.add_child(cornice)

	var dome := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = col_ring_r * 0.78
	dm.height = col_ring_r * 1.15
	dm.material = gold_mat
	dome.mesh = dm
	dome.position = Vector3(0.0, 6.25, 0.0)
	root.add_child(dome)

	var spire := MeshInstance3D.new()
	var spm := CylinderMesh.new()
	spm.top_radius = 0.08
	spm.bottom_radius = 0.26
	spm.height = 3.2
	spm.material = gold_mat
	spire.mesh = spm
	spire.position = Vector3(0.0, 6.25 + col_ring_r * 0.55 + 1.4, 0.0)
	root.add_child(spire)

	# 4 ceremonial green-white-green flagpoles around the square
	var white_mat := StandardMaterial3D.new()
	white_mat.albedo_color = Color(0.96, 0.96, 0.94, 1.0)
	for f_idx: int in range(4):
		var fang := float(f_idx) * PI * 0.5 + PI * 0.25
		var fx := cos(fang) * (radius * 0.84)
		var fz := sin(fang) * (radius * 0.84)
		var fpole := MeshInstance3D.new()
		var fpm := CylinderMesh.new()
		fpm.top_radius = 0.06
		fpm.bottom_radius = 0.09
		fpm.height = 6.2
		fpm.material = white_mat
		fpole.mesh = fpm
		fpole.position = Vector3(fx, 3.1, fz)
		root.add_child(fpole)

		var flag := MeshInstance3D.new()
		var flm := BoxMesh.new()
		flm.size = Vector3(1.5, 0.85, 0.06)
		flm.material = green_mat
		flag.mesh = flm
		flag.position = Vector3(fx + 0.78, 5.65, fz)
		root.add_child(flag)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 11.4, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.text = title_text
	lbl.font_size = 40
	lbl.outline_size = 8
	lbl.pixel_size = 0.0085
	lbl.shaded = false
	lbl.modulate = Color(0.98, 0.92, 0.58, 1.0)
	root.add_child(lbl)

	return root


static func spawn_transit_bus(
	parent: Node3D,
	pos: Vector3,
	rot_y: float,
	body_color: Color = Color(0.12, 0.52, 0.30, 1.0),
	stripe_color: Color = Color(0.96, 0.96, 0.94, 1.0),
	route_label: String = "ABUJA - LAGOS EXPRESS"
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = rot_y
	parent.add_child(body)

	var col := CollisionShape3D.new()
	var cs := BoxShape3D.new()
	cs.size = Vector3(2.6, 2.9, 8.6)
	col.shape = cs
	col.position = Vector3(0.0, 1.65, 0.0)
	body.add_child(col)

	var paint_mat := StandardMaterial3D.new()
	paint_mat.albedo_color = body_color
	paint_mat.roughness = 0.42
	paint_mat.metallic = 0.15

	var stripe_mat := StandardMaterial3D.new()
	stripe_mat.albedo_color = stripe_color
	stripe_mat.roughness = 0.45

	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.10, 0.16, 0.22, 1.0)
	glass_mat.metallic = 0.35
	glass_mat.roughness = 0.18

	var tire_mat := StandardMaterial3D.new()
	tire_mat.albedo_color = Color(0.12, 0.12, 0.13, 1.0)
	tire_mat.roughness = 0.92

	# Lower hull + upper white livery band
	var hull := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(2.5, 1.45, 8.5)
	hm.material = paint_mat
	hull.mesh = hm
	hull.position = Vector3(0.0, 1.15, 0.0)
	body.add_child(hull)

	var upper := MeshInstance3D.new()
	var um := BoxMesh.new()
	um.size = Vector3(2.48, 1.25, 8.4)
	um.material = stripe_mat
	upper.mesh = um
	upper.position = Vector3(0.0, 2.48, 0.0)
	body.add_child(upper)

	# Tinted panoramic window wrap
	var win := MeshInstance3D.new()
	var wm := BoxMesh.new()
	wm.size = Vector3(2.54, 0.82, 7.6)
	wm.material = glass_mat
	win.mesh = wm
	win.position = Vector3(0.0, 2.38, 0.1)
	body.add_child(win)

	# Roof AC pod
	var ac := MeshInstance3D.new()
	var acm := BoxMesh.new()
	acm.size = Vector3(1.5, 0.32, 3.2)
	acm.material = stripe_mat
	ac.mesh = acm
	ac.position = Vector3(0.0, 3.24, -0.4)
	body.add_child(ac)

	# 4 wheels
	for wx: float in [-1.22, 1.22]:
		for wz: float in [-2.6, 2.5]:
			var wheel := MeshInstance3D.new()
			var whm := CylinderMesh.new()
			whm.top_radius = 0.48
			whm.bottom_radius = 0.48
			whm.height = 0.34
			whm.material = tire_mat
			wheel.mesh = whm
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(wx, 0.48, wz)
			body.add_child(wheel)

	# Side & front route boards
	for side_spec: Array in [[Vector3(1.30, 1.42, 0.0), PI * 0.5], [Vector3(-1.30, 1.42, 0.0), -PI * 0.5], [Vector3(0.0, 2.86, 4.26), 0.0]]:
		var lbl := Label3D.new()
		lbl.position = side_spec[0]
		lbl.rotation.y = float(side_spec[1])
		lbl.text = route_label
		lbl.font_size = 24
		lbl.outline_size = 5
		lbl.pixel_size = 0.0052
		lbl.shaded = false
		lbl.modulate = Color(0.98, 0.94, 0.74, 1.0)
		body.add_child(lbl)

	return body


static func spawn_heritage_tower(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	title_text: String,
	primary_color: Color = Color(0.76, 0.22, 0.18, 1.0),
	accent_color: Color = Color(0.92, 0.74, 0.22, 1.0)
) -> Node3D:
	var root := Node3D.new()
	root.name = "HeritageTower"
	root.position = pos
	parent.add_child(root)

	var island := StaticBody3D.new()
	root.add_child(island)
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = radius * 0.65
	cs.height = 2.0
	col.shape = cs
	col.position = Vector3(0.0, 1.0, 0.0)
	island.add_child(col)

	var lawn_mat := StandardMaterial3D.new()
	lawn_mat.albedo_color = Color(0.18, 0.46, 0.22, 1.0)
	lawn_mat.roughness = 0.9

	var stone_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(stone_mat, &"tile_floor", Color(0.86, 0.82, 0.74, 1.0), 0.45)

	var prim_mat := StandardMaterial3D.new()
	prim_mat.albedo_color = primary_color
	prim_mat.roughness = 0.55

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = accent_color
	gold_mat.metallic = 0.48
	gold_mat.roughness = 0.28

	# Landscaped circular square + stepped stone base
	var lawn := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = radius
	lm.bottom_radius = radius + 0.35
	lm.height = 0.36
	lm.material = lawn_mat
	lawn.mesh = lm
	lawn.position = Vector3(0.0, 0.18, 0.0)
	root.add_child(lawn)

	for tier_i: int in range(3):
		var step := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		var r_step := radius * (0.62 - float(tier_i) * 0.12)
		sm.top_radius = r_step
		sm.bottom_radius = r_step + 0.25
		sm.height = 0.65
		sm.material = stone_mat if tier_i != 1 else prim_mat
		step.mesh = sm
		step.position = Vector3(0.0, 0.55 + float(tier_i) * 0.62, 0.0)
		root.add_child(step)

	# Iconic Umuahia-style fluted heritage tower shaft with concentric golden rings
	var shaft := MeshInstance3D.new()
	var shm := CylinderMesh.new()
	shm.top_radius = 1.05
	shm.bottom_radius = 1.85
	shm.height = 9.2
	shm.material = stone_mat
	shaft.mesh = shm
	shaft.position = Vector3(0.0, 6.4, 0.0)
	root.add_child(shaft)

	for ring_y: float in [3.8, 6.2, 8.6, 10.6]:
		var ring := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		var r_ring := lerpf(2.2, 1.45, (ring_y - 3.8) / 7.0)
		rm.top_radius = r_ring
		rm.bottom_radius = r_ring
		rm.height = 0.42
		rm.material = gold_mat if int(ring_y) % 2 == 0 else prim_mat
		ring.mesh = rm
		ring.position = Vector3(0.0, ring_y, 0.0)
		root.add_child(ring)

	# Glowing golden civic crown orb at top of the tower
	var orb := MeshInstance3D.new()
	var om := SphereMesh.new()
	om.radius = 1.15
	om.height = 2.3
	var glow_mat := StandardMaterial3D.new()
	glow_mat.albedo_color = accent_color
	glow_mat.metallic = 0.45
	glow_mat.roughness = 0.22
	glow_mat.emission_enabled = true
	glow_mat.emission = accent_color
	glow_mat.emission_energy_multiplier = 0.45
	om.material = glow_mat
	orb.mesh = om
	orb.position = Vector3(0.0, 12.1, 0.0)
	root.add_child(orb)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 14.3, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.text = title_text
	lbl.font_size = 42
	lbl.outline_size = 8
	lbl.pixel_size = 0.0088
	lbl.shaded = false
	lbl.modulate = Color(0.98, 0.92, 0.58, 1.0)
	root.add_child(lbl)

	return root


static func spawn_waterfront_promenade(
	parent: Node3D,
	pos: Vector3,
	length: float = 156.0,
	water_depth: float = 28.0,
	water_color: Color = Color(0.08, 0.36, 0.44, 1.0),
	sign_text: String = "GARDEN CITY WATERFRONT"
) -> Node3D:
	var root := Node3D.new()
	root.name = "WaterfrontPromenade"
	root.position = pos
	parent.add_child(root)

	# Concrete quay wall & tiled promenade deck
	var quay_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(quay_mat, &"tile_floor", Color(0.76, 0.74, 0.68, 1.0), 0.45)

	var deck := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(length, 0.45, 5.2)
	dm.material = quay_mat
	deck.mesh = dm
	deck.position = Vector3(0.0, 0.22, 2.6)
	root.add_child(deck)

	# Shimmering Niger Delta river/creek water surface
	var water_mat := StandardMaterial3D.new()
	water_mat.albedo_color = water_color
	water_mat.metallic = 0.25
	water_mat.roughness = 0.16

	var water := MeshInstance3D.new()
	var wm := BoxMesh.new()
	wm.size = Vector3(length + 24.0, 0.18, water_depth)
	wm.material = water_mat
	water.mesh = wm
	water.position = Vector3(0.0, 0.09, -water_depth * 0.5)
	root.add_child(water)

	# Teal quay safety rail + mooring bollards along the promenade
	var rail_mat := StandardMaterial3D.new()
	rail_mat.albedo_color = Color(0.10, 0.42, 0.46, 1.0)
	rail_mat.metallic = 0.35

	var rail := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(length, 0.14, 0.14)
	rm.material = rail_mat
	rail.mesh = rm
	rail.position = Vector3(0.0, 1.05, 0.15)
	root.add_child(rail)

	var post_step := 12.0
	var half_l := length * 0.5 - 4.0
	var px := -half_l
	while px <= half_l:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.12
		pm.bottom_radius = 0.16
		pm.height = 1.1
		pm.material = rail_mat
		post.mesh = pm
		post.position = Vector3(px, 0.55, 0.15)
		root.add_child(post)
		px += post_step

	# Two moored Niger Delta coastal ferry boats gently resting on the creek
	var hull_mat := StandardMaterial3D.new()
	hull_mat.albedo_color = Color(0.92, 0.92, 0.90, 1.0)
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.10, 0.48, 0.52, 1.0)
	for bx: float in [-24.0, 22.0]:
		var boat := Node3D.new()
		boat.position = Vector3(bx, 0.35, -5.2)
		boat.rotation.y = 0.12 if bx < 0.0 else -0.15
		root.add_child(boat)

		var hull := MeshInstance3D.new()
		var hm := BoxMesh.new()
		hm.size = Vector3(8.5, 1.1, 2.8)
		hm.material = hull_mat
		hull.mesh = hm
		hull.position = Vector3(0.0, 0.45, 0.0)
		boat.add_child(hull)

		var cabin := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(4.8, 1.25, 2.3)
		cm.material = trim_mat
		cabin.mesh = cm
		cabin.position = Vector3(-0.6, 1.55, 0.0)
		boat.add_child(cabin)

	if not sign_text.is_empty():
		var lbl := Label3D.new()
		lbl.position = Vector3(0.0, 4.2, -1.0)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.text = sign_text
		lbl.font_size = 44
		lbl.outline_size = 8
		lbl.pixel_size = 0.011
		lbl.shaded = false
		lbl.modulate = Color(0.82, 0.96, 0.96, 1.0)
		root.add_child(lbl)

	return root


static func spawn_sahel_city_gate(
	parent: Node3D,
	pos: Vector3,
	rot_y: float,
	span_width: float = 18.0,
	gate_height: float = 10.6,
	earthen_color: Color = Color(0.76, 0.54, 0.34, 1.0),
	accent_color: Color = Color(0.16, 0.24, 0.48, 1.0),
	sign_text: String = "KOFAR KANO  •  CENTRE OF COMMERCE"
) -> Node3D:
	var root := Node3D.new()
	root.name = "SahelCityGate"
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	var body := StaticBody3D.new()
	root.add_child(body)

	var mud_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(mud_mat, &"plaster", earthen_color, 0.24)
	mud_mat.roughness = 0.92

	var dark_mud_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(dark_mud_mat, &"plaster", earthen_color.darkened(0.18), 0.28)
	dark_mud_mat.roughness = 0.94

	var indigo_mat := StandardMaterial3D.new()
	indigo_mat.albedo_color = accent_color
	indigo_mat.roughness = 0.72

	var half_span := span_width * 0.5
	var pier_w := 3.4
	var pier_d := 3.2

	# Twin battered mud-plaster Hausa bastion towers with stepped plinths & zankwaye horn pinnacles
	for side_sign: float in [-1.0, 1.0]:
		var px := side_sign * half_span
		var pcol := CollisionShape3D.new()
		var pcs := BoxShape3D.new()
		pcs.size = Vector3(pier_w, gate_height, pier_d)
		pcol.shape = pcs
		pcol.position = Vector3(px, gate_height * 0.5, 0.0)
		body.add_child(pcol)

		var lower := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(pier_w + 0.6, gate_height * 0.45, pier_d + 0.6)
		lm.material = dark_mud_mat
		lower.mesh = lm
		lower.position = Vector3(px, gate_height * 0.225, 0.0)
		root.add_child(lower)

		var upper := MeshInstance3D.new()
		var um := BoxMesh.new()
		um.size = Vector3(pier_w, gate_height * 0.62, pier_d)
		um.material = mud_mat
		upper.mesh = um
		upper.position = Vector3(px, gate_height * 0.72, 0.0)
		root.add_child(upper)

		# Iconic Hausa zankwaye earthen parapet horn pinnacles at each bastion corner
		for cx: float in [-1.25, 1.25]:
			for cz: float in [-1.15, 1.15]:
				var horn := MeshInstance3D.new()
				var hm := CylinderMesh.new()
				hm.top_radius = 0.08
				hm.bottom_radius = 0.36
				hm.height = 1.9
				hm.material = mud_mat
				horn.mesh = hm
				horn.position = Vector3(px + cx, gate_height + 1.15, cz)
				root.add_child(horn)

	# Heavy crenellated Sahel bridging parapet across the roadway
	var bridge := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(span_width + pier_w, 2.8, pier_d * 0.88)
	bm.material = mud_mat
	bridge.mesh = bm
	bridge.position = Vector3(0.0, gate_height - 1.1, 0.0)
	root.add_child(bridge)

	# Decorative crenellated battlements along the parapet roof
	var merlon_count := 7
	for i: int in range(merlon_count):
		var mx := lerpf(-half_span + 2.2, half_span - 2.2, float(i) / float(merlon_count - 1))
		var merlon := MeshInstance3D.new()
		var mm := CylinderMesh.new()
		mm.top_radius = 0.14
		mm.bottom_radius = 0.42
		mm.height = 1.25
		mm.material = dark_mud_mat
		merlon.mesh = mm
		merlon.position = Vector3(mx, gate_height + 0.85, 0.0)
		root.add_child(merlon)

	# Deep indigo fascia plaque + crisp golden lettering on both faces
	for face_spec: Array in [[0.0, 1.0], [PI, -1.0]]:
		var plaque := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(span_width * 0.84, 1.4, 0.10)
		pm.material = indigo_mat
		plaque.mesh = pm
		plaque.position = Vector3(0.0, gate_height - 1.1, float(face_spec[1]) * (pier_d * 0.44 + 0.06))
		root.add_child(plaque)

		var lbl := Label3D.new()
		lbl.position = Vector3(0.0, gate_height - 1.1, float(face_spec[1]) * (pier_d * 0.44 + 0.15))
		lbl.rotation.y = float(face_spec[0])
		lbl.text = sign_text
		lbl.font_size = 44
		lbl.outline_size = 8
		lbl.pixel_size = 0.010
		lbl.shaded = false
		lbl.modulate = Color(0.98, 0.90, 0.56, 1.0)
		root.add_child(lbl)

	return root


static func spawn_bridge_span(
	parent: Node3D,
	pos: Vector3,
	rot_y: float = 0.0,
	span_length: float = 116.0,
	deck_height: float = 6.4,
	pylon_color: Color = Color(0.90, 0.90, 0.88, 1.0),
	accent_color: Color = Color(0.12, 0.26, 0.54, 1.0),
	sign_text: String = "RIVER NIGER BRIDGE  •  ONITSHA APPROACH"
) -> Node3D:
	## Iconic cable-stayed / twin-pylon Nigerian river bridge (Niger Bridge, 2nd Niger Bridge, Makurdi, etc.).
	var root := Node3D.new()
	root.name = "RiverBridgeSpan"
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	var concrete_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(concrete_mat, &"plaster", pylon_color, 0.22)
	concrete_mat.roughness = 0.82

	var deck_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(deck_mat, &"asphalt", Color(0.22, 0.24, 0.27, 1.0), 0.30)

	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = accent_color
	steel_mat.metallic = 0.45
	steel_mat.roughness = 0.36

	var cable_mat := StandardMaterial3D.new()
	cable_mat.albedo_color = Color(0.86, 0.88, 0.92, 1.0)
	cable_mat.metallic = 0.55
	cable_mat.roughness = 0.28

	var beacon_mat := StandardMaterial3D.new()
	beacon_mat.albedo_color = Color(1.0, 0.86, 0.30, 1.0)
	beacon_mat.emission_enabled = true
	beacon_mat.emission = Color(1.0, 0.84, 0.24, 1.0)
	beacon_mat.emission_energy_multiplier = 2.4

	# Main elevated bridge deck & steel side trusses
	var deck := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(span_length, 1.15, 9.6)
	dm.material = deck_mat
	deck.mesh = dm
	deck.position = Vector3(0.0, deck_height, 0.0)
	root.add_child(deck)

	for side_z: float in [-4.7, 4.7]:
		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(span_length, 0.85, 0.35)
		rm.material = steel_mat
		rail.mesh = rm
		rail.position = Vector3(0.0, deck_height + 0.9, side_z)
		root.add_child(rail)

	# Concrete river piers supporting the deck
	for px: float in [-46.0, -24.0, 24.0, 46.0]:
		var pier := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(3.0, deck_height + 1.0, 7.2)
		pm.material = concrete_mat
		pier.mesh = pm
		pier.position = Vector3(px, (deck_height - 0.5) * 0.5, 0.0)
		root.add_child(pier)

	# Twin soaring H-frame cable-stayed pylons + fanned steel stay cables
	var pylon_h := 24.0
	for tx: float in [-24.0, 24.0]:
		for tz: float in [-4.8, 4.8]:
			var tower_leg := MeshInstance3D.new()
			var lm := BoxMesh.new()
			lm.size = Vector3(2.2, pylon_h, 2.0)
			lm.material = concrete_mat
			tower_leg.mesh = lm
			tower_leg.position = Vector3(tx, deck_height + pylon_h * 0.5, tz)
			root.add_child(tower_leg)

			# Glowing gold aviation & aesthetic beacon atop every pylon peak
			var lamp := MeshInstance3D.new()
			var lpm := SphereMesh.new()
			lpm.radius = 0.55
			lpm.height = 1.1
			lpm.material = beacon_mat
			lamp.mesh = lpm
			lamp.position = Vector3(tx, deck_height + pylon_h + 0.65, tz)
			root.add_child(lamp)

		# High-altitude portal crossbeam connecting twin legs
		for bar_y: float in [deck_height + pylon_h * 0.58, deck_height + pylon_h - 1.4]:
			var bar := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(2.0, 1.5, 11.4)
			bm.material = steel_mat
			bar.mesh = bm
			bar.position = Vector3(tx, bar_y, 0.0)
			root.add_child(bar)

		# Fanning diagonal stay cables from upper pylon down to deck anchors
		var top_anchor := Vector3(tx, deck_height + pylon_h - 2.6, 0.0)
		for dx: float in [-20.0, -14.0, -8.5, 8.5, 14.0, 20.0]:
			for cz: float in [-4.5, 4.5]:
				var p_top := Vector3(top_anchor.x, top_anchor.y, cz)
				var p_bot := Vector3(tx + dx, deck_height + 0.7, cz)
				var diff := p_bot - p_top
				var cable := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.10
				cm.bottom_radius = 0.10
				cm.height = diff.length()
				cm.material = cable_mat
				cable.mesh = cm
				cable.position = (p_top + p_bot) * 0.5
				var up_dir := diff.normalized()
				var angle := acos(clampf(Vector3.UP.dot(up_dir), -1.0, 1.0))
				var axis := Vector3.UP.cross(up_dir)
				if axis.length() > 0.001:
					cable.rotate(axis.normalized(), angle)
				root.add_child(cable)

	if not sign_text.is_empty():
		var fascia := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(36.0, 2.2, 0.25)
		fm.material = steel_mat
		fascia.mesh = fm
		fascia.position = Vector3(0.0, deck_height + 16.5, 4.9)
		root.add_child(fascia)

		var lbl := Label3D.new()
		lbl.position = Vector3(0.0, deck_height + 16.5, 5.15)
		lbl.text = sign_text
		lbl.font_size = 52
		lbl.outline_size = 10
		lbl.pixel_size = 0.015
		lbl.shaded = false
		lbl.modulate = Color(1.0, 0.92, 0.52, 1.0)
		root.add_child(lbl)

	return root
