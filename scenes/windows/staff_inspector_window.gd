@tool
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

	var safe_id := employee.ID.replace("[", "[lb]")
	var safe_name := display_name.replace("[", "[lb]")
	employee_details.text = "\nName: %s\nPreferred shift length: %d hours\n\nBase salary: $%d\nHourly salary: $%d / hour\n\n[b]Morale[/b]\n%d / 100" % [
		safe_name,
		employee.preferred_shift_hours,
		employee.base_salary,
		employee.hourly_salary,
		employee.morale,
	]

func _ready() -> void:
	super._ready()
	if staff:
		display_employee(staff)

func _on_close_button_pressed() -> void:
	SignalBus.update_all_UI.emit()
	close()
