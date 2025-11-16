extends Panel

signal actions_completed(night_actions: Dictionary)

@onready var title = $VBoxContainer/Title
@onready var werewolf_action = $VBoxContainer/WerewolfAction
@onready var werewolf_select = $VBoxContainer/WerewolfAction/WerewolfSelect
@onready var seer_action = $VBoxContainer/SeerAction
@onready var seer_select = $VBoxContainer/SeerAction/SeerSelect
@onready var guard_action = $VBoxContainer/GuardAction
@onready var guard_select = $VBoxContainer/GuardAction/GuardSelect
@onready var confirm_button = $VBoxContainer/ConfirmButton

func _ready():
	confirm_button.pressed.connect(_on_confirm)

func setup(game: Dictionary, alive_players: Array):
	title.text = "Night Actions (Round " + str(game.currentRound) + " Night)"
	
	var werewolves = []
	var seer = null
	var guard = null
	
	for player in alive_players:
		if player.role == "Werewolf":
			werewolves.append(player)
		elif player.role == "Seer":
			seer = player
		elif player.role == "Guard":
			guard = player
	
	# Setup werewolf select
	werewolf_action.visible = (werewolves.size() > 0)
	werewolf_select.clear()
	werewolf_select.add_item("-- Select victim --")
	if werewolves.size() > 0:
		for player in alive_players:
			if player.role != "Werewolf":
				werewolf_select.add_item(player.id + " - " + player.name)
	
	# Setup seer select
	seer_action.visible = (seer != null)
	seer_select.clear()
	seer_select.add_item("-- Select to inspect --")
	if seer != null:
		for player in alive_players:
			if player.id != seer.id:
				seer_select.add_item(player.id + " - " + player.name)
	
	# Setup guard select
	guard_action.visible = (guard != null)
	guard_select.clear()
	guard_select.add_item("-- Select to protect --")
	if guard != null:
		for player in alive_players:
			guard_select.add_item(player.id + " - " + player.name)
	
	# If no night roles, auto-complete
	if werewolves.size() == 0 and seer == null and guard == null:
		actions_completed.emit({})

func _on_confirm():
	var night_actions = {}
	
	# Get werewolf kill
	if werewolf_action.visible and werewolf_select.selected > 0:
		var item_text = werewolf_select.get_item_text(werewolf_select.selected)
		night_actions.killedByWerewolves = item_text.split(" - ")[0]
	
	# Get seer check
	if seer_action.visible and seer_select.selected > 0:
		var item_text = seer_select.get_item_text(seer_select.selected)
		night_actions.seerChecked = item_text.split(" - ")[0]
	
	# Get guard protection
	if guard_action.visible and guard_select.selected > 0:
		var item_text = guard_select.get_item_text(guard_select.selected)
		night_actions.guardProtected = item_text.split(" - ")[0]
	
	# Validate werewolf kill
	if werewolf_action.visible and not night_actions.has("killedByWerewolves"):
		# Show error - but for simplicity, we'll allow it
		pass
	
	actions_completed.emit(night_actions)
