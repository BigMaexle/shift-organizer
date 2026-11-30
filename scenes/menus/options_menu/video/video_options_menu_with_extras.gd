extends "res://addons/maaacks_game_template/base/nodes/menus/options_menu/video/video_options_menu.gd"

func _ready() -> void:
	super._ready()
	$VBoxContainer/OptionControl.setting_changed.connect(_on_crt_shader_setting_changed)

func _on_crt_shader_setting_changed(enabled: bool) -> void:
	SignalBus.crt_shader_changed.emit(enabled)
