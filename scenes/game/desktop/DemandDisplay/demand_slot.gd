class_name DemandSlot
extends Control

@export var DEMAND_BLOCK_SCENE: PackedScene
@onready var block_sprite: Sprite2D = $BlockSprite
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var demand_value: int

func hour_passed(success:bool):
	if success:
		succeed_demand()
	if not success:
		fail_demand()

func fail_demand():
	animation_player.play("fail")
	pass
	
func succeed_demand():
	animation_player.play("suceed")
	pass

func set_demand(amount: int):
	animation_player.play("RESET")
	demand_value = amount
	block_sprite.frame = int(amount)

func clear_demand():
	for c in get_children():
		c.queue_free()
