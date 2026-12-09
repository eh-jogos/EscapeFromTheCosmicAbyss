extends Node

func _on_VisibilityNotifier2D_exit_screen():
	#print("Kill")
	get_parent().queue_free()
