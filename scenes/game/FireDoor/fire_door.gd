class_name FireDoor
extends Control

func staff_card_on_door(drop_position: Vector2):
	var bounding_box:Rect2 = get_global_rect()
	if bounding_box.has_point(drop_position):
		return true
	return false
