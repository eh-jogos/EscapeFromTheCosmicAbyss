extends Button

func _ready():
	Utilities.connect_to(mouse_entered, _on_mouse_enter)


func _on_mouse_enter():
	grab_focus()
