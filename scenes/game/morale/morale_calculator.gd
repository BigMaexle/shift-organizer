# resources/morale/morale_calculator.gd
class_name MoraleCalculator
extends RefCounted

const HOURLY_PENALTY := -1

func calculate_impacts(
	staff_list: Array[Staff],
	assignments: Array[ShiftAssignment],) -> Array[MoraleImpact]:
	var impacts: Array[MoraleImpact] = []

	for assignment in assignments:
		if assignment == null or assignment.staff == null:
			continue

		for traitt in assignment.staff.traits:
			if traitt == null:
				continue

			match traitt.type:
				StaffTrait.Type.EARLYBIRD:
					_add_earlybird_impacts(impacts, assignment, traitt)
				StaffTrait.Type.LONG_SLEEPER:
					_add_long_sleeper_impacts(impacts, assignment, traitt)
				StaffTrait.Type.LONER:
					_add_loner_impacts(impacts, assignment, assignments, traitt)
				StaffTrait.Type.HATES_STAFF_MEMBER:
					_add_hates_staff_impacts(impacts, assignment, assignments, traitt)
				StaffTrait.Type.NOT_ALONE:
					_add_not_alone_impacts(impacts, assignment, assignments, traitt)
				StaffTrait.Type.FUN_PERSON:
					_add_fun_person_impacts(impacts,assignment,assignments,traitt)

	return impacts


func _add_earlybird_impacts(
	impacts: Array[MoraleImpact],
	assignment: ShiftAssignment,
	_trait: StaffTrait,
) -> void:
	for hour in range(assignment.start_hour, assignment.get_end_hour()):
		if hour >= 14:
			impacts.append(_make_impact(
				assignment.staff,
				HOURLY_PENALTY,
                "Worked during the afternoon"
			))

func _add_not_alone_impacts(
	impacts :Array[MoraleImpact], 
	assignment:ShiftAssignment, 
	assignments: Array[ShiftAssignment], 
	_trait: StaffTrait,
) -> void:
	for hour in range(assignment.start_hour, assignment.get_end_hour()):
		if not _has_coworker_during_hour(assignment.staff, hour, assignments):
			impacts.append(_make_impact(
				assignment.staff,
				HOURLY_PENALTY,
                "Worked Alone"
			))
		
	
	
func _add_fun_person_impacts(	
	impacts: Array[MoraleImpact],
	assignment: ShiftAssignment,
	assignments: Array[ShiftAssignment],
	_trait: StaffTrait) -> void:
	for hour in range(assignment.start_hour, assignment.get_end_hour()):
		for coworker_assignment in assignments:
			if coworker_assignment == null or coworker_assignment.staff == null:
				continue
			if coworker_assignment.staff == assignment.staff:
				continue
			if coworker_assignment.start_hour <= hour and hour < coworker_assignment.get_end_hour():
				impacts.append(_make_impact(
					coworker_assignment.staff,
					1,
					"Worked with %s" % assignment.staff.name
				))
	

func _add_long_sleeper_impacts(
	impacts: Array[MoraleImpact],
	assignment: ShiftAssignment,
	_trait: StaffTrait,
) -> void:
	for hour in range(assignment.start_hour, assignment.get_end_hour()):
		if hour < 10:
			# Earlier hours have a larger penalty:
			# 11:00 = -1, 10:00 = -2, 6:00 = -6.
			impacts.append(_make_impact(
				assignment.staff,
				hour - 10,
                "Worked in the morning"
			))


func _add_loner_impacts(
	impacts: Array[MoraleImpact],
	assignment: ShiftAssignment,
	assignments: Array[ShiftAssignment],
	_trait: StaffTrait,
) -> void:
	for hour in range(assignment.start_hour, assignment.get_end_hour()):
		if _has_coworker_during_hour(assignment.staff, hour, assignments):
			impacts.append(_make_impact(
				assignment.staff,
				HOURLY_PENALTY,
                "Worked with another staff member"
			))


func _add_hates_staff_impacts(
	impacts: Array[MoraleImpact],
	assignment: ShiftAssignment,
	assignments: Array[ShiftAssignment],
	_trait: StaffTrait,
) -> void:
	var target := _find_staff(_trait.target_staff_id)
	if target == null:
		return

	for hour in range(assignment.start_hour, assignment.get_end_hour()):
		if _staff_is_working_during_hour(target, hour, assignments):
			impacts.append(_make_impact(
				assignment.staff,
				HOURLY_PENALTY,
				"Worked with %s" % target.name
			))


func _has_coworker_during_hour(
	staff: Staff,
	hour: int,
	assignments: Array[ShiftAssignment],
) -> bool:
	for other in assignments:
		if other == null or other.staff == null or other.staff == staff:
			continue
		if other.start_hour <= hour and hour < other.get_end_hour():
			return true
	return false


func _staff_is_working_during_hour(
	staff: Staff,
	hour: int,
	assignments: Array[ShiftAssignment],
) -> bool:
	for other in assignments:
		if other == null or other.staff != staff:
			continue
		if other.start_hour <= hour and hour < other.get_end_hour():
			return true
	return false


func _find_staff(staff_id: String) -> Staff:
	for staff in GameState.get_staff_list():
		if staff != null and staff.ID == staff_id:
			return staff
	return null


func _make_impact(
	staff: Staff,
	amount: int,
	reason: String,
) -> MoraleImpact:
	var impact := MoraleImpact.new()
	impact.staff_id = staff.ID
	impact.amount = amount
	impact.reason = reason
	return impact
