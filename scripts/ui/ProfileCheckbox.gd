extends HBoxContainer

signal toggled(profile_id: String, button_pressed: bool)

@onready var checkbox = $CheckBox
@onready var name_label = $NameLabel
@onready var type_label = $TypeLabel

var profile_id: String = ""

func _ready():
	if not checkbox:
		checkbox = $CheckBox
	checkbox.toggled.connect(_on_checkbox_toggled)

func setup(profile: Dictionary):
	profile_id = profile.id
	# Ensure nodes are ready (they might not be if setup is called before _ready)
	if not name_label:
		name_label = $NameLabel
	if not type_label:
		type_label = $TypeLabel
	if not checkbox:
		checkbox = $CheckBox
	
	name_label.text = profile.id + " - " + profile.name
	type_label.text = profile.type
	
	if profile.type == "Human":
		type_label.add_theme_color_override("font_color", Color(0.1, 0.47, 0.83))
	else:
		type_label.add_theme_color_override("font_color", Color(0.22, 0.55, 0.24))

func _on_checkbox_toggled(button_pressed: bool):
	toggled.emit(profile_id, button_pressed)
