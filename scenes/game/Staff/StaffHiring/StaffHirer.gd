class_name StaffHirer
extends Resource


@export var staff_pool : Array[Staff] = []

func get_random_staff_member() -> Staff:
	if staff_pool.is_empty():
		return null
	return staff_pool.pick_random()
