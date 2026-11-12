class_name ShiftAssignment
extends Resource

## Stable index of the calendar slot this assignment belongs to.
@export var slot_index: int = -1
@export var staff: Staff
@export_range(0, 23, 1) var start_hour: int = 6
@export_range(0, 24, 1) var duration_hours: int = 2

func get_end_hour() -> int:
	return start_hour + duration_hours
