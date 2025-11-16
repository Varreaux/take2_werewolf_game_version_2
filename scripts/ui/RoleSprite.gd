extends TextureRect

# Loads and displays role sprite images from assets folder

func _ready():
	# Set up the TextureRect properties
	expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	visible = true

func create_sprite(role: String):
	# Use call_deferred to ensure layout is complete
	call_deferred("_do_create_sprite", role)

func _do_create_sprite(role: String):
	# Clear any existing fallback sprites
	for child in get_children():
		if child is ColorRect:
			child.queue_free()
	
	# Make sure this TextureRect is visible
	visible = true
	
	var sprite_path = ""
	match role:
		"Werewolf":
			sprite_path = "res://assets/sprites/werewolf.png"
		"Seer":
			sprite_path = "res://assets/sprites/seer.png"
		"Guard":
			sprite_path = "res://assets/sprites/guard.png"
		"Villager":
			sprite_path = "res://assets/sprites/villager.png"
		_:
			sprite_path = "res://assets/sprites/villager.png"  # Default
	
	print("Attempting to load sprite: ", sprite_path)
	if ResourceLoader.exists(sprite_path):
		var texture = load(sprite_path) as Texture2D
		if texture:
			self.texture = texture
			visible = true
			# Force update
			queue_redraw()
			print("✓ Successfully loaded sprite for role: ", role, " from: ", sprite_path)
			print("  Texture size: ", texture.get_size())
			print("  RoleSprite visible: ", visible)
			print("  RoleSprite size: ", size)
			print("  RoleSprite position: ", position)
		else:
			print("✗ Failed to load texture from: ", sprite_path)
			_create_fallback_sprite(role)
	else:
		print("✗ Sprite file not found: ", sprite_path)
		_create_fallback_sprite(role)

func _create_fallback_sprite(role: String):
	# Fallback: create a simple colored rectangle if image not found
	var color = Color.WHITE
	match role:
		"Werewolf":
			color = Color(0.5, 0.5, 0.5)  # Grey
		"Seer":
			color = Color(0.6, 0.3, 0.8)  # Purple
		"Guard":
			color = Color(0.2, 0.4, 0.8)   # Blue
		"Villager":
			color = Color(0.6, 0.4, 0.2)  # Brown
	
	var fallback = ColorRect.new()
	fallback.color = color
	fallback.anchors_preset = Control.PRESET_FULL_RECT
	add_child(fallback)
