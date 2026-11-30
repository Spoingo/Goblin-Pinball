extends RigidBody2D


func _ready() -> void:
	get_parent().pinballs.append(self)

func _physics_process(delta: float) -> void:
	if position.y > 1280:
		get_parent().pinballs.erase(self)
		if get_parent().pinballs.is_empty():
			get_parent().new_ball()
		queue_free()
