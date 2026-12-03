extends AnimatableBody2D


@onready var pinball_y_location = get_parent().get_parent().pinball_y_location


var speed = 50

var dir = Vector2.ZERO
var x_dir_flip = false
var y_dir_flip =  false

var stopped = false

var dead = false

var spawn_position

var spawning = true

var push_dir

var on_fire = false


func _process(delta: float) -> void:
	if !dead:
		pinball_y_location = get_parent().get_parent().pinball_y_location
		if global_position.y > pinball_y_location:
			z_index = 3
		else:
			z_index = 1

func _physics_process(delta: float) -> void:
	if spawning:
		dir = global_position.direction_to(spawn_position)
		if round(global_position) == spawn_position:
			spawning = false
			_on_move_timer_timeout()
		if !dead:
			global_position += (speed*2)*dir*delta
	elif !stopped and !dead:
		if global_position.x+410 >= get_viewport_rect().size.x or global_position.x-50 <= 0:
			if !x_dir_flip:
				x_dir_flip = true
				dir.x *= -1
		if global_position.y+400 >= get_viewport_rect().size.y or global_position.y <= 100:
			if !y_dir_flip:
				y_dir_flip = true
				dir.y *= -1
		global_position += speed*dir*delta
		if dir.x < 0:
			$AnimatedSprite2D.flip_h = false
		else:
			$AnimatedSprite2D.flip_h = true


func die():
	dead = true
	z_index = 0
	$MoveTimer.stop()
	stopped = true
	$Hitbox/CollisionShape2D.set_deferred("disabled",true)
	$CollisionShape2D.set_deferred("disabled",true)
	$AnimatedSprite2D.visible = false
	$Sprite2D.rotation = push_dir.angle()
	$Sprite2D.visible = true
	if $AnimatedSprite2D.animation != "burn_death":
		get_parent().get_parent().enemy_count -= 1
		get_parent().get_parent().dead_goblin("ArmorPeon")
	
	var random1 = randi_range(1,50)
	if random1 == 1:
		var card_drop = load("res://card_pickup.tscn").instantiate()
		card_drop.position = global_position
		get_parent().get_parent().find_child("PowerUps").call_deferred("add_child",card_drop)
	elif random1 <= 5:
		var random2 = randi_range(1,2)
		if random2 == 1:
			var powerup = load("res://PowerUps/multi_ball.tscn").instantiate()
			powerup.position = global_position
			get_parent().get_parent().find_child("PowerUps").call_deferred("add_child",powerup)
		else:
			var powerup = load("res://PowerUps/one_up.tscn").instantiate()
			powerup.position = global_position
			get_parent().get_parent().find_child("PowerUps").call_deferred("add_child",powerup)

func wipe():
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.tween_callback(queue_free)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body in get_parent().get_parent().pinballs:
		#body.apply_central_force(-body.linear_velocity * 50)
		push_dir = (body.global_position-global_position).normalized()
		$Clang.play()
		$Yelp.play()
		die()



func _on_move_timer_timeout() -> void:
	if on_fire:
		stopped = false
		dir = Vector2.RIGHT.rotated(randf()*TAU)
		$AnimatedSprite2D.play("default")
		$MoveTimer.start(randf_range(0.5,1.5))
	elif stopped:
		stopped = false
		dir = Vector2.RIGHT.rotated(randf()*TAU)
		
		$AnimatedSprite2D.play("default")
	else:
		stopped = true
		x_dir_flip = false
		y_dir_flip = false
		$AnimatedSprite2D.stop()
	$MoveTimer.start(randf_range(1.0,7.0))


func _on_despawn_timeout() -> void:
	queue_free()


func ignite():
	$IgniteSFX.play()
	$FireTimer.start(randf_range(3.0,5.0))
	speed*=1.8
	on_fire = true
	$AnimatedSprite2D/IgniteSprite.visible = true
	_on_move_timer_timeout()


func _on_fire_timer_timeout() -> void:
	$AnimatedSprite2D/IgniteSprite.visible = false
	$AnimatedSprite2D.play("burn_death")
	$MoveTimer.stop()
	stopped = true
	get_parent().get_parent().enemy_count -= 1
	get_parent().get_parent().dead_goblin("ArmorPeon")
