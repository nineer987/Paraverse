extends CanvasLayer
class_name HudController

@export var camera_rig_path: NodePath
@export var system_view_path: NodePath

var _camera_rig: OrbitalCameraRig
var _system_view: SystemView
var _bridge: Node

var _lbl_system: Label
var _lbl_metal: Label
var _lbl_crystal: Label
var _lbl_deuterium: Label
var _lbl_tech: Label
var _lbl_clock: Label
var _lbl_footer: Label
var _btn_pause: Button
var _speed_buttons: Dictionary = {}
var _outliner_box: VBoxContainer


func _ready() -> void:
	_camera_rig = get_node_or_null(camera_rig_path) as OrbitalCameraRig
	_system_view = get_node_or_null(system_view_path) as SystemView
	_bridge = get_node_or_null("/root/SimBridge")

	_build_ui()

	if _bridge != null:
		_bridge.connect("SimUpdated", Callable(self, "_on_sim_updated"))
		_bridge.connect("SpeedChanged", Callable(self, "_on_speed_changed"))
		_populate_outliner(_bridge.GetSystemSnapshot())
		_refresh_hud(_bridge.GetElapsedSimTime(), _bridge.GetTimeScale(), _bridge.IsPaused())


func _unhandled_input(event: InputEvent) -> void:
	if _bridge == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_SPACE:
			_bridge.TogglePause()
		elif k == KEY_1:
			_bridge.SetTimeScale(0.5)
		elif k == KEY_2:
			_bridge.SetTimeScale(1.0)
		elif k == KEY_3:
			_bridge.SetTimeScale(2.0)
		elif k == KEY_4:
			_bridge.SetTimeScale(4.0)


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- TOP BAR ---
	var top_panel := PanelContainer.new()
	top_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_panel.offset_left = 14
	top_panel.offset_top = 12
	top_panel.offset_right = -14
	top_panel.offset_bottom = 62
	root.add_child(top_panel)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 18)
	top_panel.add_child(top_row)

	var title_lbl := Label.new()
	title_lbl.text = "侧位宇宙 // PARAVERSE"
	title_lbl.add_theme_color_override("font_color", Color(0.42, 0.88, 1.0))
	title_lbl.add_theme_font_size_override("font_size", 16)
	top_row.add_child(title_lbl)

	_lbl_system = Label.new()
	_lbl_system.text = "星系加载中..."
	top_row.add_child(_lbl_system)

	var spacer1 := Control.new()
	spacer1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer1)

	_lbl_metal = _make_resource_label(Color(0.75, 0.84, 0.94))
	_lbl_crystal = _make_resource_label(Color(0.44, 0.86, 1.0))
	_lbl_deuterium = _make_resource_label(Color(0.68, 0.56, 1.0))
	_lbl_tech = _make_resource_label(Color(0.32, 0.92, 0.72))
	top_row.add_child(_lbl_metal)
	top_row.add_child(_lbl_crystal)
	top_row.add_child(_lbl_deuterium)
	top_row.add_child(_lbl_tech)

	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer2)

	_lbl_clock = Label.new()
	_lbl_clock.text = "T+00:00"
	top_row.add_child(_lbl_clock)

	_btn_pause = Button.new()
	_btn_pause.text = "暂停"
	_btn_pause.pressed.connect(func(): if _bridge != null: _bridge.TogglePause())
	top_row.add_child(_btn_pause)

	for spd in [0.5, 1.0, 2.0, 4.0]:
		var b := Button.new()
		b.text = "%sx" % String.num(spd)
		var captured: float = spd
		b.pressed.connect(func(): if _bridge != null: _bridge.SetTimeScale(captured))
		top_row.add_child(b)
		_speed_buttons[spd] = b

	# --- RIGHT OUTLINER PANEL ---
	var right_panel := PanelContainer.new()
	right_panel.anchor_left = 1.0
	right_panel.anchor_right = 1.0
	right_panel.anchor_top = 0.0
	right_panel.anchor_bottom = 0.0
	right_panel.offset_left = -310
	right_panel.offset_right = -14
	right_panel.offset_top = 74
	right_panel.offset_bottom = 420
	root.add_child(right_panel)

	var outliner_outer := VBoxContainer.new()
	outliner_outer.add_theme_constant_override("separation", 8)
	right_panel.add_child(outliner_outer)

	var header := Label.new()
	header.text = "星系战略大纲（点击镜头跟随）"
	header.add_theme_color_override("font_color", Color(0.42, 0.88, 1.0))
	outliner_outer.add_child(header)

	_outliner_box = VBoxContainer.new()
	_outliner_box.add_theme_constant_override("separation", 6)
	outliner_outer.add_child(_outliner_box)

	# --- BOTTOM STATUS BAR ---
	var bottom_panel := PanelContainer.new()
	bottom_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_panel.offset_left = 14
	bottom_panel.offset_right = -14
	bottom_panel.offset_top = -50
	bottom_panel.offset_bottom = -12
	root.add_child(bottom_panel)

	_lbl_footer = Label.new()
	_lbl_footer.text = "操作：右键旋转/俯仰 | 中键或WASD平移 | 滚轮缩放 | Space暂停 | 1-4倍速 | R复位全景"
	_lbl_footer.add_theme_color_override("font_color", Color(0.68, 0.78, 0.88))
	bottom_panel.add_child(_lbl_footer)


func _make_resource_label(col: Color) -> Label:
	var lbl := Label.new()
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _populate_outliner(snap: Dictionary) -> void:
	for child in _outliner_box.get_children():
		child.queue_free()

	if snap.is_empty():
		return

	_lbl_system.text = "[ %s ]" % str(snap.get("name", ""))

	_add_focus_button("★ 恒星全景（复位视角）", "star", 128.0)
	_add_focus_button("⬡ 前沿母星空间站", "station", 26.0)

	var sep := Label.new()
	sep.text = "— 舰队编组 —"
	sep.add_theme_color_override("font_color", Color(0.55, 0.72, 0.86))
	_outliner_box.add_child(sep)

	for f in snap.get("fleets", []):
		var fd: Dictionary = f
		var fid: String = str(fd.get("id", ""))
		var fname: String = str(fd.get("name", fid))
		var total: int = int(fd.get("total_ships", 0))
		var prefix := "▲ " if str(fd.get("faction", "player")) == "player" else "◆ "
		_add_focus_button("%s%s (%d舰)" % [prefix, fname, total], fid, 20.0)

	var summary: Dictionary = _bridge.GetDataSummary()
	_lbl_footer.text = "C#仿真核就绪（%d舰船 / %d武器 / %d科技 / %d建筑）  |  右键旋转 | WASD平移 | 滚轮缩放 | Space暂停 | 1-4倍速 | R复位" % [
		int(summary.get("ship_count", 0)),
		int(summary.get("weapon_count", 0)),
		int(summary.get("tech_count", 0)),
		int(summary.get("building_count", 0))
	]


func _add_focus_button(label_text: String, target_id: String, zoom_dist: float) -> void:
	var b := Button.new()
	b.text = label_text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func():
		if _camera_rig == null or _system_view == null:
			return
		if target_id == "star":
			_camera_rig.reset_view()
		else:
			var target_node := _system_view.get_focus_node(target_id)
			if is_instance_valid(target_node):
				_camera_rig.follow_node(target_node, zoom_dist)
	)
	_outliner_box.add_child(b)


func _on_sim_updated(sim_time: float, time_scale: float, is_paused: bool) -> void:
	_refresh_hud(sim_time, time_scale, is_paused)


func _on_speed_changed(time_scale: float, is_paused: bool) -> void:
	_refresh_hud(_bridge.GetElapsedSimTime(), time_scale, is_paused)


func _refresh_hud(sim_time: float, time_scale: float, is_paused: bool) -> void:
	if _bridge == null:
		return
	var res: Dictionary = _bridge.GetResourcesSnapshot()
	if not res.is_empty():
		_lbl_metal.text = "金属 %.0f (+%.1f/s)" % [float(res.get("metal", 0.0)), float(res.get("metal_rate", 0.0))]
		_lbl_crystal.text = "晶体 %.0f (+%.1f/s)" % [float(res.get("crystal", 0.0)), float(res.get("crystal_rate", 0.0))]
		_lbl_deuterium.text = "重氢 %.0f (+%.1f/s)" % [float(res.get("deuterium", 0.0)), float(res.get("deuterium_rate", 0.0))]
		_lbl_tech.text = "科研 %.0f (+%.1f/s)" % [float(res.get("tech_data", 0.0)), float(res.get("tech_data_rate", 0.0))]

	var mins := int(sim_time) / 60
	var secs := int(sim_time) % 60
	_lbl_clock.text = "T+%02d:%02d%s" % [mins, secs, " [暂停]" if is_paused else ""]
	_btn_pause.text = "继续" if is_paused else "暂停"

	for spd in _speed_buttons.keys():
		var btn := _speed_buttons[spd] as Button
		var active: bool = (not is_paused) and absf(float(spd) - time_scale) < 0.01
		btn.modulate = Color(0.55, 1.0, 1.0) if active else Color(0.82, 0.88, 0.94)
