class_name GameState
extends Resource

const STATE_NAME : String = "GameState"
const FILE_PATH = "res://scripts/game_state.gd"

@export var level_states : Dictionary = {}
@export var current_level_path : String
@export var checkpoint_level_path : String
@export var total_games_played : int
@export var play_time : int
@export var total_time : int
@export var current_day_state: DayState
@export var staff_unavailability: StaffUnavailableTimeTable
@export var tutorial_state: TutorialState

static func get_level_state(level_state_key : String) -> LevelState:
	level_state_key = ResourceUID.ensure_path(level_state_key)
	if not has_game_state(): 
		return
	var game_state := get_or_create_state()
	if level_state_key.is_empty() : return
	if level_state_key in game_state.level_states:
		return game_state.level_states[level_state_key] 
	else:
		var new_level_state := LevelState.new()
		game_state.level_states[level_state_key] = new_level_state
		GlobalState.save()
		return new_level_state

static func has_game_state() -> bool:
	return GlobalState.has_state(STATE_NAME)

static func get_or_create_state() -> GameState:
	return GlobalState.get_or_create_state(STATE_NAME, FILE_PATH)
	
static func get_current_level_path() -> String:
	if not has_game_state(): 
		return ""
	var game_state := get_or_create_state()
	return game_state.current_level_path
	
static func get_checkpoint_level_path() -> String:
	if not has_game_state(): 
		return ""
	var game_state := get_or_create_state()
	return game_state.checkpoint_level_path

static func get_levels_reached() -> int:
	if not has_game_state(): 
		return 0
	var game_state := get_or_create_state()
	return game_state.level_states.size()

static func set_checkpoint_level_path(level_path : String) -> void:
	var game_state := get_or_create_state()
	game_state.checkpoint_level_path = level_path
	get_level_state(level_path)
	GlobalState.save()

static func set_current_level_path(level_path : String) -> void:
	var game_state := get_or_create_state()
	game_state.current_level_path = level_path
	GlobalState.save()

static func start_game() -> void:
	var game_state := get_or_create_state()
	game_state.total_games_played += 1
	GlobalState.save()

static func continue_game() -> void:
	var game_state := get_or_create_state()
	game_state.current_level_path = game_state.checkpoint_level_path
	GlobalState.save()
	
static func start_tutorial() -> void:
	var state := get_or_create_state()
	state.tutorial_state = TutorialState.new()
	state.tutorial_state.start("first_week")
	GlobalState.save()

static func reset() -> void:
	var game_state := get_or_create_state()
	game_state.level_states = {}
	game_state.current_level_path = ""
	game_state.checkpoint_level_path = ""
	game_state.play_time = 0
	game_state.total_time = 0
	
	##indivduell
	
	game_state.cash = 20
	game_state.current_day = 1
	game_state.employees = []
	game_state.staff_unavailability = StaffUnavailableTimeTable.new()
	start_tutorial()
	start_new_day()

	
	GlobalState.save()
	
#region Hour



#endregion
#region Day
	
signal on_working_day_finished
signal current_day_state_changed
signal level_lost
@export var current_day: int = 1

static func get_current_day() -> int:
	return get_or_create_state().current_day
	
static func start_new_day() -> void:
	var game_state := get_or_create_state()
	var day := DayState.new()
	day.prepare_day(game_state.current_day)
	day.rent_unpaid.connect(game_state._on_rent_unpaid)

	game_state.current_day_state = day
	GlobalState.save()
	game_state.current_day_state_changed.emit()
	SignalBus.new_day.emit()
	SignalBus.update_all_UI.emit()

func _on_rent_unpaid() -> void:
	level_lost.emit()

static func get_current_day_state() -> DayState:
	var game_state := get_or_create_state()
	if game_state.current_day_state == null:
		start_new_day()
		GlobalState.save()
	return game_state.current_day_state
	
static func advance_hour():
	get_current_day_state().advance_hour()
	
static func start_working_day():
	get_current_day_state().start_working()
	
	
static func close_day() -> void:
	var game_state := get_or_create_state()
	game_state.current_day += 1
	start_new_day()
	GlobalState.save()
	
	
static func get_final_balance():
	var day_state := get_current_day_state()
	var balance = day_state.get_balance()
	return balance
	

signal settlement_ready
signal morale_impacts_ready(impacts: Array[MoraleImpact])

static func proceed_to_balance() -> void:
	get_current_day_state().settle()

static func proceed_to_morale() -> void:
	get_current_day_state().apply_morale()
	
static func apply_morale_impacts(impacts: Array[MoraleImpact]):
	var state = get_or_create_state()
	for impact in impacts:
		for emp in state.employees:
			if impact.staff_id == emp.ID:
				emp.morale = emp.morale + impact.amount
	SignalBus.update_all_UI.emit()
		
	
static func get_current_week() -> int:
	return floori((get_current_day() - 1) / 7.0) + 1

static func get_weekday() -> int:
	return ((get_current_day() - 1) % 7) + 1

static func get_unavailable_staff_for_day(day: int) -> Array[String]:
	var unavailable_staff_ids: Array[String] = []
	var game_state := get_or_create_state()
	var timetable := game_state.staff_unavailability
	if timetable == null:
		push_error("No timetable!")
		return unavailable_staff_ids

	for entry in timetable.entries:
		if entry == null or entry.day != day or entry.staff_id.is_empty():
			continue
		if not unavailable_staff_ids.has(entry.staff_id):
			unavailable_staff_ids.append(entry.staff_id)

	# Project settings provide a quick test hook without changing saved game data.
	# Keep it out of exported/release builds, even if the setting is accidentally enabled.
	if OS.is_debug_build() and ProjectSettings.get_setting("debug/staff_unavailability_enabled", false):
		for forced_entry in ProjectSettings.get_setting("debug/staff_unavailability_entries", []):
			if typeof(forced_entry) != TYPE_DICTIONARY:
				continue
			if int(forced_entry.get("day", -1)) == day:
				var forced_staff_id := str(forced_entry.get("staff_id", ""))
				if not forced_staff_id.is_empty() and not unavailable_staff_ids.has(forced_staff_id):
					unavailable_staff_ids.append(forced_staff_id)

		var probability := clampf(float(ProjectSettings.get_setting("debug/staff_unavailability_probability", 0.0)), 0.0, 1.0)
		if probability > 0.0:
			for staff in get_staff_list():
				if staff == null or staff.ID.is_empty() or unavailable_staff_ids.has(staff.ID):
					continue
				# Same staff/day pair gets the same result after reloads, which makes bugs reproducible.
				var rng := RandomNumberGenerator.new()
				rng.seed = hash("%s:%s" % [day, staff.ID])
				if rng.randf() < probability:
					unavailable_staff_ids.append(staff.ID)

	return unavailable_staff_ids
	
#endregion

#region Staff
@export var employees: Array[Staff] = []

static func get_staff_list() -> Array:
	return get_or_create_state().employees
	
static func add_staff(emp: Staff) -> void:
	var game_state := get_or_create_state()
	if emp != null and emp.hiring_date <= 0:
		emp.hiring_date = game_state.current_day
	game_state.employees.append(emp)
	UISoundController.shutter_sound.play()
	GlobalState.save()
	
static func fire_staff(emp:Staff) -> void:
	var game_state := get_or_create_state()
	game_state.employees.erase(emp)
	for staff in get_staff_list():
		staff.morale -= Constants.STAFF_FIRING_MORALE_PENALTY
	GlobalState.save()
	SignalBus.update_all_UI.emit()

static func quit_staff_by_id(staff_id: String) -> void:
	if staff_id.is_empty():
		return
	var game_state := get_or_create_state()
	for staff in game_state.employees:
		if staff != null and staff.ID == staff_id:
			game_state.employees.erase(staff)
			if game_state.current_day_state != null:
				for i in range(game_state.current_day_state.assignments.size() - 1, -1, -1):
					var assignment := game_state.current_day_state.assignments[i]
					if assignment != null and assignment.staff != null and assignment.staff.ID == staff_id:
						game_state.current_day_state.assignments.remove_at(i)
			GlobalState.save()
			SignalBus.update_all_UI.emit()
			return
	
static func get_staff_name_by_id(id) -> String:
	var game_state := get_or_create_state()
	for staff in game_state.employees:
		if staff.ID == id:
			return staff.name
	return "UNKNOWN STAFF"
#endregion

#region Cash
signal cash_changed
@export var cash: int = 0

static func get_cash() -> int:
	return get_or_create_state().cash

static func set_cash(value: int) -> void:
	var game_state := get_or_create_state()
	if game_state.cash == value:
		return
	game_state.cash = value
	game_state.cash_changed.emit()
	GlobalState.save()

#endregion

#region Demand

static func get_current_day_demand() -> DayDemand:
	#var game_state := get_or_create_state()
	var day_state := get_current_day_state()
	var demand = day_state.costumer_demand as DayDemand
	if demand == null:
		push_error("No Demand for current Day saved")
		return null
	return demand
	
#endregion

#region rent:
static func get_current_rent_amount():
	var amount: int
	amount = Constants.RENT_COST[\
	 ceili((get_or_create_state().current_day-1) / 7.0) -1
	]
	return amount
