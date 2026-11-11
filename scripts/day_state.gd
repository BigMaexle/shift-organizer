# day_state.gd
class_name DayState
extends Resource

enum Phase { PLANNING, SETTLED }

@export var phase: Phase = Phase.PLANNING
@export var assignments: Array[ShiftAssignment] = []
@export var revenue: int = 0
@export var wage_cost: int = 0


func get_assignment_for_slot(slot_index: int) -> ShiftAssignment:
	for assignment in assignments:
		if assignment.slot_index == slot_index:
			return assignment
	return null
	
func get_revenue_for_day() -> int:
	return 70
	
func calculate_balance(employees: Array[Staff]):
	print("Abrechnung:")
	var revenue: int = get_revenue_for_day()
	var costs: int = employees.size() * 20
	
	var balance: int = revenue - costs
	print("Tagesbilanz: %3d $"%balance)
	
	return balance

func set_assignment(assignment: ShiftAssignment) -> void:
	remove_assignment_from_slot(assignment.slot_index)
	assignments.append(assignment)

func remove_assignment_from_slot(slot_index: int) -> void:
	for i in range(assignments.size() - 1, -1, -1):
		if assignments[i].slot_index == slot_index:
			assignments.remove_at(i)
