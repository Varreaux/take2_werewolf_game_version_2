extends Panel

signal selected

var game_data: Dictionary = {}

@onready var header = $VBoxContainer/Header
@onready var details = $VBoxContainer/Details

func _ready():
	gui_input.connect(_on_gui_input)

func setup(game: Dictionary, is_selected: bool):
	game_data = game
	# Ensure nodes are ready (they might not be if setup is called before _ready)
	if not header:
		header = $VBoxContainer/Header
	if not details:
		details = $VBoxContainer/Details
	
	header.text = "Game " + game.gameId
	
	var player_names = []
	for player in game.players:
		player_names.append(player.id)
	var outcome = game.get("outcome", "Unknown")
	details.text = "Players: [" + ", ".join(player_names) + "] - Outcome: " + outcome
	
	_update_selection(is_selected)

func _update_selection(is_selected: bool):
	if is_selected:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.89, 0.95, 1)
		style.border_color = Color(0.13, 0.59, 0.95)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		set("theme_override_styles/panel", style)
	else:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1)
		style.border_color = Color(0.8, 0.8, 0.8)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		set("theme_override_styles/panel", style)

func _on_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected.emit(game_data.gameId)
