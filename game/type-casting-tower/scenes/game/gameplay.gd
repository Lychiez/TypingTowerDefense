extends Node

const POPUP_TEXTURE := preload("res://assets/Input Prompts Pixel - Kenny/Tiles/tile_0470.png")
const KEY_DROP_BONUS := 2

@export var tower: Node
@export var player: Node
@export var waveController: waveController

var sessionEnded := false
var streak := 0
var score := 0
const listOfBuffs := ["Upgrade Damage", "Upgrade Health", "Slow Down The Monsters", "Increase Key Drops"]
var currBuffs := [null, null, null]
var _equipped_hat: Sprite2D

@onready var buffOverlay: PanelContainer = $"Buffs Screen"
@onready var buffs: Array[Button] = [
	$"Buffs Screen/MarginContainer/VBoxContainer/ButtonMargins/Buffs/Buff1",
	$"Buffs Screen/MarginContainer/VBoxContainer/ButtonMargins/Buffs/Buff2",
	$"Buffs Screen/MarginContainer/VBoxContainer/ButtonMargins/Buffs/Buff3",
]
@onready var stats_label: Label = $StatsRow/Stats
@onready var enemy_stats_label: Label = $"StatsRow/Enemy Stats"
@onready var gameOverBox: MarginContainer = $MarginContainer
@onready var finalStreak: Label = $"MarginContainer/Game Over Box/Score Display"


func _ready() -> void:
	PlayerData.profile.equipped_changed.connect(_update_equipped_hat)
	_update_equipped_hat(PlayerData.profile.equipped)
	# Hide the buffOverlay
	buffOverlay.hide()
	for i in range(buffs.size()):
		buffs[i].pressed.connect(on_buff_selected.bind(i))
	waveController.enemy_spawned.connect(_on_enemy_spawned)
	waveController.wave_cleared.connect(_on_wave_cleared)
	waveController.enemy_stats_changed.connect(_update_enemy_stats_label)
	player.streak_changed.connect(_on_streak_changed)
	player.enemy_defeated.connect(_update_stats_label)
	tower.destroyed.connect(_on_tower_destroyed)
	tower.receiveEnemyAttack.connect(_on_enemy_hit)
	_update_stats_label()
	waveController.start_wave(2);

func _update_equipped_hat(item: Item) -> void:
	if _equipped_hat != null:
		player.remove_child(_equipped_hat)
		_equipped_hat.queue_free()
		_equipped_hat = null
	if item == null:
		return

	var hat := Sprite2D.new()
	hat.texture = item.texture
	hat.position = player.position
	match item.itemName:
		"TopHat":
			hat.position += Vector2(-7, -41)
			hat.rotation_degrees = -10
			hat.scale = Vector2(0.35, 0.35)
		"ShadesHat":
			hat.flip_h = true
			hat.position += Vector2(-2, -18)
			hat.scale = Vector2(0.4, 0.4)
		"CrownHat":
			hat.flip_h = true
			hat.position += Vector2(-5, -36)
			hat.rotation_degrees = -10
			hat.scale = Vector2(0.45, 0.45)
	hat.name = "hatNode"
	add_child(hat)
	hat.reparent(player)
	_equipped_hat = hat

func _on_enemy_spawned(enemyNode: Enemy) -> void:
	enemyNode.enemyDeath.connect(_on_enemy_death)

func _on_wave_cleared() -> void:
	choose_buffs()

func choose_buffs() -> void:
	buffOverlay.show()
	get_tree().paused
	var stat_upgrade := _stat_upgrade_amount()
	var BuffsToLink = 2
	var prevBuff = 0
	while (BuffsToLink >= 0):
		var buff = randi_range(0, 3)
		while (currBuffs.has(listOfBuffs[buff])):
			buff = randi_range(0, 3)
		match buff:
			0:
				buffs[BuffsToLink].text = "Upgrade damage by %d" % stat_upgrade
				currBuffs[BuffsToLink] = listOfBuffs[0]
			1:
				buffs[BuffsToLink].text = "Upgrade Tower Health by %d" % stat_upgrade
				currBuffs[BuffsToLink] = listOfBuffs[1]
			2:
				buffs[BuffsToLink].text = "Slow The Enemies Down!"
				currBuffs[BuffsToLink] = listOfBuffs[2]
			3:
				buffs[BuffsToLink].text = "Increase Key Drops by %d" % KEY_DROP_BONUS
				currBuffs[BuffsToLink] = listOfBuffs[3]
		BuffsToLink -= 1
		prevBuff = buff

func on_buff_selected(choice: int) -> void:
	apply_buffs(currBuffs[choice])
	buffOverlay.hide()
	get_tree().paused = false
	waveController.start_wave(2 + (waveController.wave + 1))

func _stat_upgrade_amount() -> int:
	return 2 + waveController.wave

func apply_buffs(buffChoice: String) -> void:
	match buffChoice:
		listOfBuffs[0]:
			player.damage += _stat_upgrade_amount()
		listOfBuffs[1]:
			tower.health += _stat_upgrade_amount()
			tower.updateAppearance()
		listOfBuffs[2]:
			waveController.enemy_speed_modifier *= 0.85
		listOfBuffs[3]:
			player.keyModifier += KEY_DROP_BONUS
	_update_stats_label()

func _on_enemy_hit() -> void:
	_update_stats_label()
	waveController.active_enemies -= 1
	waveController.check_completed_wave()

func _on_enemy_death(deathPosition: Vector2i, enemyDamage: int) -> void:
	if (enemyDamage > 10):
		score += 5 + streak
	else:
		score += 1 + streak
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
	_update_stats_label()

func _update_stats_label() -> void:
	stats_label.text = "Player\nStreak: %d\nHealth: %d\nDamage: %d\nKeys: %d" % [
		streak, tower.health, player.damage, PlayerData.profile.keys
	]

func _update_enemy_stats_label() -> void:
	var stats := waveController.get_basic_enemy_stats()
	enemy_stats_label.text = "Enemy\nWave Number: %d\nSpeed: %d\nDamage: %d\nTotal Health: %d" % [
		waveController.wave, stats["speed"], stats["damage"], stats["health"]
	]

func _on_tower_destroyed() -> void:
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
	var save_error: Error = ScoreManager.saveScore(final_score)
	if save_error != OK:
		push_warning("Could not save high score: %s" % error_string(save_error))
	gameOverBox.show()


func _on_play_again_pressed() -> void:
	var reload_error := get_tree().reload_current_scene()
	if reload_error != OK:
		push_warning("Could not restart the game: %s" % error_string(reload_error))
