class_name Staff
extends Resource

@export var ID: String = ""
@export var hiring_date: int = 0
@export var last_pay_increase_request_day: int = -1000000
@export var name: String = ""
@export_range(0, 100) var skill: int = 0
@export_range(0, 8, 1) var preferred_shift_hours: int = 2
## Personal additions to the global daily salary and hourly wage.
@export_range(0,30) var base_salary: int = 0
@export_range(0,30) var hourly_salary: int = 0
@export_range(0,100) var morale: int = 100
@export var traits: Array[StaffTrait] = []

@export var profile_picture: Texture2D

func _init(p_name: String = "", p_skill: int = 0, p_shift_hours: int = 2) -> void:
	name = p_name
	skill = clampi(p_skill, 0, 100)
	preferred_shift_hours = clampi(p_shift_hours, 0, 8)



func get_sick_chance(base_chance: float = Constants.BASE_SICK_CHANCE) -> float:
	var chance := base_chance
	for t in traits:
		if t == null:
			continue
		match t.type:
			StaffTrait.Type.HIGH_SICK_CHANCE:
				chance = chance * 2
			StaffTrait.Type.NO_SICK_CHANCE:
				return 0.0
	return clampf(chance, 0.0, 1.0)
