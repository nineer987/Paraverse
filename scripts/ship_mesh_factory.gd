class_name ShipMeshFactory
extends RefCounted

## Builds recognizable modular hard-sci-fi 3D meshes for ships, space station, and planets.
## Automatically prefers external glTF/GLB assets if placed under res://assets/models/ships/<ship_id>.glb.

static func create_ship_node(ship_id: String, ship_class: String, visual_scale: float, accent_hex: String) -> Node3D:
	var external_path := "res://assets/models/ships/%s.glb" % ship_id
	if ResourceLoader.exists(external_path):
		var packed := load(external_path) as PackedScene
		if packed != null:
			var inst := packed.instantiate() as Node3D
			inst.scale = Vector3.ONE * visual_scale
			return inst

	var root := Node3D.new()
	var accent := Color.from_string(accent_hex, Color(0.22, 0.74, 0.97))
	var hull_mat := _make_hull_material(Color(0.20, 0.25, 0.34).lerp(accent, 0.14))
	var trim_mat := _make_hull_material(Color(0.11, 0.14, 0.20))
	var glow_mat := _make_emissive_material(accent, 2.4)

	match ship_class:
		"Carrier":
			# Twin-deck flat flight bay carrier
			_add_box(root, Vector3(1.5, 0.55, 3.8), Vector3(0, 0, 0), hull_mat)
			_add_box(root, Vector3(0.45, 0.42, 3.1), Vector3(-0.92, 0.08, 0.1), trim_mat)
			_add_box(root, Vector3(0.45, 0.42, 3.1), Vector3(0.92, 0.08, 0.1), trim_mat)
			_add_box(root, Vector3(0.35, 0.55, 0.9), Vector3(0.75, 0.48, -0.7), hull_mat)
			_add_box(root, Vector3(0.65, 0.06, 2.8), Vector3(0, 0.30, 0.2), glow_mat)
			_add_box(root, Vector3(1.1, 0.28, 0.24), Vector3(0, 0, -2.02), glow_mat)
		"Battlecruiser":
			# Heavy spearhead capital ship with twin dorsal railguns
			_add_box(root, Vector3(1.25, 0.65, 3.9), Vector3(0, 0, 0), hull_mat)
			_add_box(root, Vector3(0.82, 0.48, 1.4), Vector3(0, 0.05, 2.2), hull_mat)
			_add_box(root, Vector3(1.85, 0.32, 1.7), Vector3(0, -0.05, -0.5), trim_mat)
			_add_box(root, Vector3(0.52, 0.55, 1.15), Vector3(0, 0.52, -0.65), hull_mat)
			_add_box(root, Vector3(0.16, 0.16, 1.7), Vector3(-0.28, 0.36, 1.25), trim_mat)
			_add_box(root, Vector3(0.16, 0.16, 1.7), Vector3(0.28, 0.36, 1.25), trim_mat)
			_add_box(root, Vector3(0.95, 0.30, 0.22), Vector3(0, 0, -2.05), glow_mat)
		"Cruiser":
			_add_box(root, Vector3(0.92, 0.48, 2.85), Vector3(0, 0, 0), hull_mat)
			_add_box(root, Vector3(1.42, 0.24, 1.15), Vector3(0, -0.04, -0.35), trim_mat)
			_add_box(root, Vector3(0.40, 0.38, 0.85), Vector3(0, 0.36, -0.45), hull_mat)
			_add_box(root, Vector3(0.72, 0.22, 0.18), Vector3(0, 0, -1.52), glow_mat)
		"Destroyer":
			_add_box(root, Vector3(0.65, 0.36, 2.2), Vector3(0, 0, 0), hull_mat)
			_add_box(root, Vector3(1.15, 0.16, 0.72), Vector3(0, 0, -0.35), trim_mat)
			_add_box(root, Vector3(0.46, 0.18, 0.16), Vector3(0, 0, -1.18), glow_mat)
		"Utility":
			# Industrial miner with cargo pods & amber beacon
			_add_box(root, Vector3(0.75, 0.45, 1.75), Vector3(0, 0, 0), trim_mat)
			_add_box(root, Vector3(0.32, 0.34, 1.1), Vector3(-0.56, 0, 0.15), hull_mat)
			_add_box(root, Vector3(0.32, 0.34, 1.1), Vector3(0.56, 0, 0.15), hull_mat)
			_add_box(root, Vector3(0.45, 0.20, 0.15), Vector3(0, 0, -0.96), glow_mat)
		_:
			# Frigate / Corvette / Fighter sleek wedge
			_add_box(root, Vector3(0.52, 0.28, 1.55), Vector3(0, 0, 0), hull_mat)
			_add_box(root, Vector3(0.95, 0.12, 0.55), Vector3(0, -0.02, -0.25), trim_mat)
			_add_box(root, Vector3(0.36, 0.14, 0.14), Vector3(0, 0, -0.84), glow_mat)

	root.scale = Vector3.ONE * visual_scale
	return root


static func create_home_station() -> Node3D:
	var root := Node3D.new()
	var hull_mat := _make_hull_material(Color(0.24, 0.30, 0.40))
	var dark_mat := _make_hull_material(Color(0.11, 0.15, 0.23))
	var cyan_glow := _make_emissive_material(Color(0.22, 0.82, 1.0), 2.8)

	# Central spire
	var core := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.6
	cyl.bottom_radius = 2.4
	cyl.height = 7.5
	core.mesh = cyl
	core.material_override = hull_mat
	root.add_child(core)

	# Upper command dome
	var dome := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.55
	sphere.height = 2.2
	dome.mesh = sphere
	dome.position = Vector3(0, 3.8, 0)
	dome.material_override = dark_mat
	root.add_child(dome)

	# Rotating outer habitat & shipyard ring
	var ring_holder := Node3D.new()
	ring_holder.name = "SpinRing"
	root.add_child(ring_holder)

	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 5.4
	torus.outer_radius = 6.6
	ring.mesh = torus
	ring.material_override = hull_mat
	ring_holder.add_child(ring)

	var glow_ring := MeshInstance3D.new()
	var glow_torus := TorusMesh.new()
	glow_torus.inner_radius = 5.85
	glow_torus.outer_radius = 6.08
	glow_ring.mesh = glow_torus
	glow_ring.position = Vector3(0, 0.55, 0)
	glow_ring.material_override = cyan_glow
	ring_holder.add_child(glow_ring)

	# Four shipyard radial arms
	for i in range(4):
		var arm := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.7, 0.55, 11.4)
		arm.mesh = box
		arm.rotation_degrees.y = i * 45.0
		arm.material_override = dark_mat
		ring_holder.add_child(arm)

	return root


static func create_planet_mesh(radius: float, kind: String, has_ring: bool) -> Node3D:
	var root := Node3D.new()

	var body := MeshInstance3D.new()
	body.name = "PlanetBody"
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 40
	sphere.rings = 24
	body.mesh = sphere

	var mat := StandardMaterial3D.new()
	mat.roughness = 0.78
	mat.metallic = 0.08
	match kind:
		"volcanic":
			mat.albedo_color = Color(0.58, 0.25, 0.16)
			mat.emission_enabled = true
			mat.emission = Color(0.95, 0.32, 0.08)
			mat.emission_energy_multiplier = 0.32
		"terran":
			mat.albedo_color = Color(0.18, 0.45, 0.72)
			mat.roughness = 0.52
		"gas_giant":
			mat.albedo_color = Color(0.32, 0.56, 0.76)
			mat.roughness = 0.62
		"ice":
			mat.albedo_color = Color(0.68, 0.84, 0.94)
			mat.roughness = 0.38
		_:
			mat.albedo_color = Color(0.55, 0.58, 0.64)

	# Load external planet texture automatically if available
	var tex_path := "res://assets/textures/planets/%s.jpg" % kind
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		mat.albedo_color = Color.WHITE

	body.material_override = mat
	root.add_child(body)

	if has_ring:
		var ring_mesh := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = radius * 1.45
		torus.outer_radius = radius * 2.15
		torus.rings = 48
		torus.ring_segments = 16
		ring_mesh.mesh = torus
		ring_mesh.scale = Vector3(1.0, 0.04, 1.0)
		ring_mesh.rotation_degrees = Vector3(16.0, 0.0, 10.0)
		var ring_mat := StandardMaterial3D.new()
		ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ring_mat.albedo_color = Color(0.58, 0.78, 0.95, 0.45)
		ring_mat.roughness = 0.7
		ring_mesh.material_override = ring_mat
		root.add_child(ring_mesh)

	return root


static func create_orbit_ring(orbit_radius: float, color: Color) -> MeshInstance3D:
	var im := ImmediateMesh.new()
	var mi := MeshInstance3D.new()
	mi.mesh = im
	im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	var segments := 96
	for i in range(segments + 1):
		var a := TAU * float(i) / float(segments)
		im.surface_add_vertex(Vector3(cos(a) * orbit_radius, 0.0, sin(a) * orbit_radius))
	im.surface_end()

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mi.material_override = mat
	return mi


static func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = sz
	mi.mesh = box
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)


static func _make_hull_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.52
	mat.roughness = 0.42
	return mat


static func _make_emissive_material(color: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	return mat
