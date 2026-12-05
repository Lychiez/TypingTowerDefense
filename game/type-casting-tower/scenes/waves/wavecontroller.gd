class_name waveController
extends Node

signal wave_cleared()
signal enemy_spawned(enemy: Enemy)

@export var current_player: Node2D
@export var spawn_point: Marker2D
@export var basic_enemy: PackedScene
@export var boss_enemy: PackedScene
@export var current_enemies: Node
@export var spawn_interval = 3.0
@onready var spawn_timer: Timer = $SpawnTimer

var enemy_speed_modifier := 1
var enemies_to_spawn := 0
var active_enemies := 0
var wave := 0

func start_wave(count: int) -> void:
	enemies_to_spawn = count
	spawn_timer.wait_time = spawn_interval
	spawn_timer.start()
	wave += 1
	pass

func _on_spawn_timer_timeout() -> void:
	if enemies_to_spawn <= 0:
		spawn_timer.stop()
		return
	enemies_to_spawn -= 1
	spawn_enemy("basic")
	
func _on_enemy_defeated() -> void:
	active_enemies -= 1
	check_completed_wave()

func spawn_enemy(enemyType: String) -> void:
	if enemyType != "basic" and enemyType != "boss":
		print("Not a valid enemy type!")
		return
	var enemy = null
	match enemyType:
		"basic":
			enemy = basic_enemy.instantiate()
			enemy.health = 20 + int(10 * wave)
			# damage is static, I don't really think 
			# scalable damage by wave is balanced nor fun.
			# difficulty will change through the speed of the enemy.
			enemy.damage = 10
			enemy.speed = 30 + int(5 * wave) - enemy_speed_modifier
			enemy.set_word()
	if spawn_point != null and enemy != null:
		# set the enemies position to the spawn point position before 
		# it enters the scene tree
		enemy.global_position = spawn_point.global_position
	active_enemies += 1
	current_enemies.add_child(enemy)
	enemy_spawned.emit(enemy)
	# line sets the opacity of the spawning enemies to come in as darkened
	# if there is already a word being typed
	if current_player.currEnemy != null:
		enemy.set_word_state(false)

func _update_enemy_label_positions() -> void:
	var queue_index := 0
	for child in current_enemies.get_children():
		var enemy := child as Enemy
		if enemy == null or enemy.is_queued_for_deletion():
			continue
		enemy.set_queue_position(queue_index)
		queue_index += 1

# used by gameplay.gd to signal if a wave has been cleared.
func check_completed_wave() -> void:
	if active_enemies <= 0 and enemies_to_spawn <= 0:
		print("wave signal was emitted!")
		wave_cleared.emit()
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	current_player.enemy_defeated.connect(_on_enemy_defeated)
	current_enemies.child_order_changed.connect(_update_enemy_label_positions, CONNECT_DEFERRED)
	_update_enemy_label_positions()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
