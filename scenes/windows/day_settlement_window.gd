extends PopupWindowPanel

signal continue_pressed


func set_settlement(revenue: int, wage_cost: int) -> void:
	title = "End of day %s" %GameState.get_current_day()
	text = "revenue: %d $\nstaff costs: %d $\n\nbalance: %d $" % [revenue, wage_cost, revenue - wage_cost]
	close_button_text = "next day"


func _on_close_button_pressed() -> void:
	continue_pressed.emit()
	close()
