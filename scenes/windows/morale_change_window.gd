@tool
class_name MoraleChangeWindow
extends PopupWindowPanel


func display_impacts(impacts: Array[MoraleImpact]) -> void:
	title = "Daily morale changes"
	if impacts.is_empty():
		text = "No morale changes."
		return

	var report := "Morale changes for the day\n"
	var grouped_impacts: Array[Dictionary] = _group_impacts(impacts)
	for staff_group in grouped_impacts:
		var staff_name: String = GameState.get_staff_name_by_id(staff_group["staff_id"])
		report += "\n%s :\n" % _escape_bbcode(
			staff_name if not staff_name.is_empty() else "Staff member"
		)
		for reason_group: Dictionary in staff_group["reasons"]:
			var amount: int = reason_group["amount"]
			var occurrence_count: int = reason_group["count"]
			var reason: String = reason_group["reason"]
			var count_text := " (%d h)" % occurrence_count if occurrence_count > 1 else ""
			report += "  %s%d : %s %s\n\n" % [
				"+" if amount > 0 else "",
				amount,
				_escape_bbcode(reason),
				count_text,
			]

	text = report


## Groups repeated impacts by staff member and reason, summing their morale values.
func _group_impacts(impacts: Array[MoraleImpact]) -> Array[Dictionary]:
	var grouped: Array[Dictionary] = []
	var staff_indices: Dictionary = {}
	var reason_indices: Dictionary = {}

	for impact in impacts:
		if impact == null:
			continue

		var staff_id := impact.staff_id
		if not staff_indices.has(staff_id):
			staff_indices[staff_id] = grouped.size()
			grouped.append({"staff_id": staff_id, "reasons": []})
			reason_indices[staff_id] = {}

		var staff_group_index: int = staff_indices[staff_id]
		var staff_group: Dictionary = grouped[staff_group_index]
		var reason_key := impact.reason
		var staff_reason_indices: Dictionary = reason_indices[staff_id]
		var reasons: Array = staff_group["reasons"]
		if not staff_reason_indices.has(reason_key):
			staff_reason_indices[reason_key] = reasons.size()
			reasons.append({
				"reason": reason_key,
				"amount": 0,
				"count": 0,
			})

		var reason_index: int = staff_reason_indices[reason_key]
		var reason_group: Dictionary = reasons[reason_index]
		reason_group["amount"] += impact.amount
		reason_group["count"] += 1

	return grouped


func _escape_bbcode(value: String) -> String:
	return value.replace("[", "[lb]")
