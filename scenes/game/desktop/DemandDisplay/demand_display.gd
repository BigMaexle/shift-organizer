class_name DemandDisplay
extends VBoxContainer

@onready var hours: HBoxContainer = $Hours

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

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
