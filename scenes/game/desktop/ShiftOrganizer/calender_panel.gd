class_name CalendarPanel
extends Control

signal shift_time_changed(shift_panel: ShiftPanel, new_start_hour: int)

var shiftPanelScene = preload("res://scenes/game/desktop/ShiftOrganizer/shift_panel.tscn")

var panel_size_x: int = 240 #### HARDCODED TO SHIFTPANELLAYOUT - HARDCODED, DONT MESS

var shiftpanels: Array[ShiftPanel]
var day_state: DayState

## Whole hours. The visible calendar initially spans 06:00–18:00.
@export_range(0, 23, 1) var earliest_hour: int = 6
@export_range(1, 24, 1) var latest_hour: int = 18

@onready var shift_layer: VBoxContainer = %ShiftLayer
@onready var demand_display: DemandDisplay = %DemandDisplay



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	for i in range(6):
		var new_shift: ShiftPanel = shiftPanelScene.instantiate()
		shift_layer.add_child(new_shift)
		new_shift.shift_moved.connect(_on_shift_panel_moved.bind(new_shift))
		new_shift.assignment_released.connect(_on_shiftpanel_cleared.bind(new_shift))
		shiftpanels.append(new_shift)
		new_shift.set_meta("slot_index", i)
	
	if day_state:
		_render_day_state()
		
func update_UI():
	var day_state = GameState.get_or_create_state().get_current_day_state()
	set_day_state(day_state)
	_render_day_state()

func set_day_state(value: DayState) -> void:
	day_state = value
	if is_node_ready():
		_render_day_state()
		
func staff_is_planned(staff_id:String):
	var is_planned_flag = false
	for shift_panel in shiftpanels:
		if not shift_panel.assignment:
			continue
		if shift_panel.assignment.staff.ID == staff_id:
			is_planned_flag = true
	return is_planned_flag

func _render_day_state() -> void:
	
	demand_display.display_demand(day_state.costumer_demand)
	
	for shift_panel in shiftpanels:
		var slot_index: int = shift_panel.get_meta("slot_index")
		var assignment := day_state.get_assignment_for_slot(slot_index)
		if assignment:
			shift_panel.set_assignment(assignment, hours_to_x(assignment.duration_hours))
			shift_panel.set_shift_position(hour_to_x(assignment.start_hour))
		else:
			shift_panel.clear_assignment()

func try_assign_staff_at(staff:Staff,drop_position:Vector2):
	if staff == null or not GameState.get_staff_list().has(staff):
		return false
	if drop_position.y > 260:
		return false
	if drop_position.y < 160:
		return false
	if GameState.get_current_day_state().unavailable_staff_for_day.has(staff.ID):
		return false
	for shift_panel in shiftpanels:
		if shift_panel.get_global_rect().has_point(drop_position):
			if shift_panel.assignment == null:
				add_employee_to_shift_panel(staff, shift_panel)
				return true
	return false
	
func _on_shiftpanel_cleared(shiftpanel:ShiftPanel):
	if day_state:
		day_state.remove_assignment_from_slot(shiftpanel.get_meta("slot_index"))
		GlobalState.save()
	SignalBus.update_all_UI.emit()
	
#region utils

func hour_to_x(hour: int) -> float:
	var time_range := float(latest_hour - earliest_hour)
	if time_range <= 0.0 or panel_size_x <= 0.0:
		return 0.0
	var clamped_hour := clampf(float(hour), earliest_hour, latest_hour)
	return (clamped_hour - earliest_hour) / time_range * panel_size_x
	
func hours_to_x(hours: int) -> float:
	var time_range := float(latest_hour - earliest_hour)
	if time_range <= 0.0 or panel_size_x <= 0.0:
		return 0.0
	return float(hours) / time_range * panel_size_x


func x_to_hour(x: float) -> int:
	var time_range := latest_hour - earliest_hour
	if time_range <= 0 or panel_size_x <= 0.0:
		return earliest_hour
	var clamped_x := clampf(x, 0.0, panel_size_x)
	return roundi(earliest_hour + clamped_x / panel_size_x * time_range)


func snap_hour(hour: int) -> int:
	return clampi(hour, earliest_hour, latest_hour)


func format_hour(hour: int) -> String:
	return "%02d:00" % hour

#endregion

func _on_shift_panel_moved(new_x: float, shift_panel: ShiftPanel) -> void:
	var new_start_hour := snap_hour(x_to_hour(new_x))
	var snapped_x := hour_to_x(new_start_hour)
	shift_panel.set_shift_position(snapped_x)
	if day_state and shift_panel.assignment:
		shift_panel.assignment.start_hour = new_start_hour
		GlobalState.save()
	shift_time_changed.emit(shift_panel, new_start_hour)

func add_employee_to_shift_panel(employee:Staff,shiftpanel:ShiftPanel):
	if day_state == null:
		return
	if shiftpanel.employee:
		shiftpanel.free_employee_from_slot()
	var assignment := ShiftAssignment.new()
	assignment.slot_index = shiftpanel.get_meta("slot_index")
	assignment.staff = employee
	assignment.start_hour = earliest_hour
	assignment.duration_hours = employee.preferred_shift_hours
	day_state.set_assignment(assignment)
	shiftpanel.set_assignment(assignment, hours_to_x(assignment.duration_hours))
	shiftpanel.set_shift_position(hour_to_x(assignment.start_hour))
	GlobalState.save()
	
