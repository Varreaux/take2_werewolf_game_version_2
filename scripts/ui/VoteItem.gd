extends HBoxContainer

signal vote_changed(voter_id: String, target_id: String)

@onready var voter_label = $VoterLabel
@onready var target_select = $TargetSelect

var voter_id: String = ""

func _ready():
	if not target_select:
		target_select = $TargetSelect
	target_select.item_selected.connect(_on_selection_changed)

func setup(voter: Dictionary, possible_targets: Array, current_votes: Dictionary):
	voter_id = voter.id
	# Ensure nodes are ready (they might not be if setup is called before _ready)
	if not voter_label:
		voter_label = $VoterLabel
	if not target_select:
		target_select = $TargetSelect
	
	var is_ai = voter.id.begins_with("L")
	voter_label.text = voter.id + (" (AI)" if is_ai else "") + " votes:"
	
	target_select.clear()
	target_select.add_item("-- Select target --")
	
	for target in possible_targets:
		if target.id != voter.id:
			target_select.add_item(target.id + " - " + target.name)
	
	# Set current vote if exists
	if current_votes.has(voter_id) and current_votes[voter_id] != "":
		set_vote(current_votes[voter_id])

func set_vote(target_id: String):
	for i in range(1, target_select.get_item_count()):
		var item_text = target_select.get_item_text(i)
		if item_text.begins_with(target_id):
			target_select.selected = i
			break

func _on_selection_changed(index: int):
	if index == 0:
		vote_changed.emit(voter_id, "")
	else:
		var item_text = target_select.get_item_text(index)
		var target_id = item_text.split(" - ")[0]
		vote_changed.emit(voter_id, target_id)
