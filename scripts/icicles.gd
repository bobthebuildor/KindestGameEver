extends Node2D

signal scored

@onready var top_label = $TopIcicle/Body/MarginContainer/Label
@onready var bottom_label = $BottomIcicle/Body/MarginContainer/Label

func _on_score_zone_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		scored.emit()

func set_text(input: Dictionary):
	top_label.text = input.text
	bottom_label.text = input.text
