extends Panel

@onready var game_list = $VBoxContainer/ScrollContainer/GameList
@onready var game_log_detail = $VBoxContainer/GameLogDetail
@onready var json_text = $VBoxContainer/GameLogDetail/VBoxContainer2/JSONText
@onready var close_button = $VBoxContainer/GameLogDetail/VBoxContainer2/Header2/CloseButton

var game_item_scene = preload("res://scenes/ui/GameLogItem.tscn")

func _ready():
	GameManager.past_games_changed.connect(_on_past_games_changed)
	GameManager.selected_game_log_changed.connect(_on_selected_game_log_changed)
	close_button.pressed.connect(_on_close_detail)
	_update_game_list()

func _on_past_games_changed():
	_update_game_list()

func _on_selected_game_log_changed():
	_update_detail_view()

func _update_game_list():
	# Clear existing items
	for child in game_list.get_children():
		child.queue_free()
	
	if GameManager.past_games.size() == 0:
		var label = Label.new()
		label.text = "No games played yet."
		game_list.add_child(label)
		return
	
	for game in GameManager.past_games:
		var item = game_item_scene.instantiate()
		item.setup(game, game.gameId == GameManager.selected_game_log)
		item.selected.connect(_on_game_selected)
		game_list.add_child(item)

func _on_game_selected(game_id: String):
	GameManager.set_selected_game_log(game_id)

func _update_detail_view():
	if GameManager.selected_game_log == "":
		game_log_detail.visible = false
		return
	
	var game = null
	for g in GameManager.past_games:
		if g.gameId == GameManager.selected_game_log:
			game = g
			break
	
	if game:
		json_text.text = JSON.stringify(game, "\t")
		game_log_detail.visible = true
	else:
		game_log_detail.visible = false

func _on_close_detail():
	GameManager.set_selected_game_log("")

