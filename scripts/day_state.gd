# day_state.gd
class_name DayState
extends Resource

signal setup_calculated
signal working_day_started
signal settlement_ready
signal rent_unpaid
signal morale_impacts_ready(impacts: Array[MoraleImpact])

enum Phase { 
	SETUP = 0,
	NOTIFICATION = 6,
	PLANNING = 1,
	WORKING = 2,
	SETTLEMENT = 3,
	MORALE = 4,
	SETTLED = 5 }

@export var phase: Phase = Phase.SETUP
@export var assignments: Array[ShiftAssignment] = []
@export var revenue: int = 0
@export var wage_cost: int = 0
@export var costumer_demand: DayDemand
var daily_balance: DayBalance
var current_hour: int
var end_hour: int = 12
@export var morale_impacts: Array[MoraleImpact] = []
@export var morale_impacts_applied: bool = false
@export var notifications: Array[Notification] = []
@export var notification_index: int = 0
@export var unavailable_staff_for_day: Array[String]

const OFF_REQUEST_CHANCE := 0.20

func get_assignment_for_slot(slot_index: int) -> ShiftAssignment:
	for assignment in assignments:
		if assignment.slot_index == slot_index:
			return assignment
	return null
	
func prepare_day(current_day: int) -> void:
	costumer_demand = DemandService.get_demand_for_day(current_day)
	unavailable_staff_for_day = GameState.get_unavailable_staff_for_day(current_day)
	_add_rent_notification(current_day)
	for staff in get_sick_staff_for_the_day():
		if not unavailable_staff_for_day.has(staff.ID):
			unavailable_staff_for_day.append(staff.ID)
		var notification := Notification.new()
		notification.content = "%s: Sorry boss! cannot make it today *caugh* *caugh*." % staff.name
		notifications.append(notification)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for staff in GameState.get_staff_list().duplicate():
		if staff == null or staff.ID.is_empty():
			continue
		if staff.morale < 0:
			var quit_notification := Notification.new()
			quit_notification.is_quit = true
			quit_notification.staff_id = staff.ID
			quit_notification.content = "%s: I Quit!" % staff.name
			notifications.append(quit_notification)
			# Remove them immediately; the notification is only a report of the event.
			GameState.quit_staff_by_id(staff.ID)
			continue
		if unavailable_staff_for_day.has(staff.ID):
			continue
		if rng.randf() < OFF_REQUEST_CHANCE:
			var request := Notification.new()
			request.is_off_request = true
			request.staff_id = staff.ID
			request.requested_day = current_day + 1
			request.content = "%s: Could I have tomorrow off?" % staff.name
			notifications.append(request)
	var tutorial_notification := TutorialDirector.get_notification_for_day(current_day)
	if tutorial_notification != null:
		notifications.push_front(tutorial_notification)
	setup_calculated.emit()
	phase = Phase.NOTIFICATION

func _add_rent_notification(current_day: int) -> void:
	var weekday := ((current_day - 1) % 7) + 1
	var notification := Notification.new()

	match weekday:
		5:
			notification.content = "Rent is due in 3 days!"
		7:
			notification.content = "Rent is due tomorrow!"
		1:
			# Day 1 is the starting day; rent is due every following Monday.
			if current_day == 1:
				return
			notification.is_rent_payment = true
			notification.content = "Rent is due: $%d." % Constants.RENT_COST
		_:
			return

	notifications.append(notification)

func get_sick_staff_for_the_day() -> Array[Staff]:
	var sick_staff: Array[Staff] = []
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for staff in GameState.get_staff_list():
		if staff == null or staff.ID.is_empty():
			continue
		if rng.randf() < staff.get_sick_chance():
			sick_staff.append(staff)
	return sick_staff

func finish_notifications() -> bool:
	if phase != Phase.NOTIFICATION:
		return false
	if notification_index < notifications.size():
		return false
	phase = Phase.PLANNING
	GlobalState.save()
	return true

func advance_notification() -> bool:
	if phase != Phase.NOTIFICATION or notification_index >= notifications.size():
		return false
	var notification := notifications[notification_index]
	if notification != null and not notification.tutorial_step_id.is_empty():
		TutorialDirector.complete_step(notification.tutorial_step_id)
	if notification != null and notification.is_quit:
		GameState.quit_staff_by_id(notification.staff_id)
	if notification != null and notification.is_rent_payment:
		if GameState.get_cash() >= Constants.RENT_COST:
			GameState.set_cash(GameState.get_cash() - Constants.RENT_COST)
		else:
			rent_unpaid.emit()
	notification_index += 1
	GlobalState.save()
	return true

func decide_off_request(notification: Notification, granted: bool) -> void:
	if notification == null or not notification.is_off_request:
		return
	if granted:
		var game_state := GameState.get_or_create_state()
		if game_state.staff_unavailability == null:
			game_state.staff_unavailability = StaffUnavailableTimeTable.new()
		var already_added := false
		for entry in game_state.staff_unavailability.entries:
			if entry != null and entry.staff_id == notification.staff_id and entry.day == notification.requested_day:
				already_added = true
				break
		if not already_added:
			var entry := StaffUnavailableEntry.new()
			entry.staff_id = notification.staff_id
			entry.day = notification.requested_day
			game_state.staff_unavailability.entries.append(entry)
	else:
		for staff in GameState.get_staff_list():
			if staff != null and staff.ID == notification.staff_id:
				staff.morale -= Constants.OFF_REQUEST_DENIAL_MORALE_PENALTY
				break
	GlobalState.save()
	SignalBus.update_all_UI.emit()

func start_working() -> bool:
	if phase != Phase.PLANNING:
		return false
	phase = Phase.WORKING
	working_day_started.emit()
	SignalBus.working_day_started.emit()
	return true

func advance_hour() -> bool:
	if phase != Phase.WORKING:
		return false
	current_hour += 1
	SignalBus.hour_advanced.emit()
	if current_hour >= end_hour:
		SignalBus.end_working_day.emit()
		settle()
	return true

func settle() -> bool:
	if phase != Phase.WORKING:
		return false
	var balance := calculate_balance()
	GameState.set_cash(GameState.get_cash() + balance)
	phase = Phase.SETTLEMENT
	GlobalState.save()
	settlement_ready.emit()
	GameState.get_or_create_state().settlement_ready.emit()
	return true

func apply_morale() -> bool:
	if phase != Phase.SETTLEMENT:
		return false
	var impacts := calculate_morale_impacts()
	GameState.apply_morale_impacts(impacts)
	phase = Phase.MORALE
	GlobalState.save()
	morale_impacts_ready.emit(impacts)
	GameState.get_or_create_state().morale_impacts_ready.emit(impacts)
	return true
	

	
func get_balance():
	return daily_balance

func calculate_balance() -> int:
	
	daily_balance = DayBalance.new()
	daily_balance.staffList = GameState.get_staff_list()
	daily_balance.assignments = assignments
	daily_balance.demand = costumer_demand
	
	var balancer := BalanceCalculator.new()
	balancer.current_balance = daily_balance
	
	var total_balance: int = balancer.calculate_total_balance()

	return  total_balance

func calculate_morale_impacts() -> Array[MoraleImpact]:
	var calculator := MoraleCalculator.new()
	morale_impacts = calculator.calculate_impacts(GameState.get_staff_list(), assignments)
	return morale_impacts
	
func total_assignent_staff_for_hour(hour_raw: int) -> int:
	var hour = hour_raw + 6
	var total_staff: int = 0
	for assignment in assignments:
		if assignment == null or assignment.staff == null:
			continue
		if assignment.start_hour <= hour and hour < assignment.get_end_hour():
			total_staff += 1
	return total_staff
		

func set_assignment(assignment: ShiftAssignment) -> void:
	remove_assignment_from_slot(assignment.slot_index)
	assignments.append(assignment)

func remove_assignment_from_slot(slot_index: int) -> void:
	for i in range(assignments.size() - 1, -1, -1):
		if assignments[i].slot_index == slot_index:
			assignments.remove_at(i)
