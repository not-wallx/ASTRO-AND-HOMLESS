extends RigidBody2D

@export var life_time: float = 1.0 

func _ready():
	
	await get_tree().create_timer(life_time).timeout
	queue_free()

func _on_body_entered(body):
	if body.name =="Player":
		if body.has_method("take_damage"):
			body.take_damage(10) 
		queue_free()
	elif body.name == "TileMap":
		queue_free()
