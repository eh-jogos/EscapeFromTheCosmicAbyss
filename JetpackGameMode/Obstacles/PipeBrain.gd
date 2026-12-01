extends Node

# class member variables go here, for example:
# var a = 2
# var b = "textvar"
var tentacle_pipe
var collision_top
var collision_bottom
var tentacle_position
var animation

var tentacle_trigger

# warning-ignore:unused_signal
signal player_killed


func _ready() -> void:
	initialize_node_variables()
	
	_on_PipeTentacles_Reset()
	
	if not tentacle_trigger.is_connected("body_entered", Callable(self, "_on_TentacleTrigger")):
		tentacle_trigger.connect("body_entered", Callable(self, "_on_TentacleTrigger"))
	
	randomize()


func initialize_node_variables() -> void:
	tentacle_pipe = self.get_parent()
	collision_top = tentacle_pipe.get_node("TentaclePath/TentaclePosition/TentacleTopStatic")
	collision_bottom = tentacle_pipe.get_node("TentaclePath/TentaclePosition/TentacleBottomStatic")
	tentacle_position = tentacle_pipe.get_node("TentaclePath/TentaclePosition")
	
	animation = tentacle_pipe.get_node("AnimationPlayer")
	
	tentacle_trigger = \
			self.get_tree().get_root().get_node("JetpackGame").camera.get_node("TentacleTrigger")
#	print(tentacle_trigger.get_name())


func _on_TentacleTrigger( body ) -> void:
	if body.is_in_group("pipes") and (body == collision_top or body == collision_bottom):
		animation.play("spawn")
		tentacle_position.set_progress_ratio(randf_range(0.0,1.0))


func _on_PipeTentacles_Reset() -> void:
	animation.play("hidden")
	tentacle_position.set_progress_ratio(0.5)


func _on_player_pass(body) -> void:
	if body.is_in_group("player"):
		tentacle_pipe.scored()


func _on_kill_player(body, offset_y) -> void:
	#print(offset_y)
	#print(tentacle_position.get_global_position().y)  #-- NOTE: Automatically converted by Godot 2 to 3 converter, please review
	var tentacle_top
	var tentacle_bottom
	var dead_player
	var relative_pos = offset_y - tentacle_position.get_global_position().y  #-- NOTE: Automatically converted by Godot 2 to 3 converter, please review
	#print(relative_pos)
	
	if relative_pos > 0:
		tentacle_bottom = body.get_node("TentacleBottom")
		dead_player = tentacle_bottom.get_node("DeadPlayer")
		offset_y = relative_pos - tentacle_bottom.get_position().y  #-- NOTE: Automatically converted by Godot 2 to 3 converter, please review
	else:
		tentacle_top = body.get_node("TentacleTop")
		dead_player = tentacle_top.get_node("DeadPlayer")
		offset_y = relative_pos - tentacle_top.get_position().y  #-- NOTE: Automatically converted by Godot 2 to 3 converter, please review
	var target_pos = Vector2(dead_player.get_position().x, offset_y)  #-- NOTE: Automatically converted by Godot 2 to 3 converter, please review
	#print(target_pos)
	dead_player.set_position(target_pos)  #-- NOTE: Automatically converted by Godot 2 to 3 converter, please review
	dead_player.show()
	
	animation.play("kill_player")
	await animation.animation_finished
	tentacle_pipe._on_player_killed()


func _on_PipeTentacles_Die() -> void:
	#print("Signal 'Die' Received")
	animation.play("die")


func go_to_idle() -> void:
	animation.play("idle")


func _on_VisibilityNotifier2D_exit_screen() -> void:
	#print("Kill")
	tentacle_pipe.queue_free()
