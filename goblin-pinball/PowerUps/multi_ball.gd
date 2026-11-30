extends Area2D


var pulse_speed = 4.0
var pulse_amount = 0.15
var base_scale = 1.0

var time = 0.0

func _process(delta: float) -> void:
	time += delta*pulse_speed
	var s = base_scale + sin(time) * pulse_amount
	scale = Vector2(s,s)

func _on_body_entered(body: Node2D) -> void:
	if body in get_parent().get_parent().pinballs:
		var ball = load("res://pinball.tscn").instantiate()
		ball.global_position = global_position
		get_parent().get_parent().call_deferred("add_child",ball)
		queue_free()


func _on_timer_timeout() -> void:
	$CollisionShape2D.set_deferred("disabled",false)
