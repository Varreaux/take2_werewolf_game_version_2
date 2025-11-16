extends Panel

@onready var add_button = $VBoxContainer/AddButton
@onready var profile_list = $VBoxContainer/ScrollContainer/ProfileList
@onready var add_profile_form = $VBoxContainer/AddProfileForm
@onready var profile_detail = $VBoxContainer/ProfileDetail

var profile_item_scene = preload("res://scenes/ui/ProfileItem.tscn")

func _ready():
	# Ensure nodes are ready
	if not add_button:
		add_button = $VBoxContainer/AddButton
	if not profile_list:
		profile_list = $VBoxContainer/ScrollContainer/ProfileList
	if not add_profile_form:
		add_profile_form = $VBoxContainer/AddProfileForm
	if not profile_detail:
		profile_detail = $VBoxContainer/ProfileDetail
	
	GameManager.profiles_changed.connect(_update_profile_list)
	GameManager.selected_profile_changed.connect(_update_detail_view)
	if add_button:
		add_button.pressed.connect(_on_add_pressed)
	# Wait a frame to ensure GameManager has initialized
	await get_tree().process_frame
	# Debug: Check if GameManager is available
	if GameManager:
		print("GameManager found, profiles count: ", GameManager.profiles.size())
	else:
		print("ERROR: GameManager not found!")
	_update_profile_list()

func _update_profile_list():
	if not profile_list:
		profile_list = $VBoxContainer/ScrollContainer/ProfileList
		if not profile_list:
			return
	
	for child in profile_list.get_children():
		child.queue_free()
	
	if GameManager.profiles.size() == 0:
		var label = Label.new()
		label.text = "No profiles yet. Add profiles to get started."
		profile_list.add_child(label)
		return
	
	for profile in GameManager.profiles:
		var item = profile_item_scene.instantiate()
		item.setup(profile, profile == GameManager.selected_profile)
		item.selected.connect(_on_profile_selected)
		profile_list.add_child(item)

func _on_add_pressed():
	add_profile_form.visible = true

func _on_profile_selected(profile: Dictionary):
	GameManager.set_selected_profile(profile)

func _update_detail_view():
	if GameManager.selected_profile.size() > 0:
		profile_detail.setup(GameManager.selected_profile)
		profile_detail.visible = true
	else:
		profile_detail.visible = false
