@tool
class_name ColorMenuLine
extends HBoxContainer

@export var description: String = "": set = _set_description

@export_enum("waves", "tentacles", "laser_eye", "bg_boss", "mid_bg_boss", \
		"final_boss") var category = "waves": set = _set_category

@export_enum("outline", "body") var waves_part = "outline"
@export_enum("outline", "body") var tentacles_part = "outline"
@export_enum("outline", "body", "eye", "warning1", "warning2", "warning3", \
		"laser_outline", "laser_core") var laser_eye_part = "outline"
@export_enum("eye", "iris", "mouth", "teeth") var bg_boss_part = "eye"
@export_enum("outline", "body", "teeth", "eye", "iris") \
		var mid_bg_boss_part = "outline"
@export_enum("outline", "body", "eye", "warning1", "warning2", "warning3", \
		"iris", "tongue", "teeth", "gengiva", "laser_outline", "laser_core") \
		var final_boss_part = "outline"

@export_enum("waves_part", "tentacles_part", "laser_eye_part", "bg_boss_part", \
		"mid_bg_boss_part", "final_boss_part") \
		var selected_part = "waves_part": set = _set_selected_part


var main_button: ColorPickerButton = null
var description_label = null

func _ready():
	main_button = get_node("ColorPickerButton")
	description_label = get_node("ColorPickerButton/Description")
	
	description = description
	category = category
	selected_part = selected_part


func enable_buttons() -> void:
	var button_area = $ColorPickerButton/ButtonArea
	main_button.mouse_filter = Control.MOUSE_FILTER_STOP
	button_area.mouse_filter = Control.MOUSE_FILTER_PASS


func disable_buttons() -> void:
	var button_area = $ColorPickerButton/ButtonArea
	main_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button_area.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _set_description(value):
	description = value
	if description_label == null:
		return
	
	description_label.text = description


func _set_category(value):
	category = value
	if Engine.is_editor_hint() or main_button == null:
		return
	
	main_button.category = category


func _set_selected_part(value):
	selected_part = value
	if Engine.is_editor_hint() or main_button == null:
		return
	
	var actual_part = get(selected_part)
	print_debug(actual_part)
	main_button.selected_part = actual_part
	main_button.set_current_color()
