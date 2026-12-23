extends Scene

@onready var checkpoint: Checkpoint = $Checkpoint

func _ready() -> void:
	super()
	# level scene selection condition
	player_ref.set_process_unhandled_input(true)
	SignalManager.on_player_put_checkpoint.connect(move_checkpoint)

func fade_in() -> void:
	super()
	move_checkpoint()

func move_checkpoint() -> void:
	checkpoint.global_position = GameData.get_checkpoint_pos()
