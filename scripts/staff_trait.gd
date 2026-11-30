class_name StaffTrait
extends Resource

enum Category {
	TIME,
	COWORKER,
	SICK,
}

enum Type {
	EARLYBIRD,
	LONG_SLEEPER,
	LONER,
	HATES_STAFF_MEMBER,
	HIGH_SICK_CHANCE,
	NO_SICK_CHANCE,
	NOT_ALONE,
	FUN_PERSON
}


@export var category: Category
@export var type: Type
@export var description: String:
	get:
		return get_description()
var title: String:
	get:
		return get_title()

@export var target_staff_id: String = ""

func get_title() -> String:
	match type:
		Type.NOT_ALONE:
			return "Afraid Alone"
		Type.EARLYBIRD:
			return "Early Bird"
		Type.LONG_SLEEPER:
			return "Night Owl"
		Type.LONER:
			return "Lonely Wolf"
		Type.HATES_STAFF_MEMBER:
			return "Dislikes Other Staffmember"
		Type.HIGH_SICK_CHANCE:
			return "Often Sick"
		Type.NO_SICK_CHANCE:
			return "Out of Steel"
		Type.FUN_PERSON:
			return "Everybodys Darling"
	return "Unknown trait."

func get_description() -> String:
	match type:
		Type.EARLYBIRD:
			return "Dislikes afternoon shifts. (after 12PM)"
		Type.LONG_SLEEPER:
			return "Dislikes morning shifts. (before 12PM)"
		Type.LONER:
			return "Prefers working alone."
		Type.HATES_STAFF_MEMBER:
			return "Dislikes working with %s." % _get_target_staff_name()
		Type.HIGH_SICK_CHANCE:
			return "Has double chance of calling in sick."
		Type.NO_SICK_CHANCE:
			return "Never calls in sick."
		Type.NOT_ALONE:
			return "Does not want to work alone"
		Type.FUN_PERSON:
			return "raises morale when working with other staff"
	return "Unknown trait."

func _get_target_staff_name() -> String:
	for staff in GameState.get_staff_list():
		if staff != null and staff.ID == target_staff_id:
			return staff.name
	return "unbekannter Staff"
