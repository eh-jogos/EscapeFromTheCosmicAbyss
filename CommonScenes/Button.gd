class_name BasicGameButton
extends BaseButton

@export_enum("Confirm", "Change") var pressed_sfx = "Change"

func _ready():
	Utilities.connect_to(mouse_entered, _on_mouse_entered)
	Utilities.connect_to(focus_entered, _on_focus_entered)


func _on_focus_entered():
	# TODO This should probably be somewhere else
	SoundManager.stop_preview_bgm()
	
	Utilities.connect_to(focus_exited, _on_focus_exited)
	Utilities.connect_to(pressed, _on_pressed)


func _on_mouse_entered():
	if not disabled:
		grab_focus()


func _on_focus_exited():
	SoundManager.play_sfx("Select")
	pass


func _on_pressed():
	Utilities.disconnect_from(focus_exited, _on_focus_exited)
	
	if pressed_sfx == "Confirm":
		SoundManager.play_sfx(pressed_sfx)
	else:
		SoundManager.play_sfx(pressed_sfx, true)
		await get_tree().process_frame
		Utilities.connect_to(focus_exited, _on_focus_exited)
