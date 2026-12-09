extends ColorPickerButton

var category = ""
var selected_part = ""

var _main_hbox_container: HBoxContainer
var _value_saturation_box: Control
var _hue_column: Control

@onready var _popup: PopupPanel = get_popup()
@onready var _picker: ColorPicker = get_picker()
@onready var _picker_margin_container: MarginContainer = _picker.get_child(0, true)
@onready var _button_area : Button = get_node("ButtonArea")

func _ready():
	_main_hbox_container = _picker_margin_container.get_child(0, true).get_child(0, true)
	_value_saturation_box = _main_hbox_container.get_child(0, true)
	_hue_column = _main_hbox_container.get_child(2, true)
	
	_name_color_picker_elements()
	_set_color_picker_appearence()
	_connect_signals()
	
	if Utilities.is_standalone_run_for(owner):
		grab_focus()


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		Global.navigated_to_right.emit()
	elif event.is_action_pressed("ui_left"):
		Global.navigated_to_left.emit()


func _process(_delta):
	if not _popup.visible:
		return
	
	var has_color_changed = false
	
	has_color_changed = (
			_handle_color_input("hue", true)
			or _handle_color_input("saturation")
			or _handle_color_input("value")
	)
	
	if has_color_changed:
		print("new_color: %s"%[color])
		color_changed.emit(color)
	
	if Input.is_action_just_pressed("ui_accept"):
		_popup.hide()


func set_current_color():
	color = Global.savedata.colors[category][selected_part]


func _connect_signals() -> void:
	Utilities.connect_to(color_changed, _on_color_changed)
	Utilities.connect_to(focus_entered, _on_focus_entered)
	Utilities.connect_to(focus_exited, _on_focus_exited)
	Utilities.connect_to(_popup.about_to_popup, _on_popup_about_to_open)
	Utilities.connect_to(_popup.popup_hide, _on_popup_hide)
	Utilities.connect_to(_popup.visibility_changed, _on_backpanel_visibility_changed)
	Utilities.connect_to(Global.reset_color_pickers, _on_Global_reset_color_pickers)


func _on_color_changed(color):
	Global.savedata.colors[category][selected_part] = color
	
	get_tree().call_group("interactive_color", "colors_changed")


func _on_Global_reset_color_pickers():
	set_current_color()


func _on_popup_about_to_open() -> void:
	Global.mouse_pointer_hander.enabled = false


func _on_popup_hide():
	_button_area.mouse_filter = Control.MOUSE_FILTER_STOP
	$Cooldown.start()
	await get_tree().process_frame
	
	SoundManager.play_sfx("Change")
	
	grab_focus()
	Global.mouse_pointer_hander.enabled = true


func _on_focus_entered():
	var description = get_node("Description")
	description.add_theme_color_override("font_color", Color("ffffff"))


func _on_focus_exited():
	SoundManager.play_sfx("Select")
	var description = get_node("Description")
	description.add_theme_color_override("font_color", Color("00f5ff"))


func _on_ButtonArea_mouse_enter():
	grab_focus()


func _handle_color_input(hsv_option: String, should_wrap := false) -> bool:
	var has_color_changed = false
	var action_up: String = ""
	var action_down: String = ""
	var color_string: String = ""
	match hsv_option:
		"hue":
			action_up = "color_hue_down"
			action_down = "color_hue_up"
			color_string = "h"
		"saturation":
			action_up = "color_saturation_up"
			action_down = "color_saturation_down"
			color_string = "s"
		"value":
			action_up = "color_value_up"
			action_down = "color_value_down"
			color_string = "v"
		_:
			push_warning("Unindentified option: %s | Must be one of"
					+ "hue, saturation or value"%[hsv_option])
			return false
	
	
	if Input.is_action_pressed(action_up):
		var strength = Input.get_action_strength(action_up)
		color[color_string] = color[color_string] + 0.01 * abs(strength)
		has_color_changed = true
	elif Input.is_action_pressed(action_down):
		var strength = Input.get_action_strength(action_down)
		color[color_string] = color[color_string] - 0.01 * abs(strength)
		has_color_changed = true
	
	if should_wrap:
		color[color_string] = fposmod(color[color_string], 1.0)
	else:
		color[color_string] = clamp(color[color_string], 0.0, 1.0)
	
	return has_color_changed


func _on_Cooldown_timeout():
	_button_area.mouse_filter = Control.MOUSE_FILTER_PASS


func _set_color_picker_appearence() -> void:
	const VALUE_BOX_SIZE = Vector2.ONE * 400.0
	const HUE_COLUMN_WIDTH = Vector2(50.0, 0.0)
	_popup.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_picker.presets_visible = false
	_picker.sliders_visible = false
	_picker.hex_visible = false
	_picker.sampler_visible = false
	_picker.color_modes_visible = false
	_value_saturation_box.custom_minimum_size = VALUE_BOX_SIZE
	_hue_column.custom_minimum_size = HUE_COLUMN_WIDTH


func _name_color_picker_elements() -> void:
	# I'm doing this just to help with debugging
	_popup.name = "BackPanel"
	_picker.name = "ColorPicker"
	_picker_margin_container.name = "PickerMarginContainer"
	_main_hbox_container.name = "MainContainer"
	_value_saturation_box.name = "ValueSaturationBox"
	_hue_column.name = "HueColumn"


func _on_backpanel_visibility_changed():
	if _popup.visible:
		Global.color_picker_opened.emit()
	else:
		Global.color_picker_closed.emit()
