class_name NigeriaStatesCatalog
extends RefCounted
## Complete Registry of Nigeria's 36 States + FCT Abuja (37 Playable Map Regions).
##
## Tracks real geopolitical zones, capitals, geographic map coordinates, signature
## landmarks, venues, and live hand-crafted rollout status (Flagship-First order:
## #1 Lagos -> #2 FCT Abuja -> #3 Abia -> #4 Imo -> #5 Rivers -> #6 Kano -> all 37).

const ZONE_COLORS: Dictionary = {
	"South-West": Color(0.20, 0.76, 0.48, 1.0),
	"South-East": Color(0.95, 0.72, 0.24, 1.0),
	"South-South": Color(0.24, 0.68, 0.92, 1.0),
	"North-Central": Color(0.70, 0.56, 0.94, 1.0),
	"North-West": Color(0.94, 0.52, 0.30, 1.0),
	"North-East": Color(0.92, 0.42, 0.52, 1.0),
}

const STATES: Array[Dictionary] = [
	# --- SOUTH-WEST (6) ---
	{
		"id": "lagos", "name": "Lagos", "capital": "Ikeja", "zone": "South-West",
		"map_pos": Vector2(0.14, 0.78), "status": "live", "build_order": 1,
		"scene_path": "res://scenes/states/lagos_playground.tscn",
		"landmarks": "Marina & VI Skyscrapers, Balogun Kiosk Market, Eko Freedom Roundabout, Ojuelegba Motor Park, Ilupeju & Balogun Polling Units",
		"venues": ["Marina Skyscrapers", "Balogun Kiosk Market", "Eko Roundabout", "Ojuelegba Motor Park", "Polling Unit 001 & 002"],
	},
	{
		"id": "ogun", "name": "Ogun", "capital": "Abeokuta", "zone": "South-West",
		"map_pos": Vector2(0.15, 0.71), "status": "live", "build_order": 11,
		"scene_path": "res://scenes/states/ogun_playground.tscn",
		"landmarks": "Olumo Rock Granite Ridge, Abeokuta Civic Plaza, Kuto & Itoku Adire Kiosks, Gateway Park & Abeokuta Polling Units",
		"venues": ["Oke-Mosan Gateway Towers", "Kuto & Itoku Market", "Abeokuta Civic Plaza", "Gateway Motor Park", "Oke-Mosan & Kuto Polling Units"],
	},
	{
		"id": "oyo", "name": "Oyo", "capital": "Ibadan", "zone": "South-West",
		"map_pos": Vector2(0.18, 0.61), "status": "live", "build_order": 7,
		"scene_path": "res://scenes/states/oyo_playground.tscn",
		"landmarks": "Cocoa House Tower (1965), Mapo Hall Classical Square, Bodija Amala & Trade Kiosks, Iwo Road Park & Ibadan Polling Units",
		"venues": ["Cocoa House & Dugbe CBD", "Bodija Kiosk Market", "Mapo Hall Square", "Iwo Road Motor Park", "Bodija Estate & Dugbe Polling Units"],
	},
	{
		"id": "osun", "name": "Osun", "capital": "Osogbo", "zone": "South-West",
		"map_pos": Vector2(0.255, 0.665), "status": "live", "build_order": 19,
		"scene_path": "res://scenes/states/osun_playground.tscn",
		"landmarks": "Osun Sacred Grove & River Edge, Olaiya Heritage Square, Oja Oba Batik Kiosks, Old Garage Park & Osogbo Polling Units",
		"venues": ["Olaiya Commercial Hub", "Oja Oba & Batik Market", "Olaiya Heritage Square", "Old Garage Motor Park", "Oke-Fia & Olaiya Polling Units"],
	},
	{
		"id": "ondo", "name": "Ondo", "capital": "Akure", "zone": "South-West",
		"map_pos": Vector2(0.295, 0.72), "status": "live", "build_order": 20,
		"scene_path": "res://scenes/states/ondo_playground.tscn",
		"landmarks": "Idanre Hills Horizon, Oba Adesida Square, Alagbaka Towers, Oja Oba Cocoa Kiosks & Akure Polling Units",
		"venues": ["Alagbaka & Adesida Towers", "Oja Oba Akure Market", "Oba Adesida Civic Square", "Benin-Ore Motor Park", "Alagbaka & Adesida Polling Units"],
	},
	{
		"id": "ekiti", "name": "Ekiti", "capital": "Ado-Ekiti", "zone": "South-West",
		"map_pos": Vector2(0.34, 0.615), "status": "live", "build_order": 21,
		"scene_path": "res://scenes/states/ekiti_playground.tscn",
		"landmarks": "Ikogosi & Ekiti Hills, Fajuyi Park Memorial, Campus Corridor Towers, Oja Bisi Market & Ado-Ekiti Polling Units",
		"venues": ["Ado-Ekiti Campus & Civic Towers", "Oja Bisi Market", "Fajuyi Park Memorial", "Ado-Ekiti Motor Park", "GRA Campus & Fajuyi Polling Units"],
	},
	# --- SOUTH-EAST (5) ---
	{
		"id": "abia", "name": "Abia", "capital": "Umuahia", "zone": "South-East",
		"map_pos": Vector2(0.58, 0.79), "status": "live", "build_order": 3,
		"scene_path": "res://scenes/states/abia_playground.tscn",
		"landmarks": "Ariaria International Leather & Trade Kiosks, Umuahia Golden Tower Square, Enyimba Commercial Towers, Osisioma Park & Abia Polling Units",
		"venues": ["Enyimba Commercial Towers", "Ariaria Kiosk Market", "Umuahia Golden Tower", "Osisioma Motor Park", "Aba North & Umuahia Polling Units"],
	},
	{
		"id": "imo", "name": "Imo", "capital": "Owerri", "zone": "South-East",
		"map_pos": Vector2(0.48, 0.79), "status": "live", "build_order": 4,
		"scene_path": "res://scenes/states/imo_playground.tscn",
		"landmarks": "Assumpta Square Pavilion, New Owerri Hospitality Towers, Relief & Eke Market Kiosks, Imo Welcome Gate & Owerri Polling Units",
		"venues": ["New Owerri Hospitality Strip", "Relief Kiosk Market", "Assumpta Square", "Owerri Motor Park", "Owerri Municipal & Ikenegbu Polling Units"],
	},
	{
		"id": "anambra", "name": "Anambra", "capital": "Awka", "zone": "South-East",
		"map_pos": Vector2(0.47, 0.73), "status": "live", "build_order": 10,
		"scene_path": "res://scenes/states/anambra_playground.tscn",
		"landmarks": "River Niger Bridge & Waterfront, Onitsha Main Market Towers, Awka Civic Hub, Bridgehead Park & Anambra Polling Units",
		"venues": ["Onitsha Main Market Towers", "Onitsha Main Market", "Awka Civic Hub", "Bridgehead Motor Park", "Awka Aroma & Bridgehead Polling Units"],
	},
	{
		"id": "enugu", "name": "Enugu", "capital": "Enugu", "zone": "South-East",
		"map_pos": Vector2(0.54, 0.67), "status": "live", "build_order": 9,
		"scene_path": "res://scenes/states/enugu_playground.tscn",
		"landmarks": "Okpara Civic Square, Udi & Milliken Hills Horizon, Ogbete Main Market Kiosks, Holy Ghost Park & Enugu Polling Units",
		"venues": ["Independence Layout Towers", "Ogbete Main Market", "Okpara Civic Square", "Holy Ghost Motor Park", "Independence Layout & Ogbete Polling Units"],
	},
	{
		"id": "ebonyi", "name": "Ebonyi", "capital": "Abakaliki", "zone": "South-East",
		"map_pos": Vector2(0.64, 0.72), "status": "live", "build_order": 22,
		"scene_path": "res://scenes/states/ebonyi_playground.tscn",
		"landmarks": "Salt City Flyover & Ebonyi River, Ochudo Civic Square, Centenary City Towers, Abakaliki Int'l Market & Polling Units",
		"venues": ["Centenary City Towers", "Abakaliki Int'l Market", "Ochudo Civic Square", "Abakaliki Express Park", "Centenary & Int'l Market Polling Units"],
	},
	# --- SOUTH-SOUTH (6) ---
	{
		"id": "rivers", "name": "Rivers", "capital": "Port Harcourt", "zone": "South-South",
		"map_pos": Vector2(0.49, 0.88), "status": "live", "build_order": 5,
		"scene_path": "res://scenes/states/rivers_playground.tscn",
		"landmarks": "Garden City Waterfront Creek & Boats, GRA Energy Skyscrapers, Garrison Square Tower, Mile 1 Bole & Fish Kiosks, Waterlines Park & PH Polling Units",
		"venues": ["GRA Energy Skyscrapers", "Mile 1 Bole & Fish Market", "Garrison Garden Square", "Waterlines Motor Park", "GRA Phase 2 & Diobu Polling Units"],
	},
	{
		"id": "akwa_ibom", "name": "Akwa Ibom", "capital": "Uyo", "zone": "South-South",
		"map_pos": Vector2(0.64, 0.88), "status": "live", "build_order": 15,
		"scene_path": "res://scenes/states/akwa_ibom_playground.tscn",
		"landmarks": "Ibom Plaza Amphitheatre, Uyo Wide Palm Boulevards, Oron Road Towers, Itam Market Kiosks & Uyo Polling Units",
		"venues": ["Oron Road Commercial Towers", "Itam Kiosk Market", "Ibom Plaza Amphitheatre", "Uyo AKTC Motor Park", "Ewet Housing & Itam Polling Units"],
	},
	{
		"id": "bayelsa", "name": "Bayelsa", "capital": "Yenagoa", "zone": "South-South",
		"map_pos": Vector2(0.355, 0.885), "status": "live", "build_order": 23,
		"scene_path": "res://scenes/states/bayelsa_playground.tscn",
		"landmarks": "Oxbow Lake Waterfront, Melford Okilo Square, Yenagoa Energy Towers, Swali Creek Market & Yenagoa Polling Units",
		"venues": ["Melford Okilo Energy Towers", "Swali Creek Market", "Melford Okilo Square", "Ekeki Park & Oxbow Jetty", "New Yenagoa & Swali Polling Units"],
	},
	{
		"id": "cross_river", "name": "Cross River", "capital": "Calabar", "zone": "South-South",
		"map_pos": Vector2(0.73, 0.81), "status": "live", "build_order": 17,
		"scene_path": "res://scenes/states/cross_river_playground.tscn",
		"landmarks": "Calabar Marina Waterfront, Carnival Calabar Boulevard, Marian & Tinapa Towers, Watt Market Kiosks & Calabar Polling Units",
		"venues": ["Marian & Tinapa Towers", "Watt Market Kiosks", "Carnival Calabar Square", "Calabar Paradise Park", "Marian & Watt Polling Units"],
	},
	{
		"id": "delta", "name": "Delta", "capital": "Asaba", "zone": "South-South",
		"map_pos": Vector2(0.365, 0.815), "status": "live", "build_order": 14,
		"scene_path": "res://scenes/states/delta_playground.tscn",
		"landmarks": "Asaba-Onitsha Bridge Corridor, Asaba Civic Avenue, Warri/Effurun Plaza, Ogbeogonogo Market Kiosks & Delta Polling Units",
		"venues": ["Asaba & Warri Energy Towers", "Ogbeogonogo Market", "Asaba Civic Avenue", "Effurun & Asaba Park", "Asaba GRA & Warri Polling Units"],
	},
	{
		"id": "edo", "name": "Edo", "capital": "Benin City", "zone": "South-South",
		"map_pos": Vector2(0.37, 0.75), "status": "live", "build_order": 12,
		"scene_path": "res://scenes/states/edo_playground.tscn",
		"landmarks": "King's Square (Ring Road), Benin Bronze Heritage Plaza, Oba Market & Igun Guild Kiosks, New Benin Park & Benin Polling Units",
		"venues": ["Sapele Road & Igun Towers", "Oba Market & Igun Bronze", "King's Square (Ring Road)", "New Benin Motor Park", "GRA Sapele Rd & Oba Sq Polling Units"],
	},
	# --- NORTH-CENTRAL (7 including FCT Abuja) ---
	{
		"id": "fct_abuja", "name": "FCT Abuja", "capital": "Abuja", "zone": "North-Central",
		"map_pos": Vector2(0.45, 0.50), "status": "live", "build_order": 2,
		"scene_path": "res://scenes/states/fct_abuja_playground.tscn",
		"landmarks": "Aso Rock Granite Monolith, Abuja City Gate Arch, CBD Federal Skyscrapers, Eagle Civic Square, Wuse Market Kiosks & Utako Park",
		"venues": ["CBD Federal Skyscrapers", "Eagle Civic Square", "Wuse Kiosk Market", "Utako Motor Park", "Wuse Zone 3 & Garki Area 11 Polling Units"],
	},
	{
		"id": "benue", "name": "Benue", "capital": "Makurdi", "zone": "North-Central",
		"map_pos": Vector2(0.62, 0.61), "status": "live", "build_order": 24,
		"scene_path": "res://scenes/states/benue_playground.tscn",
		"landmarks": "River Benue Cable-Stayed Bridge, Makurdi Food Basket Plaza, High-Level Towers, Wurukum Market Kiosks & Makurdi Polling Units",
		"venues": ["High-Level Agro Towers", "Wurukum Market", "Makurdi Food Basket Square", "North Bank Motor Park", "High-Level & Wurukum Polling Units"],
	},
	{
		"id": "kogi", "name": "Kogi", "capital": "Lokoja", "zone": "North-Central",
		"map_pos": Vector2(0.45, 0.61), "status": "live", "build_order": 25,
		"scene_path": "res://scenes/states/kogi_playground.tscn",
		"landmarks": "Niger-Benue River Confluence & Bridge, Mount Patti Mesa Horizon, Confluence Unity Square, Lokoja Market & Polling Units",
		"venues": ["Confluence Boulevard CBD", "Lokoja Central Market", "Confluence Unity Square", "Felele Motor Park", "Lokoja GRA & Ganaja Polling Units"],
	},
	{
		"id": "kwara", "name": "Kwara", "capital": "Ilorin", "zone": "North-Central",
		"map_pos": Vector2(0.24, 0.52), "status": "live", "build_order": 18,
		"scene_path": "res://scenes/states/kwara_playground.tscn",
		"landmarks": "Ilorin Harmony Plaza, Sahel-Yoruba Heritage Gate, Taiwo Commercial Road, Oja Oba Kiosks & Ilorin Polling Units",
		"venues": ["Taiwo Commercial Strip", "Oja Oba Market", "Ilorin Harmony Plaza", "Challenge Motor Park", "GRA Fate & Oja Oba Polling Units"],
	},
	{
		"id": "nasarawa", "name": "Nasarawa", "capital": "Lafia", "zone": "North-Central",
		"map_pos": Vector2(0.60, 0.53), "status": "live", "build_order": 26,
		"scene_path": "res://scenes/states/nasarawa_playground.tscn",
		"landmarks": "Eggon Granite Hills Horizon, Lafia Solid Minerals Plaza, Secretariat Towers, Mararaba & Lafia Market Kiosks & Polling Units",
		"venues": ["Solid Minerals CBD", "Lafia & Mararaba Market", "Lafia Civic Square", "Lafia Interstate Park", "Lafia GRA & Mararaba Polling Units"],
	},
	{
		"id": "niger", "name": "Niger", "capital": "Minna", "zone": "North-Central",
		"map_pos": Vector2(0.34, 0.44), "status": "live", "build_order": 27,
		"scene_path": "res://scenes/states/niger_playground.tscn",
		"landmarks": "Zuma Rock Monolith Gateway, Minna Power Grid Plaza, Bosso Commercial Towers, Kure Ultra-Modern Market & Minna Polling Units",
		"venues": ["Bosso Power Grid CBD", "Kure Ultra-Modern Market", "Minna Power Square", "Abdulsalami Motor Park", "Minna GRA & Bosso Polling Units"],
	},
	{
		"id": "plateau", "name": "Plateau", "capital": "Jos", "zone": "North-Central",
		"map_pos": Vector2(0.61, 0.44), "status": "live", "build_order": 16,
		"scene_path": "res://scenes/states/plateau_playground.tscn",
		"landmarks": "Shere & Jos Granite Highlands, Jos Civic Square, Terminus Commercial Hub, Highland Produce Market & Jos Polling Units",
		"venues": ["Terminus Commercial Hub", "Terminus Highland Market", "Jos Highland Civic Square", "Terminus / Bukuru Park", "Rayfield & Terminus Polling Units"],
	},
	# --- NORTH-WEST (7) ---
	{
		"id": "kano", "name": "Kano", "capital": "Kano", "zone": "North-West",
		"map_pos": Vector2(0.55, 0.23), "status": "live", "build_order": 6,
		"scene_path": "res://scenes/states/kano_playground.tscn",
		"landmarks": "Ancient Kofar Terracotta City Gate, Kofar Nassarawa Square, Kurmi & Sabon Gari Kiosks, Bompai Commercial Towers & Kano Polling Units",
		"venues": ["Bompai Commercial Towers", "Kurmi & Sabon Gari Market", "Kofar Nassarawa Square", "Naibawa Motor Park", "Nassarawa GRA & Sabon Gari Polling Units"],
	},
	{
		"id": "kaduna", "name": "Kaduna", "capital": "Kaduna", "zone": "North-West",
		"map_pos": Vector2(0.49, 0.34), "status": "live", "build_order": 13,
		"scene_path": "res://scenes/states/kaduna_playground.tscn",
		"landmarks": "River Kaduna & Kawo Bridge, Murtala Civic Square, Ahmadu Bello Way Towers, Central Market Kiosks & Kaduna Polling Units",
		"venues": ["Ahmadu Bello Way CBD", "Kaduna Central Market", "Murtala Civic Square", "Kawo Motor Park", "Barnawa GRA & AB Way Polling Units"],
	},
	{
		"id": "katsina", "name": "Katsina", "capital": "Katsina", "zone": "North-West",
		"map_pos": Vector2(0.48, 0.14), "status": "live", "build_order": 28,
		"scene_path": "res://scenes/states/katsina_playground.tscn",
		"landmarks": "Gobarau Heritage Minaret, Kofar Sauri Terracotta Gate, Katsina Central & Chake Market, Kofar Kaura Park & Polling Units",
		"venues": ["Katsina Secretariat CBD", "Central & Chake Market", "Gobarau Heritage Square", "Kofar Kaura Park", "GRA & Kofar Marusa Polling Units"],
	},
	{
		"id": "jigawa", "name": "Jigawa", "capital": "Dutse", "zone": "North-West",
		"map_pos": Vector2(0.67, 0.20), "status": "live", "build_order": 29,
		"scene_path": "res://scenes/states/jigawa_playground.tscn",
		"landmarks": "Dutse Granite Rock Outcrops, Kiyawa Road Solar Towers, Dutse New World Square, Shuwarin Market & Polling Units",
		"venues": ["Kiyawa Road Solar CBD", "Shuwarin & Dutse Market", "Dutse New World Square", "Dutse Express Park", "Dutse GRA & Kiyawa Polling Units"],
	},
	{
		"id": "kebbi", "name": "Kebbi", "capital": "Birnin Kebbi", "zone": "North-West",
		"map_pos": Vector2(0.20, 0.26), "status": "live", "build_order": 30,
		"scene_path": "res://scenes/states/kebbi_playground.tscn",
		"landmarks": "Argungu Fishing River Waterfront, Argungu Heritage Arch, Birnin Kebbi Equity Square, Rice Mill Towers & Polling Units",
		"venues": ["Kebbi Agro-Equity CBD", "Birnin Kebbi Central Market", "Birnin Kebbi Equity Square", "Birnin Kebbi Park", "GRA & Ahmadu Bello Polling Units"],
	},
	{
		"id": "sokoto", "name": "Sokoto", "capital": "Sokoto", "zone": "North-West",
		"map_pos": Vector2(0.27, 0.13), "status": "live", "build_order": 31,
		"scene_path": "res://scenes/states/sokoto_playground.tscn",
		"landmarks": "Sokoto Caliphate Terracotta Arches, Sultan Abubakar Heritage Square, Sokoto Old Leather Market, Caliphate Towers & Polling Units",
		"venues": ["Caliphate Secretariat CBD", "Sokoto Old & Central Market", "Sultan Abubakar Square", "Sokoto Central Park", "GRA & Sultan Abubakar Polling Units"],
	},
	{
		"id": "zamfara", "name": "Zamfara", "capital": "Gusau", "zone": "North-West",
		"map_pos": Vector2(0.38, 0.21), "status": "live", "build_order": 32,
		"scene_path": "res://scenes/states/zamfara_playground.tscn",
		"landmarks": "Kwatarkwashi Granite Rock Ridge, Gusau Farming Pride Square, Commercial Boulevard Towers, Tudun Wada Market & Polling Units",
		"venues": ["Gusau Agro-Gold CBD", "Tudun Wada & Gusau Market", "Gusau Farming Pride Square", "Gusau Motor Park", "Gusau GRA & Tudun Wada Polling Units"],
	},
	# --- NORTH-EAST (6) ---
	{
		"id": "adamawa", "name": "Adamawa", "capital": "Yola", "zone": "North-East",
		"map_pos": Vector2(0.84, 0.45), "status": "live", "build_order": 33,
		"scene_path": "res://scenes/states/adamawa_playground.tscn",
		"landmarks": "Mandara Hills Horizon, River Benue Yola Bridge & Waterfront, Yola Beauty Square, Jimeta Modern Market & Polling Units",
		"venues": ["Yola Secretariat CBD", "Jimeta Modern Market", "Yola Land of Beauty Square", "Jimeta Express Park", "Yola GRA & Jimeta Polling Units"],
	},
	{
		"id": "bauchi", "name": "Bauchi", "capital": "Bauchi", "zone": "North-East",
		"map_pos": Vector2(0.64, 0.33), "status": "live", "build_order": 34,
		"scene_path": "res://scenes/states/bauchi_playground.tscn",
		"landmarks": "Yankari Savannah Horizon, Wunti Heritage Gate, Abubakar Tafawa Balewa Square, Wunti & Central Market & Polling Units",
		"venues": ["Yankari Tourism CBD", "Wunti & Central Market", "ATB Civic Square", "Bauchi Central Park", "Bauchi GRA & Wunti Polling Units"],
	},
	{
		"id": "borno", "name": "Borno", "capital": "Maiduguri", "zone": "North-East",
		"map_pos": Vector2(0.87, 0.21), "status": "live", "build_order": 8,
		"scene_path": "res://scenes/states/borno_playground.tscn",
		"landmarks": "Kanem-Bornu Sandstone City Gate, Post Office Heritage Square, Monday Market Kiosks, Sahel Neem Boulevards & Maiduguri Polling Units",
		"venues": ["Lake Chad Commercial Towers", "Monday Kiosk Market", "Post Office Square", "Borno Express Park", "Shehu Laminu & Monday Market Polling Units"],
	},
	{
		"id": "gombe", "name": "Gombe", "capital": "Gombe", "zone": "North-East",
		"map_pos": Vector2(0.77, 0.37), "status": "live", "build_order": 35,
		"scene_path": "res://scenes/states/gombe_playground.tscn",
		"landmarks": "Tangale Peak Horizon, Gombe Jewel Civic Square, Dadin Kowa Energy Towers, Gombe Main & Pantami Market & Polling Units",
		"venues": ["Dadin Kowa Energy CBD", "Gombe Main & Pantami Market", "Gombe Jewel Square", "Gombe Line Motor Park", "Gombe GRA & Pantami Polling Units"],
	},
	{
		"id": "taraba", "name": "Taraba", "capital": "Jalingo", "zone": "North-East",
		"map_pos": Vector2(0.75, 0.56), "status": "live", "build_order": 36,
		"scene_path": "res://scenes/states/taraba_playground.tscn",
		"landmarks": "Mambilla Plateau Green Highlands, River Taraba Waterfront, Jalingo Nature's Gift Square, Jalingo Market & Polling Units",
		"venues": ["Mambilla Highland Tea CBD", "Jalingo Central Market", "Jalingo Nature's Gift Square", "Jalingo Express Park", "Jalingo GRA & Roadblock Polling Units"],
	},
	{
		"id": "yobe", "name": "Yobe", "capital": "Damaturu", "zone": "North-East",
		"map_pos": Vector2(0.77, 0.20), "status": "live", "build_order": 37,
		"scene_path": "res://scenes/states/yobe_playground.tscn",
		"landmarks": "Sahel Golden Dunes Horizon, Pride of the Sahel Arch, Damaturu Civic Square, Damaturu & Potiskum Market & Polling Units",
		"venues": ["Sahel Agro-Livestock CBD", "Damaturu & Potiskum Market", "Damaturu Sahel Square", "Damaturu Express Park", "Damaturu GRA & Potiskum Polling Units"],
	},
]


static func get_all_states() -> Array[Dictionary]:
	return STATES


static func get_state(state_id: String) -> Dictionary:
	var clean := state_id.strip_edges().to_lower()
	for s: Dictionary in STATES:
		if String(s.id) == clean:
			return s
	return {}


static func get_states_by_zone(zone_name: String) -> Array[Dictionary]:
	if zone_name == "All" or zone_name.is_empty():
		return STATES
	var out: Array[Dictionary] = []
	for s: Dictionary in STATES:
		if String(s.zone) == zone_name:
			out.append(s)
	return out


static func get_live_states() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Dictionary in STATES:
		if String(s.status) == "live":
			out.append(s)
	return out
