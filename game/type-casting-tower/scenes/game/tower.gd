extends Sprite2D
signal destroyed
signal receiveEnemyAttack

#30 health for testing
var health = 100
@export var three_lives := Rect2(134, 2, 345, 867)
@export var two_lives := Rect2(507, 5, 345, 867)
@export var one_lives := Rect2(887, 31, 345, 867)
@export var no_lives := Rect2(1274, 42, 345, 867)
@export var player: Node2D
@export var one_life_player_offset := Vector2(35, -30)
@export var no_lives_player_offset := Vector2(-20, 200)

var _player_start_position := Vector2.ZERO

func _ready() -> void:
	if is_instance_valid(player):
		_player_start_position = player.position
	updateAppearance()

func updateAppearance() -> void:
	region_enabled = true
	var player_offset := Vector2.ZERO
	if health >= 75:
		region_rect = three_lives
	elif health >= 50:
		region_rect = two_lives
	elif health >= 25:
		region_rect = one_lives
		player_offset = one_life_player_offset
	else:
		region_rect = no_lives
		player_offset = no_lives_player_offset
	if is_instance_valid(player):
		player.position = _player_start_position + player_offset

func getHealth() -> int:
	return health

func decrementHealth(damage: int) -> void:
	if health <= 0 or damage <= 0:
		return
	health = maxi(health - damage, 0)
	updateAppearance()
	if health == 0:
		destroyed.emit()

func _on_tower_2_body_entered(body: Node2D) -> void:
	var enemy := body as Enemy
	if health <= 0 or not enemy or not enemy.is_in_group("enemies") or enemy.is_queued_for_deletion():
		return
	var enemySprite := enemy.Sprite
	if enemySprite.animation == &"attack":
		return
	enemy.set_process(false)
	enemySprite.animation_finished.connect(_on_enemy_attack_finished.bind(enemy), CONNECT_ONE_SHOT)
	enemySprite.play(&"attack")
	

func _on_enemy_attack_finished(enemy: Enemy) -> void:
	if enemy.is_queued_for_deletion() or enemy.health <= 0:
		return
	enemy.queue_free()
	decrementHealth(enemy.damage)
	receiveEnemyAttack.emit()
