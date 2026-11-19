class_name Desktop
extends Control

const DAY_SETTLEMENT_WINDOW_SCENE: PackedScene = preload("res://scenes/windows/day_settlement_window.tscn")

@onready var day_label: Label = %DayLabel
@onready var start_day_button: Button = %StartDayButton
@onready var staff_card_holder: StaffCardHolder = $StaffCardHolder
@onready var calendar_panel: CalendarPanel = %CalenderPanel
@onready var money_amount: Label = %MoneyAmount
@export var staff_hirer: StaffHirer
@onready var day_settlement_window: PopupWindowPanel = $DaySettlementWindow
@onready var magnifying_glass: MagnifyingGlass = %MagnifyingGlass
@onready var staff_inspector_window: StaffInspectorWindow = %StaffInspectorWindow
@onready var fire_confirmation_window: FireConfirmationWindow = %FireConfirmationWindow
@onready var fire_door: FireDoor = %FireDoor
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var morale_change_window: MoraleChangeWindow = %MoraleChangeWindow

var current_money: int



func _ready() -> void:
	calendar_panel.set_day_state(GameState.get_current_day_state())
	start_day_button.pressed.connect(_on_start_day_pressed)
	staff_card_holder.connect("staff_card_dropped",_on_staff_card_dropped)
	GameState.get_or_create_state().cash_changed.connect(_update_money_label)
	GameState.get_or_create_state().current_day_state_changed.connect(_update_UI)
	GameState.get_or_create_state().settlement_ready.connect(show_settlement)
	GameState.get_or_create_state().morale_impacts_ready.connect(show_morale_impact_window)
	SignalBus.update_all_UI.connect(_update_UI)
	_update_UI()
	
func _update_UI(staff: Staff = null):
	var current_demand = GameState.get_or_create_state().get_current_day_state().costumer_demand
	calendar_panel.update_UI()
	_update_StaffCards()
	_update_day_label()
	_update_money_label()
	
func lock_UI():
	pass
	
func unlock_UI():
	pass
	
	
func _on_staff_returned(staff:Staff):
	staff_card_holder.add_staff(staff)
	
func _update_StaffCards():
	var free_staff = _get_non_planned_staff()
	for staff in free_staff:
		var id = staff.ID
		if not staff_card_holder.staff_is_in_hand(id):
			staff_card_holder.add_staff(staff)
	
func _get_non_planned_staff() -> Array[Staff]:
	var free_staff: Array[Staff] = []

	for staff in GameState.get_staff_list():
		if staff == null:
			continue
		if not calendar_panel.staff_is_planned(staff.ID):
			free_staff.append(staff)

	return free_staff
	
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
		
	var success_on_fire = fire_door.staff_card_on_door(drop_position)
	if success_on_fire:
		fire_confirmation_window.text = fire_confirmation_window.content_text %[staff.name]
		fire_confirmation_window.set_staff_ref(staff)
		fire_confirmation_window.show()
		staff_card_holder.card_on_valid_pos_dropped(true)
		return
		
	staff_card_holder.card_on_valid_pos_dropped(false)

	
		

func hire_staff(new_staff:Staff):
	staff_card_holder.add_staff(new_staff)

func _on_start_day_pressed() -> void:
	GameState.start_working_day()
	
func on_day_end():
	GameState.proceed_to_balance()
	var daily_balance = GameState.get_final_balance()
	day_settlement_window.set_settlement(daily_balance)
	day_settlement_window.show()

func show_settlement():
	var daily_balance = GameState.get_final_balance()
	day_settlement_window.set_settlement(daily_balance)
	day_settlement_window.show()
	
func show_morale_impact_window(impacts: Array[MoraleImpact]):
	morale_change_window.display_impacts(impacts)
	morale_change_window.show()


func _on_settlement_continue_pressed() -> void:
	GameState.proceed_to_morale()
	


func _update_day_label() -> void:
	var weekdays := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
	var weekday_name: String = weekdays[GameState.get_weekday() - 1]
	day_label.text = "Week %d - %s" % [GameState.get_current_week(), weekday_name]

func _update_money_label() -> void:
	var old_money = current_money
	current_money = GameState.get_cash()
	money_amount.text = "%3d $"%current_money
	if old_money != current_money:
		animation_player.play("new_money")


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


func _on_morale_change_window_closed() -> void:
	GameState.close_day()
	_update_day_label()
	pass # Replace with function body.
