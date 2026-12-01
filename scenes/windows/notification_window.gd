@tool
class_name NotificationWindow
extends PopupWindowPanel

signal off_request_decided(granted: bool)

var _off_buttons: Array[Button] = []
@onready var staff_portrait: TextureRect = %StaffPortrait

func display_notification(notification: Notification, index: int, total: int) -> void:
	title = "Notification %d of %d" % [index + 1, total]
	close_button_text = "Continue"
	text = "" if notification == null else notification.content.replace("[", "[lb]")
	staff_portrait.texture = null
	staff_portrait.hide()
	if notification != null and (notification.is_sick or notification.is_off_request):
		for staff in GameState.get_staff_list():
			if staff != null and staff.ID == notification.staff_id:
				staff_portrait.texture = staff.profile_picture
				staff_portrait.visible = staff.profile_picture != null
				break
	_clear_off_buttons()
	if notification != null and notification.is_off_request:
		close_button.hide()
		_add_off_button("Approve (+%d Morale)" %Constants.OFF_REQUEST_APPROVE_MORALE_BONUS , true)
		_add_off_button("Deny (-%2d Morale)" %Constants.OFF_REQUEST_DENIAL_MORALE_PENALTY, false)
	elif notification != null and notification.is_pay_increase_request:
		close_button.hide()
		_add_off_button("Approve (+$%d hourly, +$%d base, +%d morale)" % [Constants.PAY_INCREASE_HOURLY_WAGE, Constants.PAY_INCREASE_BASE_SALARY, Constants.PAY_INCREASE_APPROVAL_MORALE], true)
		_add_off_button("Deny (-%d morale)" % Constants.PAY_INCREASE_DENIAL_MORALE, false)
	else:
		close_button.show()
	if notification != null and notification.is_rent_payment:
		close_button_text = "Pay Rent"

func _add_off_button(label: String, granted: bool) -> void:
	var button := Button.new()
	button.text = label
	button.pressed.connect(func():
		off_request_decided.emit(granted)
		close()
	)
	menu_buttons.add_child(button)
	_off_buttons.append(button)

func _clear_off_buttons() -> void:
	for button in _off_buttons:
		if is_instance_valid(button):
			button.queue_free()
	_off_buttons.clear()
