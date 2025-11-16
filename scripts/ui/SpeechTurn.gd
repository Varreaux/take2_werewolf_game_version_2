extends Panel

signal speech_completed(player_id: String, speech_text: String)

@onready var player_label = $VBoxContainer/Header/PlayerLabel
@onready var timer_label = $VBoxContainer/Header/TimerLabel
@onready var speech_input = $VBoxContainer/SpeechInput
@onready var generate_button = $VBoxContainer/Actions/GenerateButton
@onready var submit_button = $VBoxContainer/Actions/SubmitButton

var player_data: Dictionary = {}
var is_current: bool = false
var is_llm: bool = false
var time_remaining: int = 20
var timer: Timer

func _ready():
	# Ensure nodes are ready
	if not generate_button:
		generate_button = $VBoxContainer/Actions/GenerateButton
	if not submit_button:
		submit_button = $VBoxContainer/Actions/SubmitButton
	generate_button.pressed.connect(_on_generate)
	submit_button.pressed.connect(_on_submit)
	
	# Initialize timer if not already created (setup might have been called first)
	if not timer:
		timer = Timer.new()
		timer.wait_time = 1.0
		timer.timeout.connect(_on_timer_tick)
		add_child(timer)

func setup(player: Dictionary, current: bool, llm: bool, existing_speech: Dictionary = {}):
	player_data = player
	is_current = current
	is_llm = llm
	
	# Ensure nodes are ready (they might not be if setup is called before _ready)
	if not player_label:
		player_label = $VBoxContainer/Header/PlayerLabel
	if not timer_label:
		timer_label = $VBoxContainer/Header/TimerLabel
	if not speech_input:
		speech_input = $VBoxContainer/SpeechInput
	if not generate_button:
		generate_button = $VBoxContainer/Actions/GenerateButton
	if not submit_button:
		submit_button = $VBoxContainer/Actions/SubmitButton
	
	# Initialize timer if not already created
	if not timer:
		timer = Timer.new()
		timer.wait_time = 1.0
		timer.timeout.connect(_on_timer_tick)
		add_child(timer)
	
	var player_name = player.name
	player_label.text = player.id + " - " + player_name
	if is_llm:
		player_label.text += " (AI)"
	else:
		player_label.text += " (Human)"
	
	if existing_speech != null and existing_speech.has("text"):
		speech_input.text = existing_speech.text
		speech_input.editable = false
		generate_button.visible = false
		submit_button.visible = false
		timer_label.visible = false
		_update_active_state(false)
		return
	
	if is_current:
		time_remaining = 20
		# Update timer label immediately
		var total_seconds: float = float(time_remaining)
		var mins: int = int(total_seconds / 60.0)
		var secs: int = time_remaining % 60
		timer_label.text = "%02d:%02d" % [mins, secs]
		timer_label.visible = true
		_update_active_state(true)
		
		# Start timer and handle AI generation after node is in tree
		if is_inside_tree():
			_start_timer_and_handle_ai()
		else:
			# Defer until node is added to tree
			call_deferred("_start_timer_and_handle_ai")
		
		if not is_llm:
			speech_input.editable = true
			speech_input.placeholder_text = "Type your speech here..."
			generate_button.visible = false
	else:
		speech_input.editable = false
		speech_input.text = ""
		speech_input.placeholder_text = ""
		generate_button.visible = false
		submit_button.visible = false
		timer_label.visible = false
		_update_active_state(false)

func _start_timer_and_handle_ai():
	# Start timer now that we're in the tree
	if timer and is_inside_tree():
		timer.start()
	
	if is_llm:
		speech_input.editable = false
		speech_input.placeholder_text = "(AI will generate response)"
		generate_button.visible = true
		# Auto-generate for LLM
		_on_generate()

func _update_active_state(active: bool):
	var style = StyleBoxFlat.new()
	if active:
		style.bg_color = Color(0.89, 0.95, 1)
		style.border_color = Color(0.13, 0.59, 0.95)
	else:
		style.bg_color = Color(0.3, 0.3, 0.3, 1)
		style.border_color = Color(0.5, 0.5, 0.5, 1)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	set("theme_override_styles/panel", style)

func _on_timer_tick():
	if is_current:
		time_remaining -= 1
		var total_seconds: float = float(time_remaining)
		var mins: int = int(total_seconds / 60.0)
		var secs: int = time_remaining % 60
		timer_label.text = "%02d:%02d" % [mins, secs]
		
		if time_remaining <= 0:
			timer.stop()
			# Auto-submit when timer hits zero
			var text = speech_input.text.strip_edges()
			if text != "":
				_on_submit()
			else:
				# Submit empty response or no response message
				if is_llm:
					speech_completed.emit(player_data.id, "(No response)")
				else:
					# Human player with no text - submit empty string
					speech_completed.emit(player_data.id, "")

func _on_generate():
	generate_button.disabled = true
	speech_input.placeholder_text = "Generating AI response..."
	
	# Wait until we're in the scene tree before using get_tree()
	if not is_inside_tree():
		# Wait for next frame - by then we should be in the tree
		await Engine.get_main_loop().process_frame
	
	# Simulate API call - replace with actual LLM API
	if is_inside_tree() and get_tree():
		await get_tree().create_timer(1.5).timeout
	
	var generated_text = "I think we should discuss the situation. (AI-generated response)"
	speech_input.text = generated_text
	generate_button.disabled = false
	submit_button.visible = true

func _on_submit():
	var text = speech_input.text.strip_edges()
	if text != "" or is_llm:
		if timer:
			timer.stop()
		speech_completed.emit(player_data.id, text)
