# day_state.gd
class_name DayState
extends Resource

enum Phase { PLANNING, SETTLED }

@export var phase: Phase = Phase.PLANNING
@export var assignments: Array[ShiftAssignment] = []
@export var revenue: int = 0
@export var wage_cost: int = 0
