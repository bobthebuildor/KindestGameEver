extends CharacterBody2D

signal died

var speed = 300.0

const GRAVITY = 1400.0
const FLAP_STRENGTH = -500.0

var started = false
var alive = true

func _ready() -> void:
	self.get_parent().score_changed.connect(_on_score_changed)

func _physics_process(delta: float) -> void:
	if not alive: return
	
	if Input.is_action_just_pressed("jump"):
		if get_parent().button.is_hovered():
			return
		
		velocity.y = FLAP_STRENGTH
		started = true
	
	if not started:
		return

	velocity.x = speed
	velocity.y += GRAVITY * delta
	
	move_and_slide()
	
	$Sprite2D.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)
	
	if get_slide_collision_count() > 0:
		die()
	

func die() -> void:
	alive = false
	died.emit()

func _on_score_changed(new_score):
	speed = 300 + (50 * int(('%.2f' % (new_score / 5))))
	print(speed)
