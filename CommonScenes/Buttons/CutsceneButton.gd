extends Button

func _ready():
	Utilities.connect_to(focus_entered, _on_focus_enter)
	Utilities.connect_to(focus_exited, _on_focus_exit)


func _on_focus_enter():
	var animator = get_node("AnimationPlayer")
	animator.play("loop")

func _on_focus_exit():
	var animator = get_node("AnimationPlayer")
	animator.play("base")
