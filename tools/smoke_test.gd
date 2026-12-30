extends Node

## Phase 0+ Automated Smoke Test & Screenshot Helper
## Usage: Godot_console.exe --path D:\GameItem\Paraverse res://tools/smoke_test.tscn -- --shot <overview.png> --fleet-shot <fleet.png>

var _shot_path: String = ""
var _fleet_shot_path: String = ""
var _frames: int = 0
var _main_instance: Node = null


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(args.size()):
		if args[i] == "--shot" and i + 1 < args.size():
			_shot_path = args[i + 1]
		elif args[i] == "--fleet-shot" and i + 1 < args.size():
			_fleet_shot_path = args[i + 1]

	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("[SmokeTest] Failed to load res://scenes/main.tscn")
		get_tree().quit(1)
		return

	_main_instance = packed.instantiate()
	get_tree().root.add_child.call_deferred(_main_instance)


func _process(_delta: float) -> void:
	_frames += 1
	var bridge := get_node_or_null("/root/SimBridge")

	if _frames == 8:
		if bridge == null:
			push_error("[SmokeTest] SimBridge Autoload missing!")
			get_tree().quit(2)
			return
		bridge.SetTimeScale(4.0)

	if _frames == 25:
		var elapsed: float = float(bridge.GetElapsedSimTime())
		var snap: Dictionary = bridge.GetSystemSnapshot()
		var res: Dictionary = bridge.GetResourcesSnapshot()
		print("[SmokeTest] Overview: SimTime=%.2fs | Metal=%.1f | Planets=%d | Fleets=%d" % [
			elapsed,
			float(res.get("metal", 0.0)),
			(snap.get("planets", []) as Array).size(),
			(snap.get("fleets", []) as Array).size()
		])
		if elapsed <= 0.0:
			push_error("[SmokeTest] Simulation clock did not advance!")
			get_tree().quit(3)
			return
		if _shot_path != "":
			var img := get_viewport().get_texture().get_image()
			if img != null:
				img.save_png(_shot_path)
				print("[SmokeTest] Saved overview screenshot: %s" % _shot_path)

		# Switch camera to follow TF-01 fleet for close-up inspection
		if is_instance_valid(_main_instance):
			var cam := _main_instance.get_node_or_null("OrbitalCameraRig") as OrbitalCameraRig
			var sys := _main_instance.get_node_or_null("SystemView") as SystemView
			if cam != null and sys != null:
				var flt := sys.get_focus_node("flt_vanguard_01")
				if is_instance_valid(flt):
					cam.follow_node(flt, 18.0)

	if _frames == 85:
		if _fleet_shot_path != "":
			var img2 := get_viewport().get_texture().get_image()
			if img2 != null:
				img2.save_png(_fleet_shot_path)
				print("[SmokeTest] Saved fleet screenshot: %s" % _fleet_shot_path)
		get_tree().quit(0)
