extends Button
class_name BaseArrowsButton
# Write your doc striing for this file here

### Member Variables and Dependencies -----
# signals 
# enums
# constants
# export variables
# public variables
# private variables
# onready variables
@onready var arrows_highlight = get_node("ArrowsIndicator")

### ---------------------------------------


### Built in Engine Methods ---------------

func _ready() -> void:
	Utilities.connect_to(mouse_entered, _on_mouse_enter)
	Utilities.connect_to(focus_entered, _on_focus_enter)
	Utilities.connect_to(focus_exited, _on_focus_exit)
	Utilities.connect_to(gui_input, _on_gui_input)
	Utilities.connect_to(arrows_highlight.right_pressed, _on_arrows_highlight_right_pressed)
	Utilities.connect_to(arrows_highlight.left_pressed, _on_arrows_highlight_left_pressed)


### ---------------------------------------


### Public Methods ------------------------

func change_option() -> void:
	push_error("This method must be overridden in a script that extends this one")
	assert(false)

### ---------------------------------------


### Private Methods -----------------------

func _play_change_sfx() -> void:
	SoundManager.play_sfx("Change", true)


func _on_mouse_enter() -> void:
	grab_focus()


func _on_focus_enter() -> void:
	#print("FOCUS GRABBED")
	set_process_input(true)
	arrows_highlight.show_highlight()


func _on_focus_exit() -> void:
	#print("FOCUS LOST")
	set_process_input(false)
	arrows_highlight.stop_highlight()
	SoundManager.play_sfx("Select")


func _on_gui_input(event) -> void:
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_left"):
		change_option()


func _on_arrows_highlight_right_pressed() -> void:
	change_option()


func _on_arrows_highlight_left_pressed() -> void:
	change_option()

### ---------------------------------------
