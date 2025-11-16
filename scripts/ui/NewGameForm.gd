extends Panel

@onready var title = $VBoxContainer/Header/Title
@onready var cancel_button = $VBoxContainer/Header/CancelButton
@onready var error_label = $VBoxContainer/ErrorLabel
@onready var name_input = $VBoxContainer/NameInput
@onready var start_button = $VBoxContainer/Actions/StartButton

func _ready():
	if title:
		title.text = "New Game - Enter Your Name"
	cancel_button.pressed.connect(_on_cancel)
	start_button.pressed.connect(_on_start)
	if name_input:
		name_input.placeholder_text = "Enter your name..."
		name_input.text_submitted.connect(_on_name_submitted)
	
	# Auto-focus the name input when form becomes visible
	visibility_changed.connect(_on_visibility_changed)
	if visible:
		call_deferred("_focus_name_input")

func _on_visibility_changed():
	if visible:
		# Wait a frame to ensure the form is fully shown before grabbing focus
		call_deferred("_focus_name_input")

func _focus_name_input():
	if name_input:
		name_input.grab_focus()

func _on_start():
	var player_name = name_input.text.strip_edges()
	if player_name == "":
		error_label.text = "Please enter your name to start a game."
		error_label.visible = true
		return
	
	GameManager.start_new_game(player_name)
	visible = false

func _on_name_submitted(_text: String):
	_on_start()

func _on_cancel():
	visible = false
