class_name Desktop
extends Control

const DAY_SETTLEMENT_WINDOW_SCENE: PackedScene = preload("res://scenes/windows/day_settlement_window.tscn")

@onready var day_label: Label = %DayLabel
@onready var next_day_button: Button = %NextDayButton
@onready var staff_card_holder: StaffCardHolder = $StaffCardHolder
@onready var calendar_panel: CalendarPanel = %CalenderPanel
@onready var money_amount: Label = %MoneyAmount
@export var staff_hirer: StaffHirer
@onready var day_settlement_window: PopupWindowPanel = $DaySettlementWindow
@onready var magnifying_glass: MagnifyingGlass = %MagnifyingGlass
@onready var staff_inspector_window: StaffInspectorWindow = %StaffInspectorWindow



func _ready() -> void:
	calendar_panel.set_day_state(GameState.get_current_day_state())
	next_day_button.pressed.connect(_on_next_day_pressed)
	staff_card_holder.connect("staff_card_dropped",_on_staff_card_dropped)
	GameState.get_or_create_state().cash_changed.connect(_update_money_label)
	GameState.get_or_create_state().current_day_state_changed.connect(_update_UI)
	SignalBus.update_all_UI.connect(_update_UI)
	_update_UI()
	
func _update_UI(staff: Staff = null):
	var current_demand = GameState.get_or_create_state().get_current_day_state().costumer_demand
	calendar_panel.update_UI()
	_update_StaffCards()
	_update_day_label()
	_update_money_label()
	
func _on_staff_returned(staff:Staff):
	staff_card_holder.add_staff(staff)
	
func _update_StaffCards():
	var free_staff = _get_non_planned_staff()
	for staff in free_staff:
		var id = staff.ID
		if not staff_card_holder.staff_is_in_hand(id):
			staff_card_holder.add_staff(staff)
	
func _get_non_planned_staff():
	var all_staff = GameState.get_or_create_state().get_staff_list().duplicate()
	###throw out all planned staff
	for staff in all_staff:
		var id = staff.ID
		if calendar_panel.staff_is_planned(id):
			all_staff.erase(staff)
	return all_staff

	
func _on_staff_card_dropped(staff: Staff,drop_position:Vector2):
	var success_on_shift = calendar_panel.try_assign_staff_at(staff, drop_position)
	if success_on_shift:
		staff_card_holder.card_on_valid_pos_dropped(true)
		return
	
	var success_on_glass = magnifying_glass.staff_card_on_glass(drop_position)
	if success_on_glass:
		staff_inspector_window.display_employee(staff)
		staff_inspector_window.show()
		staff_card_holder.card_on_valid_pos_dropped(true)
		return
		
	staff_card_holder.card_on_valid_pos_dropped(false)

	
		

func hire_staff(new_staff:Staff):
	staff_card_holder.add_staff(new_staff)

func _on_next_day_pressed() -> void:
	GameState.proceed_to_balance()
	var daily_balance = GameState.get_final_balance()
	day_settlement_window.set_settlement(daily_balance)
	day_settlement_window.show()


func _on_settlement_continue_pressed() -> void:
	GameState.close_day()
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
	SignalBus.update_all_UI.emit()
