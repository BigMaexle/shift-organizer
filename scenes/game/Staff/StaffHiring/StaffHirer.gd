class_name StaffHirer
extends Resource


@export var staff_pool : Array[Staff] = []

func get_random_staff_member() -> Staff:
	if staff_pool.is_empty():
		push_error("Staff Pool leer!")
		return null

	var available_staff: Array[Staff] = []
	var valid_staff: Array[Staff] = []
	for staff in staff_pool:
		if staff == null:
			continue
		valid_staff.append(staff)
		if not is_already_hired(staff):
			available_staff.append(staff)

	if not available_staff.is_empty():
		var picked_staff: Staff = available_staff.pick_random()
		picked_staff.morale = 100
		return picked_staff

	# All pool members are hired. Return a separate resource so changing its ID
	# does not change the original staff member stored in the pool.
	if valid_staff.is_empty():
		push_error("no Valid Staff availabe!")
		return null
	var duplicate_staff := valid_staff.pick_random().duplicate() as Staff
	if duplicate_staff == null:
		push_error("duplication did not work")
		return null
	duplicate_staff.ID = _create_unique_duplicate_id(duplicate_staff.ID)
	duplicate_staff.name = duplicate_staff.ID
	return duplicate_staff


func is_already_hired(staff: Staff) -> bool:
	if staff == null:
		return false

	for hired_staff in GameState.get_staff_list():
		if hired_staff != null and hired_staff.ID == staff.ID:
			return true
	return false


func _create_unique_duplicate_id(original_id: String) -> String:
	var hired_ids: Array[String] = []
	for hired_staff in GameState.get_staff_list():
		if hired_staff != null:
			hired_ids.append(hired_staff.ID)

	var candidate_id := ""
	while candidate_id.is_empty() or hired_ids.has(candidate_id):
		candidate_id = "%s-%03d" % [original_id, randi_range(100, 999)]
	return candidate_id
