class_name Staff
extends Resource

@export var name: String = ""
@export_range(0, 100) var skill: int = 0
@export_range(0,8*60) var preffered_shift_length: int = 120

@export var profile_picture: Texture2D

func _init(p_name: String = "", p_skill: int = 0,p_shift_length: int = 120) -> void:
	name = p_name
	skill = clampi(p_skill, 0, 100)
	preffered_shift_length = clampi(p_shift_length, 0, 8*60)
