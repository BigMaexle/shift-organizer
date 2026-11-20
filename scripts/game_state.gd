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
	start_new_day()
	game_state.employees = []
	
	
	GlobalState.save()
	
#region Hour



#endregion
#region Day
	
signal on_working_day_finished
signal current_day_state_changed
@export var current_day: int = 1

static func get_current_day() -> int:
	return get_or_create_state().current_day
	
static func start_new_day() -> void:
	var game_state := get_or_create_state()
	var day := DayState.new()
	day.prepare_day(game_state.current_day)

	game_state.current_day_state = day
	GlobalState.save()
	game_state.current_day_state_changed.emit()
	SignalBus.new_day.emit()

static func get_current_day_state() -> DayState:
	var game_state := get_or_create_state()
	if game_state.current_day_state == null:
		start_new_day()
		GlobalState.save()
	return game_state.current_day_state
	
static func advance_hour():
	var game_state := get_or_create_state()
	var day_state := get_current_day_state()
	day_state.current_hour += 1
	SignalBus.hour_advanced.emit()
	if day_state.current_hour >= day_state.end_hour:
		SignalBus.end_working_day.emit()
		proceed_to_balance()
	
static func start_working_day():
	var game_state := get_or_create_state()
	var day_state := get_current_day_state()
	day_state.phase = day_state.Phase.WORKING
	SignalBus.working_day_started.emit()
	
	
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
	var state := get_or_create_state()
	var day := get_current_day_state()

	if day.phase != DayState.Phase.WORKING:
		return

	set_cash(state.cash + day.calculate_balance())
	day.phase = DayState.Phase.SETTLEMENT
	GlobalState.save()
	state.settlement_ready.emit()

static func proceed_to_morale() -> void:
	var state := get_or_create_state()
	var day := get_current_day_state()

	if day.phase != DayState.Phase.SETTLEMENT:
		return

	var impacts := day.calculate_morale_impacts()
	state.apply_morale_impacts(impacts)
	day.phase = DayState.Phase.MORALE
	GlobalState.save()
	state.morale_impacts_ready.emit(impacts)
	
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
	
#endregion

#region Staff
@export var employees: Array[Staff] = []

static func get_staff_list() -> Array:
	return get_or_create_state().employees
	
static func add_staff(emp: Staff) -> void:
	var game_state := get_or_create_state()
	game_state.employees.append(emp)
	GlobalState.save()
	
static func fire_staff(emp:Staff) -> void:
	var game_state := get_or_create_state()
	game_state.employees.erase(emp)
	GlobalState.save()
	SignalBus.update_all_UI.emit()
	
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
