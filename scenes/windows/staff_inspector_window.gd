class_name StaffInspectorWindow
extends PopupWindowPanel

signal continue_pressed

@export var staff:Staff

@onready var employee_picture: TextureRect = %EmployeePicture
@onready var employee_details: RichTextLabel = %EmployeeDetails

func display_employee(employee: Staff) -> void:
	staff = employee
	if employee == null:
		title = "Staff details"
		employee_picture.texture = null
		employee_details.text = "No staff member selected."
		return

	var display_name := employee.name if not employee.name.is_empty() else "Unnamed staff member"
	title = display_name
	employee_picture.texture = employee.profile_picture

	employee_details.text = _create_employee_details_text(employee, display_name)

func _create_employee_details_text(employee: Staff, display_name: String) -> String:
	var sections: Array[String] = [
		_create_identity_section(display_name),
		_create_shift_section(employee),
		_create_salary_section(employee),
		_create_morale_section(employee),
		_create_traits_section(employee.traits),
		_create_planned_days_off_section(employee),
	]
	return "\n\n".join(sections)

func _create_identity_section(display_name: String) -> String:
	return "Name: %s" % _escape_bbcode(display_name)

func _create_shift_section(employee: Staff) -> String:
	return "Preferred shift length: %d hours" % employee.preferred_shift_hours

func _create_planned_days_off_section(employee: Staff) -> String:
	var planned_days: Array[int] = []
	var game_state := GameState.get_or_create_state()
	if game_state.staff_unavailability != null:
		for entry in game_state.staff_unavailability.entries:
			if entry == null or entry.staff_id != employee.ID or entry.day <= game_state.current_day:
				continue
			if not planned_days.has(entry.day):
				planned_days.append(entry.day)

	planned_days.sort()
	if planned_days.is_empty():
		return "Planned days off:\n- None"

	var descriptions: Array[String] = []
	for day in planned_days:
		var weekday := _weekday_name_for_day(day)
		if day == game_state.current_day + 1:
			descriptions.append("- Tomorrow (%s)" % weekday)
		else:
			descriptions.append("- Day %d (%s)" % [day, weekday])
	return "Planned days off:\n%s" % "\n".join(descriptions)

func _weekday_name_for_day(day: int) -> String:
	var weekdays := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
	return weekdays[(day - 1) % weekdays.size()]

func _create_salary_section(employee: Staff) -> String:
	return "Base salary: $%d / day\nHourly salary: $%d / hour" % [
		Constants.BASE_DAILY_STAFF_SALARY + employee.base_salary,
		Constants.BASE_HOURLY_WAGE + employee.hourly_salary,
	]

func _create_morale_section(employee: Staff) -> String:
	return "Morale\n%d / 100" % employee.morale

func _create_traits_section(traits: Array[StaffTrait]) -> String:
	var trait_descriptions: Array[String] = []

	for t in traits:
		if t == null:
			continue
		if not t.title:
			continue
		trait_descriptions.append(_escape_bbcode(t.title+" - "+t.description))

	if trait_descriptions.is_empty():
		return "Traits\nNo traits"
	return "Traits\n%s" % "\n".join(trait_descriptions)

func _escape_bbcode(value: String) -> String:
	return value.replace("[", "[lb]")

func _ready() -> void:
	super._ready()
	if staff:
		display_employee(staff)

func _on_close_button_pressed() -> void:
	_close_and_refresh_ui()

func _handle_cancel_input() -> void:
	_close_and_refresh_ui()

func _close_and_refresh_ui() -> void:
	await close()
	SignalBus.update_all_UI.emit()
