extends ColorRect

const VIDEO_SETTINGS_SECTION := "VideoSettings"
const CRT_SHADER_KEY := "CrtShader"

func _ready() -> void:
	SignalBus.crt_shader_changed.connect(_on_crt_shader_changed)
	_on_crt_shader_changed(PlayerConfig.get_config(VIDEO_SETTINGS_SECTION, CRT_SHADER_KEY, false))

func _on_crt_shader_changed(enabled: bool) -> void:
	visible = enabled
