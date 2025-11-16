extends Window

signal popup_closed

@onready var role_sprite = $VBoxContainer/SpriteContainer/RoleSprite
@onready var role_label = $VBoxContainer/RoleLabel
@onready var description_label = $VBoxContainer/DescriptionLabel
@onready var ok_button = $VBoxContainer/OKButton
@onready var confetti_particles = $ConfettiParticles

var player_data: Dictionary = {}

func _ready():
	ok_button.pressed.connect(_on_ok)
	close_requested.connect(_on_ok)
	set_process_input(true)

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_on_ok()
			get_viewport().set_input_as_handled()

func setup(player: Dictionary):
	player_data = player
	title = "Your Role"
	
	# Wait for next frame to ensure all @onready variables are initialized
	await get_tree().process_frame
	# Wait another frame for layout to complete
	await get_tree().process_frame
	
	var role = player.role
	if role_label:
		role_label.text = "You are: " + role
	
	# Create and display the role sprite
	if role_sprite:
		print("RoleSprite found, calling create_sprite for role: ", role)
		role_sprite.create_sprite(role)
	else:
		print("ERROR: role_sprite is null!")
	
	# Add role description
	var description = ""
	match role:
		"Werewolf":
			description = "You are a Werewolf! Work with other werewolves (if any) to eliminate villagers. You can kill one player each night."
		"Seer":
			description = "You are the Seer! Each night, you can inspect one player to learn their true role."
		"Guard":
			description = "You are the Guard! Each night, you can protect one player from werewolf attacks."
		"Villager":
			description = "You are a Villager! You have no special powers, but you must work with others to identify and eliminate the werewolves."
		_:
			description = "Your role: " + role
	
	if description_label:
		description_label.text = description
	
	# Trigger confetti effect
	if confetti_particles:
		confetti_particles.emitting = true
		# Stop confetti after 2 seconds
		await get_tree().create_timer(2.0).timeout
		confetti_particles.emitting = false

func _on_ok():
	popup_closed.emit()
	queue_free()
