extends "res://JetpackGameMode/Boss/BackgroundBoss.gd"

#region Member Variables and Dependencies ---------------------------------------------------------
#--- signals --------------------------------------------------------------------------------------

#--- enums ----------------------------------------------------------------------------------------

#--- constants ------------------------------------------------------------------------------------

#--- public variables - order: export > normal var > onready --------------------------------------

var has_killed_player = false
var raycasts

var game
var collision_timer

#--- private variables - order: export > normal var > onready -------------------------------------

#endregion Member Variables and Dependencies ------------------------------------------------------

#region Built in Engine Methods -------------------------------------------------------------------

func _ready():
	super()
	raycasts = get_node("FinalBossSkin/FaceOutline/EyeOutline/LaserMargins/LaserCenter/Raycasts").get_children()
	game = get_tree().get_root().get_node("JetpackGame")
	collision_timer = get_node("CollisionTimer")
	
	animator.play("base")
	animator.seek(0, true)
	set_physics_process(true)
	
	if Utilities.is_standalone_run_for(self):
		animator.play("entrance")


func _physics_process(_delta):
	for raycast in raycasts:
		if raycast.is_colliding():
			handle_collision(raycast)

#endregion Built in Engine Methods ----------------------------------------------------------------


#region Public Methods ----------------------------------------------------------------------------

func increment_laser_count() -> void:
	Global.achievements_handler.current_lasers +=1


func handle_collision(raycast):
	var collider = raycast.get_collider()
	print("Boss | Raycast: %s | Collider: %s" %[raycast.get_name(), collider.get_name()])
	if collider.is_in_group("player"):
		set_physics_process(false) 
		collision_timer.start()
		if not collider.is_dead and collider.shield_energy > 0:
			collider.take_hit()
		elif not collider.is_dead:
			var player_global_position = collider.global_position
			has_killed_player = true
			kill_player(collider, player_global_position)


func kill_player(_p_player: Player, _player_global_position: Vector2) -> void:
	#play player killing animation here in the future, if you want/have to
	#at the end of that animation, either from a signal or by calling it directly, call _on_player_killed
	_on_player_killed()

#endregion Public Methods -------------------------------------------------------------------------

#region Private Methods ---------------------------------------------------------------------------

func _on_player_killed():
	if not has_killed_player:
		set_physics_process(true)
	else:
		game.game_over()


func _on_CollisionTimer_timeout():
	set_physics_process(true)

#endregion Private Methods ------------------------------------------------------------------------
