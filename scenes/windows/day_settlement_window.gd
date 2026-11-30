@tool
class_name DaySettlementWindow
extends PopupWindowPanel

signal continue_pressed
@onready var cash = $Cash

@onready var right_description: RichTextLabel = %RightDescription

func set_settlement(day_balance:DayBalance) -> void:
	close_button_text = "Continue to next day"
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
	
	var report: String =""
	var amounts: String = "\n\n\n\n"
	report += "Revenue:\n\n[left]      DemandLevel[/left]\n\n"
	for block in calculator.calculate_revenue_breakdown():
		var demand_level: int = block.demand
		var hours: int = block.hours
		var block_revenue: int = block.revenue
		report += "[left] %d ×        %d     \n" % [hours, demand_level]
		amounts += "[right]%d × %s $ = %s $[/right]\n" % [
			hours ,
			_format_money(Constants.BASE_DEMAND_BLOCK_REVENUE * demand_level),
			_format_money(block_revenue)
		]
	report += "\nTotal\n"
	amounts += "\n[right]%s $[/right]\n" % _format_money(revenue)
	report += "\n"
	amounts += "\n"
	report += "Base salaries\nShift wages\n\n\nNet balance\n\n"
	amounts += "[right]-%s $[/right]\n[right]-%s $[/right]\n\n[right]------[/right]\n[right]%s %s $[/right]\n[right]------[/right]\n" % [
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
			var shift_pay := (Constants.BASE_HOURLY_WAGE + assignment.staff.hourly_salary) * assignment.duration_hours
			report += "• %s   (%d hrs)\n" % [
				staff_name,
				assignment.duration_hours
			]
			amounts += "[right]%s $[/right]\n" % _format_money(shift_pay)

	text = report
	right_description.text = amounts
	cash.play()


func _format_money(amount: int) -> String:
	return "%d" % amount


func _on_close_button_pressed() -> void:
	continue_pressed.emit()
	close()
