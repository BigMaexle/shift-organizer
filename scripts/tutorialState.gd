class_name TutorialState
extends Resource

@export var is_active: bool = false
@export var is_completed: bool = false
@export var scenario_id: String = ""
@export var current_step_index: int = 0
@export var applied_step_ids: Array[String] = []
@export var completed_step_ids: Array[String] = []
@export var sickness_intro_seen: bool = false
@export var scripted_sickness_triggered: bool = false

func has_applied(step_id: String) -> bool:
	return applied_step_ids.has(step_id)

func mark_applied(step_id: String) -> void:
	if not step_id.is_empty() and not applied_step_ids.has(step_id):
		applied_step_ids.append(step_id)

func start(scenario: String) -> void:
	scenario_id = scenario
	is_active = true
	is_completed = false
	current_step_index = 0
	applied_step_ids.clear()
	completed_step_ids.clear()
	sickness_intro_seen = false
	scripted_sickness_triggered = false

func complete_current_step(step_id: String) -> void:
	if not is_active or is_completed:
		return
	if not completed_step_ids.has(step_id):
		completed_step_ids.append(step_id)
	current_step_index += 1

func finish() -> void:
	is_active = false
	is_completed = true
