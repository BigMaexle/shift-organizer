class_name Desktop
extends Control

@onready var day_label: Label = %DayLabel
@onready var next_day_button: Button = %NextDayButton
@onready var staff_card_holder: StaffCardHolder = $StaffCardHolder
@onready var calendar_panel: CalendarPanel = %CalenderPanel
@onready var money_amount: Label = %MoneyAmount

@export var staff_hirer: StaffHirer




func _ready() -> void:
	calendar_panel.set_day_state(GameState.get_current_day_state())
	next_day_button.pressed.connect(_on_next_day_pressed)
	staff_card_holder.connect("staff_card_dropped",_on_staff_card_dropped)
	calendar_panel.connect("staff_returned",_on_staff_returned)
	GameState.get_or_create_state().cash_changed.connect(_update_money_label)
	_update_money_label()
	_update_day_label()
	

	
func _on_staff_returned(staff:Staff):
	staff_card_holder.add_staff(staff)
	
func _on_staff_card_dropped(staff: Staff,drop_position:Vector2):
	var success = calendar_panel.try_assign_staff_at(staff, drop_position)
	staff_card_holder.card_on_valid_pos_dropped(success)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("DEBUG_ADD_DUMMYSHIFT"):
		var test_joe:Staff = load("res://scenes/game/Staff/employees/joe_average/JoeAverage.tres")
		hire_staff(test_joe)

func hire_staff(new_staff:Staff):
	staff_card_holder.add_staff(new_staff)

func _on_next_day_pressed() -> void:
	GameState.advance_day()
	_update_day_label()

func _update_day_label() -> void:
	day_label.text = "Day %d - Morning" % GameState.get_current_day()
func _update_money_label() -> void:
	money_amount.text = "%3d $"%GameState.get_cash()


func _on_hire_employee_button_pressed() -> void:
	if staff_hirer == null:
		push_warning("No StaffHirer is assigned to the Desktop.")
		return

	var new_staff := staff_hirer.get_random_staff_member()
	if new_staff == null:
		push_warning("The StaffHirer has no staff in its pool.")
		return

	GameState.add_staff(new_staff)
	staff_card_holder.add_staff(new_staff)
