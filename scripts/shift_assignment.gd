class_name ShiftAssignment
extends Resource

## Stable index of the calendar slot this assignment belongs to.
@export var slot_index: int = -1
@export var staff: Staff
@export_range(0, 1439) var start_time_minutes: int = 6 * 60
@export_range(0, 1440) var duration_minutes: int = 120

func get_end_time_minutes() -> int:
	return start_time_minutes + duration_minutes
