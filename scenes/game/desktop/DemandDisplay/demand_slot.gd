class_name DemandSlot
extends Control

@export var DEMAND_BLOCK_SCENE: PackedScene


func set_demand(amount: int):
	var block = DEMAND_BLOCK_SCENE.instantiate() as Sprite2D
	add_child(block)
	block.position = Vector2(0,0)
	block.frame = int(amount)

func clear_demand():
	for c in get_children():
		c.queue_free()
