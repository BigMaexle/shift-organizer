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
		Morale: 
			
		Be sure to keep the morale of your staff above 0,
		or they will quit the next day!
		
		Traits:
			
		Your employees are unique individuals with 
		their own traits. 
		Right-click on a staff card 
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
	In the first week, that is 100$. Be sure you have enough money to pay your
	rent. Otherwise the 
	GAME will be OVER""",
	},
	{
		"id": "explain_sickness",
		"type": "notification",
		"day": 4,
		"content": """
		Sickness/Days Off: 
			
		Staff can call in sick and will be 
		unavailable for the day. 
		You have no choice than to accept
		this and plan accordinly. 
		Also they have a live outside of work (don't worry, you dont't) 
		and therefore will ask for a day off from time to time. 
		You can ask or deny that request, 
		You also still have to pay the
		base salary for that staff.""",
	},
	{
		"id": "day_4_sickness",
		"type": "event",
		"event": "staff_sick",
		"day": 4,
	},
	{
		"id": "Quitting",
		"type": "notification",
		"day": 5,
		"content": """
		Morale/Quitting: 
			
		As you noticed, every staff has a morale value. 
		Your decisions can affect the moral positive or negativly.
		keep your staff happy, if the morale drops below 0 your
		staff member will quit the next morning!""",
	},
	{
	"id": "tutoria_complete",
	"type": "notification",
	"day": 8,
	"content": """
	Tutorial complete: 
		
	Congratulations, you completed your first week!
	There is nothing much I can teach you. Try to make it until 
	
	Monday, Week 5
	
	to show you are a true roster planning genius.
	Consider that the rent goes up every week. Its inflation, not greed
	from the landlord. """,
	},
	{
	"id": "tutoria_complete",
	"type": "notification",
	"day": 29,
	"content": """
	Game Won: 
		
	WOW! You did it! Thank you very much for playing!
	
	of course you can continue playing, but we are done here. I want
	to get you out of here. Rent will get unfairly high. Go home! write a 
	comment on Itch.io, read a book, or touch grass, idc. You won this game""",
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
	if step.get("id", "") != "day_4_sickness":
		return false
	if day != int(step.get("day", -1)):
		return false

	# Liefert true, wenn der Director den Tag durch ein Tutorial-Ereignis
	# gesteuert hat. Der Aufrufer erzeugt die Krankmeldung.
	return true


func is_sickness_system_active(day: int) -> bool:
	# Die ersten drei Tage sind die GracePeriod. Tag 4 führt Krankheit ein;
	# ab dann gelten die normalen Krankheitswürfe.
	return day >= 4


func get_scripted_sick_staff(day: int) -> Staff:
	if day != 4:
		return null

	var step := get_current_step()
	if step.get("id", "") not in ["explain_sickness", "day_4_sickness"]:
		return null

	var state := _get_state()
	if state.scripted_sickness_triggered:
		return null

	for staff in GameState.get_staff_list():
		if staff != null and not staff.ID.is_empty():
			state.scripted_sickness_triggered = true
			GlobalState.save()
			return staff
	return null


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
