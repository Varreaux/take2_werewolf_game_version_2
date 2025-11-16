extends Panel

@onready var name_label = $VBoxContainer/NameLabel
@onready var role_label = $VBoxContainer/RoleLabel
@onready var status_label = $VBoxContainer/StatusLabel

func setup(player: Dictionary):
	# Ensure nodes are ready (they might not be if setup is called before _ready)
	if not name_label:
		name_label = $VBoxContainer/NameLabel
	if not role_label:
		role_label = $VBoxContainer/RoleLabel
	if not status_label:
		status_label = $VBoxContainer/StatusLabel
	
	name_label.text = player.id + " - " + player.name
	role_label.text = "Role: " + player.role
	status_label.text = "Status: " + ("Alive" if player.alive else "Eliminated")
	
	if player.role == "Werewolf":
		var style = StyleBoxFlat.new()
		style.bg_color = Color(1, 0.92, 0.93)
		style.border_color = Color(0.96, 0.26, 0.21)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		set("theme_override_styles/panel", style)
