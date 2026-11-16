class_name MagnifyingGlass
extends Control

var mouse_on: bool = false

func staff_card_on_glass(drop_position: Vector2):
	var bounding_box:Rect2 = get_global_rect()
	if bounding_box.has_point(drop_position):
		return true
	return false
		
func _on_mouse_entered() -> void:
	mouse_on = true


func _on_mouse_exited() -> void:
	mouse_on = false
	
