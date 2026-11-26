# scripts/tutorial_director.gd
extends Node

signal step_started(step_id: String)
signal step_completed(step_id: String)

const FIRST_WEEK_STEPS: Array[Dictionary] = [
	{
		"id": "intro",
		"type": "notification",
		"day": 1,
		"content": """Hello!
		
		Welcome to your new job! 
		You will be responsible for managing the 
		staff in this wonderful lovely cafe with
		wonderful decoration, super sweet
		handrawn art und an breathtaking
		view out of the window
		
		(of which you will not see anything! you
		are an office worker! come on...)
		
		So click in the corner to hire your first staff member
		and plan him/her for the day!""",
	},
	{
		"id": "hire_first_staff",
		"type": "hire",
		"staff_id": "JOE",
	},
	{
		"id": "explain_traits",
		"day": 2,
		"type": "notification",
		"content": """
		Traits:
			
		Your employees are unique individuals with 
		their own traits. 
		Right-click on a StaffCard 
		or drag it to the magnifying glass to view it.
		Be sure to take their wishes into account, 
		or their morale will drop.
		But sometimes that is not avoidable""",
	},
	{
	"id": "explain rent",
	"day": 3,
	"type": "notification",
	"content": """
	Rent:
		
	At the end of the week, you have to have your rent ready.
	In the first week, that is 100$. Be sure you make enough money to make that""",
	},
	{
		"id": "day_5_sickness",
		"type": "event",
		"event": "staff_sick",
		"day": 5,
	},
]

func is_active() -> bool:
	var state := _get_state()
	return state != null and state.is_active and not state.is_completed


func get_current_step() -> Dictionary:
	if not is_active():
		return {}

	var state := _get_state()
	if state.current_step_index < 0 or state.current_step_index >= FIRST_WEEK_STEPS.size():
		return {}
		
	return FIRST_WEEK_STEPS[state.current_step_index]


func get_hire_override_id() -> String:
	var step := get_current_step()
	if step.get("id", "") == "hire_first_staff":
		return str(step.get("staff_id", ""))
	return ""


func get_notification_for_day(day: int) -> Notification:
	var step := get_current_step()
	if step.get("type", "") != "notification" or int(step.get("day", -1)) != day:
		return null

	var notification := Notification.new()
	notification.content = str(step.get("content", ""))
	notification.tutorial_step_id = str(step.get("id", ""))
	return notification

func on_staff_hired(staff: Staff) -> void:
	var step := get_current_step()
	if step.get("id", "") != "hire_first_staff" or staff == null:
		return

	if staff.ID == step.get("staff_id", ""):
		complete_current_step()


func on_day_prepared(day: int, day_state: DayState) -> bool:
	var step := get_current_step()
	if step.get("id", "") != "day_5_sickness":
		return false
	if day != int(step.get("day", -1)):
		return false

	# Liefert true, wenn der Director den Tag durch ein Tutorial-Ereignis
	# gesteuert hat. Der Aufrufer erzeugt die Krankmeldung.
	return true


func complete_current_step() -> void:
	if not is_active():
		return

	var state := _get_state()
	var step := get_current_step()
	if step.is_empty():
		return

	var step_id: String = step.get("id", "")
	step_completed.emit(step_id)

	state.current_step_index += 1
	if state.current_step_index >= FIRST_WEEK_STEPS.size():
		state.finish()

	GlobalState.save()

	if is_active():
		step_started.emit(get_current_step().get("id", ""))


func complete_step(step_id: String) -> void:
	var step := get_current_step()
	if step.get("id", "") == step_id:
		complete_current_step()





func _get_state() -> TutorialState:
	var game_state := GameState.get_or_create_state()
	return game_state.tutorial_state
