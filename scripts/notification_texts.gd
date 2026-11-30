extends Resource
class_name NotificationTexts

@export var off_request_strings: Array[String] = []
@export var sickness_strings: Array[String] = []

func get_random_off_request(rng: RandomNumberGenerator) -> String:
	return _pick_random(off_request_strings, rng)

func get_random_sickness(rng: RandomNumberGenerator) -> String:
	return _pick_random(sickness_strings, rng)

func _pick_random(strings: Array[String], rng: RandomNumberGenerator) -> String:
	if strings.is_empty():
		return ""
	return strings[rng.randi_range(0, strings.size() - 1)]
