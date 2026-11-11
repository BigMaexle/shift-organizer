class_name StaffHirer
extends Resource


@export var staff_pool : Array[Staff] = []

func get_random_staff_member():
	return staff_pool.pick_random()
