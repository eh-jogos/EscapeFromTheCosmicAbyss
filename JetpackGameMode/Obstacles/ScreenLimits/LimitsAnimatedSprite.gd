extends AnimatedSprite2D

func _ready():
	play()
	add_to_group("interactive_color")
	colors_changed()
	pass


func colors_changed():
	self_modulate = Global.savedata.colors.waves.body
