# day_state.gd
class_name DayState
extends Resource

signal setup_calculated

enum Phase { SETUP, PLANNING, SETTLED }

@export var phase: Phase = Phase.SETUP
@export var assignments: Array[ShiftAssignment] = []
@export var revenue: int = 0
@export var wage_cost: int = 0
@export var costumer_demand: DayDemand


func get_assignment_for_slot(slot_index: int) -> ShiftAssignment:
	for assignment in assignments:
		if assignment.slot_index == slot_index:
			return assignment
	return null
	
func prepare_day(current_day:int):
	costumer_demand = DemandService.get_demand_for_day(current_day)
	setup_calculated.emit()
	phase = Phase.PLANNING
	pass
	
func get_revenue_for_day() -> int:
	return 70
	
func get_wage_cost(employees: Array[Staff]) -> int:
	return employees.size() * 20

func calculate_balance(employees: Array[Staff]) -> int:
	return get_revenue_for_day() - get_wage_cost(employees)

func set_assignment(assignment: ShiftAssignment) -> void:
	remove_assignment_from_slot(assignment.slot_index)
	assignments.append(assignment)

func remove_assignment_from_slot(slot_index: int) -> void:
	for i in range(assignments.size() - 1, -1, -1):
		if assignments[i].slot_index == slot_index:
			assignments.remove_at(i)
