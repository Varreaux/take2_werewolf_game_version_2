extends Panel

@onready var content = $Content
@onready var header = $Header
@onready var game_setup = $Content/GameSetup
@onready var new_game_button = $Content/GameSetup/NewGameButton
@onready var new_game_form = $Content/NewGameForm
@onready var role_assignment_view = $Content/RoleAssignmentView
@onready var round_view = $Content/RoundView
@onready var game_end = $Content/GameEnd

func _ready():
	# Try multiple ways to find nodes
	content = get_node_or_null("Content") if not content else content
	header = get_node_or_null("Header") if not header else header
	game_setup = get_node_or_null("Content/GameSetup") if not game_setup else game_setup
	new_game_button = get_node_or_null("Content/GameSetup/NewGameButton") if not new_game_button else new_game_button
	new_game_form = get_node_or_null("Content/NewGameForm") if not new_game_form else new_game_form
	role_assignment_view = get_node_or_null("Content/RoleAssignmentView") if not role_assignment_view else role_assignment_view
	round_view = get_node_or_null("Content/RoundView") if not round_view else round_view
	game_end = get_node_or_null("Content/GameEnd") if not game_end else game_end
	
	# Debug: Print what we found
	print("=== GameControlPanel Debug ===")
	print("Content: ", content)
	print("Header: ", header)
	print("GameSetup: ", game_setup)
	print("NewGameButton: ", new_game_button)
	
	if game_setup:
		print("GameSetup children: ", game_setup.get_children())
		print("GameSetup visible: ", game_setup.visible)
	
	GameManager.current_game_changed.connect(_on_current_game_changed)
	if new_game_button:
		new_game_button.pressed.connect(_on_new_game_pressed)
		print("New Game button connected")
	else:
		print("ERROR: New Game button not found!")
		# Try to find it manually
		var found_button = find_child("NewGameButton", true, false)
		if found_button:
			print("Found NewGameButton via find_child: ", found_button)
			new_game_button = found_button
			new_game_button.pressed.connect(_on_new_game_pressed)
	
	if role_assignment_view:
		role_assignment_view.role_assignment_complete.connect(_on_role_assignment_complete)
	
	_update_view()

func _on_current_game_changed():
	_update_view()

func _update_view():
	if GameManager.current_game.has("outcome") and GameManager.current_game.outcome != null:
		_show_game_end()
	elif GameManager.current_game.size() > 0:
		# Check if we need to show role assignment first
		if not GameManager.role_assignment_shown:
			_show_role_assignment()
		else:
			_show_round_view()
	else:
		_show_setup()

func _show_setup():
	# Ensure all nodes are found
	if not game_setup:
		game_setup = get_node_or_null("Content/GameSetup")
		if not game_setup:
			game_setup = find_child("GameSetup", true, false)
	if not new_game_form:
		new_game_form = get_node_or_null("Content/NewGameForm")
	if not role_assignment_view:
		role_assignment_view = get_node_or_null("Content/RoleAssignmentView")
	if not round_view:
		round_view = get_node_or_null("Content/RoundView")
	if not game_end:
		game_end = get_node_or_null("Content/GameEnd")
	
	print("_show_setup() called")
	print("game_setup: ", game_setup)
	
	if game_setup:
		game_setup.visible = true
		game_setup.show()
		# Make sure buttons are visible too
		if new_game_button:
			new_game_button.visible = true
			new_game_button.show()
			print("NewGameButton position: ", new_game_button.position, " size: ", new_game_button.size, " rect: ", new_game_button.get_rect())
		print("GameSetup is now visible: ", game_setup.visible)
		print("GameSetup position: ", game_setup.position, " size: ", game_setup.size, " rect: ", game_setup.get_rect())
		print("Content position: ", content.position if content else "null", " size: ", content.size if content else "null")
		print("GameSetup children count: ", game_setup.get_child_count())
		for child in game_setup.get_children():
			print("  - Child: ", child.name, " visible: ", child.visible, " size: ", child.size)
	else:
		print("ERROR: GameSetup still not found in _show_setup()!")
	
	if new_game_form:
		new_game_form.visible = false
	if role_assignment_view:
		role_assignment_view.visible = false
	if round_view:
		round_view.visible = false
	if game_end:
		game_end.visible = false
	if header:
		header.text = "Game Control"

func _show_new_game_form():
	game_setup.visible = false
	new_game_form.visible = true
	role_assignment_view.visible = false
	round_view.visible = false
	game_end.visible = false

func _show_role_assignment():
	game_setup.visible = false
	new_game_form.visible = false
	role_assignment_view.visible = true
	round_view.visible = false
	game_end.visible = false
	header.text = "Role Assignment"
	role_assignment_view.setup(GameManager.current_game)

func _show_round_view():
	game_setup.visible = false
	new_game_form.visible = false
	role_assignment_view.visible = false
	round_view.visible = true
	game_end.visible = false
	header.text = "Game " + GameManager.current_game.gameId + " - Round " + str(GameManager.current_game.currentRound)
	round_view.setup(GameManager.current_game)

func _show_game_end():
	game_setup.visible = false
	new_game_form.visible = false
	role_assignment_view.visible = false
	round_view.visible = false
	game_end.visible = true
	header.text = "Game Over"
	game_end.setup(GameManager.current_game)

func _on_role_assignment_complete():
	GameManager.role_assignment_shown = true
	_show_round_view()

func _on_new_game_pressed():
	_show_new_game_form()
