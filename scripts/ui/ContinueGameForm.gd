extends Panel

@onready var cancel_button = $VBoxContainer/Header/CancelButton
@onready var error_label = $VBoxContainer/ErrorLabel
@onready var game_select = $VBoxContainer/GameSelect
@onready var round_input = $VBoxContainer/RoundInput
@onready var description = $VBoxContainer/Description
@onready var continue_button = $VBoxContainer/ContinueButton

func _ready():
	GameManager.past_games_changed.connect(_update_game_list)
	cancel_button.pressed.connect(_on_cancel)
	continue_button.pressed.connect(_on_continue)
	game_select.item_selected.connect(_on_game_selected)
	_update_game_list()

func _update_game_list():
	game_select.clear()
	game_select.add_item("-- Select a game --")
	
	for game in GameManager.past_games:
		var outcome = game.get("outcome", "Incomplete")
		game_select.add_item("Game " + game.gameId + " - " + outcome)

func _on_game_selected(index: int):
	if index > 0:
		var selected_game = GameManager.past_games[index - 1]
		var max_round = selected_game.rounds.size() + 1
		round_input.max_value = max_round
		round_input.value = 1
		description.text = "The game will resume from the beginning of round " + str(int(round_input.value)) + ". Rounds 1 to " + str(int(round_input.value) - 1) + " will be loaded from the saved game."

func _on_continue():
	if game_select.selected == 0:
		error_label.text = "Please select a game to continue."
		error_label.visible = true
		return
	
	var selected_game = GameManager.past_games[game_select.selected - 1]
	var round_num = int(round_input.value)
	var max_round = selected_game.rounds.size() + 1
	
	if round_num < 1 or round_num > max_round:
		error_label.text = "Round number must be between 1 and " + str(max_round)
		error_label.visible = true
		return
	
	var continued_game = GameManager.continue_game(selected_game.gameId, round_num)
	if continued_game.size() > 0:
		visible = false
	else:
		error_label.text = "Failed to load game. Please try again."
		error_label.visible = true

func _on_cancel():
	visible = false
