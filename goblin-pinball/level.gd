extends Node2D


var pinballs = []

var blinsball_cards = [
	#[card, acquired]
	["Fusion Douglas", "res://Cards/FusionDouglasCard.tscn", true],
	["Skip Bogus", "res://Cards/SkipBogusCard.tscn", false],
	["May Power", "res://Cards/MayPowerCard.tscn", false],
	["Twitch Trembles", "res://Cards/TwitchTremblesCard.tscn", false],
	["Pillow Fort", "res://Cards/PillowFortCard.tscn", false],
	["Luck Hamnenman", "res://Cards/LuckHamnenmanCard.tscn", false],
	["Blip Gnarly", "res://Cards/BlipGnarlyCard.tscn", false],
	["Boom Batty", "res://Cards/BoomBattyCard.tscn", false],
	["Alex Oven-Kitchen", "res://Cards/AlexOvenKitchenCard.tscn", false]
]


@onready var pinball_y_location = 0

var wave = 0

var wiping_screen = false
var wipe_point = 0

var ball_in_launcher = true

var enemy_count = 0
var game_started = false

var balls_left = 2

var GameOver = false

var bumper_strength = 1500.0


@onready var peon = preload("res://Goblins/peon.tscn")
@onready var armor_peon = preload("res://Goblins/ArmorPeon.tscn")
@onready var boom_peon = preload("res://Goblins/BoomPeon.tscn")
@onready var runt = preload("res://Goblins/Runt.tscn")


@onready var dead_peon_sprite = preload("res://Untitled_Artwork 47 copy 2.png")
@onready var dead_armor_sprite = preload("res://Untitled_Artwork 48.png")
@onready var dead_boom_sprite = preload("res://Untitled_Artwork 46 copy 6.png")

@onready var dead_runt_sprite = preload("res://Untitled_Artwork 46 copy 6.png")


@onready var waves = [
	
	[
	#[nodepath,position]
	[armor_peon,Vector2(390,425)],
	[armor_peon,Vector2(670,425)],
	[peon,Vector2(300,240)],
	[peon,Vector2(530,240)],
	[peon,Vector2(760,240)]
	],
	
	[
	[peon,Vector2(390,450)],
	[peon,Vector2(670,450)],
	[peon,Vector2(250,240)],
	[boom_peon,Vector2(515,240)],
	[peon,Vector2(810,240)]
	],
	
	[
	[peon,Vector2(332,240)],
	[peon,Vector2(716,240)],
	[peon,Vector2(332,450)],
	[peon,Vector2(716,450)],
	[peon,Vector2(535,337)]
	],
	
	[
	[boom_peon,Vector2(535,240)],
	[peon,Vector2(535,450)],
	[armor_peon,Vector2(332,450)],
	[armor_peon,Vector2(716,450)]
	],
	
	[
	[armor_peon,Vector2(332,240)],
	[armor_peon,Vector2(716,240)],
	[armor_peon,Vector2(332,450)],
	[armor_peon,Vector2(716,450)],
	[armor_peon,Vector2(535,337)]
	],
	
	[
	[boom_peon,Vector2(535,395)],
	[peon,Vector2(535,535)],
	[peon,Vector2(535,240)],
	[peon,Vector2(385,295)],
	[peon,Vector2(700,295)],
	[peon,Vector2(385,450)],
	[peon,Vector2(700,450)]
	],
	
	[
	[boom_peon,Vector2(535,450)],
	[boom_peon,Vector2(332,337)],
	[boom_peon,Vector2(716,337)]
	],
]


var current_card

func _ready() -> void:
	load_game()


func _process(delta: float) -> void:
	if pinballs.size() != 0:
		pinball_y_location = pinballs[0].global_position.y + 45
	if ball_in_launcher:
		$LaunchDetect.monitoring = true
		$LaunchBlock.rotation_degrees = -90
		$LaunchBlock2.rotation_degrees = -90
		$LaunchBlock3.rotation_degrees = 90
		$FlickBlock.rotation_degrees = 55
	
	

	else:
		$LaunchDetect.monitoring = false
	if enemy_count <= 1 and game_started:
		wave += 1
		spawn_wave()
	
	#if Input.is_action_just_pressed("esc"):
		#if game_started:
			#if $UI/MenuOverlay.visible:
				#$UI/MenuOverlay.set_deferred("visible",false)
			#else:
				#$UI/MenuOverlay.set_deferred("visible",true)
	
	if Input.is_action_pressed("Lshift") and Input.is_action_pressed("Rshift") and game_started:
		if $wipe.is_stopped():
			$wipe.start(1.0)
	elif !$wipe.is_stopped():
		$wipe.stop()
	if wiping_screen:
		wipe_screen(delta)

func _on_timer_timeout() -> void:
	$LaunchBlock.position.y = 1110
	$LaunchBlock2.position.y = 1110
	$LaunchBlock.rotation_degrees = 78
	$LaunchBlock2.rotation_degrees = -258


func _on_launch_detect_body_entered(body: Node2D) -> void:
	if body in pinballs:
		ball_in_launcher = false
		$LaunchBlock.position.y = 1018
		$LaunchBlock.rotation_degrees = -46
		$LaunchBlock2.position.y = 1018
		$LaunchBlock2.rotation_degrees = -134
		$LaunchBlock3.rotation_degrees = -48
		#$CenterRiser.position.y = 1047
		$LaunchBlock/Timer.start()
		$FlickBlock/FlickBlockTimer.start()
		#$CenterRiser/RiserTimer.start()


func _on_Lbumper_body_entered(body: Node2D) -> void:
	if body in pinballs:
		
		var push_dir = Vector2(0, 1).rotated($LBumper/CollisionShape2D.global_rotation).normalized()
		var incoming_velocity_component: float = body.linear_velocity.dot(push_dir)
		
		if incoming_velocity_component < 0:
			body.linear_velocity -= push_dir * incoming_velocity_component
		
		#var upward_bias = 0.5
		#push_dir = (push_dir + Vector2.UP * upward_bias).normalized()
		
		body.apply_central_impulse(push_dir * bumper_strength)
		
		$LBumper/AudioStreamPlayer2D.play()
		
		$LBumper/BumpSprite.visible = true
		await get_tree().create_timer(0.1).timeout
		$LBumper/BumpSprite.visible = false
		
		#<ROUND> POP BUMPER CODE
		#var bounce_strength = 7000.0
		#var push_dir = (body.global_position-global_position).normalized()
		#body.apply_central_impulse(push_dir*bounce_strength)


func _on_Rbumper_body_entered(body: Node2D) -> void:
	if body in pinballs:
		
		var push_dir = Vector2(0, 1).rotated($RBumper/CollisionShape2D.global_rotation).normalized()
		var incoming_velocity_component: float = body.linear_velocity.dot(push_dir)
		
		if incoming_velocity_component < 0:
			body.linear_velocity -= push_dir * incoming_velocity_component
		
		#var upward_bias = 0.5
		#push_dir = (push_dir + Vector2.UP * upward_bias).normalized()
		
		body.apply_central_impulse(push_dir * bumper_strength)
		
		$RBumper/AudioStreamPlayer2D.play()
		
		$RBumper/BumpSprite.visible = true
		await get_tree().create_timer(0.1).timeout
		$RBumper/BumpSprite.visible = false


func _on_flick_block_timer_timeout() -> void:
	$FlickBlock.rotation_degrees = 90

func spring_compression(amount: float) -> void:
	$Spring.add_theme_constant_override(
		"separation",
		roundi(lerpf(-117, -200, clampf(amount, 0.0, 1.0)))
	)

func add_ball():
	for ball in $UI/BallsLeft.get_children():
		if !ball.visible:
			ball.visible = true
			break
	balls_left += 1

func new_ball():
	if balls_left >= 1:
		for ball in $UI/BallsLeft.get_children():
			if ball.visible:
				ball.visible = false
				break
		var ball = load("res://pinball.tscn").instantiate()
		ball.global_position = Vector2(1035,1354)
		ball_in_launcher = true
		add_child(ball)
		balls_left -= 1
	else:
		game_over()

func game_over():
	$GameMusic.stop()
	$MenuMusic.play()
	var game_over_card = load("res://GameOver_card.png")
	$UI/MenuOverlay/TextureRect.texture = game_over_card
	$UI/MenuOverlay.visible = true
#	$UI/PointerHand.visible = true
	#$UI/PointerHand.position.y = 646
	game_started = false
	GameOver = true
	save_game()

func _on_riser_timer_timeout() -> void:
	$CenterRiser.position.y = 1847


func wipe_screen(delta):
	if wipe_point <= get_viewport_rect().size.x:
		wipe_point += 200*delta
		$Wiper.position.x = wipe_point
		for enemy in $Enemies.get_children():
			if wipe_point >= enemy.global_position.x:
				if enemy.dead:
					enemy.wipe()
	else:
		wipe_point = 0
		$Wiper.position.x = wipe_point - $Wiper.size.x
		wiping_screen = false

func spawn_wave():
	var wave_spawns = []
	if wave == 1:
		wave_spawns = [
			#[nodepath,position]
			[peon,Vector2(535,490)],
			[peon,Vector2(380,300)],
			[peon,Vector2(690,300)]
		]
	else:
		wave_spawns = waves.pick_random()
	enemy_count += wave_spawns.size()
	
	for enemy in wave_spawns:
		var enemy_spawn = enemy[0].instantiate()
		enemy_spawn.spawn_position = enemy[1]
		enemy_spawn.position = enemy[1]
		enemy_spawn.position.y = -enemy[1].y/2
		$Enemies.add_child(enemy_spawn)
	

func dead_goblin(gob_type):
	var gob_sprite = TextureRect.new()
	if gob_type == "Peon":
		gob_sprite.texture = dead_peon_sprite
		$UI/VBoxContainer/GoblinCorpses.add_child(gob_sprite)
	if gob_type == "ArmorPeon":
		gob_sprite.texture = dead_armor_sprite
		$UI/VBoxContainer/ArmorGoblinCorpses.add_child(gob_sprite)
	if gob_type == "BoomPeon":
		gob_sprite.texture = dead_boom_sprite
		$UI/VBoxContainer/BoomGoblinCorpses.add_child(gob_sprite)
	if gob_type == "Runt":
		gob_sprite.texture = dead_runt_sprite
		$UI/VBoxContainer/RuntCorpses.add_child(gob_sprite)

func card_overlay(front,back):
	current_card = [load(front),load(back)]
	$UI/CardOverlay/TextureRect.texture = current_card[0]
	$UI/CardOverlay.visible = true
	$UI/CardBackButton.visible = false
	#$UI/CardMenu.visible = false

func _on_wipe_timeout() -> void:
	if !wiping_screen:
		wipe_point = 0
		wiping_screen = true


func _on_play_button_pressed() -> void:
	if GameOver:
		for enemy in $Enemies.get_children():
			enemy.queue_free()
		for powerup in $PowerUps.get_children():
			powerup.queue_free()
		for sprite in $UI/VBoxContainer/ArmorGoblinCorpses.get_children():
			sprite.queue_free()
		for sprite in $UI/VBoxContainer/BoomGoblinCorpses.get_children():
			sprite.queue_free()
		for sprite in $UI/VBoxContainer/GoblinCorpses.get_children():
			sprite.queue_free()
		wave = 0
		enemy_count = 0
		var new_balls = 3
		for ball in new_balls:
			add_ball()
		new_ball()
	$UI/MenuOverlay.visible = false
	#$UI/PointerHand.visible = false
	game_started = true
	GameOver = false
	$MenuMusic.stop()
	$GameMusic.play()
	#spawn_wave()


func pickup_card():
	var picked_card
	blinsball_cards.shuffle()
	for card in blinsball_cards:
		if !card[2]:
			picked_card = load(card[1]).instantiate()
			$UI/PickUpLabel.text = card[0]+"\ncard acquired"
			card[2] = true
			break
	$UI/CardMenu/ScrollContainer/Cards.add_child(picked_card)
	$UI/PickUpLabel.visible = true
	$UI/PickUpLabel/Timer.start()

func _on_cards_button_pressed() -> void:
	$UI/MenuOverlay.visible = false
	$UI/CardMenu.visible = true
	$UI/CardBackButton.visible = true
	


func _on_card_back_button_pressed() -> void:
	$UI/MenuOverlay.visible = true
	$UI/CardMenu.visible = false
	$UI/CardBackButton.visible = false

#func _unhandled_input(event: InputEvent) -> void:
	#if event is InputEventMouseButton:
		#if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			#if $UI/CardOverlay.visible == true:
				#$UI/CardOverlay.visible = false


func _on_CardOverlay_flip_button_pressed() -> void:
	if $UI/CardOverlay/TextureRect.texture == current_card[0]:
		$UI/CardOverlay/TextureRect.texture = current_card[1]
	elif $UI/CardOverlay/TextureRect.texture == current_card[1]:
		$UI/CardOverlay/TextureRect.texture = current_card[0]

func _on_CardOverlay_back_button_pressed() -> void:
	$UI/CardOverlay.visible = false
	$UI/CardBackButton.visible = true
	#$UI/CardMenu.visible = true


func _on_PickupLabel_timer_timeout() -> void:
	$UI/PickUpLabel.visible = false

func save_game():
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	save_file.store_string(JSON.stringify(blinsball_cards))
	save_file.close()

func load_game():
	if not FileAccess.file_exists("user://savegame.save"):
		return
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	blinsball_cards = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	
	for card in blinsball_cards:
		if card[2]:
			print(card)
			var picked_card = load(card[1]).instantiate()
			$UI/CardMenu/ScrollContainer/Cards.add_child(picked_card)


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_touch_screen_button_pressed() -> void:
	Input.action_press("Lshift")


func _on_touch_screen_button_released() -> void:
	Input.action_release("Lshift")


func _on_touch_screen_button_2_pressed() -> void:
	Input.action_press("Rshift")


func _on_touch_screen_button_2_released() -> void:
	Input.action_release("Rshift")
