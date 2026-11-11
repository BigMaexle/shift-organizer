# business_state.gd
class_name BusinessState
extends Resource

@export var current_day: int = 1
@export var cash: int = 0
@export var staff: Array[Staff] = []
@export var current_day_state: DayState
