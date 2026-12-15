extends Area2D

const MIN_DISTANCE_TO_PLAYER: float = 175.0

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var light: PointLight2D = $Light
@onready var sound: AudioStreamPlayer2D = $Sound

var player_ref: Player
var is_player_near: bool = false
var error_message: String = "player too far from crafting spot"

func _ready() -> void:
	player_ref = get_tree().get_first_node_in_group(Constants.PLAYER_BODY_GROUP)
	canvas_layer.hide()

func _on_clickzone_mouse_entered() -> void:
	light.texture_scale = 0.14
	light.energy = 3.0

func _on_clickzone_mouse_exited() -> void:
	light.texture_scale = 0.1
	light.energy = 2.0

func _on_clickzone_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	# if clicked by left_mouse
	if event is InputEventMouseButton \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		if is_player_near:
			canvas_layer.show()
			light.show()
			SoundManager.play_clip(sound, SoundManager.OPEN_CRAFTING_MENU_SOUND, 2.0, 1.0)
		else:
			# hide the menu if player is too far
			canvas_layer.hide()
			# instantiate prompt "too far" from crafting spot
			SignalManager.on_error_message.emit(error_message)
			

func _on_body_entered(_body: Node2D) -> void:
	is_player_near = true

func _on_body_exited(_body: Node2D) -> void:
	is_player_near = false
	canvas_layer.hide()

# if player click the panel, hide the Crafting Menu
func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		canvas_layer.hide()
