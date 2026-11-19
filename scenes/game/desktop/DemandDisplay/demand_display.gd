class_name DemandDisplay
extends Control

@onready var hours: HBoxContainer = $Hours
@onready var time_progressor: ColorRect = $HourPointer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.hour_advanced.connect(move_hour_pointer)
	SignalBus.new_day.connect(reset_hour_pointer)
	SignalBus.working_day_started.connect(_show_HourPointer)
	pass # Replace with function body.
	
func _show_HourPointer():
	time_progressor.visible = true
	
func move_hour_pointer(amount: int = 1):
	var hour = GameState.get_current_day_state().current_hour
	var last_hour_demand_met = check_for_last_hour(hour)
	hours.hourly_slots[hour -1].hour_passed(last_hour_demand_met)
	time_progressor.position.x = hour * 20 -10
	
func check_for_last_hour(hour: int):
	var success: bool = false
	var day_state = GameState.get_current_day_state()
	var demand = hours.hourly_slots[hour-1].demand_value
	var staff_assigned = day_state.total_assignent_staff_for_hour(hour-1)
	if staff_assigned >= demand:
		success = true
	else:
		success = false
	return success
	

func reset_hour_pointer():
	time_progressor.visible = false
	time_progressor.position.x = -10
	

func display_demand(demand: DayDemand):
	if demand == null:
		push_error("No Demand given")
	
	var idx = 0
	for hour in demand.hours:
		var hourblock = hours.hourly_slots.get(idx) as DemandSlot
		hourblock.set_demand(hour)
		idx += 1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
