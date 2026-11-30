class_name ShiftPanel
extends HBoxContainer

signal shift_moved(new_x:float)
signal assignment_released

var employee: Staff = null
var assignment: ShiftAssignment
var shift_size: int

var slot_dragged: bool = false
var bounding_min_x: int
var bounding_max_x: int
@onready var time_slot: Panel = %TimeSlot
@onready var boundary: Control = $Calender/Panel/Boundary

@export var empty_picture: Texture2D
@export var drag_color: Color = Color.CORAL
@onready var panel: PanelContainer = $Calender/Panel
@onready var employeepicture: TextureRect = $EmployeePictureMargin/Employeepicture
@onready var name_label: Label = $NameLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var drop = $Drop
@onready var slot = $Slot
@onready var release = $Release


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	
	bounding_min_x = boundary.position.x
	bounding_max_x = boundary.position.x + boundary.size.x
	
	
	time_slot.visible = false
	name_label.text = ""
	
	
	pass # Replace with function body.
	
func set_assignment(new_assignment: ShiftAssignment, p_shift_size: int) -> void:
	if assignment == new_assignment:
		return
	assignment = new_assignment
	employee = new_assignment.staff
	employeepicture.texture = employee.profile_picture
	shift_size = p_shift_size
	time_slot.size.x = shift_size
	time_slot.visible=true
	name_label.text = new_assignment.staff.name
	animation_player.play("assign")
	drop.play()

func clear_assignment() -> void:
	if employee:
		free_employee_from_slot()
	time_slot.visible = false
	
	
func get_employee():
	return employee

func _input(event: InputEvent) -> void:
	if not slot_dragged: return
	
func set_shift_position(new_x):
	time_slot.position.x = new_x
	
func get_panel_size_x():
	return panel.size.x
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	if slot_dragged:
		var floating_pos = _get_floating_x_position()
		time_slot.global_position.x = _get_floating_x_position()
		
		pass

func _get_floating_x_position():
	var floating_pos: float
	floating_pos = get_global_mouse_position().x -  (time_slot.size.x * 0.5)
	floating_pos = clampi(floating_pos,bounding_min_x,bounding_max_x)
	return floating_pos
	
func _update_boundaries():
	bounding_min_x = boundary.global_position.x
	bounding_max_x = boundary.global_position.x \
			+ boundary.size.x - time_slot.size.x
	
	

func _on_panel_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		_update_boundaries()
		slot_dragged = true
		time_slot.modulate = drag_color
	if event.is_action_released("click"):
		slot_dragged = false
		
		shift_moved.emit(time_slot.position.x)
		slot.play()
		
		time_slot.modulate = Color.WHITE
	pass # Replace with function body.


func _on_mouse_entered() -> void:
	pass # Replace with function body.

func free_employee_from_slot():
	time_slot.visible = false
	employeepicture.texture = empty_picture
	employee = null
	assignment = null
	name_label.text = ""
	release.play()

func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("right_click") and employee:
		assignment_released.emit()
