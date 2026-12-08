extends MarginContainer

signal activated

func activate():
	var list = get_node("List/Buttons")
	var first_button: ColorPickerButton = null
	var last_button: ColorPickerButton = null
	
	var visible_buttons: Array[Node] = list.get_children().filter(_is_valid_line)
	
	var last_button_index: int = visible_buttons.size()-1
	for index: int in visible_buttons.size():
		var index_next = index + 1
		var index_prev = index - 1
		
		var line: ColorMenuLine = list.get_child(index)
		line.enable_buttons()
		
		if index > 0:
			var prev_button := (list.get_child(index_prev) as ColorMenuLine).main_button
			var path_to_neighbor := line.main_button.get_path_to(prev_button)
			line.main_button.focus_previous = path_to_neighbor
			line.main_button.focus_neighbor_top = path_to_neighbor
		elif index == 0:
			first_button = line.main_button
		
		if index < last_button_index:
			var next_button := (list.get_child(index_next) as ColorMenuLine).main_button
			var path_to_neighbor := line.main_button.get_path_to(next_button)
			line.main_button.focus_next = path_to_neighbor
			line.main_button.focus_neighbor_bottom = path_to_neighbor
		elif index == last_button_index:
			last_button = line.main_button 
	
	first_button.grab_focus()
	
	Global.page_updated.emit(first_button, last_button)
	activated.emit()


func deactivate():
	var list = get_node("List/Buttons")
	for button_line in list.get_children():
		button_line.disable_buttons()


func _is_valid_line(p_element: Control) -> bool:
	var value = p_element is ColorMenuLine and p_element.visible
	return value
