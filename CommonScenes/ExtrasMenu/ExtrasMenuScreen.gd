extends CanvasLayer

@export_file("*.tscn") var credits_scene_path
@export_file("*.tscn") var cutscene_intro_path
@export_file("*.tscn") var cutscene_level5_path
@export_file("*.tscn") var cutscene_ending_path

# node variables
@onready var _btn_achievements: BasicGameButton = $MenuContainer/Achievements
@onready var _btn_credits: BasicGameButton = $MenuContainer/Credits
@onready var _btn_intro: BasicGameButton = $MenuContainer/Intro
@onready var _btn_level5: BasicGameButton = $MenuContainer/Level5
@onready var _btn_ending: BasicGameButton = $MenuContainer/Ending
@onready var _btn_back: BasicGameButton = $MenuContainer/Back
@onready var _animator: AnimationPlayer = $AnimationPlayer

@onready var state_animator = $StatePlayer

func _ready():
	var last_unlocked_level = Global.savedata["story"]["last unlock"]
	ScreenManager.connect("mid_transition_reached", Callable(self, "_on_ScreenManager_mid_transition_reached"))
	
	var buttons = [_btn_credits, _btn_intro, _btn_level5, _btn_ending]
	for button in buttons:
		button.set_disabled(true)
		button.focus_mode = Control.FOCUS_NONE
		if not button.is_connected("pressed", Callable(self, "_on_button_pressed")):
			button.connect("pressed", Callable(self, "_on_button_pressed").bind(button))
	
	if credits_scene_path == "":
		_btn_intro.focus_neighbor_top = _btn_intro.get_path_to(_btn_back)
	else:
		_btn_credits.set_disabled(false)
		_btn_credits.focus_mode = Control.FOCUS_ALL
	
	if Global.is_tutorial_completed() or Global.is_story_completed():
		_btn_intro.set_disabled(false)
		_btn_intro.focus_mode = Control.FOCUS_ALL
	
	if last_unlocked_level > 5 or Global.is_story_completed():
		_btn_level5.set_disabled(false)
		_btn_level5.focus_mode = Control.FOCUS_ALL
	
	if Global.is_story_completed():
		_btn_ending.set_disabled(false)
		_btn_ending.focus_mode = Control.FOCUS_ALL
	
	_animator.play("open")
	await _animator.animation_finished
	_btn_achievements.grab_focus()


func _unhandled_input(event):
	if event.is_action("ui_cancel"):
		get_viewport().set_input_as_handled()
	
	if event.is_action_released("ui_cancel"):
		var focus_button: BasicGameButton = null
		var back_to_extras = $AchievementsMenu/BackToExtras
		if state_animator.assigned_animation == "achievements_menu":
			focus_button = back_to_extras
		else:
			focus_button = _btn_back
		
		if focus_button.has_focus():
			if focus_button == _btn_back:
				_on_Back_pressed()
			elif focus_button == back_to_extras:
				_on_BackToExtras_pressed()
			else:
				_on_Back_pressed()
		else:
			focus_button.grab_focus()


func _on_button_pressed(button: BasicGameButton):
	var path
	if button == _btn_credits:
		Global.was_credits_called_from_extras = true
		path = credits_scene_path
	elif button == _btn_intro:
		path = cutscene_intro_path
	elif button == _btn_level5:
		path = cutscene_level5_path
	elif button == _btn_ending:
		Global.was_ending_called_from_extras = true
		path = cutscene_ending_path
	else:
		print("ERROR | INVALID BUTTON PRESSED: %s"%button)
	
	set_process_unhandled_input(false)
	ScreenManager.black_transition(path, button, self)


func _on_Back_pressed():
	_animator.play("close")
	SoundManager.play_sfx("Confirm")
	await _animator.animation_finished
	ScreenManager.clear_above()


func _on_ScreenManager_mid_transition_reached():
	var legend_confirm_cancel: BaseLegend = $LegendConfirmCancel
	var menu_container: VBoxContainer = $MenuContainer
	var bg_dark = $ColorFrame1
	var bg_screen = $ColorFrame2
	if ScreenManager.scene_above == self:
		_animator.assigned_animation = "open"
		_animator.seek(_animator.current_animation_length, true)
		legend_confirm_cancel.show()
		menu_container.show()
		bg_dark.show()
		bg_screen.show()
		set_process_unhandled_input(true)
	else:
		_animator.assigned_animation = "close"
		_animator.seek(_animator.current_animation_length, true)
		legend_confirm_cancel.hide()
		menu_container.hide()
		bg_dark.hide()
		bg_screen.hide()


func _on_Achievements_pressed():
	state_animator.play("achievements_menu")


func _on_BackToExtras_pressed():
	state_animator.play("extras_menu")
	await state_animator.animation_finished
	_btn_achievements.grab_focus()
