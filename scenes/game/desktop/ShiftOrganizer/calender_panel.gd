class_name CalendarPanel
extends Control

signal shift_time_changed(shift_panel: ShiftPanel, new_start_time: int)

var shiftPanelScene = preload("res://scenes/game/desktop/ShiftOrganizer/shift_panel.tscn")

var panel_size_x: int = 240 #### HARDCODED TO SHIFTPANELLAYOUT - HARDCODED, DONT MESS

signal staff_returned(staff:Staff)

var shiftpanels: Array[ShiftPanel]
var day_state: DayState

## Minutes after midnight. The visible calendar initially spans 06:00–18:00.
@export_range(0, 1439) var earliest_time: int = 6 * 60
@export_range(1, 1440) var latest_time: int = 18 * 60
## Time-grid size in minutes. Can be changed in the Inspector or by gameplay code.
@export_range(1, 240, 1) var snap_interval_minutes: int = 60

@onready var shift_layer: VBoxContainer = %ShiftLayer
@onready var demand_display: DemandDisplay = %DemandDisplay



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	for i in range(3):
		var new_shift: ShiftPanel = shiftPanelScene.instantiate()
		shift_layer.add_child(new_shift)
		new_shift.shift_moved.connect(_on_shift_panel_moved.bind(new_shift))
		new_shift.employee_freed.connect(return_freed_staff_to_desktop.bind(new_shift))
		shiftpanels.append(new_shift)
		new_shift.set_meta("slot_index", i)
	
	if day_state:
		_render_day_state()
		
func update_UI():
	
	_render_day_state()

func set_day_state(value: DayState) -> void:
	day_state = value
	if is_node_ready():
		_render_day_state()
		

func _render_day_state() -> void:
	
	demand_display.display_demand(day_state.costumer_demand)
	
	for shift_panel in shiftpanels:
		var slot_index: int = shift_panel.get_meta("slot_index")
		var assignment := day_state.get_assignment_for_slot(slot_index)
		if assignment:
			shift_panel.set_assignment(assignment, timespan_to_x(assignment.duration_minutes))
			shift_panel.set_shift_position(time_to_x(assignment.start_time_minutes))
		else:
			shift_panel.clear_assignment()

func try_assign_staff_at(staff:Staff,drop_position:Vector2):
	for shift_panel in shiftpanels:
		if shift_panel.get_global_rect().has_point(drop_position):
			add_employee_to_shift_panel(staff, shift_panel)
			return true
	return false
	
func return_freed_staff_to_desktop(staff:Staff,shiftpanel:ShiftPanel):
	if day_state:
		day_state.remove_assignment_from_slot(shiftpanel.get_meta("slot_index"))
		GlobalState.save()
	staff_returned.emit(staff)
	
#region utils

func time_to_x(time_minutes: int) -> float:
	var time_range := float(latest_time - earliest_time)
	if time_range <= 0.0 or panel_size_x <= 0.0:
		return 0.0
	var clamped_time := clampf(float(time_minutes), earliest_time, latest_time)
	return (clamped_time - earliest_time) / time_range * panel_size_x
	
func timespan_to_x(time_span: int) -> float:
	var time_range := float(latest_time - earliest_time)
	if time_range <= 0.0 or panel_size_x <= 0.0:
		return 0.0
	return (time_span) / time_range * panel_size_x


func x_to_time(x: float) -> int:
	var time_range := latest_time - earliest_time
	if time_range <= 0 or panel_size_x <= 0.0:
		return earliest_time
	var clamped_x := clampf(x, 0.0, panel_size_x)
	return roundi(earliest_time + clamped_x / panel_size_x * time_range)


func snap_time(time_minutes: int) -> int:
	var interval := maxi(1, snap_interval_minutes)
	var clamped_time := clampi(time_minutes, earliest_time, latest_time)
	var offset_from_start := clamped_time - earliest_time
	var snapped_offset := roundi(float(offset_from_start) / interval) * interval
	return clampi(earliest_time + snapped_offset, earliest_time, latest_time)


func format_minutes_as_time(time_minutes: int) -> String:
	var hours := floori(float(time_minutes) / 60.0)
	var minutes := posmod(time_minutes, 60)
	return "%02d:%02d" % [hours, minutes]

#endregion

func _on_shift_panel_moved(new_x: float, shift_panel: ShiftPanel) -> void:
	var new_start_time := snap_time(x_to_time(new_x))
	var snapped_x := time_to_x(new_start_time)
	shift_panel.set_shift_position(snapped_x)
	if day_state and shift_panel.assignment:
		shift_panel.assignment.start_time_minutes = new_start_time
		GlobalState.save()
	shift_time_changed.emit(shift_panel, new_start_time)
	print("new start Time: %s" % format_minutes_as_time(new_start_time))

func add_employee_to_shift_panel(employee:Staff,shiftpanel:ShiftPanel):
	if day_state == null:
		return
	if shiftpanel.employee:
		shiftpanel.free_employee_from_slot()
	var assignment := ShiftAssignment.new()
	assignment.slot_index = shiftpanel.get_meta("slot_index")
	assignment.staff = employee
	assignment.start_time_minutes = earliest_time
	assignment.duration_minutes = employee.preffered_shift_length
	day_state.set_assignment(assignment)
	shiftpanel.set_assignment(assignment, timespan_to_x(assignment.duration_minutes))
	shiftpanel.set_shift_position(time_to_x(assignment.start_time_minutes))
	GlobalState.save()
	
