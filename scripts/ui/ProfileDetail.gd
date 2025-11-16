extends Panel

@onready var close_button = $VBoxContainer/Header/CloseButton
@onready var json_text = $VBoxContainer/JSONText

func _ready():
	close_button.pressed.connect(_on_close)

func setup(profile: Dictionary):
	var wins = profile.get("wins", 0)
	var losses = profile.get("losses", 0)
	var total = wins + losses
	var win_rate = 0.0
	if total > 0:
		win_rate = (float(wins) / float(total)) * 100.0
	
	var profile_data = {
		"id": profile.id,
		"name": profile.name,
		"type": profile.type,
		"gamesPlayed": total,
		"wins": wins,
		"losses": losses,
		"winRate": "%.1f%%" % win_rate
	}
	
	json_text.text = JSON.stringify(profile_data, "\t")

func _on_close():
	GameManager.set_selected_profile({})

