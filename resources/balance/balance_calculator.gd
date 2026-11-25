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
		total += (Constants.BASE_HOURLY_WAGE + assignment.staff.hourly_salary) * assignment.duration_hours
	return roundi(total)

func calculate_total_base_salary() -> int:
	if current_balance == null:
		return 0
	var total := 0
	for staff in current_balance.staffList:
		if staff != null:
			total += Constants.BASE_DAILY_STAFF_SALARY + staff.base_salary
	return total

func calculate_total_wages() -> int:
	return calculate_total_base_salary() + calculate_hourly_wages()
	
func calculate_total_revenue() -> int:
	var revenue := 0
	for block in calculate_revenue_breakdown():
		revenue += block.revenue
	return revenue

## Groups fully fulfilled demand hours by demand level.
func calculate_revenue_breakdown() -> Array[Dictionary]:
	var breakdown: Array[Dictionary] = []
	if current_balance == null or current_balance.demand == null:
		return breakdown

	var grouped: Dictionary = {}
	for hour_index in range(current_balance.demand.hours.size()):
		var demand_level := ceili(current_balance.demand.hours[hour_index])
		if demand_level <= 0:
			continue

		# Demand slot 0 represents 06:00, matching the calendar's default start.
		var hour_start := 6 + hour_index
		var assigned_staff := _count_assigned_staff(hour_start)
		if assigned_staff < demand_level:
			continue
		var fulfilled_staff := demand_level

		if not grouped.has(demand_level):
			grouped[demand_level] = {}
		var fulfilled_counts: Dictionary = grouped[demand_level]
		fulfilled_counts[fulfilled_staff] = fulfilled_counts.get(fulfilled_staff, 0) + 1

	var demand_levels: Array = grouped.keys()
	demand_levels.sort()
	for demand_level in demand_levels:
		var fulfilled_counts: Dictionary = grouped[demand_level]
		var fulfilled_levels: Array = fulfilled_counts.keys()
		fulfilled_levels.sort()
		for fulfilled_staff in fulfilled_levels:
			var hours: int = fulfilled_counts[fulfilled_staff]
			breakdown.append({
				"demand": demand_level,
				"hours": hours,
				"revenue": hours * fulfilled_staff * Constants.BASE_DEMAND_BLOCK_REVENUE
			})
	return breakdown


func _count_assigned_staff(hour_start: int) -> int:
	var assigned_staff := 0
	if current_balance == null:
		return assigned_staff
	for assignment in current_balance.assignments:
		if assignment == null or assignment.staff == null:
			continue
		if assignment.start_hour < hour_start + 1 and assignment.get_end_hour() > hour_start:
			assigned_staff += 1
	return assigned_staff
	
func calculate_total_balance() -> int:
	return calculate_total_revenue() - calculate_total_wages()
