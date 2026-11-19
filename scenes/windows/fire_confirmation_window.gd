@tool
class_name FireConfirmationWindow
extends ConfirmationPopupWindowPanel

var staff: Staff
@export_multiline var content_text: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	pass # Replace with function body.
	
func set_staff_ref(p_staff:Staff):
	staff = p_staff
	
func _on_confirm_button_pressed():
	GameState.fire_staff(staff)
	close()


func _on_close_button_pressed() -> void:
	SignalBus.update_all_UI.emit()
	close()
