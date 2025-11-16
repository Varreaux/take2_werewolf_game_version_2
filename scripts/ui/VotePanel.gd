extends Panel

signal votes_submitted(votes: Array, eliminated: String)

@onready var error_label = $VBoxContainer/ErrorLabel
@onready var auto_fill_button = $VBoxContainer/AutoFillButton
@onready var votes_list = $VBoxContainer/VotesList
@onready var submit_button = $VBoxContainer/SubmitButton

var vote_item_scene = preload("res://scenes/ui/VoteItem.tscn")
var votes: Dictionary = {}
var game_data: Dictionary = {}
var alive_players: Array = []

func _ready():
	auto_fill_button.pressed.connect(_on_auto_fill_ai)
	submit_button.pressed.connect(_on_submit)

func setup(game: Dictionary, players: Array):
	game_data = game
	alive_players = players
	votes.clear()
	
	for child in votes_list.get_children():
		child.queue_free()
	
	# Initialize votes
	for player in alive_players:
		votes[player.id] = ""
	
	# Create vote items
	for voter in alive_players:
		var item = vote_item_scene.instantiate()
		item.setup(voter, alive_players, votes)
		item.vote_changed.connect(_on_vote_changed)
		votes_list.add_child(item)
	
	# Check if there are AI players
	var has_ai = false
	for player in alive_players:
		if player.id.begins_with("L"):
			has_ai = true
			break
	auto_fill_button.visible = has_ai

func _on_vote_changed(voter_id: String, target_id: String):
	votes[voter_id] = target_id
	error_label.visible = false

func _on_auto_fill_ai():
	auto_fill_button.disabled = true
	
	# Simulate AI vote generation
	for player in alive_players:
		if player.id.begins_with("L") and (not votes.has(player.id) or votes[player.id] == ""):
			await get_tree().create_timer(0.5).timeout
			var possible_targets = []
			for p in alive_players:
				if p.id != player.id:
					possible_targets.append(p)
			if possible_targets.size() > 0:
				var random_target = possible_targets[randi() % possible_targets.size()]
				votes[player.id] = random_target.id
				# Update UI
				for child in votes_list.get_children():
					if child.voter_id == player.id:
						child.set_vote(random_target.id)
	
	auto_fill_button.disabled = false

func _on_submit():
	# Validate all votes
	var missing_votes = []
	for player in alive_players:
		if not votes.has(player.id) or votes[player.id] == "":
			missing_votes.append(player.id)
	
	if missing_votes.size() > 0:
		error_label.text = "Please select votes for: " + ", ".join(missing_votes)
		error_label.visible = true
		return
	
	# Convert to array format
	var votes_array = []
	for voter in alive_players:
		votes_array.append({
			"voter": voter.id,
			"target": votes[voter.id]
		})
	
	# Count votes
	var vote_counts = {}
	for vote in votes_array:
		var target = vote.target
		if not vote_counts.has(target):
			vote_counts[target] = 0
		vote_counts[target] += 1
	
	# Find player with most votes
	var max_votes = 0
	var eliminated = null
	var tied_players = []
	
	for player_id in vote_counts:
		var count = vote_counts[player_id]
		if count > max_votes:
			max_votes = count
			eliminated = player_id
			tied_players = [player_id]
		elif count == max_votes:
			tied_players.append(player_id)
	
	# Handle ties
	if tied_players.size() > 1:
		eliminated = tied_players[randi() % tied_players.size()]
	
	if eliminated == null:
		error_label.text = "Error calculating votes. Please try again."
		error_label.visible = true
		return
	
	votes_submitted.emit(votes_array, eliminated)
