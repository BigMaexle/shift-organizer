# day_state.gd
class_name DayState
extends Resource

signal setup_calculated
signal working_day_started

enum Phase { 
	SETUP, 
	PLANNING, 
	WORKING, 
	SETTLEMENT,
	MORALE,
	SETTLED }

@export var phase: Phase = Phase.SETUP
@export var assignments: Array[ShiftAssignment] = []
@export var revenue: int = 0
@export var wage_cost: int = 0
@export var costumer_demand: DayDemand
var daily_balance: DayBalance
var current_hour: int
var end_hour: int = 12
@export var morale_impacts: Array[MoraleImpact] = []
@export var morale_impacts_applied: bool = false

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
	

	
func get_balance():
	return daily_balance

func calculate_balance() -> int:
	
	daily_balance = DayBalance.new()
	daily_balance.staffList = GameState.get_staff_list()
	daily_balance.assignments = assignments
	daily_balance.demand = costumer_demand
	
	var balancer := BalanceCalculator.new()
	balancer.current_balance = daily_balance
	
	var total_balance: int = balancer.calculate_total_balance()

	return  total_balance

func calculate_morale_impacts() -> Array[MoraleImpact]:
	var calculator := MoraleCalculator.new()
	morale_impacts = calculator.calculate_impacts(GameState.get_staff_list(), assignments)
	return morale_impacts
	
func total_assignent_staff_for_hour(hour_raw: int) -> int:
	var hour = hour_raw + 6
	var total_staff: int = 0
	for assignment in assignments:
		if assignment == null or assignment.staff == null:
			continue
		if assignment.start_hour <= hour and hour < assignment.get_end_hour():
			total_staff += 1
	return total_staff
		

func set_assignment(assignment: ShiftAssignment) -> void:
	remove_assignment_from_slot(assignment.slot_index)
	assignments.append(assignment)

func remove_assignment_from_slot(slot_index: int) -> void:
	for i in range(assignments.size() - 1, -1, -1):
		if assignments[i].slot_index == slot_index:
			assignments.remove_at(i)
