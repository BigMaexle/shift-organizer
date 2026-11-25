extends Node

@onready var hour_timer: Timer = $HourTimer

func _ready() -> void:
	SignalBus.working_day_started.connect(start_day_timer)
	SignalBus.end_working_day.connect(stop_day_timer)
	hour_timer.wait_time = Constants.HOUR_SPEED

func start_day_timer():
	hour_timer.start()
	
func stop_day_timer():
	hour_timer.stop()


func _on_hour_timer_timeout() -> void:
	GameState.advance_hour()
	pass # Replace with function body.
