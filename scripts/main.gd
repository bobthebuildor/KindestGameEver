extends Node

signal score_changed(num)

const icicles_scene = preload("res://scenes/icicles.tscn")

const SPACING = 750.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var sensitivity = 1.0
var next_icicle_x = 900.0
var icicle_list = []
var compliments: Array = [
	{"id": "default_1", "text": "you're really cool! have a good day.", "from": "game"}
]

var pulse: float = 0.0
var next_index := 0
var score = 0
var game_over = false
var can_restart = false

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/Panel/ScoreLabel
@onready var message_label = $UI/MessageLabel
@onready var music_driver = AudioServer.get_bus_index("Music")
@onready var glow_rect = $GlowCanvasLayer/TextureRect
@onready var button = $UI/MarginContainer/Button

func _ready() -> void:
	player.died.connect(_on_player_died)
	
	Firebase.request_failed.connect(func(code, msg):
		push_warning("Firebase (%d): %s" % [code, msg])
	)
	Firebase.compliments_loaded.connect(func(list):
		if not list.is_empty():
			compliments = list
			print("Loaded %d compliments" % list.size())
	)
	Firebase.get_compliments()
	
	$Music.play()

func _process(delta: float) -> void:
	borders.position.x = player.position.x
	
	if player.started and not game_over:
		message_label.hide()
	
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()
	
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()
	
	var peak_db = AudioServer.get_bus_peak_volume_left_db(music_driver, 0)
	var linear = db_to_linear(peak_db)
	var limited = clamp(linear * sensitivity, 0.0, 1.0)
	pulse = lerp(pulse, limited, clampf(10.0 * delta, 0.0, 1.0))
	glow_rect.modulate.a = lerp(0.2, 0.7, pulse)

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))	
	icicles.scored.connect(_on_scored)
	
	add_child(icicles)
	icicles.set_text(get_next_compliment())
	icicle_list.append(icicles)

func _on_scored() -> void:
	score += 1
	score_label.text = str(score)
	
	score_changed.emit(score)

func _on_player_died() -> void:
	game_over = true
	message_label.text = "oh no, the reindeer are not impressed :(\npress space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	
	can_restart = true

func get_next_compliment() -> Dictionary:
	var entry: Dictionary = compliments[next_index % compliments.size()]
	next_index += 1
	return entry


func _on_button_pressed() -> void:
	if button.text == "Mute":
		$Music.stop()
		button.text = "Unmute"
		button.custom_minimum_size = Vector2(140.0, button.custom_minimum_size.y)
	else:
		$Music.play()
		button.text = "Mute"
		button.custom_minimum_size = Vector2(100.0, button.custom_minimum_size.y)
