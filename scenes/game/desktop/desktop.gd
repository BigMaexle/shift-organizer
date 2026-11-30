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
@onready var notification_window: NotificationWindow = %NotificationWindow
@onready var hire_employee_button: Button = %HireEmployeeButton
@onready var no_staff_confirmation: ConfirmationPopupWindowPanel = %NoStaffConfirmation

var current_money: int



func _ready() -> void:
	calendar_panel.set_day_state(GameState.get_current_day_state())
	start_day_button.pressed.connect(_on_start_day_pressed)
	no_staff_confirmation.confirmed.connect(_on_no_staff_confirmation_confirmed)
	staff_card_holder.connect("staff_card_dropped",_on_staff_card_dropped)
	GameState.get_or_create_state().cash_changed.connect(_update_money_label)
	GameState.get_or_create_state().current_day_state_changed.connect(_update_UI)
	GameState.get_or_create_state().settlement_ready.connect(show_settlement)
	GameState.get_or_create_state().morale_impacts_ready.connect(show_morale_impact_window)
	GameState.get_or_create_state().current_day_state_changed.connect(_show_day_notifications)
	notification_window.off_request_decided.connect(_on_off_request_decided)
	SignalBus.update_all_UI.connect(_update_UI)
	SignalBus.on_right_click_on_card.connect(_display_card_info)
	_update_UI()
	_show_day_notifications()
	
func _update_UI(staff: Staff = null):
	var current_demand = GameState.get_or_create_state().get_current_day_state().costumer_demand
	calendar_panel.update_UI()
	_update_StaffCards()
	_update_day_label()
	_update_money_label()
	_update_hiring_button_text()

func _show_day_notifications() -> void:
	var day_state := GameState.get_current_day_state()
	if day_state.phase != DayState.Phase.NOTIFICATION:
		return
	if day_state.notification_index >= day_state.notifications.size():
		if day_state.finish_notifications():
			_update_UI()
		return
	notification_window.display_notification(
		day_state.notifications[day_state.notification_index],
		day_state.notification_index,
		day_state.notifications.size()
	)
	notification_window.show()

func _advance_day_notification() -> void:
	var day_state := GameState.get_current_day_state()
	if day_state.advance_notification():
		if day_state.finish_notifications():
			_update_UI()
		else:
			_show_day_notifications()

func _on_off_request_decided(granted: bool) -> void:
	var day_state := GameState.get_current_day_state()
	if day_state.notification_index < day_state.notifications.size():
		var notification := day_state.notifications[day_state.notification_index]
		if notification.is_off_request:
			day_state.decide_off_request(notification, granted)
		elif notification.is_pay_increase_request:
			day_state.decide_pay_increase_request(notification, granted)
	
func lock_UI():
	pass
	
func unlock_UI():
	pass
	
	
func _on_staff_returned(staff:Staff):
	staff_card_holder.add_staff(staff)
	
func _update_StaffCards():
	var free_staff = _get_non_planned_staff()
	staff_card_holder.update_staff_cards(free_staff)
	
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
		_show_staff_inspector(staff)
		staff_card_holder.card_on_valid_pos_dropped(true)
		return
		
	var success_on_fire = fire_door.staff_card_on_door(drop_position)
	if success_on_fire:
		fire_confirmation_window.text = fire_confirmation_window.content_text %[staff.name,Constants.STAFF_FIRING_MORALE_PENALTY]
		fire_confirmation_window.set_staff_ref(staff)
		fire_confirmation_window.show()
		staff_card_holder.card_on_valid_pos_dropped(true)
		return
		
	staff_card_holder.card_on_valid_pos_dropped(false)

	
		

func hire_staff(new_staff:Staff):
	staff_card_holder.add_staff(new_staff)

func _on_start_day_pressed() -> void:
	var assignments := GameState.get_current_day_state().assignments
	for assignment in assignments:
		if assignment != null and assignment.staff != null:
			GameState.start_working_day()
			return

	no_staff_confirmation.show()

func _on_no_staff_confirmation_confirmed() -> void:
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
		
func _update_hiring_button_text():
	var hired_staff_count := GameState.get_staff_list().size()
	var hiring_cost: int
	if hired_staff_count < Constants.STAFF_HIRING_COSTS.size():
		hiring_cost = Constants.STAFF_HIRING_COSTS[hired_staff_count]
	else:
		hiring_cost = Constants.STAFF_HIRING_COSTS.max()
	hire_employee_button.text = "Hire new\nemployee\n - %02d$ - " %hiring_cost


func _on_hire_employee_button_pressed() -> void:
	if staff_hirer == null:
		push_warning("No StaffHirer is assigned to the Desktop.")
		return

	var hired_staff_count := GameState.get_staff_list().size()
	var hiring_cost: int
	if hired_staff_count < Constants.STAFF_HIRING_COSTS.size():
		hiring_cost = Constants.STAFF_HIRING_COSTS[hired_staff_count]
	else:
		hiring_cost = Constants.STAFF_HIRING_COSTS.max()
	
	
	
	if GameState.get_cash() < hiring_cost:
		push_warning("Not enough money to hire this employee.")
		animation_player.play("money_wiggle")
		return

	var new_staff := staff_hirer.get_staff_member_for_hire()
	if new_staff == null:
		push_warning("The StaffHirer has no staff in its pool.")
		return

	GameState.set_cash(GameState.get_cash() - hiring_cost)
	GameState.add_staff(new_staff)
	TutorialDirector.on_staff_hired(new_staff)
	SignalBus.update_all_UI.emit()


func _on_morale_change_window_closed() -> void:
	GameState.close_day()
	_update_day_label()
	pass # Replace with function body.
	
func _display_card_info(card:StaffCard):
	_show_staff_inspector(card.employee)

func _show_staff_inspector(staff: Staff) -> void:
	staff_inspector_window.display_employee(staff)
	staff_inspector_window.open()
	
func _input(event: InputEvent) -> void:
	if event.is_action("DEBUG_CHEAT_ADD_MONEY"):
		GameState.set_cash(1000)
