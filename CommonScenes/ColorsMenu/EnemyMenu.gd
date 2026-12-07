extends MarginContainer

signal activated

func activate():
	var list = get_node("List/Buttons")
	var first_button: ColorPickerButton = null
	var last_button: ColorPickerButton = null
	
	for index: int in list.get_child_count():
		var index_next = index + 1
		var index_prev = index - 1
		
		var line: ColorMenuLine = list.get_child(index)
		line.enable_buttons()
		
		if index > 0:
			var prev_button := (list.get_child(index_prev) as ColorMenuLine).main_button
			var path_to_neighbor := line.get_path_to(prev_button)
			line.focus_previous = path_to_neighbor
			line.focus_neighbor_top = path_to_neighbor
		elif index == 0:
			first_button = line.main_button
		
		if index < list.get_child_count() - 1:
			var next_button := (list.get_child(index_next) as ColorMenuLine).main_button
			var path_to_neighbor := line.get_path_to(next_button)
			line.focus_next = path_to_neighbor
			line.focus_neighbor_bottom = path_to_neighbor
		elif index == list.get_child_count() - 1:
			last_button = line.main_button 
	
	first_button.grab_focus()
	
	Global.page_updated.emit(first_button, last_button)
	activated.emit()


func deactivate():
	var list = get_node("List/Buttons")
	for button_line in list.get_children():
		button_line.disable_buttons()
