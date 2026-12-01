extends CharacterBody2D

class_name BaseEnemy

signal enemy_die

@onready var anim: AnimationPlayer = $AnimationPlayer
#@onready var anim_tree: AnimationTree = $AnimationTree
@onready var hitbox: Area2D = $Hitbox
@onready var hurtbox: Area2D = $Hurtbox
@onready var body_col: CollisionShape2D = $BodyCollision
@onready var hitbox_col: CollisionPolygon2D = $Hitbox/HitboxCollision
@onready var hurtbox_col: CollisionShape2D = $Hurtbox/HurtboxCollision
@onready var health_bar: TextureProgressBar = $HealthBar
@onready var sound: AudioStreamPlayer2D = $Sound

var player_ref: Player
var hp: float
var points: int
var gravity_scale: float = 0.5
var player_pos_before_die: Vector2

# land
var was_on_floor: bool = true

func _ready() -> void:
	# if it is defeated earlier, free
	if GameData.is_enemy_defeated(get_path()):
		set_physics_process(false)  
		queue_free()
		return
	player_ref = get_tree().get_first_node_in_group(
		 Constants.PLAYER_BODY_GROUP
	)
	# setup the initial hp for enemy
	health_bar.hide()
	health_bar.init_setup(hp, hp)
	# check if this enemy is just exhibition in lobby

func _physics_process(_delta: float) -> void:
	check_land()

func check_land() -> void:
	if is_on_floor() and not was_on_floor:
		SoundManager.play_clip(sound, SoundManager.LAND_SOUND, -5.0, 1.2)
	was_on_floor = is_on_floor()

func to_obj_pos_dir(pos: Vector2) -> float:
	if global_position.x > pos.x:
		return 1.0
	else:
		return -1.0

func spawn_collectible():
	SignalManager.on_spawn_collectible.emit(global_position, to_obj_pos_dir(player_pos_before_die))

#region HealthPoint
func take_damage(amount: int, _pos: Vector2) -> void:
	# PARAM "pos": whoever hit the enemy, such as MindBlade or Player
	health_bar.show()
	hp -= amount
	health_bar.set_hp(hp)
	if hp <= 0:
		# spawn collectible in its own child
		enemy_die.emit()
	# slash effect is in child class
#endregion

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group(Constants.DANGER_GROUP):
		enemy_die.emit()
		
