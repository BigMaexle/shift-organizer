@tool
extends PopupWindowPanel

signal restart_pressed
signal main_menu_pressed

func _ready() -> void:
	super._ready()
	text = "Game over!\n\nYou couldn't pay the rent! too bad!\n\n"\
	+"you made it to day: %d" % GameState.get_or_create_state().current_day
	if OS.has_feature("web"):
		%ExitButton.hide()

func _on_exit_button_pressed():
	%ExitConfirmation.show()

func _on_main_menu_button_pressed():
	%MainMenuConfirmation.show()

func _on_close_button_pressed():
	restart_pressed.emit()
	close()

func _on_main_menu_confirmation_confirmed():
	main_menu_pressed.emit()
	close()

func _on_exit_confirmation_confirmed():
	get_tree().quit()
