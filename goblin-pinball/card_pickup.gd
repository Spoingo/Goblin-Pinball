extends Area2D



func _on_body_entered(body: Node2D) -> void:
	if body in get_parent().get_parent().pinballs:
		get_parent().get_parent().pickup_card()
		queue_free()


func _on_timer_timeout() -> void:
	$CollisionShape2D.set_deferred("disabled",false)
