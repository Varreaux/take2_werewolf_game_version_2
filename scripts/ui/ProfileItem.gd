extends Panel

signal selected

var profile_data: Dictionary = {}

@onready var name_label = $VBoxContainer/Header/NameLabel
@onready var type_label = $VBoxContainer/Header/TypeLabel
@onready var stats_label = $VBoxContainer/StatsLabel

func _ready():
	gui_input.connect(_on_gui_input)

func setup(profile: Dictionary, is_selected: bool):
	profile_data = profile
	# Ensure nodes are ready (they might not be if setup is called before _ready)
	if not name_label:
		name_label = $VBoxContainer/Header/NameLabel
	if not type_label:
		type_label = $VBoxContainer/Header/TypeLabel
	if not stats_label:
		stats_label = $VBoxContainer/StatsLabel
	
	name_label.text = profile.id + " - " + profile.name
	type_label.text = profile.type
	
	var wins = profile.get("wins", 0)
	var losses = profile.get("losses", 0)
	var total = wins + losses
	var win_rate = 0
	if total > 0:
		win_rate = int((float(wins) / float(total)) * 100)
	stats_label.text = str(wins) + "W / " + str(losses) + "L (" + str(win_rate) + "%)"
	
	_update_selection(is_selected)

func _update_selection(is_selected: bool):
	var style = StyleBoxFlat.new()
	if is_selected:
		style.bg_color = Color(0.89, 0.95, 1)
		style.border_color = Color(0.13, 0.59, 0.95)
	else:
		style.bg_color = Color(0.3, 0.3, 0.3, 1)
		style.border_color = Color(0.5, 0.5, 0.5, 1)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	set("theme_override_styles/panel", style)

func _on_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected.emit(profile_data)
