extends ScrollContainer

@onready var title = $VBoxContainer/Header/Title
@onready var phase = $VBoxContainer/Header/Phase
@onready var speeches_section = $VBoxContainer/SpeechesSection
@onready var speeches_list = $VBoxContainer/SpeechesSection/SpeechesList
@onready var vote_panel = $VBoxContainer/VotePanel
@onready var night_actions_form = $VBoxContainer/NightActionsForm
@onready var manual_end_button = $VBoxContainer/ManualEndButton

var speech_turn_scene = preload("res://scenes/ui/SpeechTurn.tscn")
var current_round_data: Dictionary = {}
var current_speaker_index: int = 0
var game_phase: String = "discussion"  # discussion, voting, night

func _ready():
	manual_end_button.pressed.connect(_on_manual_end)
	vote_panel.votes_submitted.connect(_on_votes_submitted)
	night_actions_form.actions_completed.connect(_on_night_actions_completed)

func setup(game: Dictionary):
	current_round_data = {
		"round": game.currentRound,
		"speeches": [],
		"votes": [],
		"eliminated": null,
		"nightActions": {}
	}
	
	# Check if round already exists
	if game.rounds.size() >= game.currentRound:
		var existing_round = game.rounds[game.currentRound - 1]
		current_round_data = existing_round.duplicate()
		if existing_round.has("eliminated") and existing_round.eliminated != null:
			game_phase = "night"
		else:
			game_phase = "voting"
	
	current_speaker_index = 0
	_update_view()

func _update_view():
	var alive_players = []
	for player in GameManager.current_game.players:
		if player.alive:
			alive_players.append(player)
	
	title.text = "Round " + str(GameManager.current_game.currentRound) + " - "
	match game_phase:
		"discussion":
			title.text += "Day"
			phase.text = "Discussion Phase - Players are speaking"
		"voting":
			title.text += "Voting"
			phase.text = "Voting Phase - Players are voting"
		"night":
			title.text += "Night"
			phase.text = "Night Phase - Special roles act"
	
	speeches_section.visible = (game_phase == "discussion")
	vote_panel.visible = (game_phase == "voting")
	night_actions_form.visible = (game_phase == "night")
	
	if game_phase == "discussion":
		_update_speeches_list(alive_players)
	elif game_phase == "voting":
		vote_panel.setup(GameManager.current_game, alive_players)
	elif game_phase == "night":
		night_actions_form.setup(GameManager.current_game, alive_players)

func _update_speeches_list(alive_players: Array):
	for child in speeches_list.get_children():
		child.queue_free()
	
	for i in range(alive_players.size()):
		var player = alive_players[i]
		var is_current = (i == current_speaker_index)
		var existing_speech = {}
		for speech in current_round_data.speeches:
			if speech.player == player.id:
				existing_speech = speech
				break
		
		var speech_turn = speech_turn_scene.instantiate()
		speech_turn.setup(player, is_current, player.id.begins_with("L"), existing_speech)
		speech_turn.speech_completed.connect(_on_speech_completed)
		speeches_list.add_child(speech_turn)

func _on_speech_completed(player_id: String, speech_text: String):
	var new_speech = {
		"player": player_id,
		"text": speech_text,
		"time": Time.get_datetime_string_from_system()
	}
	
	if not current_round_data.has("speeches"):
		current_round_data.speeches = []
	current_round_data.speeches.append(new_speech)
	
	var alive_players = []
	for player in GameManager.current_game.players:
		if player.alive:
			alive_players.append(player)
	
	if current_speaker_index < alive_players.size() - 1:
		current_speaker_index += 1
		_update_speeches_list(alive_players)
	else:
		# All players have spoken
		game_phase = "voting"
		_update_view()

func _on_votes_submitted(votes: Array, eliminated: String):
	current_round_data.votes = votes
	current_round_data.eliminated = eliminated
	
	# Mark eliminated player as dead
	var updated_players = []
	for player in GameManager.current_game.players:
		if player.id == eliminated:
			player.alive = false
		updated_players.append(player)
	
	GameManager.update_current_game({"players": updated_players})
	
	# Check win conditions
	var alive_werewolves = []
	var alive_villagers = []
	for player in updated_players:
		if player.alive:
			if player.role == "Werewolf":
				alive_werewolves.append(player)
			else:
				alive_villagers.append(player)
	
	if alive_werewolves.size() == 0:
		_complete_round("Villagers")
		return
	
	if alive_werewolves.size() >= alive_villagers.size():
		_complete_round("Werewolves")
		return
	
	# Check for night actions
	var has_night_roles = false
	for player in updated_players:
		if player.alive and ["Werewolf", "Seer", "Guard"].has(player.role):
			has_night_roles = true
			break
	
	if has_night_roles:
		game_phase = "night"
		_update_view()
	else:
		_complete_round(null)

func _on_night_actions_completed(night_actions: Dictionary):
	current_round_data.nightActions = night_actions
	
	var updated_players = []
	for player in GameManager.current_game.players:
		updated_players.append(player.duplicate())
	
	# Process werewolf kill
	if night_actions.has("killedByWerewolves") and night_actions.killedByWerewolves != null:
		var target = night_actions.killedByWerewolves
		var is_protected = (night_actions.get("guardProtected", "") == target)
		
		if not is_protected:
			for player in updated_players:
				if player.id == target:
					player.alive = false
	
	GameManager.update_current_game({"players": updated_players})
	
	# Check win conditions after night
	var alive_werewolves = []
	var alive_villagers = []
	for player in updated_players:
		if player.alive:
			if player.role == "Werewolf":
				alive_werewolves.append(player)
			else:
				alive_villagers.append(player)
	
	if alive_werewolves.size() == 0:
		_complete_round("Villagers")
		return
	
	if alive_werewolves.size() >= alive_villagers.size():
		_complete_round("Werewolves")
		return
	
	_complete_round(null)

func _complete_round(outcome):
	var updated_rounds = GameManager.current_game.rounds.duplicate()
	updated_rounds.append(current_round_data)
	
	if outcome != null:
		# Game ended
		var final_game = GameManager.current_game.duplicate()
		final_game.rounds = updated_rounds
		final_game.outcome = outcome
		GameManager.finish_game(final_game)
	else:
		# Move to next round
		var next_round = GameManager.current_game.currentRound + 1
		GameManager.update_current_game({
			"rounds": updated_rounds,
			"currentRound": next_round
		})
		
		# Reset for next round
		current_round_data = {
			"round": next_round,
			"speeches": [],
			"votes": [],
			"eliminated": null,
			"nightActions": {}
		}
		current_speaker_index = 0
		game_phase = "discussion"
		_update_view()

func _on_manual_end():
	var final_game = GameManager.current_game.duplicate()
	var updated_rounds = GameManager.current_game.rounds.duplicate()
	updated_rounds.append(current_round_data)
	final_game.rounds = updated_rounds
	final_game.outcome = "Manual End"
	GameManager.finish_game(final_game)
