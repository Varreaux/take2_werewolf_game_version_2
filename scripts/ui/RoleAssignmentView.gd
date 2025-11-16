extends ScrollContainer

signal role_assignment_complete

@onready var title = $VBoxContainer/Title
@onready var assignment_list = $VBoxContainer/AssignmentList
@onready var continue_button = $VBoxContainer/ContinueButton

var assignment_item_scene = preload("res://scenes/ui/RoleAssignmentItem.tscn")
var players: Array = []
var current_index: int = 0
var is_human_player: bool = false

func _ready():
	continue_button.visible = false
	continue_button.pressed.connect(_on_continue)
	set_process_input(true)

func setup(game: Dictionary):
	players = game.players.duplicate()
	players.shuffle()  # Randomize order for dramatic effect
	current_index = 0
	title.text = "Assigning Roles..."
	
	# Clear any existing items
	for child in assignment_list.get_children():
		child.queue_free()
	
	# Start showing assignments
	_show_next_assignment()

func _show_next_assignment():
	if current_index >= players.size():
		# All players assigned, show continue button
		continue_button.visible = true
		title.text = "All Roles Assigned!"
		# Give the button focus so Enter key works
		call_deferred("_focus_continue_button")
		return
	
	var player = players[current_index]
	is_human_player = (player.id == "H1")
	
	# Create assignment item
	var item = assignment_item_scene.instantiate()
	assignment_list.add_child(item)
	# Wait a frame to ensure _ready() has been called
	await get_tree().process_frame
	item.setup(player, is_human_player)
	
	# Show "Being assigned role..." message
	item.show_assigning()
	
	# Wait 1 second, then show "Secret role assigned"
	await get_tree().create_timer(1.0).timeout
	item.show_assigned()
	
	# If this is the human player, show popup after a brief delay
	if is_human_player:
		await get_tree().create_timer(0.5).timeout
		await _show_human_role_popup(player)  # Wait for popup to be dismissed
	else:
		# Wait a bit before next assignment
		await get_tree().create_timer(0.5).timeout
	
	current_index += 1
	_show_next_assignment()

func _show_human_role_popup(player: Dictionary):
	var popup = preload("res://scenes/ui/RoleRevealPopup.tscn").instantiate()
	get_tree().root.add_child(popup)
	popup.setup(player)
	popup.popup_centered()
	
	# Wait for popup to be closed
	await popup.popup_closed

func _focus_continue_button():
	if continue_button and continue_button.visible:
		continue_button.grab_focus()

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed:
		if (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER) and continue_button.visible:
			_on_continue()
			get_viewport().set_input_as_handled()

func _on_continue():
	role_assignment_complete.emit()
