class_name StaffCardHolder
extends Control

signal staff_card_dropped(staff: Staff, drop_position: Vector2)

@export var card_scene: PackedScene
@onready var cards: HBoxContainer = %Cards


var dragged_card: StaffCard

func _ready():
	pass
	
func staff_is_in_hand(id):
	var is_in_hand_flag = false
	for card in cards.get_children():
		if id == card.employee.ID:
			is_in_hand_flag = true
	return is_in_hand_flag
	
func card_on_valid_pos_dropped(success: bool):
	if not success:
		dragged_card.move_back_to_place()
		cards.queue_sort()
	if success:
		dragged_card.queue_free()
	dragged_card = null

func add_staff(staff: Staff) -> void:

	var card := card_scene.instantiate() as StaffCard
	card.employee = staff
	if GameState.get_current_day_state().unavailable_staff_for_day.has(staff.ID):
		card.set_available(false)
	else:
		card.set_available(true)
	cards.add_child(card)
	card.is_being_dragged.connect(note_dragged_card)
	card.stop_being_dragged.connect(on_card_stopped_dragged)
	
func note_dragged_card(card):
	dragged_card = card
func on_card_stopped_dragged():
	staff_card_dropped.emit(dragged_card.employee,get_global_mouse_position())
	
func update_staff_card(staff:Staff):
	for card in cards.get_children():
		if card.employee == staff:
			card.update_info(staff)

func update_staff_cards(free_staff: Array[Staff]):
	var active_ids: Array[String] = []
	for staff in GameState.get_staff_list():
		if staff != null and not staff.ID.is_empty():
			active_ids.append(staff.ID)
	for card in cards.get_children():
		if card.employee == null or not active_ids.has(card.employee.ID):
			card.queue_free()

	for staff in free_staff:
		var id = staff.ID
		if not staff_is_in_hand(id):
			add_staff(staff)
		if staff_is_in_hand(id):
			update_staff_card(staff)

func remove_staff(staff: Staff) -> void:

	for card in cards.get_children():
		if card.employee == staff:
			card.queue_free()
			break
