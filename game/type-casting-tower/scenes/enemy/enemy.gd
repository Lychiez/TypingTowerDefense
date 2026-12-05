class_name Enemy
extends Node2D
signal enemyDeath(deathPos: Vector2i, enemyDamage: int)

#a constant to ensure no overlapping texts
const LABEL_LIFT := 52.0

# Export enemy stats
@export var health = 100
@export var damage = 10
@export var speed = 10
# currWord set to "" for empty string, will be set when enemy spawns through spawn() func.
@export var currWord = ""
@onready var enemyText: RichTextLabel = $EnemyText
@onready var Sprite: AnimatedSprite2D = $Enemy
@onready var _label_base_y := enemyText.position.y

# Position is global to the scene/node in godot, so no need for position variable. 

# used by waveController to set the word for the enemy
func set_word() -> void:
	currWord = WordClass.wordsList.pick_random()

func set_queue_position(queue_index: int) -> void:
	var lift := LABEL_LIFT if queue_index % 2 == 1 else 0.0
	enemyText.position.y = _label_base_y - lift

# used by player to set opacity and layering of enemies to make it easy to see
# which word is being typed.
func set_word_state(is_target: bool) -> void:
	if is_target == true:
		enemyText.modulate.a = 1.0
		enemyText.z_index = 10
	else:
		enemyText.modulate.a = 0.5
		enemyText.z_index = 1

func clear_word_states() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	for node in enemies:
		var enemy = node as Enemy
		enemy.set_word_state(false)

# Used to check accuracy, ie. change coloring of letters.
# For prototype, likely won't need to include it
# but this function will likely be updated to add checks
# and updates for accuracy.
func checkAcc(input: String) -> void:
	enemyText.clear()
	if input.is_empty():
		enemyText.add_text(currWord)
		return

	for i in range(currWord.length()):
		var letter_color := Color.WHITE
		if i < input.length():
			if input[i] == currWord[i]:
				letter_color = Color.DARK_GREEN
			else:
				letter_color = Color.RED
		enemyText.push_color(letter_color)
		enemyText.add_text(currWord[i])
		enemyText.pop()

func destroy() -> void:
	if health <= 0:
		visible = false
		print("+1 key")
		enemyDeath.emit(global_position, damage)
		queue_free()
		print("signal emitted!")
		currWord = ""
		set_process(false)

func attack() -> void:
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# The rich text label should be set when the enemy enters the scene tree
	# To avoid null errors, from accessing it before its been instantiated.
	enemyText.text = currWord
	Sprite.play("default")

# _process will mainly be used for loading and for animating the sprites frames.
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x -= speed * delta
