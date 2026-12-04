class_name Player
extends Node

signal streak_changed(new_streak)
@export var health = 100
@export var input: String = ""
@export var playerData = preload("res://scenes/player/playerData.tres")
@export var score: int = 0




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
			return
		elif event.keycode == KEY_ENTER:
			if currEnemy == null:
				return
			if input == currEnemy.currWord:
				print("Word is correct!")
				dealDamage(currEnemy)
				streak += 1
				streak_changed.emit(streak)
			else:
				streak = 0
				streak_changed.emit(streak)
			input = ""
			if currEnemy.health <= 0:
				currEnemy = null
			else:
				currEnemy.checkAcc(input)
			return
		typedChar = char(event.unicode)
		if currEnemy == null:
			grabEnemy(typedChar)
		if currEnemy != null:
			input += typedChar
			currEnemy.checkAcc(input)
		get_viewport().set_input_as_handled()

# Used to grab enemy for dedicated input
# When typing a word should only be able to type that one word
# Unless you backspace fully and input becomes "" again.
func grabEnemy(currentChar: String) -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	for node in enemies:
		var enemy = node as Enemy
		if enemy and enemy.health > 0 and not enemy.is_queued_for_deletion() and enemy.currWord.begins_with(currentChar):
			currEnemy = enemy
			return

func dealDamage(currEnemy: Enemy) -> void:
	if (currEnemy.health > 0):
		currEnemy.health -= 50
		currEnemy.currWord = WordClass.wordsList.pick_random()
	if currEnemy.health <= 0:
		currEnemy.destroy()
		playerData.keys += 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
