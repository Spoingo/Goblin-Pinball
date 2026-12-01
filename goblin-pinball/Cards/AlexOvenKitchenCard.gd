extends TextureRect

var card_front = "res://Assets/CardTextures/AlexOvenKitchen_Front.png"
var card_back = "res://Assets/CardTextures/AlexOvenKitchen_Back.png"


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			get_parent().get_parent().get_parent().get_parent().get_parent().card_overlay(card_front,card_back)
			#put own front and back testures into card overlay and make card verlay visible
