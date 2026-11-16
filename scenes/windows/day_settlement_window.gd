@tool
class_name DaySettlementWindow
extends PopupWindowPanel

signal continue_pressed

@onready var right_description: RichTextLabel = %RightDescription

func set_settlement(day_balance:DayBalance) -> void:
	close_button_text = "Continue"
	if day_balance == null:
		text = "[b]No daily settlement available.[/b]"
		right_description.text = ""
		return

	var calculator := BalanceCalculator.new()
	calculator.current_balance = day_balance
	var revenue := calculator.calculate_total_revenue()
	var base_salary := calculator.calculate_total_base_salary()
	var hourly_wages := calculator.calculate_hourly_wages()
	var wages := base_salary + hourly_wages
	var result := revenue - wages

	var report := "[b]Daily result[/b]\nRevenue\nBase salaries\nShift wages\n[b]Net balance[/b]\n\n"
	var amounts := "\n[right]%s $[/right]\n[right]−%s $[/right]\n[right]−%s $[/right]\n[right][b]%s %s $[/b][/right]\n\n" % [
		_format_money(revenue),
		_format_money(base_salary),
		_format_money(hourly_wages),
		"+" if result >= 0 else "−",
		_format_money(absi(result))
	]

	report += "[b]Staffing[/b]\n"
	amounts += "\n"
	if day_balance.assignments.is_empty():
		report += "No staff assigned.\n"
	else:
		for assignment in day_balance.assignments:
			if assignment == null or assignment.staff == null:
				continue
			var staff_name := assignment.staff.name
			if staff_name.is_empty():
				staff_name = "Staff member"
			staff_name = staff_name.replace("[", "[lb]")
			var shift_pay := assignment.staff.hourly_salary * assignment.duration_hours 
			report += "• %s  %02d:00–%02d:00  (%d hrs)\n" % [
				staff_name,
				assignment.start_hour,
				assignment.get_end_hour(),
				assignment.duration_hours
			]
			amounts += "[right]%s $[/right]\n" % _format_money(shift_pay)

	text = report
	right_description.text = amounts


func _format_money(amount: int) -> String:
	return "%d" % amount


func _on_close_button_pressed() -> void:
	continue_pressed.emit()
	close()
