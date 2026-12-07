extends "res://JetpackGameMode/BG/BG_LooperH.gd"

func _process(_delta):
	#print("Global Pos: %s | Pos: %s"%[global_position, position])
	if end_point.global_position.x < 0: 
		#print("Move Sprite!")
		if get_owner().current_level_index == 5:
			frame = 3
		else:
			frame = randi() % 5
		var new_pos = Vector2(position.x + (2*2020), position.y)
		position = new_pos
	pass
