extends ScrollContainer

@onready var title = $VBoxContainer/Title
@onready var role_list = $VBoxContainer/RoleReveal/RoleList
@onready var save_button = $VBoxContainer/SaveButton

var role_item_scene = preload("res://scenes/ui/RoleItem.tscn")
var game_data: Dictionary = {}

func _ready():
	save_button.pressed.connect(_on_save)

func setup(game: Dictionary):
	game_data = game
	var outcome = game.get("outcome", "Unknown")
	title.text = "Game Over - " + outcome + " Win!"
	
	if outcome == "Villagers":
		title.add_theme_color_override("font_color", Color(0.22, 0.55, 0.24))
	else:
		title.add_theme_color_override("font_color", Color(0.96, 0.26, 0.21))
	
	# Clear and populate role list
	for child in role_list.get_children():
		child.queue_free()
	
	for player in game.players:
		var item = role_item_scene.instantiate()
		item.setup(player)
		role_list.add_child(item)

func _on_save():
	var final_game = game_data.duplicate()
	if not final_game.has("outcome") or final_game.outcome == null:
		final_game.outcome = "Unknown"
	GameManager.finish_game(final_game)
