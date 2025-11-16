extends Panel

@onready var cancel_button = $VBoxContainer/Header/CancelButton
@onready var error_label = $VBoxContainer/ErrorLabel
@onready var name_input = $VBoxContainer/NameInput
@onready var type_select = $VBoxContainer/TypeSelect
@onready var add_button = $VBoxContainer/Actions/AddButton

func _ready():
	cancel_button.pressed.connect(_on_cancel)
	add_button.pressed.connect(_on_add)
	type_select.add_item("Human")
	type_select.add_item("AI")
	type_select.selected = 0

func _on_add():
	var profile_name = name_input.text.strip_edges()
	if profile_name == "":
		error_label.text = "Please enter a name for the profile."
		error_label.visible = true
		return
	
	var type = "Human" if type_select.selected == 0 else "AI"
	GameManager.add_profile(profile_name, type)
	
	name_input.text = ""
	type_select.selected = 0
	error_label.visible = false
	visible = false

func _on_cancel():
	visible = false
