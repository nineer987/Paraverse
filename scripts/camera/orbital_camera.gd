extends Node3D
class_name OrbitalCameraRig

@export var min_distance: float = 12.0
@export var max_distance: float = 240.0
@export var default_distance: float = 128.0
@export var default_pitch_deg: float = -38.0
@export var default_yaw_deg: float = 28.0
@export var zoom_factor: float = 1.14
@export var rotate_sensitivity: float = 0.28
@export var pan_speed: float = 0.95
@export var smooth_speed: float = 10.0

var _target_pivot: Vector3 = Vector3.ZERO
var _current_pivot: Vector3 = Vector3.ZERO
var _target_distance: float = 128.0
var _current_distance: float = 128.0
var _target_yaw_deg: float = 28.0
var _current_yaw_deg: float = 28.0
var _target_pitch_deg: float = -38.0
var _current_pitch_deg: float = -38.0

var _is_rotating: bool = false
var _is_panning: bool = false
var _follow_node: Node3D = null

@onready var _camera: Camera3D = $Camera3D


func _ready() -> void:
	reset_view()
	_apply_transform_immediate()


func reset_view() -> void:
	_follow_node = null
	_target_pivot = Vector3.ZERO
	_target_distance = default_distance
	_target_yaw_deg = default_yaw_deg
	_target_pitch_deg = default_pitch_deg


func focus_position(world_pos: Vector3, desired_distance: float = 34.0) -> void:
	_follow_node = null
	_target_pivot = world_pos
	_target_distance = clamp(desired_distance, min_distance, max_distance)


func follow_node(node: Node3D, desired_distance: float = 28.0) -> void:
	_follow_node = node
	if is_instance_valid(node):
		_target_pivot = node.global_position
	_target_distance = clamp(desired_distance, min_distance, max_distance)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_is_rotating = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_is_panning = mb.pressed
			if mb.pressed:
				_follow_node = null
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_target_distance = clamp(_target_distance / zoom_factor, min_distance, max_distance)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_target_distance = clamp(_target_distance * zoom_factor, min_distance, max_distance)

	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _is_rotating:
			_target_yaw_deg -= mm.relative.x * rotate_sensitivity
			_target_pitch_deg = clamp(_target_pitch_deg - mm.relative.y * rotate_sensitivity, -84.0, 55.0)
		elif _is_panning:
			_pan_by_screen_delta(mm.relative)

	elif event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if key.keycode == KEY_R:
			reset_view()


func _process(delta: float) -> void:
	_handle_keyboard_pan(delta)

	if is_instance_valid(_follow_node):
		_target_pivot = _follow_node.global_position

	var t: float = clamp(1.0 - exp(-smooth_speed * delta), 0.0, 1.0)
	_current_pivot = _current_pivot.lerp(_target_pivot, t)
	_current_distance = lerpf(_current_distance, _target_distance, t)
	_current_yaw_deg = lerpf(_current_yaw_deg, _target_yaw_deg, t)
	_current_pitch_deg = lerpf(_current_pitch_deg, _target_pitch_deg, t)
	_apply_transform_immediate()


func _handle_keyboard_pan(delta: float) -> void:
	var move_x := 0.0
	var move_z := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_z += 1.0

	if move_x == 0.0 and move_z == 0.0:
		return

	_follow_node = null
	var yaw_rad := deg_to_rad(_current_yaw_deg)
	var right := Vector3(cos(yaw_rad), 0.0, -sin(yaw_rad))
	var forward := Vector3(sin(yaw_rad), 0.0, cos(yaw_rad))
	var speed := _current_distance * pan_speed * delta
	var dir := (right * move_x + forward * move_z).normalized()
	_target_pivot += dir * speed
	_target_pivot.x = clamp(_target_pivot.x, -200.0, 200.0)
	_target_pivot.z = clamp(_target_pivot.z, -200.0, 200.0)


func _pan_by_screen_delta(relative: Vector2) -> void:
	var yaw_rad := deg_to_rad(_current_yaw_deg)
	var right := Vector3(cos(yaw_rad), 0.0, -sin(yaw_rad))
	var forward := Vector3(sin(yaw_rad), 0.0, cos(yaw_rad))
	var scale := _current_distance * 0.0018
	_target_pivot -= right * (relative.x * scale)
	_target_pivot -= forward * (relative.y * scale)
	_target_pivot.x = clamp(_target_pivot.x, -200.0, 200.0)
	_target_pivot.z = clamp(_target_pivot.z, -200.0, 200.0)


func _apply_transform_immediate() -> void:
	global_position = _current_pivot
	var yaw_rad := deg_to_rad(_current_yaw_deg)
	var pitch_rad := deg_to_rad(_current_pitch_deg)
	var cos_pitch := cos(pitch_rad)
	var offset := Vector3(
		sin(yaw_rad) * cos_pitch,
		-sin(pitch_rad),
		cos(yaw_rad) * cos_pitch
	) * _current_distance
	_camera.position = offset
	_camera.look_at(_current_pivot, Vector3.UP)
