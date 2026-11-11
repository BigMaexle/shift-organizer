class_name StaffCardHolder
extends Control

signal staff_card_dropped(staff: Staff, drop_position: Vector2)

@export var card_scene: PackedScene
@onready var cards: HBoxContainer = %Cards

var staff_members: Array[Staff] = []

var dragged_card: StaffCard

func _ready():
	pass
	
func card_on_valid_pos_dropped(success: bool):
	if not success:
		dragged_card.move_back_to_place()
	if success:
		dragged_card.queue_free()
	dragged_card = null

func add_staff(staff: Staff) -> void:
	staff_members.append(staff)

	var card := card_scene.instantiate() as StaffCard
	card.employee = staff
	cards.add_child(card)
	card.is_being_dragged.connect(note_dragged_card)
	card.stop_being_dragged.connect(on_card_stopped_dragged)
	
func note_dragged_card(card):
	dragged_card = card
func on_card_stopped_dragged():
	staff_card_dropped.emit(dragged_card.employee,get_global_mouse_position())

func remove_staff(staff: Staff) -> void:
	staff_members.erase(staff)

	for card in cards.get_children():
		if card.employee == staff:
			card.queue_free()
			break
