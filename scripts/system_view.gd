extends Node3D
class_name SystemView

## Visualizes the active StarSystem driven by C# SimBridge.
## Renders luminous star, ecliptic orbital lines, asteroid belt, home space station,
## planets, and multi-row 3D fleet formations.

var _planet_nodes: Dictionary = {}
var _fleet_nodes: Dictionary = {}
var _station_node: Node3D = null
var _star_node: Node3D = null
var _spin_ring: Node3D = null
var _initialized: bool = false


func _ready() -> void:
	var bridge := get_node_or_null("/root/SimBridge")
	if bridge == null:
		push_error("[SystemView] SimBridge Autoload not found.")
		return

	bridge.connect("SimUpdated", Callable(self, "_on_sim_updated"))
	_build_from_snapshot(bridge.GetSystemSnapshot())


func get_focus_node(target_id: String) -> Node3D:
	if target_id == "star":
		return _star_node
	if target_id == "station":
		return _station_node
	if _fleet_nodes.has(target_id):
		return _fleet_nodes[target_id]
	if _planet_nodes.has(target_id):
		return _planet_nodes[target_id]
	return _star_node


func _process(delta: float) -> void:
	if is_instance_valid(_spin_ring):
		_spin_ring.rotate_y(delta * 0.35)
	for p_node in _planet_nodes.values():
		var body := (p_node as Node3D).get_node_or_null("PlanetBody") as Node3D
		if is_instance_valid(body):
			body.rotate_y(delta * 0.16)


func _build_from_snapshot(snap: Dictionary) -> void:
	if snap.is_empty():
		return

	var star_radius: float = float(snap.get("star_radius", 11.5))
	_build_star(star_radius)
	_build_asteroid_belt(66.0, 74.0, 260)

	# Home Space Station
	var station_orbit: float = float(snap.get("station_orbit_radius", 38.0))
	add_child(ShipMeshFactory.create_orbit_ring(station_orbit, Color(0.22, 0.85, 1.0, 0.32)))
	_station_node = ShipMeshFactory.create_home_station()
	_station_node.name = "HomeStation"
	_spin_ring = _station_node.get_node_or_null("SpinRing") as Node3D
	add_child(_station_node)

	# Planets
	var planets: Array = snap.get("planets", [])
	for p in planets:
		var pd: Dictionary = p
		var pid: String = str(pd.get("id", ""))
		var orbit_r: float = float(pd.get("orbit_radius", 30.0))
		var radius: float = float(pd.get("radius", 3.0))
		var kind: String = str(pd.get("kind", "terran"))
		var has_ring: bool = bool(pd.get("has_ring", false))

		add_child(ShipMeshFactory.create_orbit_ring(orbit_r, Color(0.45, 0.65, 0.85, 0.18)))
		var planet_node := ShipMeshFactory.create_planet_mesh(radius, kind, has_ring)
		planet_node.name = pid
		add_child(planet_node)
		_planet_nodes[pid] = planet_node

	# Fleets laid out in 3 tactical Combat Rows (Front / Mid / Back)
	var fleets: Array = snap.get("fleets", [])
	for f in fleets:
		var fd: Dictionary = f
		var fid: String = str(fd.get("id", ""))
		var faction: String = str(fd.get("faction", "player"))
		var orbit_r: float = float(fd.get("orbit_radius", 50.0))
		var ring_col := Color(0.95, 0.30, 0.25, 0.22) if faction == "pirate" else Color(0.22, 0.78, 0.98, 0.22)
		add_child(ShipMeshFactory.create_orbit_ring(orbit_r, ring_col))

		var fleet_root := _build_fleet_formation(fd)
		fleet_root.name = fid
		add_child(fleet_root)
		_fleet_nodes[fid] = fleet_root

	_initialized = true
	_sync_transforms(snap)


func _build_star(radius: float) -> void:
	_star_node = Node3D.new()
	_star_node.name = "CentralStar"
	add_child(_star_node)

	var core := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 48
	sphere.rings = 32
	core.mesh = sphere

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.92, 0.96, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.55, 0.82, 1.0)
	mat.emission_energy_multiplier = 3.6
	core.material_override = mat
	_star_node.add_child(core)

	var light := OmniLight3D.new()
	light.light_color = Color(0.86, 0.93, 1.0)
	light.light_energy = 4.2
	light.omni_range = 340.0
	light.omni_attenuation = 0.65
	_star_node.add_child(light)


func _build_asteroid_belt(inner_r: float, outer_r: float, count: int) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = count
	var rock := BoxMesh.new()
	rock.size = Vector3(0.75, 0.55, 0.65)
	mm.mesh = rock

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261230
	for i in range(count):
		var angle := rng.randf_range(0.0, TAU)
		var r := rng.randf_range(inner_r, outer_r)
		var y := rng.randf_range(-1.8, 1.8)
		var b := Basis.from_euler(Vector3(rng.randf_range(0, TAU), rng.randf_range(0, TAU), rng.randf_range(0, TAU)))
		b = b.scaled(Vector3.ONE * rng.randf_range(0.5, 1.8))
		mm.set_instance_transform(i, Transform3D(b, Vector3(cos(angle) * r, y, sin(angle) * r)))

	var mmi := MultiMeshInstance3D.new()
	mmi.name = "AsteroidBelt"
	mmi.multimesh = mm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.38, 0.42, 0.48)
	mat.roughness = 0.88
	mat.metallic = 0.22
	mmi.material_override = mat
	add_child(mmi)


func _build_fleet_formation(fleet_dict: Dictionary) -> Node3D:
	var root := Node3D.new()
	var units: Array = fleet_dict.get("units", [])

	# Group individual ships into Front / Mid / Back formation rows
	var rows := { "Front": [], "Mid": [], "Back": [] }
	for entry in units:
		var ed: Dictionary = entry
		var row_name: String = str(ed.get("combat_row", "Front"))
		if not rows.has(row_name):
			row_name = "Mid"
		var cnt: int = int(ed.get("count", 1))
		for _i in range(cnt):
			rows[row_name].append(ed)

	var row_z_offsets := { "Front": 4.2, "Mid": 0.0, "Back": -4.6 }
	for row_key in ["Front", "Mid", "Back"]:
		var list: Array = rows[row_key]
		var total := list.size()
		for idx in range(total):
			var ship_info: Dictionary = list[idx]
			var ship_node := ShipMeshFactory.create_ship_node(
				str(ship_info.get("ship_id", "")),
				str(ship_info.get("ship_class", "Frigate")),
				float(ship_info.get("visual_scale", 1.0)) * 0.65,
				str(ship_info.get("accent_color", "#38bdf8"))
			)
			var lateral := (float(idx) - float(total - 1) * 0.5) * 2.4
			var vertical := ((idx % 3) - 1) * 0.45
			ship_node.position = Vector3(lateral, vertical, float(row_z_offsets[row_key]))
			root.add_child(ship_node)

	return root


func _on_sim_updated(_sim_time: float, _time_scale: float, _is_paused: bool) -> void:
	var bridge := get_node_or_null("/root/SimBridge")
	if bridge == null:
		return
	var snap: Dictionary = bridge.GetSystemSnapshot()
	if not _initialized:
		_build_from_snapshot(snap)
	else:
		_sync_transforms(snap)


func _sync_transforms(snap: Dictionary) -> void:
	if is_instance_valid(_station_node):
		_station_node.position = Vector3(float(snap.get("station_x", 38.0)), 0.0, float(snap.get("station_z", 0.0)))

	for p in snap.get("planets", []):
		var pd: Dictionary = p
		var pid: String = str(pd.get("id", ""))
		if _planet_nodes.has(pid):
			(_planet_nodes[pid] as Node3D).position = Vector3(float(pd.get("x", 0.0)), 0.0, float(pd.get("z", 0.0)))

	for f in snap.get("fleets", []):
		var fd: Dictionary = f
		var fid: String = str(fd.get("id", ""))
		if _fleet_nodes.has(fid):
			var node := _fleet_nodes[fid] as Node3D
			var fx: float = float(fd.get("x", 0.0))
			var fy: float = float(fd.get("y", 0.0))
			var fz: float = float(fd.get("z", 0.0))
			var ang: float = float(fd.get("angle", 0.0))
			var ang_spd: float = float(fd.get("angular_speed", 0.02))
			node.position = Vector3(fx, fy, fz)

			# Orient formation along orbital travel tangent (+Z forward in local ship space)
			var dir_sign := 1.0 if ang_spd >= 0.0 else -1.0
			var tangent := Vector3(-sin(ang) * dir_sign, 0.0, cos(ang) * dir_sign).normalized()
			if tangent.length_squared() > 0.001:
				node.look_at(node.position - tangent, Vector3.UP)
