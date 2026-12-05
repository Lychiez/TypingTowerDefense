class_name Player
extends Node

signal streak_changed(new_streak)
signal target_selected(locked_target: bool)
signal enemy_defeated()
@export var damage := 10
@export var input: String = ""
@export var score: int = 0
@export var session: int = 0
@export var keyModifier: int = 1

# player sprite
@onready var player = $"AnimatedSprite2D"

# fireball animated sprite
@onready var fireball = $"fireball attack"

var streak = 0
var currEnemy: Enemy = null

# Handles keyboard input
func _unhandled_input(event: InputEvent) -> void:
	var typedChar = ''
	if event is InputEventKey and event.pressed:
		if not is_instance_valid(currEnemy) or currEnemy.is_queued_for_deletion():
			currEnemy = null
			input = ""
		if event.keycode == KEY_BACKSPACE:
			print("backspace pressed")
			if not input.is_empty():
				input = input.left(-1)
				currEnemy.checkAcc(input)
			if input.is_empty():
				currEnemy = null
				clear_word_states()
			return
		elif event.keycode == KEY_ENTER:
			if currEnemy == null:
				return
			if input == currEnemy.currWord:
				print("Word is correct!")
				streak += 1
				streak_changed.emit(streak)
				dealDamage(currEnemy)
			else:
				streak = 0
				streak_changed.emit(streak)
			input = ""
			currEnemy.checkAcc(input)
			clear_word_states()
			currEnemy = null
			return
		typedChar = char(event.unicode)
		if currEnemy == null:
			grabEnemy(typedChar)
		if currEnemy != null:
			input += typedChar
			currEnemy.checkAcc(input)
		get_viewport().set_input_as_handled()

# Restore the normal draw order after clearing the selected word.
func clear_word_states() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	for node in enemies:
		var enemy = node as Enemy
		enemy.set_word_state(false)
		
# Used to grab enemy for dedicated input
# When typing a word should only be able to type that one word
# Unless you backspace fully and input becomes "" again.
func grabEnemy(currentChar: String) -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var best_enemy = null
	for node in enemies:
		var enemy = node as Enemy
		if enemy and enemy.health > 0 and not enemy.is_queued_for_deletion() and enemy.currWord.begins_with(currentChar):
			if best_enemy == null:
				best_enemy = enemy
				continue
			if (best_enemy == null or enemy.global_position.x < best_enemy.global_position.x):
				best_enemy = enemy
			continue
		else:
			enemy.set_word_state(false)
	if best_enemy != null:
		currEnemy = best_enemy
		currEnemy.set_word_state(true)
		target_selected.emit(true)

func dealDamage(currEnemy: Enemy) -> void:
	# play attack animations
	player.play("wizard attack")
	fireball.visible = true
	fireball.global_position = currEnemy.Sprite.global_position
	fireball.play("fireball explosion")
	if (currEnemy.health > 0):
		currEnemy.health -= damage
		currEnemy.currWord = WordClass.wordsList.pick_random()
	if (currEnemy.health <= 0):
		currEnemy.destroy()
		PlayerData.profile.add_keys(keyModifier)
		print("+%d key" % keyModifier)
		enemy_defeated.emit()
	# player.play("wizard standing")
func incrementSession()->void:
	session += 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.play("wizard standing")
	fireball.visible = false
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_animated_sprite_2d_animation_finished() -> void:
	player.play("wizard standing")
	pass # Replace with function body.
