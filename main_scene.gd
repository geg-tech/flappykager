extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")
const thien = preload("res://scenes/thien.tscn")
const ian = preload("res://scenes/ian.tscn")
const noah = preload("res://scenes/noah.tscn")


const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var next_icicle_x = 900.0
var icicle_list = []

var score = 0 #NEW
var game_over = false #NEW
var can_restart = false #NEW

@onready var player = $player
@onready var borders = $borders
@onready var score_label = $UI/ScoreLabel 
@onready var message_label = $UI/MessageLabel 
@onready var background = $Background

func _ready() -> void: #NEW
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script

func _process(delta: float) -> void:
	borders.position.x = player.position.x
	background.position.x = player.position.x + 330
	# ^offset cuz player is put back a couple pixels

	#hide the "press space" message as soon as santa takes off 
	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	#press space to try again once we've crashed (NEW)
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	var thienspawn = thien.instantiate()
	var ianspawn = ian.instantiate()
	var noahspawn = noah.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	thienspawn.position = Vector2(x + randf_range(GAP_Y_MIN, GAP_Y_MAX), 600)
	ianspawn.position = Vector2(x + randf_range(GAP_Y_MIN, GAP_Y_MAX), 600)
	noahspawn.position = Vector2(x + randf_range(GAP_Y_MIN, GAP_Y_MAX), 600)
	icicles.scored.connect(_on_scored) #NEW
	# connect each pair's "scored" signal to our function below, just like we did with the coins!
	add_child(icicles)
	add_child(thienspawn)
	add_child(noahspawn)
	add_child(ianspawn)
	icicle_list.append(icicles)

func _on_scored() -> void: #NEW
	score += 1
	score_label.text = "pins dodged: " + str(score)

func _on_player_died() -> void: #NEW
	game_over = true
	message_label.text = "YOU BUM!!!!!!!!!!!!!!!!!!\npress space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true
