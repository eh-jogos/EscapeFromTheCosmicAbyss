class_name MousePointerHandler
extends Node
# Class to handle mouse pointer primarily for games that do not use mouse pointer in gameplay
# but want to make it available to interact with menus and UI in general.
# The default behavior is to Hide the mouse when it's not being moved and show it when it is.
# You can use export vars to configure which mouse modes do you want for the active mouse and for
# the inactive mouse, and can set the delay to hide the mouse once it becomes inactive by setting
# the wait time on the timer.

### Member Variables and Dependencies -----
# signals 
# enums
enum MouseModes {
	VISIBLE = Input.MOUSE_MODE_VISIBLE,
	HIDDEN = Input.MOUSE_MODE_HIDDEN,
	CAPTURED = Input.MOUSE_MODE_CAPTURED,
	CONFINED = Input.MOUSE_MODE_CONFINED,
	CONFINED_HIDDEN = Input.MOUSE_MODE_CONFINED_HIDDEN,
}
# constants
# public variables - order: export > normal var > onready 

@export var enabled: bool = true: set = _set_enabled

# private variables - order: export > normal var > onready
@export var _active_mouse_mode := MouseModes.VISIBLE : set = _set_active_mouse_mode
@export var _inactive_mouse_mode := MouseModes.CAPTURED : set = _set_inactive_mouse_mode

@export var _should_log: = false

var _is_out_of_window := false

@onready var _timer: Timer = $MousePointerTimer

### ---------------------------------------


### Built in Engine Methods ---------------

func _notification(what: int) -> void:
	match what: 
		NOTIFICATION_WM_MOUSE_EXIT:
			if _should_log:
				print("Mouse OUT!")
			
			_is_out_of_window = true
			enabled = false
			if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		NOTIFICATION_WM_MOUSE_ENTER:
			if _should_log:
				print("Mouse IN!")
			
			if Input.mouse_mode != _active_mouse_mode:
				Input.mouse_mode = _active_mouse_mode as Input.MouseMode
			
			_is_out_of_window = false
			enabled = true


func _process(_delta: float) -> void:
	if _is_mouse_active():
		if _should_log:
			print("Mouse Motion")
		
		if Input.mouse_mode != _active_mouse_mode:
			Input.mouse_mode = _active_mouse_mode as Input.MouseMode
		_timer.start()
	else:
		if _should_log:
			print("Not Mouse Motion")
		
		if Input.get_mouse_mode() != _inactive_mouse_mode and _timer.is_stopped():
			_timer.start()

### ---------------------------------------


### Public Methods ------------------------

### ---------------------------------------


### Private Methods -----------------------

func _set_enabled(p_value: bool) -> void:
	if _is_out_of_window:
		p_value = false
	
	enabled = p_value
	set_process(enabled)
	
	if not is_inside_tree():
		await ready
	
	if not enabled:
		Input.mouse_mode = _active_mouse_mode as Input.MouseMode
		if not _timer.is_stopped():
			_timer.stop()


func _is_mouse_active() -> bool:
	var hovered_control: Control = get_viewport().gui_get_hovered_control()
	var mouse_velocity := Input.get_last_mouse_velocity()
	var value := (
			(Input.mouse_mode == _active_mouse_mode and hovered_control != null) 
			or not mouse_velocity.is_zero_approx()
	)
	return value


func _set_active_mouse_mode(value: MouseModes) -> void:
	if is_valid_mouse_mode(value):
		_active_mouse_mode = value
	else:
		push_invalid_mouse_mode_error(value)


func _set_inactive_mouse_mode(value: MouseModes) -> void:
	if is_valid_mouse_mode(value):
		_inactive_mouse_mode = value
	else:
		push_invalid_mouse_mode_error(value)


func is_valid_mouse_mode(value: int) -> bool:
	return MouseModes.values().has(value)


func push_invalid_mouse_mode_error(value: int) -> void:
	push_error("Invalid mouse mode: %s | It must be one of: %s %s %s %s"%[
				value,
				MouseModes.CAPTURED,
				MouseModes.CONFINED,
				MouseModes.HIDDEN,
				MouseModes.VISIBLE
		])
	assert(false)


func _on_MousePointerTimer_timeout():
	if _should_log:
		print("Mouse Pointer Time Out!")
	Input.mouse_mode = _inactive_mouse_mode as Input.MouseMode

### ---------------------------------------
