class_name StaffCard
extends Control

@export var employee: Staff

@onready var profile_picture: Sprite2D = %ProfilePicture
@onready var employee_name: Label = %Name
@onready var morale: Label = %Morale
@onready var off_label: Label = %OffLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal is_being_dragged
signal stop_being_dragged
signal on_right_click(card:StaffCard)

var dragged: bool = false:
	set(new_value):
		dragged = new_value
		if dragged:
			emit_signal("is_being_dragged",self)
		else:
			emit_signal("stop_being_dragged")
	get:
		return dragged
var offset: Vector2
var available = true:
	set(value):
		available = value
		if not value:
			modulate = Color(0.3,0.3,0.3)
		if value:
			modulate = Color.WHITE
	get:
		return available

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_player.play("entry")
	if employee == null:
			return

	employee_name.text = employee.name
	profile_picture.texture = employee.profile_picture
	morale.text = str(employee.morale)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if dragged:
		global_position = get_global_mouse_position() - offset

func update_info(staff: Staff):
	employee = staff
	employee_name.text = employee.name
	profile_picture.texture = employee.profile_picture
	morale.text = str(employee.morale)
	if GameState.get_current_day_state().unavailable_staff_for_day.has(employee.ID):
		set_available(false)
	else:
		set_available(true)

func set_available(value: bool):
	available = value
	if off_label:
		off_label.visible = not value

func _on_drag_area_button_down() -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		dragged =  true
		offset_transform_scale = Vector2.ONE * 1.3
		offset = get_global_mouse_position() - global_position
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		SignalBus.on_right_click_on_card.emit(self)

func move_back_to_place():
	position = Vector2.ZERO




func _on_drag_area_button_up() -> void:
	if dragged:
		dragged = false
		offset_transform_scale = Vector2.ONE
		mouse_filter = Control.MOUSE_FILTER_STOP
	pass # Replace with function body.
