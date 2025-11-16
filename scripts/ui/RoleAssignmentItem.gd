extends Panel

@onready var player_label = $VBoxContainer/PlayerLabel
@onready var status_label = $VBoxContainer/StatusLabel

var player_data: Dictionary = {}

func _get_player_label():
	if not player_label:
		player_label = get_node_or_null("VBoxContainer/PlayerLabel")
	return player_label

func _get_status_label():
	if not status_label:
		status_label = get_node_or_null("VBoxContainer/StatusLabel")
	return status_label

func setup(player: Dictionary, is_human: bool):
	player_data = player
	var player_name = player.name
	var pl = _get_player_label()
	var sl = _get_status_label()
	
	if pl:
		if is_human:
			pl.text = player_name + " joined the game."
		else:
			pl.text = "AI " + player_name + " joined the game."
	
	if sl:
		sl.text = ""

func show_assigning():
	var sl = _get_status_label()
	if sl:
		sl.text = "Being assigned role..."
		sl.add_theme_color_override("font_color", Color(0.9, 0.9, 0.5))

func show_assigned():
	var sl = _get_status_label()
	if sl:
		sl.text = "Secret role assigned"
		sl.add_theme_color_override("font_color", Color(0.5, 0.9, 0.5))
