class_name MultiplayerStateArena
extends Node3D
## Dynamic Multi-State 3D Nigerian City Arena Builder for Live Multiplayer Rooms.
##
## Allows real human players in Online Cloud or Direct LAN multiplayer rooms to play
## together inside ANY live hand-crafted 3D State Playground registered in
## NigeriaStatesCatalog, with authentic landmarks, skyscrapers, bustling market kiosks,
## interstate transit, 2 physical Polling Venues, Civic Rally Podium, and drivable Bus/Danfo.

const EnvTex := preload("res://scripts/world/environment_textures.gd")
const CityKit := preload("res://scripts/world/nigerian_city_kit.gd")
const Catalog := preload("res://scripts/world/nigeria_states_catalog.gd")
const DanfoScene := preload("res://scenes/props/lagos_danfo.tscn")
const KekeScene := preload("res://scenes/props/lagos_keke.tscn")

const WORLD_HALF_EXTENT: float = 80.0

var active_state_id: String = ""
var active_state_name: String = "Lagos"
var active_venues: Array[Dictionary] = []
var active_spawn_pos: Vector3 = Vector3(0.0, 1.0, 24.0)
var active_north_bound_z: float = -78.0
var active_sky_top: Color = Color(0.24, 0.56, 0.84, 1.0)
var active_sky_horizon: Color = Color(0.88, 0.86, 0.78, 1.0)
var activity_zones: Array[Dictionary] = []
var shared_vehicle: Node3D = null
var shared_vehicle_label: Label3D = null
var vehicle_home_pos: Vector3 = Vector3(24.0, 0.0, 4.0)
var vehicle_home_yaw: float = -PI * 0.5
var _rally_flare_ring: MeshInstance3D = null
var _rally_flare_timer: float = 0.0

var _city_root: Node3D


func _process(delta: float) -> void:
	if _rally_flare_timer > 0.0 and _rally_flare_ring != null and is_instance_valid(_rally_flare_ring):
		_rally_flare_timer = maxf(0.0, _rally_flare_timer - delta)
		var progress := 1.0 - (_rally_flare_timer / 3.0)
		_rally_flare_ring.visible = _rally_flare_timer > 0.0
		var s := 1.0 + progress * 4.5
		_rally_flare_ring.scale = Vector3(s, 1.0, s)
		_rally_flare_ring.position.y = 1.6 + progress * 9.5
		_rally_flare_ring.rotation.y += delta * 2.4


func load_state_arena(state_id: String) -> Dictionary:
	var clean_id := state_id.strip_edges().to_lower()
	var s_meta := Catalog.get_state(clean_id)
	if s_meta.is_empty() or String(s_meta.get("status", "")) != "live":
		clean_id = "lagos"
		s_meta = Catalog.get_state("lagos")

	if _city_root != null and is_instance_valid(_city_root):
		_city_root.queue_free()
		remove_child(_city_root)

	_city_root = Node3D.new()
	_city_root.name = "Arena_%s" % clean_id
	add_child(_city_root)

	active_state_id = clean_id
	active_state_name = String(s_meta.get("name", "Lagos"))
	active_spawn_pos = Vector3(0.0, 1.0, 24.0)

	match clean_id:
		"fct_abuja":
			_build_abuja_arena()
		"abia":
			_build_abia_arena()
		"imo":
			_build_imo_arena()
		"rivers":
			_build_rivers_arena()
		"kano":
			_build_kano_arena()
		"oyo":
			_build_oyo_arena()
		"borno":
			_build_borno_arena()
		"enugu":
			_build_enugu_arena()
		"anambra":
			_build_anambra_arena()
		"ogun":
			_build_ogun_arena()
		"edo":
			_build_edo_arena()
		"kaduna":
			_build_kaduna_arena()
		"delta":
			_build_delta_arena()
		"akwa_ibom":
			_build_akwa_ibom_arena()
		"plateau":
			_build_plateau_arena()
		"cross_river":
			_build_cross_river_arena()
		"kwara":
			_build_kwara_arena()
		"osun":
			_build_osun_arena()
		"ondo":
			_build_ondo_arena()
		"ekiti":
			_build_ekiti_arena()
		"ebonyi":
			_build_ebonyi_arena()
		"bayelsa":
			_build_bayelsa_arena()
		"benue":
			_build_benue_arena()
		"kogi":
			_build_kogi_arena()
		"nasarawa":
			_build_nasarawa_arena()
		"niger":
			_build_niger_arena()
		"katsina":
			_build_katsina_arena()
		"jigawa":
			_build_jigawa_arena()
		"kebbi":
			_build_kebbi_arena()
		"sokoto":
			_build_sokoto_arena()
		"zamfara":
			_build_zamfara_arena()
		"adamawa":
			_build_adamawa_arena()
		"bauchi":
			_build_bauchi_arena()
		"gombe":
			_build_gombe_arena()
		"taraba":
			_build_taraba_arena()
		"yobe":
			_build_yobe_arena()
		_:
			_build_lagos_arena()

	_spawn_interactive_world_activities(clean_id)

	return {
		"state_id": active_state_id,
		"state_name": active_state_name,
		"venues": active_venues,
		"spawn_pos": active_spawn_pos,
		"north_bound_z": active_north_bound_z,
		"sky_top": active_sky_top,
		"sky_horizon": active_sky_horizon,
		"activity_zones": activity_zones,
	}


func trigger_rally_flare() -> void:
	if _rally_flare_ring != null and is_instance_valid(_rally_flare_ring):
		_rally_flare_timer = 3.0
		_rally_flare_ring.visible = true
		_rally_flare_ring.scale = Vector3.ONE
		_rally_flare_ring.position = Vector3(0.0, 1.6, 14.5)


func update_shared_vehicle_label(driver_name: String, passenger_count: int) -> void:
	if shared_vehicle_label == null or not is_instance_valid(shared_vehicle_label):
		return
	var v_title := "LAGOS DANFO" if active_state_id == "lagos" else ("%s EXPRESS BUS" % active_state_name.to_upper())
	if driver_name.is_empty():
		shared_vehicle_label.text = "%s\n[E] Drive Around %s" % [v_title, active_state_name]
	else:
		var pax_txt := (" +%d riding" % passenger_count) if passenger_count > 0 else ""
		shared_vehicle_label.text = "%s (Driver: %s%s)\n[E] Hop In / Ride Together!" % [v_title, driver_name, pax_txt]


func _spawn_interactive_world_activities(clean_id: String) -> void:
	activity_zones.clear()
	shared_vehicle = null
	shared_vehicle_label = null
	_rally_flare_ring = null
	_rally_flare_timer = 0.0

	# 1. Civic Square Rally Podium right in front of the state centerpiece!
	var rally_pos := Vector3(0.0, 0.0, 14.5)
	var podium := Node3D.new()
	podium.name = "CivicRallyPodium"
	podium.position = rally_pos
	_city_root.add_child(podium)

	var base := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 2.0
	bm.bottom_radius = 2.3
	bm.height = 0.28
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.10, 0.44, 0.28, 1.0)
	bm.material = bmat
	base.mesh = bm
	base.position = Vector3(0.0, 0.14, 0.0)
	podium.add_child(base)

	var lectern := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.95, 1.25, 0.65)
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(0.88, 0.72, 0.24, 1.0)
	lmat.metallic = 0.35
	lm.material = lmat
	lectern.mesh = lm
	lectern.position = Vector3(0.0, 0.88, 0.0)
	podium.add_child(lectern)

	var r_lbl := Label3D.new()
	r_lbl.position = Vector3(0.0, 2.35, 0.0)
	r_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	r_lbl.text = "%s CIVIC RALLY PODIUM\n[E] Deliver Speech / Claim Slot" % active_state_name.to_upper()
	r_lbl.font_size = 26
	r_lbl.outline_size = 6
	r_lbl.pixel_size = 0.0056
	r_lbl.shaded = false
	r_lbl.modulate = Color(0.98, 0.90, 0.48, 1.0)
	podium.add_child(r_lbl)

	# Celebratory rising golden rally flare ring
	_rally_flare_ring = MeshInstance3D.new()
	var fm := TorusMesh.new()
	fm.inner_radius = 1.6
	fm.outer_radius = 2.0
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(1.0, 0.88, 0.32, 1.0)
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.84, 0.24, 1.0)
	fmat.emission_energy_multiplier = 2.6
	fm.material = fmat
	_rally_flare_ring.mesh = fm
	_rally_flare_ring.position = Vector3(0.0, 1.6, 14.5)
	_rally_flare_ring.visible = false
	_city_root.add_child(_rally_flare_ring)

	activity_zones.append({
		"id": "civic_rally",
		"kind": "rally",
		"title": "%s Civic Square Rally Podium" % active_state_name,
		"pos": rally_pos,
		"radius": 5.2,
	})

	# 2. Physical In-World Polling Booth Zones (Polling Unit 001 & 002) with glowing emerald beacons
	var pu_idx := 0
	for v: Dictionary in active_venues:
		var vid := String(v.get("id", ""))
		if vid == "unit_001" or vid == "unit_002":
			pu_idx += 1
			var ppos: Vector3 = v.get("pos", Vector3.ZERO)
			var beacon := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.45
			bcm.bottom_radius = 0.45
			bcm.height = 0.18
			var bcmat := StandardMaterial3D.new()
			bcmat.albedo_color = Color(0.24, 0.94, 0.56, 1.0)
			bcmat.emission_enabled = true
			bcmat.emission = Color(0.24, 0.94, 0.56, 1.0)
			bcmat.emission_energy_multiplier = 1.8
			bcm.material = bcmat
			beacon.mesh = bcm
			beacon.position = Vector3(ppos.x, 4.15, ppos.z)
			_city_root.add_child(beacon)

			var plbl := Label3D.new()
			plbl.position = Vector3(ppos.x, 4.9, ppos.z)
			plbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			plbl.text = "[E] CAST SECRET BALLOT\n%s" % String(v.get("name", "Polling Unit"))
			plbl.font_size = 24
			plbl.outline_size = 6
			plbl.pixel_size = 0.0056
			plbl.shaded = false
			plbl.modulate = Color(0.56, 0.98, 0.72, 1.0)
			_city_root.add_child(plbl)

			activity_zones.append({
				"id": vid,
				"kind": "polling_booth",
				"title": String(v.get("name", "Polling Unit %03d" % pu_idx)),
				"pos": ppos,
				"radius": 6.5,
			})

	# 3. Shared Drivable City Transit Vehicle (Yellow Danfo in Lagos, State Express Bus elsewhere!)
	vehicle_home_pos = Vector3(24.0, 0.0, 4.0)
	vehicle_home_yaw = -PI * 0.5
	shared_vehicle = Node3D.new()
	shared_vehicle.name = "SharedDrivableVehicle"
	shared_vehicle.position = vehicle_home_pos
	shared_vehicle.rotation.y = vehicle_home_yaw
	_city_root.add_child(shared_vehicle)

	if clean_id == "lagos":
		var danfo := DanfoScene.instantiate() as Node3D
		shared_vehicle.add_child(danfo)
	else:
		var livery_map: Dictionary = {
			"fct_abuja": [Color(0.10, 0.48, 0.28, 1.0), Color(0.96, 0.96, 0.94, 1.0), "ABUJA BRT EXPRESS"],
			"abia": [Color(0.76, 0.18, 0.18, 1.0), Color(0.96, 0.95, 0.92, 1.0), "ABA - UMUAHIA EXPRESS"],
			"imo": [Color(0.14, 0.34, 0.68, 1.0), Color(0.96, 0.94, 0.88, 1.0), "OWERRI HEARTLAND BUS"],
			"rivers": [Color(0.08, 0.44, 0.48, 1.0), Color(0.95, 0.96, 0.96, 1.0), "GARDEN CITY EXPRESS"],
			"kano": [Color(0.74, 0.44, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "KANO COMMERCE BUS"],
			"oyo": [Color(0.52, 0.24, 0.14, 1.0), Color(0.96, 0.94, 0.88, 1.0), "IBADAN PACE SETTER BUS"],
			"borno": [Color(0.64, 0.20, 0.28, 1.0), Color(0.96, 0.94, 0.88, 1.0), "BORNO EXPRESS BUS"],
			"enugu": [Color(0.10, 0.46, 0.30, 1.0), Color(0.96, 0.96, 0.92, 1.0), "ENUGU COAL CITY BUS"],
			"anambra": [Color(0.12, 0.26, 0.54, 1.0), Color(0.98, 0.88, 0.52, 1.0), "ANAMBRA LIGHT EXPRESS"],
			"ogun": [Color(0.18, 0.26, 0.54, 1.0), Color(0.96, 0.96, 0.92, 1.0), "OGUN GATEWAY BUS"],
			"edo": [Color(0.62, 0.14, 0.16, 1.0), Color(0.96, 0.88, 0.62, 1.0), "EDO LINE EXPRESS"],
			"kaduna": [Color(0.10, 0.46, 0.30, 1.0), Color(0.96, 0.90, 0.62, 1.0), "KADUNA LEARNING EXPRESS"],
			"delta": [Color(0.08, 0.48, 0.54, 1.0), Color(0.98, 0.90, 0.56, 1.0), "DELTA LINE EXPRESS"],
			"akwa_ibom": [Color(0.90, 0.44, 0.12, 1.0), Color(0.96, 0.96, 0.94, 1.0), "AKWA IBOM AKTC BUS"],
			"plateau": [Color(0.18, 0.38, 0.64, 1.0), Color(0.96, 0.94, 0.88, 1.0), "PLATEAU RIDERS EXPRESS"],
			"cross_river": [Color(0.76, 0.16, 0.46, 1.0), Color(0.98, 0.90, 0.56, 1.0), "CALABAR PARADISE BUS"],
			"kwara": [Color(0.12, 0.46, 0.34, 1.0), Color(0.96, 0.94, 0.88, 1.0), "KWARA HARMONY EXPRESS"],
			"osun": [Color(0.46, 0.20, 0.60, 1.0), Color(0.98, 0.90, 0.56, 1.0), "OSUN VIRTUE EXPRESS"],
			"ondo": [Color(0.88, 0.54, 0.10, 1.0), Color(0.96, 0.96, 0.92, 1.0), "ONDO SUNSHINE EXPRESS"],
			"ekiti": [Color(0.14, 0.32, 0.66, 1.0), Color(0.98, 0.90, 0.56, 1.0), "EKITI KNOWLEDGE EXPRESS"],
			"ebonyi": [Color(0.14, 0.48, 0.36, 1.0), Color(0.98, 0.98, 0.96, 1.0), "EBONYI SALT CITY BUS"],
			"bayelsa": [Color(0.08, 0.36, 0.66, 1.0), Color(0.98, 0.90, 0.52, 1.0), "BAYELSA GLORY EXPRESS"],
			"benue": [Color(0.14, 0.54, 0.24, 1.0), Color(0.98, 0.90, 0.44, 1.0), "BENUE LINKS EXPRESS"],
			"kogi": [Color(0.10, 0.44, 0.56, 1.0), Color(0.96, 0.84, 0.44, 1.0), "KOGI CONFLUENCE EXPRESS"],
			"nasarawa": [Color(0.68, 0.42, 0.14, 1.0), Color(0.96, 0.96, 0.94, 1.0), "NASARAWA MINERALS EXPRESS"],
			"niger": [Color(0.12, 0.34, 0.68, 1.0), Color(0.98, 0.86, 0.34, 1.0), "NIGER POWER EXPRESS"],
			"katsina": [Color(0.70, 0.34, 0.16, 1.0), Color(0.98, 0.90, 0.62, 1.0), "KATSINA STATE TRANSIT"],
			"jigawa": [Color(0.14, 0.54, 0.34, 1.0), Color(0.98, 0.88, 0.42, 1.0), "JIGAWA NEW WORLD EXPRESS"],
			"kebbi": [Color(0.10, 0.50, 0.46, 1.0), Color(0.98, 0.88, 0.44, 1.0), "KEBBI EQUITY EXPRESS"],
			"sokoto": [Color(0.12, 0.40, 0.36, 1.0), Color(0.98, 0.86, 0.40, 1.0), "SOKOTO CALIPHATE EXPRESS"],
			"zamfara": [Color(0.82, 0.56, 0.12, 1.0), Color(0.14, 0.48, 0.28, 1.0), "ZAMFARA PRIDE EXPRESS"],
			"adamawa": [Color(0.10, 0.46, 0.56, 1.0), Color(0.98, 0.88, 0.44, 1.0), "ADAMAWA SUNSHINE EXPRESS"],
			"bauchi": [Color(0.74, 0.42, 0.16, 1.0), Color(0.98, 0.94, 0.84, 1.0), "BAUCHI YANKARI EXPRESS"],
			"gombe": [Color(0.12, 0.54, 0.36, 1.0), Color(0.98, 0.88, 0.38, 1.0), "GOMBE LINE EXPRESS"],
			"taraba": [Color(0.10, 0.52, 0.28, 1.0), Color(0.98, 0.88, 0.42, 1.0), "TARABA MAMBILLA EXPRESS"],
			"yobe": [Color(0.86, 0.62, 0.16, 1.0), Color(0.10, 0.48, 0.50, 1.0), "YOBE LINE SAHEL EXPRESS"],
		}
		var liv: Array = livery_map.get(clean_id, [Color(0.12, 0.48, 0.30, 1.0), Color(0.96, 0.96, 0.94, 1.0), "NIGERIA EXPRESS"])
		var bus := CityKit.spawn_transit_bus(shared_vehicle, Vector3.ZERO, 0.0, liv[0], liv[1], String(liv[2]))
		# Disable static collision while driving smoothly so player never traps inside the bus
		for child: Node in bus.get_children():
			if child is CollisionShape3D:
				(child as CollisionShape3D).disabled = true

	shared_vehicle_label = Label3D.new()
	shared_vehicle_label.position = Vector3(0.0, 4.1, 0.0)
	shared_vehicle_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	shared_vehicle_label.font_size = 24
	shared_vehicle_label.outline_size = 6
	shared_vehicle_label.pixel_size = 0.0056
	shared_vehicle_label.shaded = false
	shared_vehicle_label.modulate = Color(1.0, 0.90, 0.42, 1.0)
	shared_vehicle.add_child(shared_vehicle_label)
	update_shared_vehicle_label("", 0)


func get_landmark_node(node_name: String) -> Node:
	if _city_root == null:
		return null
	return _city_root.get_node_or_null(node_name)


func _build_base_ground_and_bounds(soil_color: Color, road_width: float, dash_color: Color, median_color: Color = Color(0, 0, 0, 0), north_bound_z: float = -78.0) -> void:
	active_north_bound_z = north_bound_z
	# 170m x 170m solid textured ground
	var gbody := StaticBody3D.new()
	gbody.name = "ArenaGround"
	gbody.position = Vector3(0.0, -0.2, 0.0)
	_city_root.add_child(gbody)

	var gcol := CollisionShape3D.new()
	var gcs := BoxShape3D.new()
	gcs.size = Vector3(170.0, 0.4, 170.0)
	gcol.shape = gcs
	gbody.add_child(gcol)

	var gmesh := MeshInstance3D.new()
	var gbox := BoxMesh.new()
	gbox.size = Vector3(170.0, 0.4, 170.0)
	var gmat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(gmat, &"soil", soil_color, 0.18)
	gmat.roughness = 1.0
	gbox.material = gmat
	gmesh.mesh = gbox
	gbody.add_child(gmesh)

	# Perimeter city bounds
	var bounds := StaticBody3D.new()
	bounds.name = "ArenaBounds"
	_city_root.add_child(bounds)
	for b_spec: Array in [
		[Vector3(0.0, 3.0, north_bound_z), Vector3(166.0, 6.0, 1.0)],
		[Vector3(0.0, 3.0, 78.0), Vector3(166.0, 6.0, 1.0)],
		[Vector3(-78.0, 3.0, 0.0), Vector3(1.0, 6.0, 166.0)],
		[Vector3(78.0, 3.0, 0.0), Vector3(1.0, 6.0, 166.0)],
	]:
		var bcol := CollisionShape3D.new()
		var bcs := BoxShape3D.new()
		bcs.size = b_spec[1]
		bcol.shape = bcs
		bcol.position = b_spec[0]
		bounds.add_child(bcol)

	# Cross-boulevard asphalt roads
	var road_mat := StandardMaterial3D.new()
	EnvTex.apply_material_texture(road_mat, &"asphalt", Color(0.21, 0.22, 0.24, 1.0), 0.30)
	var ns_len := 148.0 if north_bound_z > -75.0 else 156.0
	for r_spec: Array in [[Vector3(0, 0.03, 0), Vector3(road_width, 0.06, ns_len)], [Vector3(0, 0.03, 0), Vector3(156.0, 0.06, road_width)]]:
		var road := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = r_spec[1]
		rm.material = road_mat
		road.mesh = rm
		road.position = r_spec[0]
		_city_root.add_child(road)

	if median_color.a > 0.1:
		var med_mat := StandardMaterial3D.new()
		med_mat.albedo_color = median_color
		med_mat.roughness = 0.88
		for m_spec: Array in [
			[Vector3(0.0, 0.09, -45.0), Vector3(1.5, 0.14, 50.0)],
			[Vector3(0.0, 0.09, 44.0), Vector3(1.5, 0.14, 48.0)],
			[Vector3(-46.0, 0.09, 0.0), Vector3(54.0, 0.14, 1.5)],
			[Vector3(46.0, 0.09, 0.0), Vector3(54.0, 0.14, 1.5)],
		]:
			var med := MeshInstance3D.new()
			var mm := BoxMesh.new()
			mm.size = m_spec[1]
			mm.material = med_mat
			med.mesh = mm
			med.position = m_spec[0]
			_city_root.add_child(med)

	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = dash_color
	var lanes: Array = [-4.0, 4.0] if median_color.a > 0.1 else [0.0]
	for offset: float in [-58.0, -42.0, -26.0, 26.0, 44.0, 62.0]:
		for lane_v: Variant in lanes:
			var lane_off := float(lane_v)
			var d_ns := MeshInstance3D.new()
			var m_ns := BoxMesh.new()
			m_ns.size = Vector3(0.30, 0.08, 5.5)
			m_ns.material = dmat
			d_ns.mesh = m_ns
			d_ns.position = Vector3(lane_off, 0.04, offset)
			_city_root.add_child(d_ns)

			var d_ew := MeshInstance3D.new()
			var m_ew := BoxMesh.new()
			m_ew.size = Vector3(5.5, 0.08, 0.30)
			m_ew.material = dmat
			d_ew.mesh = m_ew
			d_ew.position = Vector3(offset, 0.04, lane_off)
			_city_root.add_child(d_ew)


func _spawn_avenue_decor(is_palm_left: bool, is_palm_right: bool) -> void:
	for z_pos: float in [-52.0, -34.0, -18.0, 18.0, 36.0, 50.0]:
		CityKit.spawn_street_lamp(_city_root, Vector3(-10.0, 0.0, z_pos))
		CityKit.spawn_street_lamp(_city_root, Vector3(10.0, 0.0, z_pos))
		CityKit.spawn_tree(_city_root, Vector3(-13.5, 0.0, z_pos + 3.5), is_palm_left)
		CityKit.spawn_tree(_city_root, Vector3(13.5, 0.0, z_pos - 3.5), is_palm_right)
	for x_pos: float in [-50.0, -28.0, 28.0, 50.0]:
		CityKit.spawn_street_lamp(_city_root, Vector3(x_pos, 0.0, -10.0))
		CityKit.spawn_street_lamp(_city_root, Vector3(x_pos, 0.0, 10.0))


func _build_lagos_arena() -> void:
	active_sky_top = Color(0.24, 0.56, 0.84, 1.0)
	active_sky_horizon = Color(0.88, 0.86, 0.78, 1.0)
	active_venues = [
		{"id": "marina", "name": "Marina Skyscrapers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.32, 0.78, 0.96, 1.0)},
		{"id": "balogun", "name": "Balogun Kiosk Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.98, 0.66, 0.24, 1.0)},
		{"id": "roundabout", "name": "Eko Freedom Roundabout", "short_label": "EKO", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.88, 0.44, 1.0)},
		{"id": "motor_park", "name": "Ojuelegba Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.96, 0.82, 0.16, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Ilupeju)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.28, 0.88, 0.52, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Balogun)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.28, 0.88, 0.52, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.49, 0.45, 0.38, 1.0), 14.0, Color(0.92, 0.90, 0.82, 1.0))
	var rb := CityKit.spawn_roundabout(_city_root, Vector3.ZERO, 9.5, "EKO FREEDOM ROUNDABOUT\nLAGOS MULTIPLAYER")
	rb.name = "EkoRoundabout"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 15.0, 14.0, 14, Color(0.16, 0.42, 0.56, 1.0), Color(0.74, 0.72, 0.68, 1.0), "MARINA HARBOUR HEIGHTS")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 13.0, 13.0, 11, Color(0.18, 0.34, 0.52, 1.0), Color(0.68, 0.66, 0.62, 1.0), "LAGOS FINTECH PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.0, 12.0, 12, Color(0.14, 0.46, 0.48, 1.0), Color(0.72, 0.70, 0.66, 1.0), "ATLANTIC TRADE CENTRE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 12.0, 12.0, 9, Color(0.20, 0.38, 0.54, 1.0), Color(0.76, 0.73, 0.65, 1.0), "ECOWAS COMMERCE TOWER")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-20.0, 0.0, -14.0), 0.0, 13.0, 7.5, 3, Color(0.74, 0.69, 0.60, 1.0), "VICTORIA BANK & PLAZA", Color(0.12, 0.36, 0.54, 1.0))

	for ks: Array in [
		[Vector3(-22.0, 0.0, 20.0), 0.0, Color(0.84, 0.24, 0.20, 1.0), "MAMA PUT & COLD ZOBO"],
		[Vector3(-29.0, 0.0, 20.0), 0.0, Color(0.16, 0.48, 0.74, 1.0), "PHONE POS & CHARGERS"],
		[Vector3(-36.0, 0.0, 20.0), 0.0, Color(0.90, 0.68, 0.16, 1.0), "ANKARA & LACE STALL"],
		[Vector3(-43.0, 0.0, 20.0), 0.0, Color(0.16, 0.54, 0.34, 1.0), "FRESH PLANTAIN & RICE"],
		[Vector3(-22.0, 0.0, 32.0), PI, Color(0.72, 0.28, 0.52, 1.0), "BALOGUN SHOES & BAGS"],
		[Vector3(-29.0, 0.0, 32.0), PI, Color(0.18, 0.52, 0.48, 1.0), "BISI TAILORING ANNEX"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 20.0, 8.0, 3, Color(0.72, 0.60, 0.44, 1.0), "BALOGUN MAIN MARKET PLAZA", Color(0.14, 0.44, 0.30, 1.0))
	CityKit.spawn_commercial_plaza(_city_root, Vector3(56.0, 0.0, -14.0), -PI * 0.5, 16.0, 8.0, 2, Color(0.76, 0.66, 0.42, 1.0), "OJUELEGBA MOTOR PARK", Color(0.82, 0.56, 0.12, 1.0))

	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "ILUPEJU SCHOOL GATE", &"lagos_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "BALOGUN SQUARE", &"lagos_polling_venue_info")

	for d_spec: Array in [[Vector3(40.0, 0.0, 2.0), 0.0], [Vector3(46.0, 0.0, 12.0), -0.35]]:
		var danfo := DanfoScene.instantiate() as Node3D
		danfo.position = d_spec[0]
		danfo.rotation.y = float(d_spec[1])
		_city_root.add_child(danfo)
	var keke := KekeScene.instantiate() as Node3D
	keke.position = Vector3(34.0, 0.0, 14.0)
	_city_root.add_child(keke)
	_spawn_avenue_decor(true, true)


func _build_abuja_arena() -> void:
	active_sky_top = Color(0.18, 0.48, 0.80, 1.0)
	active_sky_horizon = Color(0.92, 0.84, 0.72, 1.0)
	active_venues = [
		{"id": "cbd", "name": "CBD Federal Skyscrapers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.76, 0.30, 1.0)},
		{"id": "wuse_market", "name": "Wuse Kiosk Market", "short_label": "WUSE", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.98, 0.56, 0.24, 1.0)},
		{"id": "eagle_square", "name": "Eagle Civic Square", "short_label": "EAGLE", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "utako_park", "name": "Utako Interstate Park", "short_label": "UTAKO", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.28, 0.76, 0.94, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Wuse 3)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.46, 0.94, 0.62, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Garki 11)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.46, 0.94, 0.62, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.58, 0.44, 0.33, 1.0), 16.0, Color(0.90, 0.90, 0.86, 1.0), Color(0.18, 0.46, 0.24, 1.0))

	var aso := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -108.0), 122.0, 62.0, 46.0, Color(0.46, 0.36, 0.30, 1.0), "ASO ROCK  •  FCT ABUJA")
	aso.name = "AsoRockMonolith"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.5, Color(0.86, 0.83, 0.76, 1.0), Color(0.08, 0.46, 0.26, 1.0), "WELCOME TO FCT ABUJA  •  CENTRE OF UNITY")
	gate.name = "AbujaCityGate"
	var eagle := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.5, "EAGLE CIVIC SQUARE\nABUJA MULTIPLAYER", Color(0.08, 0.46, 0.26, 1.0))
	eagle.name = "EagleCivicSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 15, Color(0.14, 0.44, 0.34, 1.0), Color(0.84, 0.80, 0.72, 1.0), "CENTRAL BANK PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 13, Color(0.64, 0.50, 0.20, 1.0), Color(0.82, 0.78, 0.70, 1.0), "UNITY FINANCE TOWERS")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 15.0, 12.0, 11, Color(0.18, 0.38, 0.46, 1.0), Color(0.80, 0.76, 0.68, 1.0), "FEDERAL SECRETARIAT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.16, 0.48, 0.36, 1.0), Color(0.86, 0.82, 0.74, 1.0), "CAPITAL ENERGY HEIGHTS")

	for ks: Array in [
		[Vector3(-22.0, 0.0, 20.0), 0.0, Color(0.84, 0.30, 0.18, 1.0), "SUYA & MASA CORNER"],
		[Vector3(-29.0, 0.0, 20.0), 0.0, Color(0.12, 0.48, 0.32, 1.0), "WUSE FABRIC & KAFTAN"],
		[Vector3(-36.0, 0.0, 20.0), 0.0, Color(0.20, 0.44, 0.72, 1.0), "ABUJA PHONES & POS"],
		[Vector3(-43.0, 0.0, 20.0), 0.0, Color(0.88, 0.66, 0.16, 1.0), "KILISHI & KUNU ZAKI"],
		[Vector3(-22.0, 0.0, 32.0), PI, Color(0.76, 0.24, 0.22, 1.0), "FRESH TOMATOES & YAM"],
		[Vector3(-29.0, 0.0, 32.0), PI, Color(0.18, 0.56, 0.48, 1.0), "COLD TIGER NUT DRINK"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 21.0, 8.0, 3, Color(0.80, 0.70, 0.56, 1.0), "WUSE MAIN MARKET PLAZA", Color(0.10, 0.46, 0.28, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.10, 0.48, 0.28, 1.0), Color(0.96, 0.96, 0.94, 1.0), "ABUJA - LAGOS EXPRESS")
	CityKit.spawn_transit_bus(_city_root, Vector3(47.0, 0.0, 13.0), -0.35, Color(0.10, 0.48, 0.28, 1.0), Color(0.96, 0.96, 0.94, 1.0), "ABUJA - KANO EXPRESS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "WUSE ZONE 3", &"abuja_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "GARKI AREA 11", &"abuja_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_abia_arena() -> void:
	active_sky_top = Color(0.20, 0.54, 0.78, 1.0)
	active_sky_horizon = Color(0.88, 0.86, 0.76, 1.0)
	active_venues = [
		{"id": "enyimba_cbd", "name": "Enyimba Commercial Towers", "short_label": "ABA", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.94, 0.72, 0.24, 1.0)},
		{"id": "ariaria", "name": "Ariaria Kiosk Market", "short_label": "ARIA", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.92, 0.36, 0.26, 1.0)},
		{"id": "umuahia_tower", "name": "Umuahia Golden Tower", "short_label": "TOWER", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.32, 1.0)},
		{"id": "osisioma_park", "name": "Osisioma Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.88, 0.28, 0.24, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Aba N.)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Umuahia)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.60, 0.36, 0.24, 1.0), 14.5, Color(0.95, 0.84, 0.36, 1.0))

	var tower := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.0, "UMUAHIA GOLDEN TOWER\nABIA MULTIPLAYER", Color(0.74, 0.20, 0.18, 1.0), Color(0.94, 0.76, 0.24, 1.0))
	tower.name = "UmuahiaGoldenTower"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 17.0, 10.0, Color(0.88, 0.82, 0.72, 1.0), Color(0.72, 0.18, 0.18, 1.0), "WELCOME TO ABIA STATE  •  GOD'S OWN STATE")
	gate.name = "AbiaWelcomeGate"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 15.0, 14.0, 13, Color(0.68, 0.24, 0.20, 1.0), Color(0.84, 0.76, 0.64, 1.0), "ENYIMBA TRADE TOWERS")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 13.5, 13.0, 11, Color(0.18, 0.44, 0.32, 1.0), Color(0.82, 0.75, 0.62, 1.0), "ABIA LEATHER EXPORT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.0, 12.0, 10, Color(0.76, 0.56, 0.18, 1.0), Color(0.80, 0.74, 0.64, 1.0), "UMUAHIA FINANCE HOUSE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 12.5, 12.0, 9, Color(0.20, 0.36, 0.52, 1.0), Color(0.84, 0.78, 0.68, 1.0), "GOD'S OWN COMMERCE")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.80, 0.20, 0.18, 1.0), "ARIARIA SHOES & LEATHER"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.90, 0.68, 0.16, 1.0), "MADE-IN-ABA BOOTS"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.48, 0.30, 1.0), "ISI-AGU & GEORGE FABRIC"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.18, 0.44, 0.72, 1.0), "BAGS & BELT ARTISANS"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.22, 0.54, 0.46, 1.0), "ABA PHONES & REPAIRS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.68, 0.24, 0.44, 1.0), "TAILORING & SUIT ROW"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.78, 0.64, 0.48, 1.0), "ARIARIA INTERNATIONAL PLAZA", Color(0.74, 0.20, 0.18, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.76, 0.18, 0.18, 1.0), Color(0.96, 0.95, 0.92, 1.0), "ABA - LAGOS LUXURY")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "ABA NORTH HALL", &"abia_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "UMUAHIA SQUARE", &"abia_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_imo_arena() -> void:
	active_sky_top = Color(0.16, 0.48, 0.82, 1.0)
	active_sky_horizon = Color(0.86, 0.89, 0.82, 1.0)
	active_venues = [
		{"id": "hospitality_strip", "name": "New Owerri Hospitality", "short_label": "HTL", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.28, 0.62, 0.96, 1.0)},
		{"id": "relief_market", "name": "Relief Kiosk Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.62, 0.22, 1.0)},
		{"id": "assumpta_square", "name": "Assumpta Square", "short_label": "ASMP", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.94, 0.82, 0.32, 1.0)},
		{"id": "owerri_park", "name": "Owerri Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.32, 0.56, 0.94, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Owerri)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Ikenegbu)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.50, 0.44, 0.32, 1.0), 15.5, Color(0.95, 0.94, 0.90, 1.0), Color(0.16, 0.44, 0.28, 1.0))

	var assumpta := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.0, "ASSUMPTA SQUARE\nIMO MULTIPLAYER", Color(0.14, 0.34, 0.68, 1.0))
	assumpta.name = "AssumptaSquare"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 17.5, 10.2, Color(0.90, 0.88, 0.82, 1.0), Color(0.14, 0.34, 0.68, 1.0), "WELCOME TO IMO STATE  •  EASTERN HEARTLAND")
	gate.name = "ImoWelcomeGate"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 15.5, 14.0, 14, Color(0.14, 0.36, 0.68, 1.0), Color(0.88, 0.86, 0.80, 1.0), "CONCORDE HOSPITALITY")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 13.5, 13.0, 12, Color(0.72, 0.56, 0.20, 1.0), Color(0.86, 0.84, 0.76, 1.0), "HEARTLAND GRAND HOTEL")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.16, 0.46, 0.58, 1.0), Color(0.84, 0.82, 0.76, 1.0), "WETHERAL FINANCE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.18, 0.38, 0.64, 1.0), Color(0.88, 0.86, 0.78, 1.0), "NEW OWERRI SUITES")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.16, 0.40, 0.74, 1.0), "OFE OWERRI & YAM"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.62, 0.16, 1.0), "PALM WINE & NKWOBI"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.52, 0.34, 1.0), "RELIEF ANKARA & LACE"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.78, 0.24, 0.24, 1.0), "OWERRI GADGETS"],
		[Vector3(-22.0, 0.0, 32.0), PI, Color(0.62, 0.24, 0.54, 1.0), "ISI-EWU & PEPPER SOUP"],
		[Vector3(-29.0, 0.0, 32.0), PI, Color(0.18, 0.56, 0.52, 1.0), "COLD ZOBO & TIGERNUT"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 22.0, 8.0, 3, Color(0.84, 0.78, 0.66, 1.0), "RELIEF MARKET PLAZA", Color(0.14, 0.34, 0.68, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.14, 0.34, 0.68, 1.0), Color(0.96, 0.94, 0.88, 1.0), "OWERRI - LAGOS LUXURY")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "OWERRI MUNICIPAL", &"imo_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "IKENEGBU HALL", &"imo_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_rivers_arena() -> void:
	active_sky_top = Color(0.14, 0.50, 0.72, 1.0)
	active_sky_horizon = Color(0.84, 0.90, 0.88, 1.0)
	active_venues = [
		{"id": "gra_towers", "name": "GRA Energy Skyscrapers", "short_label": "GRA", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.22, 0.78, 0.84, 1.0)},
		{"id": "mile1_market", "name": "Mile 1 Bole Market", "short_label": "MILE1", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.60, 0.20, 1.0)},
		{"id": "garrison", "name": "Garrison Garden Square", "short_label": "GARR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.24, 0.86, 0.72, 1.0)},
		{"id": "waterlines_park", "name": "Waterlines Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.26, 0.72, 0.90, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (GRA 2)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Diobu)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.42, 0.45, 0.36, 1.0), 15.5, Color(0.95, 0.96, 0.94, 1.0), Color(0.10, 0.48, 0.42, 1.0), -72.0)

	var wf := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -72.0), 156.0, 34.0, Color(0.08, 0.36, 0.44, 1.0), "PORT HARCOURT WATERFRONT  •  NIGER DELTA CREEK")
	wf.name = "GardenCityWaterfront"
	var garr := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.5, "GARRISON GARDEN SQUARE\nRIVERS MULTIPLAYER", Color(0.08, 0.44, 0.48, 1.0), Color(0.94, 0.78, 0.26, 1.0))
	garr.name = "GarrisonGardenSquare"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.88, 0.90, 0.88, 1.0), Color(0.08, 0.44, 0.48, 1.0), "WELCOME TO RIVERS STATE  •  TREASURE BASE")
	gate.name = "RiversWelcomeGate"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 15, Color(0.08, 0.44, 0.48, 1.0), Color(0.82, 0.84, 0.84, 1.0), "BONNY LNG ENERGY TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -48.0), 14.0, 13.0, 13, Color(0.76, 0.56, 0.16, 1.0), Color(0.84, 0.85, 0.82, 1.0), "GARDEN CITY PETROLEUM")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.12, 0.36, 0.56, 1.0), Color(0.80, 0.82, 0.82, 1.0), "TRANS-AMADI INDUSTRIAL")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.10, 0.48, 0.44, 1.0), Color(0.86, 0.86, 0.84, 1.0), "NIGER DELTA FINANCE")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.86, 0.34, 0.16, 1.0), "PH BOLE & ROASTED FISH"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.08, 0.48, 0.54, 1.0), "MILE 1 FRESH SEAFOOD"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.88, 0.66, 0.16, 1.0), "KALABARI FABRIC"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.18, 0.44, 0.72, 1.0), "WATERLINES PHONES"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.76, 0.24, 0.24, 1.0), "NATIVE SOUP BAR"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.16, 0.54, 0.48, 1.0), "COLD PALM WINE"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 23.0, 8.0, 3, Color(0.78, 0.80, 0.76, 1.0), "MILE 1 MARKET PLAZA", Color(0.08, 0.44, 0.48, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.08, 0.44, 0.48, 1.0), Color(0.95, 0.96, 0.96, 1.0), "PH - LAGOS LUXURY")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -36.0), 0.0, "POLLING UNIT 001", "GRA PHASE 2", &"rivers_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "DIOBU SQUARE", &"rivers_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_kano_arena() -> void:
	active_sky_top = Color(0.24, 0.50, 0.78, 1.0)
	active_sky_horizon = Color(0.95, 0.85, 0.68, 1.0)
	active_venues = [
		{"id": "bompai_cbd", "name": "Bompai Commercial Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.68, 0.26, 1.0)},
		{"id": "kurmi_market", "name": "Kurmi & Sabon Gari Market", "short_label": "KURMI", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.94, 0.50, 0.24, 1.0)},
		{"id": "kofar_square", "name": "Kofar Nassarawa Square", "short_label": "KOFAR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.80, 0.34, 1.0)},
		{"id": "naibawa_park", "name": "Naibawa Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.46, 0.58, 0.94, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Nassarawa)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Sabon Gari)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.72, 0.57, 0.39, 1.0), 15.5, Color(0.96, 0.88, 0.62, 1.0), Color(0.68, 0.44, 0.26, 1.0))

	var gate := CityKit.spawn_sahel_city_gate(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.76, 0.52, 0.32, 1.0), Color(0.16, 0.24, 0.48, 1.0), "KOFAR KANO  •  CENTRE OF COMMERCE")
	gate.name = "KofarTerracottaGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.0, "KOFAR NASSARAWA SQUARE\nKANO MULTIPLAYER", Color(0.66, 0.34, 0.18, 1.0))
	sq.name = "KofarNassarawaSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.16, 0.26, 0.50, 1.0), Color(0.84, 0.72, 0.54, 1.0), "KANO TEXTILE EXCHANGE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.74, 0.46, 0.18, 1.0), Color(0.86, 0.76, 0.58, 1.0), "SAHEL GRAIN TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.22, 0.36, 0.52, 1.0), Color(0.80, 0.68, 0.50, 1.0), "BOMPAI INDUSTRIAL")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.68, 0.34, 0.18, 1.0), Color(0.86, 0.74, 0.56, 1.0), "MURTALA TRADE PLAZA")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.16, 0.26, 0.54, 1.0), "KOFAR MATA INDIGO"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.78, 0.34, 0.18, 1.0), "KURMI LEATHER"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.88, 0.62, 0.16, 1.0), "KILISHI & SUYA"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "FURA DA NONO BAR"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.74, 0.26, 0.24, 1.0), "SABON GARI PHONES"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.84, 0.46, 0.16, 1.0), "SPICES & DATES"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.78, 0.60, 0.40, 1.0), "KURMI HERITAGE PLAZA", Color(0.16, 0.24, 0.48, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.74, 0.44, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "KANO - LAGOS EXPRESS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "NASSARAWA GRA", &"kano_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "SABON GARI", &"kano_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_oyo_arena() -> void:
	active_sky_top = Color(0.22, 0.50, 0.78, 1.0)
	active_sky_horizon = Color(0.92, 0.84, 0.74, 1.0)
	active_venues = [
		{"id": "cocoa_house", "name": "Cocoa House & Dugbe CBD", "short_label": "COCOA", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.86, 0.56, 0.24, 1.0)},
		{"id": "bodija_market", "name": "Bodija Kiosk Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.64, 0.20, 1.0)},
		{"id": "mapo_hall", "name": "Mapo Hall Square", "short_label": "MAPO", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.94, 0.78, 0.34, 1.0)},
		{"id": "iworoad_park", "name": "Iwo Road Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.76, 0.42, 0.22, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Bodija)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Dugbe)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.54, 0.41, 0.30, 1.0), 15.0, Color(0.95, 0.88, 0.62, 1.0), Color(0.52, 0.26, 0.16, 1.0))

	var mapo := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.0, "MAPO HALL SQUARE\nOYO MULTIPLAYER", Color(0.54, 0.26, 0.14, 1.0))
	mapo.name = "MapoHallSquare"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 17.5, 10.2, Color(0.88, 0.82, 0.72, 1.0), Color(0.46, 0.22, 0.12, 1.0), "WELCOME TO OYO STATE  •  PACE SETTER STATE")
	gate.name = "OyoWelcomeGate"

	var cocoa := CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.5, 14.5, 16, Color(0.46, 0.24, 0.14, 1.0), Color(0.86, 0.76, 0.58, 1.0), "COCOA HOUSE TOWER 1965")
	cocoa.name = "CocoaHouseTower"
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.76, 0.54, 0.18, 1.0), Color(0.84, 0.76, 0.62, 1.0), "DUGBE HERITAGE PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.0, 12.0, 11, Color(0.18, 0.40, 0.34, 1.0), Color(0.80, 0.74, 0.64, 1.0), "PACE SETTER FINANCE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.56, 0.28, 0.18, 1.0), Color(0.84, 0.78, 0.68, 1.0), "PREMIER HILL CENTRE")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.68, 0.26, 0.16, 1.0), "AMALA, EWEDU & GBEGIRI"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.90, 0.66, 0.16, 1.0), "BODIJA YAM & GARRI"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.16, 0.42, 0.68, 1.0), "ASO-OKE & ADIRE"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.32, 1.0), "DUGBE PHONES"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.84, 0.44, 0.16, 1.0), "MOIN-MOIN & AKAMU"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.62, 0.24, 0.46, 1.0), "IBADAN AGBADA"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.76, 0.62, 0.46, 1.0), "BODIJA MAIN MARKET PLAZA", Color(0.52, 0.24, 0.14, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.52, 0.24, 0.14, 1.0), Color(0.96, 0.94, 0.88, 1.0), "IBADAN - LAGOS EXPRESS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "BODIJA ESTATE", &"oyo_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "DUGBE SQUARE", &"oyo_polling_venue_info")
	_spawn_avenue_decor(false, true)


func _build_borno_arena() -> void:
	active_sky_top = Color(0.22, 0.46, 0.76, 1.0)
	active_sky_horizon = Color(0.96, 0.84, 0.70, 1.0)
	active_venues = [
		{"id": "lake_chad_cbd", "name": "Lake Chad Commercial Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.48, 0.54, 1.0)},
		{"id": "monday_market", "name": "Monday Kiosk Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.62, 0.24, 1.0)},
		{"id": "post_office", "name": "Post Office Square", "short_label": "POST", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.80, 0.34, 1.0)},
		{"id": "borno_express", "name": "Borno Express Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.88, 0.34, 0.42, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Monday)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.76, 0.58, 0.44, 1.0), 15.5, Color(0.96, 0.90, 0.70, 1.0), Color(0.68, 0.26, 0.32, 1.0))

	var gate := CityKit.spawn_sahel_city_gate(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.80, 0.56, 0.44, 1.0), Color(0.58, 0.18, 0.26, 1.0), "WELCOME TO BORNO STATE  •  HOME OF PEACE")
	gate.name = "KanemBornuGate"
	var tower := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.5, "POST OFFICE SQUARE\nBORNO MULTIPLAYER", Color(0.64, 0.20, 0.28, 1.0), Color(0.95, 0.78, 0.28, 1.0))
	tower.name = "PostOfficeSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.60, 0.22, 0.30, 1.0), Color(0.86, 0.74, 0.60, 1.0), "LAKE CHAD TRADE TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.46, 0.34, 1.0), Color(0.88, 0.78, 0.64, 1.0), "KANEM-BORNU PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.76, 0.54, 0.20, 1.0), Color(0.84, 0.72, 0.58, 1.0), "BORNO SECRETARIAT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.18, 0.38, 0.52, 1.0), Color(0.86, 0.76, 0.62, 1.0), "EL-KANEMI FINANCE")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.68, 0.22, 0.32, 1.0), "TURAREN WUTA"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.14, 0.48, 0.52, 1.0), "LAKE CHAD FISH"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.88, 0.62, 0.18, 1.0), "MAIDUGURI LEATHER"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.80, 0.34, 0.18, 1.0), "SUYA & KILISHI"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.22, 0.34, 0.64, 1.0), "KANURI CAPS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.76, 0.28, 0.26, 1.0), "POST OFFICE PHONES"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.80, 0.64, 0.50, 1.0), "MONDAY MARKET PLAZA", Color(0.62, 0.20, 0.28, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.64, 0.20, 0.28, 1.0), Color(0.96, 0.94, 0.88, 1.0), "MAIDUGURI - ABUJA")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GRA SHEHU LAMINU", &"borno_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "MONDAY MARKET SQ", &"borno_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_enugu_arena() -> void:
	active_sky_top = Color(0.18, 0.54, 0.84, 1.0)
	active_sky_horizon = Color(0.84, 0.90, 0.82, 1.0)
	active_venues = [
		{"id": "independence_cbd", "name": "Independence Layout Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.82, 0.62, 1.0)},
		{"id": "ogbete_market", "name": "Ogbete Main Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "okpara_square", "name": "Okpara Civic Square", "short_label": "OKP", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.34, 1.0)},
		{"id": "holy_ghost_park", "name": "Holy Ghost Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.18, 0.72, 0.44, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Ind. Layout)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Ogbete Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.58, 0.36, 0.28, 1.0), 15.5, Color(0.96, 0.94, 0.84, 1.0), Color(0.14, 0.44, 0.28, 1.0))

	var udi := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -116.0), 106.0, 52.0, 42.0, Color(0.24, 0.42, 0.30, 1.0), "UDI & MILLIKEN HILLS  •  COAL CITY HORIZON")
	udi.name = "CoalCityHillsHorizon"
	CityKit.spawn_rock_monolith(_city_root, Vector3(-68.0, 0.0, -110.0), 84.0, 40.0, 34.0, Color(0.28, 0.38, 0.30, 1.0), "")
	CityKit.spawn_rock_monolith(_city_root, Vector3(70.0, 0.0, -112.0), 88.0, 44.0, 36.0, Color(0.22, 0.40, 0.28, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.88, 0.86, 0.80, 1.0), Color(0.10, 0.42, 0.28, 1.0), "WELCOME TO ENUGU STATE  •  COAL CITY STATE")
	gate.name = "CoalCityWelcomeGate"
	var okpara := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.5, "OKPARA CIVIC SQUARE\nENUGU MULTIPLAYER", Color(0.10, 0.44, 0.30, 1.0))
	okpara.name = "OkparaCivicSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.44, 0.34, 1.0), Color(0.86, 0.84, 0.78, 1.0), "COAL CITY CIVIC TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.22, 0.34, 0.42, 1.0), Color(0.84, 0.82, 0.74, 1.0), "INDEPENDENCE PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.76, 0.56, 0.18, 1.0), Color(0.86, 0.82, 0.72, 1.0), "042 INNOVATION HEIGHTS")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.18, 0.46, 0.42, 1.0), Color(0.88, 0.86, 0.80, 1.0), "OGUI COMMERCE CENTRE")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.88, 0.54, 0.16, 1.0), "HOT OKPA ENUGU"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.14, 0.52, 0.34, 1.0), "ABACHA & UGBA BAR"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.92, 0.72, 0.16, 1.0), "NSUKKA YELLOW PEPPER"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.68, 0.22, 0.32, 1.0), "OGBETE GEORGE"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.20, 0.36, 0.66, 1.0), "042 PHONES & POS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.76, 0.20, 0.24, 1.0), "ISIAGU & RED CAPS"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.84, 0.78, 0.68, 1.0), "OGBETE MAIN MARKET PLAZA", Color(0.10, 0.44, 0.30, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.10, 0.46, 0.30, 1.0), Color(0.96, 0.96, 0.92, 1.0), "ENUGU - LAGOS EXEC")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "INDEPENDENCE LAYOUT", &"enugu_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "OGBETE / OGUI SQ", &"enugu_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_anambra_arena() -> void:
	active_sky_top = Color(0.16, 0.46, 0.80, 1.0)
	active_sky_horizon = Color(0.90, 0.92, 0.86, 1.0)
	active_venues = [
		{"id": "onitsha_cbd", "name": "Onitsha Main Market Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.32, 0.64, 0.98, 1.0)},
		{"id": "onitsha_market", "name": "Onitsha Main Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "awka_hub", "name": "Awka Civic Hub", "short_label": "AWKA", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "bridgehead_park", "name": "Bridgehead Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.24, 0.48, 0.88, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Awka Aroma)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Bridgehead)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.60, 0.44, 0.32, 1.0), 15.5, Color(0.98, 0.88, 0.46, 1.0), Color(0.12, 0.28, 0.56, 1.0), -68.0)

	var wf := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 42.0, Color(0.10, 0.34, 0.56, 1.0), "")
	wf.name = "RiverNigerWaterfront"
	var bridge := CityKit.spawn_bridge_span(_city_root, Vector3(0.0, 0.0, -88.0), 0.0, 136.0, 6.8, Color(0.92, 0.92, 0.90, 1.0), Color(0.12, 0.26, 0.54, 1.0), "RIVER NIGER BRIDGE  •  ONITSHA APPROACH")
	bridge.name = "RiverNigerBridge"

	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.92, 0.90, 0.84, 1.0), Color(0.12, 0.26, 0.54, 1.0), "WELCOME TO ANAMBRA STATE  •  LIGHT OF THE NATION")
	gate.name = "AnambraWelcomeGate"
	var hub := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.8, "AWKA CIVIC HUB\nANAMBRA MULTIPLAYER", Color(0.12, 0.26, 0.54, 1.0), Color(0.98, 0.80, 0.22, 1.0))
	hub.name = "AwkaCivicHub"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.5, 14.0, 15, Color(0.12, 0.30, 0.58, 1.0), Color(0.90, 0.88, 0.82, 1.0), "ONITSHA MAIN MARKET TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.84, 0.62, 0.16, 1.0), Color(0.88, 0.86, 0.80, 1.0), "LIGHT OF THE NATION PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 12, Color(0.14, 0.44, 0.46, 1.0), Color(0.86, 0.84, 0.78, 1.0), "NNEWI INDUSTRIAL")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.20, 0.36, 0.62, 1.0), Color(0.90, 0.88, 0.82, 1.0), "AWKA TECH TOWER")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.14, 0.32, 0.64, 1.0), "NNEWI AUTO & SOLAR"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.60, 0.16, 1.0), "HOLLANDIS & LACE"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.76, 0.20, 0.26, 1.0), "AWKA CORAL"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "OFE ONUGBU"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.72, 0.22, 0.36, 1.0), "ISIAGU & CAPS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.86, 0.48, 0.16, 1.0), "OCHANJA SHOES"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.86, 0.80, 0.70, 1.0), "ONITSHA MAIN MARKET PLAZA", Color(0.12, 0.26, 0.54, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.12, 0.26, 0.54, 1.0), Color(0.98, 0.88, 0.52, 1.0), "ONITSHA - LAGOS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "AWKA AROMA HALL", &"anambra_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "ONITSHA BRIDGEHEAD", &"anambra_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_ogun_arena() -> void:
	active_sky_top = Color(0.18, 0.48, 0.80, 1.0)
	active_sky_horizon = Color(0.88, 0.88, 0.80, 1.0)
	active_venues = [
		{"id": "okemosan_cbd", "name": "Oke-Mosan Gateway Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.38, 0.56, 0.96, 1.0)},
		{"id": "kuto_market", "name": "Kuto & Itoku Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "abeokuta_plaza", "name": "Abeokuta Civic Plaza", "short_label": "PLZ", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.34, 1.0)},
		{"id": "gateway_park", "name": "Gateway Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.24, 0.72, 0.50, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Oke-Mosan)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Kuto Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.54, 0.44, 0.34, 1.0), 15.5, Color(0.96, 0.94, 0.84, 1.0), Color(0.18, 0.26, 0.54, 1.0))

	var olumo := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -112.0), 98.0, 58.0, 46.0, Color(0.42, 0.41, 0.39, 1.0), "OLUMO ROCK  •  ABEOKUTA GATEWAY")
	olumo.name = "OlumoRockRidge"
	CityKit.spawn_rock_monolith(_city_root, Vector3(-62.0, 0.0, -108.0), 66.0, 38.0, 34.0, Color(0.36, 0.38, 0.34, 1.0), "")
	CityKit.spawn_rock_monolith(_city_root, Vector3(64.0, 0.0, -110.0), 70.0, 42.0, 36.0, Color(0.45, 0.42, 0.38, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.90, 0.88, 0.82, 1.0), Color(0.18, 0.26, 0.54, 1.0), "WELCOME TO OGUN STATE  •  GATEWAY STATE")
	gate.name = "OgunGatewayArch"
	var plaza := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "ABEOKUTA CIVIC PLAZA\nOGUN MULTIPLAYER", Color(0.18, 0.26, 0.54, 1.0))
	plaza.name = "AbeokutaCivicPlaza"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.18, 0.28, 0.56, 1.0), Color(0.88, 0.86, 0.80, 1.0), "GATEWAY SECRETARIAT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.34, 1.0), Color(0.86, 0.84, 0.78, 1.0), "OGUN INDUSTRIAL")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.76, 0.56, 0.18, 1.0), Color(0.86, 0.82, 0.74, 1.0), "ADIRE HERITAGE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.24, 0.38, 0.54, 1.0), Color(0.88, 0.86, 0.80, 1.0), "AGBARA COMMERCE")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.18, 0.26, 0.58, 1.0), "ITOKU ADIRE"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.14, 0.52, 0.34, 1.0), "OFADA & AYAMASE"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.24, 0.44, 0.72, 1.0), "ABEOKUTA TIE-DYE"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.86, 0.56, 0.16, 1.0), "KUTO PALM OIL"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.20, 0.42, 0.66, 1.0), "PANSEKE PHONES"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.76, 0.22, 0.32, 1.0), "ASO-OKE & FILA"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.84, 0.78, 0.68, 1.0), "KUTO & ITOKU ADIRE PLAZA", Color(0.18, 0.26, 0.54, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.18, 0.26, 0.54, 1.0), Color(0.96, 0.96, 0.92, 1.0), "ABEOKUTA - LAGOS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "OKE-MOSAN HALL", &"ogun_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "KUTO / ITOKU SQ", &"ogun_polling_venue_info")
	_spawn_avenue_decor(false, true)


func _build_edo_arena() -> void:
	active_sky_top = Color(0.20, 0.48, 0.78, 1.0)
	active_sky_horizon = Color(0.92, 0.84, 0.74, 1.0)
	active_venues = [
		{"id": "sapele_cbd", "name": "Sapele Road & Igun Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.54, 0.34, 1.0)},
		{"id": "oba_market", "name": "Oba Market & Igun Bronze", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "kings_square", "name": "King's Square (Ring Road)", "short_label": "RING", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.78, 0.28, 1.0)},
		{"id": "new_benin_park", "name": "New Benin Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.84, 0.28, 0.28, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Oba Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.64, 0.34, 0.24, 1.0), 15.5, Color(0.96, 0.84, 0.44, 1.0), Color(0.62, 0.14, 0.16, 1.0))

	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.86, 0.72, 0.56, 1.0), Color(0.58, 0.14, 0.16, 1.0), "WELCOME TO EDO STATE  •  HEARTBEAT OF THE NATION")
	gate.name = "BeninRoyalGate"
	var ring := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 12.2, "KING'S SQUARE (RING ROAD)\nEDO MULTIPLAYER", Color(0.58, 0.14, 0.16, 1.0), Color(0.86, 0.62, 0.20, 1.0))
	ring.name = "KingsSquareRingRoad"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.58, 0.16, 0.18, 1.0), Color(0.86, 0.76, 0.62, 1.0), "BENIN BRONZE TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.78, 0.54, 0.18, 1.0), Color(0.88, 0.80, 0.66, 1.0), "SAPELE FINANCE PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.16, 0.44, 0.36, 1.0), Color(0.84, 0.76, 0.64, 1.0), "EDO TECH & CULTURE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.42, 0.24, 0.18, 1.0), Color(0.86, 0.78, 0.66, 1.0), "OREDO SECRETARIAT")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.76, 0.52, 0.16, 1.0), "IGUN BRONZE"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.68, 0.14, 0.18, 1.0), "BENIN CORAL"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "BLACK SOUP"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.86, 0.58, 0.18, 1.0), "OBA TEXTILES"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.20, 0.38, 0.66, 1.0), "RING PHONES"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.82, 0.68, 0.42, 1.0), "BINI CRAFTS"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.82, 0.70, 0.56, 1.0), "OBA MARKET PLAZA", Color(0.58, 0.14, 0.16, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.62, 0.14, 0.16, 1.0), Color(0.96, 0.88, 0.62, 1.0), "BENIN - LAGOS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GRA SAPELE ROAD", &"edo_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "KING'S SQ / OBA", &"edo_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_kaduna_arena() -> void:
	active_sky_top = Color(0.18, 0.50, 0.80, 1.0)
	active_sky_horizon = Color(0.94, 0.88, 0.76, 1.0)
	active_venues = [
		{"id": "ahmadu_bello_cbd", "name": "Ahmadu Bello Way CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.80, 0.56, 1.0)},
		{"id": "central_market", "name": "Kaduna Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "murtala_square", "name": "Murtala Civic Square", "short_label": "SQ", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.34, 1.0)},
		{"id": "kawo_park", "name": "Kawo Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.18, 0.68, 0.42, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Barnawa)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (AB Way)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.68, 0.52, 0.36, 1.0), 15.5, Color(0.96, 0.90, 0.66, 1.0), Color(0.12, 0.46, 0.30, 1.0), -68.0)

	var wf := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 42.0, Color(0.12, 0.42, 0.48, 1.0), "")
	wf.name = "RiverKadunaWaterfront"
	var bridge := CityKit.spawn_bridge_span(_city_root, Vector3(0.0, 0.0, -88.0), 0.0, 136.0, 6.6, Color(0.94, 0.90, 0.80, 1.0), Color(0.10, 0.46, 0.30, 1.0), "KADUNA BRIDGE & KAWO FLYOVER  •  CENTRE OF LEARNING")
	bridge.name = "KadunaKawoBridge"

	var gate := CityKit.spawn_sahel_city_gate(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.76, 0.60, 0.42, 1.0), Color(0.10, 0.44, 0.28, 1.0), "WELCOME TO KADUNA STATE  •  CENTRE OF LEARNING")
	gate.name = "KadunaSahelGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "MURTALA CIVIC SQUARE\nKADUNA MULTIPLAYER", Color(0.10, 0.46, 0.30, 1.0))
	sq.name = "MurtalaCivicSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.46, 0.32, 1.0), Color(0.88, 0.82, 0.70, 1.0), "AHMADU BELLO TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.76, 0.56, 0.18, 1.0), Color(0.86, 0.80, 0.68, 1.0), "AREWA PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.18, 0.38, 0.56, 1.0), Color(0.86, 0.82, 0.72, 1.0), "LEARNING TECH HUB")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.14, 0.44, 0.40, 1.0), Color(0.88, 0.84, 0.74, 1.0), "BARNAWA HEIGHTS")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.76, 0.24, 0.18, 1.0), "KADUNA KILISHI"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.88, 0.62, 0.16, 1.0), "HOT MASA"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.12, 0.46, 0.32, 1.0), "ZARIA CAPS"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.20, 0.38, 0.66, 1.0), "AB WAY PHONES"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.82, 0.52, 0.16, 1.0), "GINGER & HONEY"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.64, 0.22, 0.40, 1.0), "ATAMPA & SHADDA"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.84, 0.74, 0.60, 1.0), "KADUNA CENTRAL MARKET PLAZA", Color(0.10, 0.46, 0.30, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.10, 0.46, 0.30, 1.0), Color(0.96, 0.90, 0.62, 1.0), "KADUNA - ABUJA")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "BARNAWA / GRA", &"kaduna_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "AHMADU BELLO SQ", &"kaduna_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_delta_arena() -> void:
	active_sky_top = Color(0.14, 0.50, 0.80, 1.0)
	active_sky_horizon = Color(0.84, 0.92, 0.90, 1.0)
	active_venues = [
		{"id": "asaba_cbd", "name": "Asaba & Warri Energy Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.20, 0.78, 0.84, 1.0)},
		{"id": "ogbeogonogo_market", "name": "Ogbeogonogo Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "asaba_avenue", "name": "Asaba Civic Avenue", "short_label": "ASB", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.34, 1.0)},
		{"id": "effurun_park", "name": "Effurun & Asaba Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.14, 0.66, 0.72, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Asaba GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Warri Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.56, 0.46, 0.34, 1.0), 15.5, Color(0.98, 0.90, 0.56, 1.0), Color(0.08, 0.48, 0.54, 1.0), -68.0)

	var wf := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 42.0, Color(0.08, 0.42, 0.56, 1.0), "")
	wf.name = "DeltaRiverWaterfront"
	var bridge := CityKit.spawn_bridge_span(_city_root, Vector3(0.0, 0.0, -88.0), 0.0, 136.0, 6.8, Color(0.92, 0.94, 0.92, 1.0), Color(0.08, 0.48, 0.54, 1.0), "ASABA - ONITSHA BRIDGE  •  THE BIG HEART")
	bridge.name = "AsabaOnitshaBridge"

	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.90, 0.90, 0.86, 1.0), Color(0.08, 0.48, 0.54, 1.0), "WELCOME TO DELTA STATE  •  THE BIG HEART")
	gate.name = "DeltaWelcomeGate"
	var hub := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.8, "ASABA CIVIC AVENUE\nDELTA MULTIPLAYER", Color(0.08, 0.48, 0.54, 1.0), Color(0.96, 0.78, 0.24, 1.0))
	hub.name = "AsabaCivicAvenue"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.08, 0.48, 0.56, 1.0), Color(0.90, 0.88, 0.82, 1.0), "WARRI ENERGY TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.84, 0.62, 0.16, 1.0), Color(0.88, 0.86, 0.80, 1.0), "ASABA SECRETARIAT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.14, 0.46, 0.36, 1.0), Color(0.86, 0.84, 0.78, 1.0), "EFFURUN PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.18, 0.38, 0.60, 1.0), Color(0.90, 0.88, 0.82, 1.0), "BIG HEART TECH")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.82, 0.34, 0.16, 1.0), "BANGA & STARCH"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.08, 0.50, 0.56, 1.0), "WARRI CATFISH"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.16, 1.0), "AKWA OCHA"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.14, 0.50, 0.34, 1.0), "PALM OIL & YAM"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.72, 0.22, 0.36, 1.0), "CORAL & GEORGE"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.86, 0.48, 0.16, 1.0), "EFFURUN SHOES"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.86, 0.80, 0.70, 1.0), "OGBEOGONOGO MARKET", Color(0.08, 0.48, 0.54, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.08, 0.48, 0.54, 1.0), Color(0.98, 0.90, 0.56, 1.0), "ASABA - LAGOS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "ASABA GRA", &"delta_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "WARRI / EFFURUN", &"delta_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_akwa_ibom_arena() -> void:
	active_sky_top = Color(0.16, 0.54, 0.86, 1.0)
	active_sky_horizon = Color(0.88, 0.94, 0.86, 1.0)
	active_venues = [
		{"id": "oron_cbd", "name": "Oron Road Commercial Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.96, 0.56, 0.18, 1.0)},
		{"id": "itam_market", "name": "Itam Kiosk Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "ibom_plaza", "name": "Ibom Plaza Amphitheatre", "short_label": "IBOM", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "aktc_park", "name": "Uyo AKTC Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.94, 0.46, 0.14, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Ewet)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Itam Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.46, 0.54, 0.36, 1.0), 17.0, Color(0.98, 0.98, 0.94, 1.0), Color(0.92, 0.46, 0.12, 1.0))

	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 19.0, 10.6, Color(0.95, 0.95, 0.92, 1.0), Color(0.88, 0.42, 0.10, 1.0), "WELCOME TO AKWA IBOM  •  LAND OF PROMISE")
	gate.name = "AkwaIbomWelcomeGate"
	var plaza := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.8, "IBOM PLAZA AMPHITHEATRE\nAKWA IBOM MULTIPLAYER", Color(0.88, 0.42, 0.10, 1.0))
	plaza.name = "IbomPlazaAmphitheatre"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.5, 14.0, 15, Color(0.88, 0.44, 0.12, 1.0), Color(0.94, 0.94, 0.90, 1.0), "IBOM TROPICANA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.10, 0.50, 0.32, 1.0), Color(0.94, 0.94, 0.90, 1.0), "ORON ROAD PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 12, Color(0.16, 0.44, 0.66, 1.0), Color(0.92, 0.92, 0.88, 1.0), "IBOM AVIATION HUB")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.12, 0.48, 0.36, 1.0), Color(0.94, 0.94, 0.90, 1.0), "UYO SECRETARIAT")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.12, 0.52, 0.32, 1.0), "AFANG & FUFU"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.90, 0.46, 0.14, 1.0), "EDIKANG IKONG"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.48, 0.58, 1.0), "IBENO SEAFOOD"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.16, 1.0), "EKET RAFFIA"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.76, 0.22, 0.30, 1.0), "IBIBIO GEORGE"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.84, 0.52, 0.16, 1.0), "FISHERMAN SOUP"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.86, 0.78, 1.0), "ITAM ULTRA-MODERN MARKET", Color(0.88, 0.42, 0.10, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.90, 0.44, 0.12, 1.0), Color(0.96, 0.96, 0.94, 1.0), "UYO - PH EXPRESS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "EWET HOUSING", &"akwa_ibom_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "IBOM PLAZA / ITAM", &"akwa_ibom_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_plateau_arena() -> void:
	active_sky_top = Color(0.16, 0.44, 0.82, 1.0)
	active_sky_horizon = Color(0.84, 0.90, 0.96, 1.0)
	active_venues = [
		{"id": "terminus_cbd", "name": "Terminus Commercial Hub", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.46, 0.72, 0.98, 1.0)},
		{"id": "terminus_market", "name": "Terminus Highland Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "jos_square", "name": "Jos Highland Civic Square", "short_label": "JOS", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.34, 1.0)},
		{"id": "terminus_park", "name": "Terminus / Bukuru Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.28, 0.54, 0.88, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Rayfield)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Terminus)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.54, 0.50, 0.42, 1.0), 15.5, Color(0.96, 0.94, 0.86, 1.0), Color(0.20, 0.42, 0.68, 1.0))

	var shere := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -114.0), 104.0, 62.0, 46.0, Color(0.36, 0.42, 0.48, 1.0), "SHERE & JOS GRANITE HIGHLANDS  •  TIN CITY")
	shere.name = "JosGraniteHighlands"
	CityKit.spawn_rock_monolith(_city_root, Vector3(-68.0, 0.0, -108.0), 76.0, 46.0, 36.0, Color(0.42, 0.46, 0.48, 1.0), "")
	CityKit.spawn_rock_monolith(_city_root, Vector3(68.0, 0.0, -110.0), 80.0, 50.0, 38.0, Color(0.34, 0.40, 0.46, 1.0), "")

	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.90, 0.90, 0.88, 1.0), Color(0.18, 0.38, 0.64, 1.0), "WELCOME TO PLATEAU STATE  •  PEACE & TOURISM")
	gate.name = "PlateauWelcomeGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "JOS HIGHLAND CIVIC SQUARE\nPLATEAU MULTIPLAYER", Color(0.18, 0.38, 0.64, 1.0))
	sq.name = "JosCivicSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.18, 0.38, 0.66, 1.0), Color(0.88, 0.88, 0.86, 1.0), "TERMINUS TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.38, 1.0), Color(0.88, 0.88, 0.84, 1.0), "JOS HIGHLAND PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.78, 0.56, 0.18, 1.0), Color(0.86, 0.86, 0.82, 1.0), "TIN CITY HERITAGE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.24, 0.44, 0.62, 1.0), Color(0.90, 0.90, 0.88, 1.0), "RAYFIELD HEIGHTS")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.82, 0.22, 0.28, 1.0), "JOS STRAWBERRIES"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.14, 0.52, 0.34, 1.0), "IRISH POTATOES"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.86, 0.52, 0.16, 1.0), "JOS SPICED SUYA"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.18, 0.42, 0.72, 1.0), "TERMINUS PHONES"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.68, 0.24, 0.44, 1.0), "HIGHLAND SWEATERS"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.90, 0.68, 0.16, 1.0), "ACHA & HONEY"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.86, 0.84, 0.80, 1.0), "TERMINUS MAIN MARKET HUB", Color(0.18, 0.38, 0.64, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.18, 0.38, 0.64, 1.0), Color(0.96, 0.94, 0.88, 1.0), "JOS - ABUJA")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "RAYFIELD HALL", &"plateau_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "TERMINUS / BUKURU", &"plateau_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_cross_river_arena() -> void:
	active_sky_top = Color(0.14, 0.54, 0.86, 1.0)
	active_sky_horizon = Color(0.88, 0.94, 0.90, 1.0)
	active_venues = [
		{"id": "marian_cbd", "name": "Marian & Tinapa Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.34, 0.62, 1.0)},
		{"id": "watt_market", "name": "Watt Market Kiosks", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "carnival_square", "name": "Carnival Calabar Square", "short_label": "CRN", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "calabar_park", "name": "Calabar Paradise Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.84, 0.22, 0.50, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Marian)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Watt Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.44, 0.54, 0.40, 1.0), 16.0, Color(0.98, 0.92, 0.58, 1.0), Color(0.80, 0.18, 0.48, 1.0), -68.0)

	var wf := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 42.0, Color(0.08, 0.44, 0.56, 1.0), "CALABAR MARINA WATERFRONT  •  PEOPLE'S PARADISE")
	wf.name = "CalabarMarinaWaterfront"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.5, 10.6, Color(0.95, 0.94, 0.90, 1.0), Color(0.76, 0.16, 0.46, 1.0), "WELCOME TO CROSS RIVER  •  PEOPLE'S PARADISE")
	gate.name = "CalabarCarnivalGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.6, "CARNIVAL CALABAR SQUARE\nCROSS RIVER MULTIPLAYER", Color(0.76, 0.16, 0.46, 1.0))
	sq.name = "CarnivalCalabarSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.76, 0.18, 0.48, 1.0), Color(0.94, 0.94, 0.90, 1.0), "TINAPA TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.10, 0.50, 0.44, 1.0), Color(0.94, 0.94, 0.90, 1.0), "MARIAN PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.88, 0.56, 0.16, 1.0), Color(0.92, 0.92, 0.88, 1.0), "OBUDU EXCHANGE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.14, 0.44, 0.64, 1.0), Color(0.94, 0.94, 0.90, 1.0), "CALABAR TOURISM")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.12, 0.52, 0.34, 1.0), "EDIKANG IKONG"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.80, 0.18, 0.50, 1.0), "CARNIVAL SASHES"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.48, 0.58, 1.0), "CALABAR SEAFOOD"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.88, 0.64, 0.16, 1.0), "EFIK ONYONYO"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.76, 0.24, 0.28, 1.0), "AFANG & LEAF"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.84, 0.52, 0.16, 1.0), "OBUDU HONEY"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.86, 0.78, 1.0), "WATT MAIN MARKET PLAZA", Color(0.76, 0.16, 0.46, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.76, 0.16, 0.46, 1.0), Color(0.98, 0.90, 0.56, 1.0), "CALABAR - UYO")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "MARIAN / HOUSING", &"cross_river_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "WATT / MILLENNIUM", &"cross_river_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_kwara_arena() -> void:
	active_sky_top = Color(0.20, 0.50, 0.80, 1.0)
	active_sky_horizon = Color(0.94, 0.88, 0.78, 1.0)
	active_venues = [
		{"id": "taiwo_cbd", "name": "Taiwo Commercial Strip", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.80, 0.56, 1.0)},
		{"id": "oja_oba", "name": "Oja Oba Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "harmony_plaza", "name": "Ilorin Harmony Plaza", "short_label": "HRM", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.34, 1.0)},
		{"id": "challenge_park", "name": "Challenge Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.16, 0.68, 0.44, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (GRA Fate)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Oja Oba)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.64, 0.50, 0.36, 1.0), 15.5, Color(0.96, 0.90, 0.66, 1.0), Color(0.12, 0.48, 0.36, 1.0))

	var gate := CityKit.spawn_sahel_city_gate(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.78, 0.62, 0.44, 1.0), Color(0.12, 0.46, 0.34, 1.0), "WELCOME TO KWARA STATE  •  STATE OF HARMONY")
	gate.name = "IlorinHeritageGate"
	var plaza := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.8, "ILORIN HARMONY PLAZA\nKWARA MULTIPLAYER", Color(0.12, 0.46, 0.34, 1.0), Color(0.96, 0.80, 0.26, 1.0))
	plaza.name = "IlorinHarmonyPlaza"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.48, 0.36, 1.0), Color(0.88, 0.84, 0.74, 1.0), "TAIWO TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.82, 0.60, 0.18, 1.0), Color(0.88, 0.84, 0.72, 1.0), "HARMONY PLAZA")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.18, 0.38, 0.58, 1.0), Color(0.86, 0.82, 0.74, 1.0), "ILORIN INNOVATION")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.16, 0.44, 0.44, 1.0), Color(0.90, 0.86, 0.78, 1.0), "UNILORIN HUB")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.12, 0.48, 0.36, 1.0), "ILORIN ASO-OFI"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.90, 0.68, 0.18, 1.0), "WARA & TUWO"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.76, 0.24, 0.24, 1.0), "BABOKO POTTERY"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.18, 0.42, 0.68, 1.0), "TAIWO PHONES"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.64, 0.24, 0.44, 1.0), "ADIRE & LACE"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.20, 0.54, 0.32, 1.0), "OFFA POTATO"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.84, 0.76, 0.64, 1.0), "OJA OBA HERITAGE PLAZA", Color(0.12, 0.46, 0.34, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.12, 0.46, 0.34, 1.0), Color(0.96, 0.94, 0.88, 1.0), "ILORIN - LAGOS")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GRA FATE ROAD", &"kwara_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "OJA OBA / TAIWO", &"kwara_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_osun_arena() -> void:
	active_sky_top = Color(0.18, 0.50, 0.82, 1.0)
	active_sky_horizon = Color(0.88, 0.92, 0.84, 1.0)
	active_venues = [
		{"id": "olaiya_cbd", "name": "Olaiya Commercial Hub", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.68, 0.44, 0.94, 1.0)},
		{"id": "oja_oba", "name": "Oja Oba & Batik Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "olaiya_square", "name": "Olaiya Heritage Square", "short_label": "OLY", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "old_garage_park", "name": "Old Garage Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.54, 0.28, 0.78, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Oke-Fia)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Olaiya)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.50, 0.46, 0.34, 1.0), 15.5, Color(0.98, 0.90, 0.56, 1.0), Color(0.46, 0.20, 0.60, 1.0), -68.0)

	var grove := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 42.0, Color(0.10, 0.42, 0.34, 1.0), "OSUN SACRED GROVE & RIVER EDGE  •  LAND OF VIRTUE")
	grove.name = "OsunSacredGroveEdge"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.92, 0.90, 0.84, 1.0), Color(0.46, 0.20, 0.60, 1.0), "WELCOME TO OSUN STATE  •  LAND OF VIRTUE")
	gate.name = "OsunVirtueGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "OLAIYA HERITAGE SQUARE\nOSUN MULTIPLAYER", Color(0.46, 0.20, 0.60, 1.0))
	sq.name = "OlaiyaHeritageSquare"

	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.46, 0.20, 0.62, 1.0), Color(0.90, 0.88, 0.82, 1.0), "OLAIYA HUB")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.14, 0.50, 0.34, 1.0), Color(0.90, 0.88, 0.82, 1.0), "SACRED ARTS TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-54.0, 0.0, -24.0), 14.5, 12.0, 11, Color(0.84, 0.60, 0.16, 1.0), Color(0.88, 0.84, 0.76, 1.0), "IFE HERITAGE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -26.0), 13.0, 12.0, 10, Color(0.18, 0.38, 0.58, 1.0), Color(0.90, 0.88, 0.82, 1.0), "VIRTUE FINANCE")

	for ks: Array in [
		[Vector3(-20.0, 0.0, 19.0), 0.0, Color(0.46, 0.22, 0.64, 1.0), "OSOGBO BATIK"],
		[Vector3(-27.0, 0.0, 19.0), 0.0, Color(0.86, 0.56, 0.16, 1.0), "IYAN & EGUSI"],
		[Vector3(-34.0, 0.0, 19.0), 0.0, Color(0.14, 0.52, 0.34, 1.0), "GROVE CARVINGS"],
		[Vector3(-41.0, 0.0, 19.0), 0.0, Color(0.18, 0.36, 0.66, 1.0), "ADIRE & INDIGO"],
		[Vector3(-20.0, 0.0, 32.0), PI, Color(0.88, 0.68, 0.18, 1.0), "ILESA COCOA"],
		[Vector3(-27.0, 0.0, 32.0), PI, Color(0.20, 0.54, 0.32, 1.0), "FRESH PALM OIL"],
	]:
		CityKit.spawn_market_kiosk(_city_root, ks[0], float(ks[1]), ks[2], String(ks[3]), true)
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.86, 0.80, 0.70, 1.0), "OJA OBA OSOGBO PLAZA", Color(0.46, 0.20, 0.60, 1.0))
	CityKit.spawn_transit_bus(_city_root, Vector3(41.0, 0.0, 2.0), 0.0, Color(0.46, 0.20, 0.60, 1.0), Color(0.98, 0.90, 0.56, 1.0), "OSOGBO - IBADAN")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "OKE-FIA GRA", &"osun_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "OLAIYA / OJA OBA", &"osun_polling_venue_info")
	_spawn_avenue_decor(false, true)


func _build_ondo_arena() -> void:
	active_sky_top = Color(0.18, 0.52, 0.84, 1.0)
	active_sky_horizon = Color(0.96, 0.90, 0.74, 1.0)
	active_venues = [
		{"id": "alagbaka_cbd", "name": "Alagbaka & Adesida Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.96, 0.72, 0.18, 1.0)},
		{"id": "oja_oba", "name": "Oja Oba Akure Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.62, 0.20, 1.0)},
		{"id": "adesida_square", "name": "Oba Adesida Civic Square", "short_label": "SUN", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.24, 1.0)},
		{"id": "benin_ore_park", "name": "Benin-Ore Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.88, 0.54, 0.12, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Alagbaka)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Adesida)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.56, 0.44, 0.30, 1.0), 15.5, Color(0.98, 0.96, 0.88, 1.0), Color(0.90, 0.58, 0.10, 1.0))
	var idanre := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -114.0), 104.0, 60.0, 46.0, Color(0.34, 0.40, 0.34, 1.0), "IDANRE HILLS  •  SUNSHINE STATE")
	idanre.name = "IdanreHillsHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.94, 0.90, 0.80, 1.0), Color(0.86, 0.52, 0.08, 1.0), "WELCOME TO ONDO STATE  •  SUNSHINE STATE")
	gate.name = "OndoSunshineGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "OBA ADESIDA SQUARE\nONDO MULTIPLAYER", Color(0.86, 0.52, 0.08, 1.0))
	sq.name = "ObaAdesidaSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.86, 0.54, 0.10, 1.0), Color(0.92, 0.88, 0.78, 1.0), "ALAGBAKA TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.32, 1.0), Color(0.90, 0.86, 0.76, 1.0), "SUNSHINE COCOA")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.88, 0.82, 0.70, 1.0), "OJA OBA AKURE PLAZA", Color(0.86, 0.52, 0.08, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "ALAGBAKA GRA", &"ondo_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "OBA ADESIDA SQ", &"ondo_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_ekiti_arena() -> void:
	active_sky_top = Color(0.16, 0.44, 0.82, 1.0)
	active_sky_horizon = Color(0.86, 0.92, 0.92, 1.0)
	active_venues = [
		{"id": "campus_cbd", "name": "Ado-Ekiti Campus & Civic Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.32, 0.64, 0.98, 1.0)},
		{"id": "oja_bisi", "name": "Oja Bisi Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "fajuyi_park", "name": "Fajuyi Park Memorial", "short_label": "FAJ", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "ado_park", "name": "Ado-Ekiti Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.20, 0.48, 0.84, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (GRA Campus)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Fajuyi Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.50, 0.48, 0.36, 1.0), 15.5, Color(0.98, 0.94, 0.72, 1.0), Color(0.14, 0.32, 0.66, 1.0))
	var hills := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -114.0), 102.0, 54.0, 42.0, Color(0.24, 0.44, 0.34, 1.0), "IKOGOSI & EKITI HILLS")
	hills.name = "IkogosiHillsHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.92, 0.92, 0.88, 1.0), Color(0.14, 0.32, 0.66, 1.0), "WELCOME TO EKITI STATE  •  FOUNTAIN OF KNOWLEDGE")
	gate.name = "EkitiKnowledgeGate"
	var faj := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.8, "FAJUYI PARK MEMORIAL\nEKITI MULTIPLAYER", Color(0.14, 0.32, 0.66, 1.0), Color(0.98, 0.82, 0.24, 1.0))
	faj.name = "FajuyiParkMemorial"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.14, 0.34, 0.68, 1.0), Color(0.92, 0.90, 0.86, 1.0), "FOUNTAIN OF KNOWLEDGE")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.50, 0.36, 1.0), Color(0.90, 0.90, 0.84, 1.0), "EKITI SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.88, 0.82, 1.0), "OJA BISI MARKET PLAZA", Color(0.14, 0.32, 0.66, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GRA CAMPUS", &"ekiti_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "FAJUYI / OJA BISI", &"ekiti_polling_venue_info")
	_spawn_avenue_decor(false, true)


func _build_ebonyi_arena() -> void:
	active_sky_top = Color(0.18, 0.50, 0.84, 1.0)
	active_sky_horizon = Color(0.92, 0.94, 0.90, 1.0)
	active_venues = [
		{"id": "centenary_cbd", "name": "Centenary City Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.92, 0.94, 0.96, 1.0)},
		{"id": "intl_market", "name": "Abakaliki Int'l Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "ochudo_square", "name": "Ochudo Civic Square", "short_label": "SLT", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "abakaliki_park", "name": "Abakaliki Express Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.16, 0.68, 0.46, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Centenary)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Int'l Mkt)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.62, 0.46, 0.36, 1.0), 15.5, Color(0.98, 0.98, 0.94, 1.0), Color(0.14, 0.48, 0.36, 1.0), -68.0)
	var wf := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 42.0, Color(0.12, 0.42, 0.54, 1.0), "")
	wf.name = "EbonyiRiverWaterfront"
	var flyover := CityKit.spawn_bridge_span(_city_root, Vector3(0.0, 0.0, -88.0), 0.0, 136.0, 6.8, Color(0.96, 0.96, 0.94, 1.0), Color(0.74, 0.16, 0.24, 1.0), "SALT CITY FLYOVER  •  ABAKALIKI")
	flyover.name = "SaltCityFlyover"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.96, 0.94, 1.0), Color(0.14, 0.48, 0.36, 1.0), "WELCOME TO EBONYI STATE  •  SALT OF THE NATION")
	gate.name = "EbonyiSaltGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "OCHUDO CIVIC SQUARE\nEBONYI MULTIPLAYER", Color(0.74, 0.16, 0.24, 1.0))
	sq.name = "OchudoCivicSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.74, 0.18, 0.26, 1.0), Color(0.96, 0.96, 0.94, 1.0), "CENTENARY TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.36, 1.0), Color(0.94, 0.94, 0.92, 1.0), "SALT CITY PLAZA")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.94, 0.92, 0.88, 1.0), "ABAKALIKI INT'L MARKET", Color(0.14, 0.48, 0.36, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "CENTENARY CITY", &"ebonyi_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "INT'L MARKET SQ", &"ebonyi_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_bayelsa_arena() -> void:
	active_sky_top = Color(0.10, 0.46, 0.82, 1.0)
	active_sky_horizon = Color(0.82, 0.92, 0.94, 1.0)
	active_venues = [
		{"id": "okilo_cbd", "name": "Melford Okilo Energy Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.74, 0.98, 1.0)},
		{"id": "swali_market", "name": "Swali Creek Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "okilo_square", "name": "Melford Okilo Square", "short_label": "OXB", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.28, 1.0)},
		{"id": "ekeki_park", "name": "Ekeki Park & Oxbow Jetty", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.14, 0.56, 0.88, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (New Yenagoa)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Swali Creek)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.42, 0.50, 0.40, 1.0), 15.5, Color(0.98, 0.90, 0.52, 1.0), Color(0.08, 0.36, 0.66, 1.0), -68.0)
	var oxbow := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.06, 0.36, 0.62, 1.0), "OXBOW LAKE WATERFRONT  •  GLORY OF ALL LANDS")
	oxbow.name = "OxbowLakeWaterfront"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.92, 0.94, 0.94, 1.0), Color(0.08, 0.36, 0.66, 1.0), "WELCOME TO BAYELSA STATE  •  GLORY OF ALL LANDS")
	gate.name = "BayelsaGloryGate"
	var sq := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 11.8, "MELFORD OKILO SQUARE\nBAYELSA MULTIPLAYER", Color(0.08, 0.36, 0.66, 1.0), Color(0.98, 0.82, 0.24, 1.0))
	sq.name = "MelfordOkiloSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.08, 0.38, 0.68, 1.0), Color(0.92, 0.94, 0.92, 1.0), "GLORY OF ALL LANDS")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.10, 0.50, 0.48, 1.0), Color(0.92, 0.94, 0.92, 1.0), "OXBOW RESORT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.92, 0.88, 1.0), "SWALI CREEK MARKET", Color(0.08, 0.36, 0.66, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "NEW YENAGOA GRA", &"bayelsa_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "SWALI CREEK SQ", &"bayelsa_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_benue_arena() -> void:
	active_sky_top = Color(0.18, 0.54, 0.84, 1.0)
	active_sky_horizon = Color(0.94, 0.90, 0.76, 1.0)
	active_venues = [
		{"id": "high_level_cbd", "name": "High-Level Agro Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.40, 1.0)},
		{"id": "wurukum_market", "name": "Wurukum Market Kiosks", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.20, 1.0)},
		{"id": "food_basket_sq", "name": "Makurdi Food Basket Square", "short_label": "BNU", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.84, 0.24, 1.0)},
		{"id": "north_bank_park", "name": "North Bank Benue Links Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.16, 0.58, 0.28, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (High-Level GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Wurukum Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.54, 0.44, 0.30, 1.0), 15.5, Color(0.98, 0.90, 0.44, 1.0), Color(0.14, 0.54, 0.24, 1.0), -68.0)
	var river := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.10, 0.42, 0.52, 1.0), "")
	river.name = "RiverBenueWaterfront"
	var bridge := CityKit.spawn_bridge_span(_city_root, Vector3(0.0, 0.0, -88.0), 0.0, 134.0, 6.8, Color(0.14, 0.52, 0.24, 1.0), Color(0.96, 0.84, 0.24, 1.0), "RIVER BENUE BRIDGE  •  FOOD BASKET")
	bridge.name = "RiverBenueBridge"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.96, 0.94, 1.0), Color(0.14, 0.54, 0.24, 1.0), "WELCOME TO BENUE STATE  •  FOOD BASKET")
	gate.name = "BenueFoodBasketGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "MAKURDI FOOD BASKET SQUARE\nBENUE MULTIPLAYER", Color(0.14, 0.54, 0.24, 1.0))
	sq.name = "MakurdiFoodBasketSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.14, 0.54, 0.24, 1.0), Color(0.94, 0.92, 0.84, 1.0), "FOOD BASKET TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.90, 0.56, 0.12, 1.0), Color(0.94, 0.92, 0.84, 1.0), "BENUE AGRO EXCHANGE")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.86, 0.74, 1.0), "WURUKUM MARKET PLAZA", Color(0.14, 0.54, 0.24, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "HIGH-LEVEL GRA", &"benue_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "WURUKUM SQUARE", &"benue_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_kogi_arena() -> void:
	active_sky_top = Color(0.16, 0.50, 0.80, 1.0)
	active_sky_horizon = Color(0.95, 0.89, 0.76, 1.0)
	active_venues = [
		{"id": "confluence_cbd", "name": "Confluence Boulevard Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.20, 0.72, 0.88, 1.0)},
		{"id": "lokoja_market", "name": "Lokoja Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.64, 0.22, 1.0)},
		{"id": "confluence_sq", "name": "Confluence Unity Square", "short_label": "KGI", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
		{"id": "felele_park", "name": "Felele Crossroads Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.14, 0.54, 0.66, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Lokoja GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Ganaja Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.58, 0.44, 0.30, 1.0), 15.5, Color(0.96, 0.84, 0.44, 1.0), Color(0.10, 0.44, 0.56, 1.0), -68.0)
	var water := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 46.0, Color(0.10, 0.44, 0.58, 1.0), "")
	water.name = "NigerBenueConfluence"
	var bridge := CityKit.spawn_bridge_span(_city_root, Vector3(0.0, 0.0, -88.0), 0.0, 134.0, 6.8, Color(0.10, 0.44, 0.56, 1.0), Color(0.96, 0.82, 0.30, 1.0), "CONFLUENCE BRIDGE  •  LOKOJA")
	bridge.name = "ConfluenceBridge"
	var patti := CityKit.spawn_rock_monolith(_city_root, Vector3(-56.0, 0.0, -124.0), 108.0, 48.0, 44.0, Color(0.42, 0.40, 0.32, 1.0), "MOUNT PATTI  •  LOKOJA")
	patti.name = "MountPattiHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.94, 0.92, 0.86, 1.0), Color(0.10, 0.44, 0.56, 1.0), "WELCOME TO KOGI STATE  •  CONFLUENCE STATE")
	gate.name = "KogiConfluenceGate"
	var sq := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 12.0, "CONFLUENCE UNITY SQUARE\nKOGI MULTIPLAYER", Color(0.10, 0.44, 0.56, 1.0), Color(0.96, 0.80, 0.28, 1.0))
	sq.name = "ConfluenceUnitySquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.44, 0.56, 1.0), Color(0.94, 0.92, 0.86, 1.0), "CONFLUENCE TOWER")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.54, 0.36, 0.22, 1.0), Color(0.92, 0.90, 0.84, 1.0), "AJAOKUTA EXCHANGE")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.86, 0.76, 1.0), "LOKOJA CENTRAL MARKET", Color(0.10, 0.44, 0.56, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "LOKOJA GRA HALL", &"kogi_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "GANAJA SQUARE", &"kogi_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_nasarawa_arena() -> void:
	active_sky_top = Color(0.22, 0.54, 0.84, 1.0)
	active_sky_horizon = Color(0.96, 0.89, 0.74, 1.0)
	active_venues = [
		{"id": "minerals_cbd", "name": "Solid Minerals Secretariat CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.88, 0.62, 0.24, 1.0)},
		{"id": "lafia_market", "name": "Lafia & Mararaba Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.64, 0.20, 1.0)},
		{"id": "lafia_square", "name": "Lafia Solid Minerals Square", "short_label": "NSR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.96, 0.82, 0.30, 1.0)},
		{"id": "lafia_park", "name": "Lafia Interstate Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.68, 0.42, 0.14, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Lafia GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Mararaba Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.62, 0.46, 0.32, 1.0), 15.5, Color(0.98, 0.94, 0.84, 1.0), Color(0.68, 0.42, 0.14, 1.0))
	var eggon := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -114.0), 102.0, 56.0, 44.0, Color(0.50, 0.42, 0.34, 1.0), "EGGON HILLS  •  SOLID MINERALS")
	eggon.name = "EggonHillsHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.88, 1.0), Color(0.68, 0.42, 0.14, 1.0), "WELCOME TO NASARAWA  •  SOLID MINERALS")
	gate.name = "NasarawaMineralsGate"
	var sq := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 12.2, "LAFIA SOLID MINERALS SQUARE\nNASARAWA MULTIPLAYER", Color(0.68, 0.42, 0.14, 1.0), Color(0.96, 0.82, 0.30, 1.0))
	sq.name = "LafiaCivicSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.68, 0.42, 0.14, 1.0), Color(0.94, 0.92, 0.86, 1.0), "SOLID MINERALS HQ")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.34, 1.0), Color(0.94, 0.92, 0.86, 1.0), "LAFIA SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.86, 0.76, 1.0), "LAFIA & MARARABA MARKET", Color(0.68, 0.42, 0.14, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "LAFIA GRA HALL", &"nasarawa_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "MARARABA SQUARE", &"nasarawa_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_niger_arena() -> void:
	active_sky_top = Color(0.20, 0.50, 0.84, 1.0)
	active_sky_horizon = Color(0.96, 0.88, 0.72, 1.0)
	active_venues = [
		{"id": "bosso_cbd", "name": "Bosso Power Grid Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.28, 0.64, 0.98, 1.0)},
		{"id": "kure_market", "name": "Kure Ultra-Modern Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.20, 1.0)},
		{"id": "minna_square", "name": "Minna Power Civic Square", "short_label": "PWR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.28, 1.0)},
		{"id": "abdulsalami_park", "name": "Abdulsalami Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.12, 0.38, 0.72, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Minna GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Bosso Road)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.64, 0.48, 0.34, 1.0), 15.5, Color(0.98, 0.86, 0.34, 1.0), Color(0.12, 0.34, 0.68, 1.0))
	var zuma := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -118.0), 116.0, 74.0, 54.0, Color(0.32, 0.28, 0.26, 1.0), "ZUMA ROCK  •  NIGER POWER STATE")
	zuma.name = "ZumaRockHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.88, 1.0), Color(0.12, 0.34, 0.68, 1.0), "WELCOME TO NIGER STATE  •  POWER STATE")
	gate.name = "NigerPowerGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "MINNA POWER SQUARE\nNIGER MULTIPLAYER", Color(0.12, 0.34, 0.68, 1.0))
	sq.name = "MinnaPowerSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.34, 0.68, 1.0), Color(0.94, 0.94, 0.90, 1.0), "KAINJI & SHIRORO HQ")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.88, 0.62, 0.14, 1.0), Color(0.94, 0.92, 0.86, 1.0), "MINNA SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.88, 0.78, 1.0), "KURE ULTRA-MODERN MARKET", Color(0.12, 0.34, 0.68, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "MINNA GRA HALL", &"niger_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "BOSSO ROAD SQ", &"niger_polling_venue_info")
	_spawn_avenue_decor(true, false)


func _build_katsina_arena() -> void:
	active_sky_top = Color(0.26, 0.56, 0.86, 1.0)
	active_sky_horizon = Color(0.98, 0.88, 0.70, 1.0)
	active_venues = [
		{"id": "katsina_cbd", "name": "Katsina Secretariat CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.90, 0.58, 0.24, 1.0)},
		{"id": "central_market", "name": "Katsina Central & Chake Mkt", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "gobarau_sq", "name": "Gobarau Heritage Square", "short_label": "GBR", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.32, 1.0)},
		{"id": "kaura_park", "name": "Kofar Kaura KTSTA Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.74, 0.36, 0.18, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Katsina GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Kofar Marusa)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.74, 0.56, 0.38, 1.0), 15.5, Color(0.98, 0.90, 0.62, 1.0), Color(0.70, 0.34, 0.16, 1.0))
	CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -122.0), 112.0, 38.0, 38.0, Color(0.68, 0.48, 0.30, 1.0), "SAHEL HORIZON  •  KATSINA")
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.84, 0.62, 0.40, 1.0), Color(0.66, 0.30, 0.14, 1.0), "KOFAR SAURI GATE  •  KATSINA")
	gate.name = "KatsinaHospitalityGate"
	var minaret := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 15.2, "GOBARAU HERITAGE MINARET\nKATSINA MULTIPLAYER", Color(0.72, 0.44, 0.24, 1.0), Color(0.96, 0.84, 0.36, 1.0))
	minaret.name = "GobarauHeritageSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.70, 0.36, 0.18, 1.0), Color(0.96, 0.92, 0.82, 1.0), "KATSINA SECRETARIAT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.32, 1.0), Color(0.94, 0.90, 0.80, 1.0), "COTTON EXCHANGE")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.82, 0.68, 1.0), "KATSINA CENTRAL MARKET", Color(0.70, 0.34, 0.16, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "KATSINA GRA HALL", &"katsina_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "KOFAR MARUSA SQ", &"katsina_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_jigawa_arena() -> void:
	active_sky_top = Color(0.24, 0.56, 0.86, 1.0)
	active_sky_horizon = Color(0.98, 0.89, 0.72, 1.0)
	active_venues = [
		{"id": "kiyawa_cbd", "name": "Kiyawa Road Solar Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.50, 1.0)},
		{"id": "shuwarin_market", "name": "Shuwarin & Dutse Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "dutse_square", "name": "Dutse New World Square", "short_label": "JGW", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.30, 1.0)},
		{"id": "dutse_park", "name": "Dutse Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.14, 0.56, 0.36, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Dutse GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Kiyawa Rd)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.72, 0.56, 0.38, 1.0), 15.5, Color(0.98, 0.88, 0.42, 1.0), Color(0.14, 0.54, 0.34, 1.0))
	var rocks := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -114.0), 104.0, 56.0, 44.0, Color(0.56, 0.44, 0.32, 1.0), "DUTSE ROCK OUTCROPS  •  JIGAWA")
	rocks.name = "DutseRockOutcropsHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.88, 1.0), Color(0.14, 0.54, 0.34, 1.0), "WELCOME TO JIGAWA  •  THE NEW WORLD")
	gate.name = "JigawaNewWorldGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "DUTSE NEW WORLD SQUARE\nJIGAWA MULTIPLAYER", Color(0.14, 0.54, 0.34, 1.0))
	sq.name = "DutseNewWorldSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.14, 0.54, 0.34, 1.0), Color(0.96, 0.94, 0.88, 1.0), "JIGAWA NEW WORLD HQ")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.88, 0.62, 0.14, 1.0), Color(0.96, 0.94, 0.88, 1.0), "SAHEL SOLAR GRID")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.88, 0.78, 1.0), "SHUWARIN MARKET PLAZA", Color(0.14, 0.54, 0.34, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "DUTSE GRA HALL", &"jigawa_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "KIYAWA ROAD SQ", &"jigawa_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_kebbi_arena() -> void:
	active_sky_top = Color(0.20, 0.54, 0.84, 1.0)
	active_sky_horizon = Color(0.96, 0.89, 0.74, 1.0)
	active_venues = [
		{"id": "kebbi_cbd", "name": "Kebbi Agro-Equity Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.22, 0.74, 0.68, 1.0)},
		{"id": "birnin_market", "name": "Birnin Kebbi Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "equity_square", "name": "Birnin Kebbi Equity Square", "short_label": "KBI", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
		{"id": "birnin_park", "name": "Birnin Kebbi Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.52, 0.48, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Kebbi GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (AB Way Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.70, 0.54, 0.36, 1.0), 15.5, Color(0.98, 0.88, 0.44, 1.0), Color(0.10, 0.50, 0.46, 1.0), -68.0)
	var river := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.10, 0.48, 0.54, 1.0), "ARGUNGU FISHING RIVER  •  KEBBI")
	river.name = "ArgunguRiverWaterfront"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.94, 0.88, 0.74, 1.0), Color(0.10, 0.50, 0.46, 1.0), "ARGUNGU HERITAGE ARCH  •  KEBBI")
	gate.name = "ArgunguHeritageGate"
	var sq := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 12.2, "BIRNIN KEBBI EQUITY SQUARE\nKEBBI MULTIPLAYER", Color(0.10, 0.50, 0.46, 1.0), Color(0.98, 0.84, 0.30, 1.0))
	sq.name = "KebbiEquitySquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.50, 0.46, 1.0), Color(0.96, 0.94, 0.88, 1.0), "KEBBI LAKE RICE HQ")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.86, 0.60, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "EQUITY SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.88, 0.78, 1.0), "BIRNIN KEBBI MARKET", Color(0.10, 0.50, 0.46, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "KEBBI GRA HALL", &"kebbi_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "AHMADU BELLO SQ", &"kebbi_polling_venue_info")
	_spawn_avenue_decor(false, true)


func _build_sokoto_arena() -> void:
	active_sky_top = Color(0.28, 0.56, 0.86, 1.0)
	active_sky_horizon = Color(0.98, 0.88, 0.68, 1.0)
	active_venues = [
		{"id": "caliphate_cbd", "name": "Caliphate Secretariat CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.72, 0.60, 1.0)},
		{"id": "old_market", "name": "Sokoto Old & Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.22, 1.0)},
		{"id": "caliphate_sq", "name": "Sultan Abubakar Square", "short_label": "SKT", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
		{"id": "sokoto_park", "name": "Sokoto Central Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.12, 0.42, 0.38, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Sokoto GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Sultan Way)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.76, 0.58, 0.38, 1.0), 15.5, Color(0.98, 0.86, 0.40, 1.0), Color(0.12, 0.40, 0.36, 1.0))
	CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -122.0), 114.0, 40.0, 40.0, Color(0.72, 0.54, 0.34, 1.0), "RIMA VALLEY HORIZON  •  SOKOTO")
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.92, 0.82, 0.64, 1.0), Color(0.12, 0.40, 0.36, 1.0), "SOKOTO CALIPHATE ARCH")
	gate.name = "SokotoCaliphateGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.6, "SULTAN ABUBAKAR SQUARE\nSOKOTO MULTIPLAYER", Color(0.12, 0.40, 0.36, 1.0))
	sq.name = "SokotoCaliphateSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.40, 0.36, 1.0), Color(0.96, 0.92, 0.84, 1.0), "CALIPHATE SECRETARIAT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.72, 0.24, 0.18, 1.0), Color(0.96, 0.92, 0.84, 1.0), "RED LEATHER EXCHANGE")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.86, 0.74, 1.0), "SOKOTO OLD MARKET", Color(0.12, 0.40, 0.36, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "SOKOTO GRA HALL", &"sokoto_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "SULTAN ABUBAKAR", &"sokoto_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_zamfara_arena() -> void:
	active_sky_top = Color(0.24, 0.54, 0.86, 1.0)
	active_sky_horizon = Color(0.98, 0.89, 0.72, 1.0)
	active_venues = [
		{"id": "gusau_cbd", "name": "Gusau Agro-Gold Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.94, 0.72, 0.20, 1.0)},
		{"id": "tudun_wada_mkt", "name": "Tudun Wada & Gusau Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.20, 1.0)},
		{"id": "gusau_square", "name": "Gusau Farming Pride Square", "short_label": "ZMF", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.28, 1.0)},
		{"id": "gusau_park", "name": "Gusau Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.82, 0.56, 0.14, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Gusau GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Tudun Wada)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.70, 0.54, 0.36, 1.0), 15.5, Color(0.98, 0.96, 0.88, 1.0), Color(0.82, 0.56, 0.12, 1.0))
	var rock := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -116.0), 106.0, 62.0, 46.0, Color(0.46, 0.38, 0.30, 1.0), "KWATARKWASHI ROCK  •  ZAMFARA")
	rock.name = "KwatarkwashiRockHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.4, Color(0.96, 0.94, 0.86, 1.0), Color(0.82, 0.56, 0.12, 1.0), "WELCOME TO ZAMFARA  •  FARMING PRIDE")
	gate.name = "ZamfaraPrideGate"
	var sq := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 12.2, "GUSAU FARMING PRIDE SQUARE\nZAMFARA MULTIPLAYER", Color(0.14, 0.48, 0.28, 1.0), Color(0.96, 0.80, 0.22, 1.0))
	sq.name = "GusauCivicSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.82, 0.56, 0.12, 1.0), Color(0.96, 0.94, 0.86, 1.0), "ZAMFARA AGRO-GOLD")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.28, 1.0), Color(0.96, 0.94, 0.86, 1.0), "GUSAU SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.88, 0.76, 1.0), "TUDUN WADA MARKET", Color(0.82, 0.56, 0.12, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GUSAU GRA HALL", &"zamfara_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "TUDUN WADA SQ", &"zamfara_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_adamawa_arena() -> void:
	active_sky_top = Color(0.18, 0.52, 0.84, 1.0)
	active_sky_horizon = Color(0.95, 0.89, 0.74, 1.0)
	active_venues = [
		{"id": "yola_cbd", "name": "Yola Secretariat & AUN CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.22, 0.72, 0.86, 1.0)},
		{"id": "jimeta_market", "name": "Jimeta Ultra-Modern Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "yola_square", "name": "Yola Land of Beauty Square", "short_label": "ADM", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.84, 0.30, 1.0)},
		{"id": "jimeta_park", "name": "Jimeta Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.48, 0.58, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Yola GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Jimeta Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.62, 0.48, 0.34, 1.0), 15.5, Color(0.98, 0.88, 0.44, 1.0), Color(0.10, 0.46, 0.56, 1.0), -68.0)
	var river := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.10, 0.44, 0.56, 1.0), "")
	river.name = "YolaBenueWaterfront"
	var bridge := CityKit.spawn_bridge_span(_city_root, Vector3(0.0, 0.0, -88.0), 0.0, 134.0, 6.8, Color(0.10, 0.46, 0.56, 1.0), Color(0.98, 0.86, 0.36, 1.0), "JIMETA-YOLA BRIDGE  •  ADAMAWA")
	bridge.name = "YolaBenueBridge"
	var mandara := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -150.0), 116.0, 62.0, 42.0, Color(0.46, 0.42, 0.36, 1.0), "MANDARA HILLS  •  ADAMAWA")
	mandara.name = "MandaraHillsHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.96, 0.94, 0.86, 1.0), Color(0.10, 0.46, 0.56, 1.0), "WELCOME TO ADAMAWA  •  LAND OF BEAUTY")
	gate.name = "AdamawaBeautyGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "YOLA LAND OF BEAUTY SQUARE\nADAMAWA MULTIPLAYER", Color(0.10, 0.46, 0.56, 1.0))
	sq.name = "YolaBeautySquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.46, 0.56, 1.0), Color(0.96, 0.94, 0.88, 1.0), "ADAMAWA SECRETARIAT")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.88, 0.62, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "YOLA ACADEMIC HUB")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.88, 0.78, 1.0), "JIMETA MODERN MARKET", Color(0.10, 0.46, 0.56, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "YOLA GRA HALL", &"adamawa_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "JIMETA SQUARE", &"adamawa_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_bauchi_arena() -> void:
	active_sky_top = Color(0.24, 0.54, 0.86, 1.0)
	active_sky_horizon = Color(0.97, 0.88, 0.72, 1.0)
	active_venues = [
		{"id": "yankari_cbd", "name": "Yankari Tourism & ATBU CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.90, 0.60, 0.22, 1.0)},
		{"id": "wunti_market", "name": "Wunti & Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "atb_square", "name": "ATB Civic Square", "short_label": "BCH", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.34, 1.0)},
		{"id": "bauchi_park", "name": "Bauchi Central Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.74, 0.42, 0.16, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Bauchi GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Wunti Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.68, 0.52, 0.34, 1.0), 15.5, Color(0.98, 0.94, 0.84, 1.0), Color(0.74, 0.42, 0.16, 1.0))
	var yankari := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -118.0), 108.0, 50.0, 42.0, Color(0.54, 0.44, 0.30, 1.0), "YANKARI SAVANNAH  •  BAUCHI")
	yankari.name = "YankariSavannahHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.88, 0.68, 0.46, 1.0), Color(0.74, 0.42, 0.16, 1.0), "WUNTI HERITAGE GATE  •  BAUCHI")
	gate.name = "WuntiHeritageGate"
	var sq := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 12.6, "ABUBAKAR TAFAWA BALEWA SQUARE\nBAUCHI MULTIPLAYER", Color(0.74, 0.42, 0.16, 1.0), Color(0.98, 0.88, 0.44, 1.0))
	sq.name = "ATBCivicSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.74, 0.42, 0.16, 1.0), Color(0.96, 0.94, 0.86, 1.0), "YANKARI TOURISM HQ")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.14, 0.48, 0.32, 1.0), Color(0.96, 0.94, 0.86, 1.0), "BAUCHI SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.86, 0.74, 1.0), "WUNTI CENTRAL MARKET", Color(0.74, 0.42, 0.16, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "BAUCHI GRA HALL", &"bauchi_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "WUNTI SQUARE", &"bauchi_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_gombe_arena() -> void:
	active_sky_top = Color(0.22, 0.54, 0.86, 1.0)
	active_sky_horizon = Color(0.97, 0.89, 0.72, 1.0)
	active_venues = [
		{"id": "dadin_kowa_cbd", "name": "Dadin Kowa Energy Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.54, 1.0)},
		{"id": "gombe_market", "name": "Gombe Main & Pantami Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "jewel_square", "name": "Gombe Jewel Civic Square", "short_label": "GMB", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.30, 1.0)},
		{"id": "gombe_line_park", "name": "Gombe Line Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.12, 0.56, 0.38, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Gombe GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Pantami Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.66, 0.50, 0.34, 1.0), 15.5, Color(0.98, 0.88, 0.38, 1.0), Color(0.12, 0.54, 0.36, 1.0))
	var tangale := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -116.0), 86.0, 72.0, 48.0, Color(0.42, 0.38, 0.34, 1.0), "TANGALE PEAK  •  GOMBE")
	tangale.name = "TangalePeakHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.96, 0.94, 0.88, 1.0), Color(0.12, 0.54, 0.36, 1.0), "WELCOME TO GOMBE  •  JEWEL IN SAVANNAH")
	gate.name = "GombeJewelGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.2, "GOMBE JEWEL SQUARE\nGOMBE MULTIPLAYER", Color(0.12, 0.54, 0.36, 1.0))
	sq.name = "GombeJewelSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.12, 0.54, 0.36, 1.0), Color(0.96, 0.94, 0.88, 1.0), "DADIN KOWA ENERGY")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.88, 0.64, 0.16, 1.0), Color(0.96, 0.94, 0.88, 1.0), "JEWEL SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.88, 0.78, 1.0), "GOMBE MAIN MARKET", Color(0.12, 0.54, 0.36, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "GOMBE GRA HALL", &"gombe_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "PANTAMI SQUARE", &"gombe_polling_venue_info")
	_spawn_avenue_decor(false, false)


func _build_taraba_arena() -> void:
	active_sky_top = Color(0.14, 0.50, 0.84, 1.0)
	active_sky_horizon = Color(0.88, 0.94, 0.84, 1.0)
	active_venues = [
		{"id": "mambilla_cbd", "name": "Mambilla Highland Tea CBD", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.24, 0.78, 0.44, 1.0)},
		{"id": "jalingo_market", "name": "Jalingo Central Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.68, 0.22, 1.0)},
		{"id": "nature_square", "name": "Jalingo Nature's Gift Square", "short_label": "TRB", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.86, 0.30, 1.0)},
		{"id": "jalingo_park", "name": "Jalingo Express Motor Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.54, 0.30, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Jalingo GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Roadblock Sq)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.46, 0.52, 0.36, 1.0), 15.5, Color(0.98, 0.88, 0.42, 1.0), Color(0.10, 0.52, 0.28, 1.0), -68.0)
	var river := CityKit.spawn_waterfront_promenade(_city_root, Vector3(0.0, 0.0, -70.0), 156.0, 44.0, Color(0.08, 0.46, 0.52, 1.0), "RIVER TARABA WATERFRONT  •  JALINGO")
	river.name = "RiverTarabaWaterfront"
	var mambilla := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -150.0), 120.0, 74.0, 42.0, Color(0.18, 0.46, 0.28, 1.0), "MAMBILLA PLATEAU  •  TARABA")
	mambilla.name = "MambillaPlateauHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.6, Color(0.94, 0.94, 0.88, 1.0), Color(0.10, 0.52, 0.28, 1.0), "WELCOME TO TARABA  •  NATURE'S GIFT")
	gate.name = "TarabaNatureGate"
	var sq := CityKit.spawn_heritage_tower(_city_root, Vector3.ZERO, 12.2, "JALINGO NATURE'S GIFT SQUARE\nTARABA MULTIPLAYER", Color(0.10, 0.52, 0.28, 1.0), Color(0.98, 0.86, 0.30, 1.0))
	sq.name = "JalingoNatureSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -46.0), 16.0, 14.0, 14, Color(0.10, 0.52, 0.28, 1.0), Color(0.94, 0.94, 0.88, 1.0), "MAMBILLA TEA HQ")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -50.0), 14.0, 13.0, 12, Color(0.12, 0.46, 0.58, 1.0), Color(0.94, 0.94, 0.88, 1.0), "MAMBILLA HYDRO GRID")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.90, 0.90, 0.82, 1.0), "JALINGO CENTRAL MARKET", Color(0.10, 0.52, 0.28, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "JALINGO GRA HALL", &"taraba_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "ROADBLOCK SQUARE", &"taraba_polling_venue_info")
	_spawn_avenue_decor(true, true)


func _build_yobe_arena() -> void:
	active_sky_top = Color(0.28, 0.56, 0.88, 1.0)
	active_sky_horizon = Color(0.99, 0.88, 0.66, 1.0)
	active_venues = [
		{"id": "sahel_cbd", "name": "Sahel Agro-Livestock Towers", "short_label": "CBD", "pos": Vector3(-42.0, 0.0, -38.0), "color": Color(0.96, 0.74, 0.24, 1.0)},
		{"id": "potiskum_market", "name": "Damaturu & Potiskum Market", "short_label": "MKT", "pos": Vector3(-38.0, 0.0, 34.0), "color": Color(0.96, 0.66, 0.20, 1.0)},
		{"id": "damaturu_square", "name": "Damaturu Sahel Square", "short_label": "YBE", "pos": Vector3(0.0, 0.0, 0.0), "color": Color(0.98, 0.88, 0.34, 1.0)},
		{"id": "damaturu_park", "name": "Damaturu Yobe Line Park", "short_label": "PARK", "pos": Vector3(44.0, 0.0, 4.0), "color": Color(0.10, 0.48, 0.50, 1.0)},
		{"id": "unit_001", "name": "Polling Unit 001 (Damaturu GRA)", "short_label": "PU1", "pos": Vector3(36.0, 0.0, -38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
		{"id": "unit_002", "name": "Polling Unit 002 (Potiskum Rd)", "short_label": "PU2", "pos": Vector3(34.0, 0.0, 38.0), "color": Color(0.32, 0.88, 0.54, 1.0)},
	]
	_build_base_ground_and_bounds(Color(0.78, 0.62, 0.40, 1.0), 15.5, Color(0.98, 0.96, 0.88, 1.0), Color(0.86, 0.62, 0.16, 1.0))
	var dunes := CityKit.spawn_rock_monolith(_city_root, Vector3(0.0, 0.0, -118.0), 124.0, 46.0, 44.0, Color(0.84, 0.66, 0.36, 1.0), "SAHEL GOLDEN DUNES  •  YOBE 37 / 37")
	dunes.name = "SahelGoldenDunesHorizon"
	var gate := CityKit.spawn_monument_arch(_city_root, Vector3(0.0, 0.0, 56.0), 0.0, 18.0, 10.8, Color(0.92, 0.80, 0.56, 1.0), Color(0.10, 0.48, 0.50, 1.0), "PRIDE OF THE SAHEL  •  37 / 37 NIGERIA LIVE!")
	gate.name = "YobeSahelGate"
	var sq := CityKit.spawn_civic_pavilion(_city_root, Vector3.ZERO, 12.6, "DAMATURU SAHEL SQUARE\nYOBE MULTIPLAYER • 37/37!", Color(0.10, 0.48, 0.50, 1.0))
	sq.name = "DamaturuSahelSquare"
	CityKit.spawn_skyscraper(_city_root, Vector3(-48.0, 0.0, -48.0), 16.0, 14.0, 14, Color(0.86, 0.62, 0.16, 1.0), Color(0.96, 0.94, 0.86, 1.0), "SAHEL LIVESTOCK HQ")
	CityKit.spawn_skyscraper(_city_root, Vector3(-26.0, 0.0, -52.0), 14.0, 13.0, 12, Color(0.10, 0.48, 0.50, 1.0), Color(0.96, 0.94, 0.86, 1.0), "YOBE SECRETARIAT")
	CityKit.spawn_commercial_plaza(_city_root, Vector3(-34.0, 0.0, 48.0), PI, 24.0, 8.0, 3, Color(0.92, 0.86, 0.72, 1.0), "DAMATURU & POTISKUM MKT", Color(0.86, 0.62, 0.16, 1.0))
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(36.0, 0.0, -38.0), 0.0, "POLLING UNIT 001", "DAMATURU GRA", &"yobe_polling_venue_info")
	CityKit.spawn_polling_venue_canopy(_city_root, Vector3(34.0, 0.0, 38.0), PI, "POLLING UNIT 002", "POTISKUM ROAD", &"yobe_polling_venue_info")
	_spawn_avenue_decor(false, false)
