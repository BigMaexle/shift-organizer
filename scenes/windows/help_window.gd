class_name HelpWindow
extends PopupWindowPanel

@export var help_content: HelpContent

@onready var page_title: Label = %PageTitle
@onready var page_text: RichTextLabel = %PageText
@onready var page_image: TextureRect = %PageImage
@onready var previous_button: Button = %PreviousButton
@onready var next_button: Button = %NextButton
@onready var page_number: Label = %PageNumber

var current_page_index: int = 0

func _ready() -> void:
	super._ready()
	previous_button.pressed.connect(_on_previous_pressed)
	next_button.pressed.connect(_on_next_pressed)
	_show_page()

func _show_page() -> void:
	if help_content == null or help_content.pages.is_empty():
		page_title.text = "Help"
		page_text.text = "No help pages are configured yet."
		page_image.hide()
		page_number.text = ""
		previous_button.hide()
		next_button.hide()
		return

	current_page_index = clampi(current_page_index, 0, help_content.pages.size() - 1)
	var page := help_content.pages[current_page_index]
	page_title.text = page.title
	page_text.text = page.text
	page_image.texture = page.image
	page_image.visible = page.image != null
	page_number.text = "%d / %d" % [current_page_index + 1, help_content.pages.size()]
	previous_button.visible = current_page_index > 0
	next_button.visible = current_page_index < help_content.pages.size() - 1

func _on_previous_pressed() -> void:
	current_page_index -= 1
	_show_page()

func _on_next_pressed() -> void:
	current_page_index += 1
	_show_page()
