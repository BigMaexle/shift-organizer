@tool
class_name MoraleChangeWindow
extends PopupWindowPanel

func display_impacts(impacts: Array[MoraleImpact]) -> void:
	title = "Daily morale changes"
	if impacts.is_empty():
		text = "No morale changes."
		return

	var report := "Morale changes for the day\n"
	for impact in impacts:
		if impact == null:
			continue
		var staff_name := impact.staff_id if not impact.staff_id.is_empty() else "Staff member"
		staff_name = _escape_bbcode(staff_name)
		var reason := _escape_bbcode(impact.reason)
		report += "\n[b]%s[/b]  %s%d: %s\n" % [
			staff_name,
			"+" if impact.amount > 0 else "",
			impact.amount,
			reason,
		]

	text = report


func _escape_bbcode(value: String) -> String:
	return value.replace("[", "[lb]")
