extends Node

# Global game state manager

signal current_game_changed

var current_game: Dictionary = {}
var role_assignment_shown: bool = false

func start_new_game(player_name: String) -> Dictionary:
	# Create human player
	var human_player = {
		"id": "H1",
		"name": player_name,
		"role": "",
		"alive": true
	}
	
	# Create 4 AI players
	var ai_players = []
	for i in range(4):
		ai_players.append({
			"id": "L" + str(i + 1),
			"name": "AI Agent " + str(i + 1),
			"role": "",
			"alive": true
		})
	
	# Combine all players
	var all_players = [human_player] + ai_players
	
	# Assign roles randomly
	var roles = _assign_roles(all_players)
	for player in all_players:
		player.role = roles[player.id]
	
	var new_game = {
		"gameId": "Game1",
		"players": all_players,
		"rounds": [],
		"currentRound": 1,
		"outcome": null
	}
	
	current_game = new_game
	role_assignment_shown = false
	current_game_changed.emit()
	return new_game

func _assign_roles(players: Array) -> Dictionary:
	var roles = {}
	var shuffled = players.duplicate()
	shuffled.shuffle()
	
	# For 5 players: 1 Werewolf, 1 Seer, 1 Guard, 2 Villagers
	roles[shuffled[0].id] = "Werewolf"
	roles[shuffled[1].id] = "Seer"
	roles[shuffled[2].id] = "Guard"
	roles[shuffled[3].id] = "Villager"
	roles[shuffled[4].id] = "Villager"
	
	return roles

func finish_game(_final_game: Dictionary):
	current_game = {}
	current_game_changed.emit()

func update_current_game(updates: Dictionary):
	for key in updates:
		current_game[key] = updates[key]
	current_game_changed.emit()
