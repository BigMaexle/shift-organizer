class_name BalanceCalculator 
extends Node

var current_balance: DayBalance


func calculate_hourly_wages() -> int:
	# Shift durations are stored as whole hours.
	if current_balance == null:
		return 0
	var total := 0.0
	for assignment in current_balance.assignments:
		if assignment == null or assignment.staff == null:
			continue
		total += assignment.staff.hourly_salary * assignment.duration_hours
	return roundi(total)

func calculate_total_base_salary() -> int:
	if current_balance == null:
		return 0
	var total := 0
	for staff in current_balance.staffList:
		if staff != null:
			total += staff.base_salary
	return total

func calculate_total_wages() -> int:
	return calculate_total_base_salary() + calculate_hourly_wages()
	
func calculate_total_revenue() -> int:
	if current_balance == null or current_balance.demand == null:
		return 0
	var revenue := 0
	for hour_index in range(current_balance.demand.hours.size()):
		var required_staff := current_balance.demand.hours[hour_index]
		if required_staff <= 0.0:
			continue
		# Demand slot 0 represents 06:00, matching the calendar's default start.
		var hour_start := 6 + hour_index
		var hour_end := hour_start + 1
		var assigned_staff := 0
		for assignment in current_balance.assignments:
			if assignment == null or assignment.staff == null:
				continue
			if assignment.start_hour < hour_end and assignment.get_end_hour() > hour_start:
				assigned_staff += 1
		# Only staff covered by demand generate revenue, at $20 per person.
		revenue += mini(assigned_staff, ceili(required_staff)) * 20
	return revenue
	
func calculate_total_balance() -> int:
	return calculate_total_revenue() - calculate_total_wages()
