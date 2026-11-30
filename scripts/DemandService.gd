extends Node

const DEMAND_FOLDER := "res://resources/DemandData/"
const DEMAND_HOUR_COUNT := 12
const MAX_DEMAND := 5


var demands_by_day: Dictionary[int, DayDemand] = {}
var random := RandomNumberGenerator.new()

func _ready() -> void:
	random.randomize()

	for entry in ResourceLoader.list_directory(DEMAND_FOLDER):
		if not entry.ends_with(".tres"):
			continue

		var demand := load(DEMAND_FOLDER + entry) as DayDemand
		if demand == null:
			continue

		var day_number := _day_number_from_filename(entry)
		demands_by_day[day_number] = demand

func get_demand_for_day(day_number: int) -> DayDemand:
	if demands_by_day.has(day_number):
		return demands_by_day[day_number]

	var generated_demand := _generate_demand(day_number)
	demands_by_day[day_number] = generated_demand
	return generated_demand

func _generate_demand(day_number: int) -> DayDemand:
	var demand := DayDemand.new()
	demand.hours.resize(DEMAND_HOUR_COUNT)
	demand.hours.fill(0)

	# For now, the day number is the total daily demand budget.
	var remaining := mini(maxi(day_number*2, 20), DEMAND_HOUR_COUNT * MAX_DEMAND)
	var weights := _make_daily_weights()
	var active_hours: Array[int] = []
	for hour_index in range(DEMAND_HOUR_COUNT):
		active_hours.append(hour_index)

	# Proportionally fit the curve under the hourly cap, redistributing overflow.
	var quotas: Dictionary[int, float] = {}
	while remaining > 0 and not active_hours.is_empty():
		var weight_sum := 0.0
		for hour_index in active_hours:
			weight_sum += weights[hour_index]

		var capped_hours: Array[int] = []
		for hour_index in active_hours:
			var quota := float(remaining) * weights[hour_index] / weight_sum
			if quota >= MAX_DEMAND:
				capped_hours.append(hour_index)

		if capped_hours.is_empty():
			for hour_index in active_hours:
				quotas[hour_index] = float(remaining) * weights[hour_index] / weight_sum
			break

		for hour_index in capped_hours:
			demand.hours[hour_index] = MAX_DEMAND
			remaining -= MAX_DEMAND
			active_hours.erase(hour_index)

	if remaining <= 0:
		return demand

	# Round the proportional curve to integers, using random tie-breaking while
	# assigning every remaining block so the daily total stays exact.
	for hour_key in quotas.keys():
		var hour_index := int(hour_key)
		demand.hours[hour_index] = floori(quotas[hour_index])
	var unassigned := mini(maxi(day_number, 0), DEMAND_HOUR_COUNT * MAX_DEMAND)
	for hour_index in range(DEMAND_HOUR_COUNT):
		unassigned -= demand.hours[hour_index]

	var rounding_candidates: Array[int] = []
	for hour_key in quotas.keys():
		rounding_candidates.append(int(hour_key))
	while unassigned > 0 and not rounding_candidates.is_empty():
		var largest_fraction := -1.0
		var tied_hours: Array[int] = []
		for hour_index in rounding_candidates:
			var fraction := quotas[hour_index] - floorf(quotas[hour_index])
			if fraction > largest_fraction and not is_equal_approx(fraction, largest_fraction):
				largest_fraction = fraction
				tied_hours = [hour_index]
			elif is_equal_approx(fraction, largest_fraction):
				tied_hours.append(hour_index)

		var selected_hour: int = tied_hours[random.randi_range(0, tied_hours.size() - 1)]
		demand.hours[selected_hour] += 1
		unassigned -= 1
		rounding_candidates.erase(selected_hour)

	return demand

func _make_daily_weights() -> Array[float]:
	var morning_center := random.randf_range(3.0, 4.2)
	var evening_center := random.randf_range(7.3, 8.8)
	var morning_spread := random.randf_range(1.5, 2.2)
	var evening_spread := random.randf_range(1.6, 2.4)
	var evening_strength := random.randf_range(0.75, 1.25)
	var noise: Array[float] = []
	for hour_index in range(DEMAND_HOUR_COUNT):
		noise.append(random.randf_range(0.88, 1.12))

	var weights: Array[float] = []
	for hour_index in range(DEMAND_HOUR_COUNT):
		var morning := _gaussian(hour_index, morning_center, morning_spread)
		var evening := _gaussian(hour_index, evening_center, evening_spread)
		var start_hour := maxi(0, hour_index - 1)
		var end_hour := mini(DEMAND_HOUR_COUNT, hour_index + 2)
		var smooth_noise := 0.0
		for neighbor_hour in range(start_hour, end_hour):
			smooth_noise += noise[neighbor_hour]
		smooth_noise /= float(end_hour - start_hour)
		weights.append((0.12 + morning + evening_strength * evening) * smooth_noise)
	return weights

func _gaussian(hour: int, center: float, spread: float) -> float:
	var x := (float(hour) - center) / spread
	return exp(-(x * x) / 2.0)

func _day_number_from_filename(filename: String) -> int:
	return int(filename.get_basename().trim_prefix("day_"))
