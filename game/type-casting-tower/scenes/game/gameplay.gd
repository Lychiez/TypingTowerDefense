extends Node

const POPUP_TEXTURE := preload("res://assets/Input Prompts Pixel - Kenny/Tiles/tile_0470.png")

@export var tower: Node
@export var player: Node
@export var waveController: waveController

var sessionEnded := false
var streak := 0
var score := 0

@onready var playerData = preload("res://scenes/player/playerData.tres")
@onready var streakBox: Label = $Streak
@onready var gameOverBox: MarginContainer = $MarginContainer
@onready var finalStreak: Label = $"MarginContainer/Game Over Box/Score Display"


func _ready() -> void:
	if playerData.boughtItems != null:
		for item in playerData.boughtItems.values():
			if item.equipped == true:
				item.itemSprite.position = player.position
				item.itemSprite.position.y -= 50
				item.itemSprite.scale = Vector2(2, 2)
				add_child(item.itemSprite)
	waveController.enemy_spawned.connect(_on_enemy_spawned)
	waveController.wave_cleared.connect(_on_wave_cleared)
	player.streak_changed.connect(_on_streak_changed)
	tower.destroyed.connect(_on_tower_destroyed)
	waveController.start_wave(2);

func _on_enemy_spawned(enemyNode: Enemy) -> void:
	enemyNode.enemyDeath.connect(_on_enemy_death)

#Saving Score for now temporarily after one completed wave.
func _on_wave_cleared() -> void:
	sessionEnded = true
	player.set_process_unhandled_input(false)
	for enemyNode in get_tree().get_nodes_in_group("enemies"):
		if not enemyNode.is_queued_for_deletion():
			enemyNode.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	finalStreak.text = "Final Score:\n%d" % (score + streak)
	ScoreManager.saveScore(score + streak)
	gameOverBox.show()
	pass

func _on_enemy_death(deathPosition: Vector2i, enemyDamage: int) -> void:
	if (enemyDamage >= 10):
		score += 5
	else:
		score += 1
	var popup := Sprite2D.new()
	popup.texture = POPUP_TEXTURE
	popup.scale = Vector2(3, 3)
	add_child(popup)
	popup.global_position = Vector2(deathPosition) - Vector2(0, 20)
	var tween := create_tween()
	tween.tween_property(popup, "modulate:a", 0.0, 1.5)
	tween.tween_callback(popup.queue_free)

func _on_streak_changed(newStreak: int) -> void:
	streak = newStreak
	streakBox.text = "Streak: %d" % streak

func _on_tower_destroyed() -> void:
	if sessionEnded:
		return
	sessionEnded = true
	player.set_process_unhandled_input(false)
	for enemyNode in get_tree().get_nodes_in_group("enemies"):
		if not enemyNode.is_queued_for_deletion():
			enemyNode.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	finalStreak.text = "Final Score:\n%d" % (score + streak)
	ScoreManager.saveScore(score + streak)
	gameOverBox.show()
