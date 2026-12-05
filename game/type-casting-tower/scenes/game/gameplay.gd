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
			if item.equipped and is_instance_valid(item.itemSprite):
				var hat := item.itemSprite.duplicate() as Sprite2D
				hat.position = player.position
				hat.z_index = 0
				match item.itemName:
					"TopHat":
						hat.position.y = player.position.y - 41
						hat.position.x = player.position.x - 7
						hat.rotation_degrees -= 10
						hat.scale = Vector2(0.35, 0.35)
						print("item equipped is tophat")
					"ShadesHat":
						hat.flip_h = true
						hat.position.y = player.position.y - 18
						hat.position.x = player.position.x - 2
						hat.scale = Vector2(0.4, 0.4)
						print("item equipped is santa hat")
					"CrownHat":
						hat.flip_h = true
						hat.position.y = player.position.y - 36
						hat.position.x = player.position.x - 5
						hat.rotation_degrees -= 10
						hat.scale = Vector2(0.45, 0.45)
						print("item equipped is santa hat")
				hat.name = "hatNode"
				add_child(hat)
	waveController.enemy_spawned.connect(_on_enemy_spawned)
	waveController.wave_cleared.connect(_on_wave_cleared)
	player.streak_changed.connect(_on_streak_changed)
	tower.destroyed.connect(_on_tower_destroyed)
	waveController.start_wave(2);

func _on_enemy_spawned(enemyNode: Enemy) -> void:
	enemyNode.enemyDeath.connect(_on_enemy_death)

func _on_wave_cleared() -> void:
	_finish_session()

func _on_enemy_death(deathPosition: Vector2i, enemyDamage: int) -> void:
	if (enemyDamage > 10):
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
	player.visible = false
	var hat = get_tree().current_scene.find_child("hatNode", true, false)
	hat.visible = false
	_finish_session()


func _finish_session() -> void:
	if sessionEnded:
		return
	sessionEnded = true
	player.set_process_unhandled_input(false)
	for enemyNode in get_tree().get_nodes_in_group("enemies"):
		if not enemyNode.is_queued_for_deletion():
			enemyNode.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	var final_score := score + streak
	finalStreak.text = "Final Score:\n%d" % final_score
	var save_error := ScoreManager.saveScore(final_score)
	if save_error != OK:
		push_warning("Could not save high score: %s" % error_string(save_error))
	gameOverBox.show()


func _on_play_again_pressed() -> void:
	var reload_error := get_tree().reload_current_scene()
	if reload_error != OK:
		push_warning("Could not restart the game: %s" % error_string(reload_error))
