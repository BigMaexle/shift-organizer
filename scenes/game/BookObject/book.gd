extends Control

@export var help_window_scene: PackedScene

var help_window: HelpWindow

func _on_button_pressed() -> void:
	if is_instance_valid(help_window):
		help_window.open()
		return

	if help_window_scene == null:
		push_warning("No help window scene is assigned to the Book.")
		return

	help_window = help_window_scene.instantiate() as HelpWindow
	get_tree().current_scene.add_child(help_window)
	help_window.closed.connect(_on_help_window_closed)
	help_window.open()

func _on_help_window_closed() -> void:
	if is_instance_valid(help_window):
		help_window.queue_free()
	help_window = null
