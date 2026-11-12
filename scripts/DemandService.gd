extends Node

const DEMAND_FOLDER := "res://resources/DemandData/"
const FALLBACK_DAY := 1


var demands_by_day: Dictionary[int, DayDemand] = {}
var fallback_demand: DayDemand

func _ready() -> void:
	fallback_demand = load(DEMAND_FOLDER + "day_01.tres") as DayDemand

	for entry in ResourceLoader.list_directory(DEMAND_FOLDER):
		if not entry.ends_with(".tres"):
			continue

		var demand := load(DEMAND_FOLDER + entry) as DayDemand
		if demand == null:
			continue

		var day_number := _day_number_from_filename(entry)
		demands_by_day[day_number] = demand

func get_demand_for_day(day_number: int) -> DayDemand:
	return demands_by_day.get(day_number, fallback_demand)

func _day_number_from_filename(filename: String) -> int:
	return int(filename.get_basename().trim_prefix("day_"))
