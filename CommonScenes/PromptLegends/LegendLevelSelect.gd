extends BaseLegend
# Write your doc striing for this file here

### Member Variables and Dependencies -----
# signals 
# enums
# constants
# public variables - order: export > normal var > onready 
# private variables - order: export > normal var > onready 

@onready var _cancel_prompt: HBoxContainer = $RootControl/LegendContainer/CancelPrompt

### ---------------------------------------


### Built in Engine Methods ---------------

func _ready():
	super()
	Utilities.connect_to(ScreenManager.scene_above_cleared, _on_ScreenManager_scene_above_cleared)

### ---------------------------------------


### Public Methods ------------------------

func show_cancel_prompt():
	_cancel_prompt.show()


func hide_cancel_prompt():
	_cancel_prompt.hide()

### ---------------------------------------


### Private Methods -----------------------

func _on_ScreenManager_scene_above_cleared(current_scene: Node) -> void:
	if current_scene == owner:
		show()

### ---------------------------------------
