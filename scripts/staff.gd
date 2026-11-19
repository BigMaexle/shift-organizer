class_name Staff
extends Resource

@export var ID: String = ""
@export var name: String = ""
@export_range(0, 100) var skill: int = 0
@export_range(0, 8, 1) var preferred_shift_hours: int = 2
@export_range(0,30) var base_salary: int = 20
@export_range(0,30) var hourly_salary: int = 5
@export_range(0,100) var morale: int = 100
@export var traits: Array[StaffTrait] = []

@export var profile_picture: Texture2D

func _init(p_name: String = "", p_skill: int = 0, p_shift_hours: int = 2) -> void:
	name = p_name
	skill = clampi(p_skill, 0, 100)
	preferred_shift_hours = clampi(p_shift_hours, 0, 8)
