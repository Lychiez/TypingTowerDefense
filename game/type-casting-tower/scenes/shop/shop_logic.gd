extends Control

@onready var music: AudioStreamPlayer = $AudioStreamPlayer
@onready var playerData = preload("res://scenes/player/playerData.tres")
@onready 	var keysLabel: Label = $keys_label
@onready	var ItemButton: Button = $"MarginContainer2/VBoxContainer/item #1 button"
func _ready() -> void:
	music.play(MusicState.shop_music_position)
	if !playerData.item1.bought:
		ItemButton.disabled = false
	else:
		ItemButton.disabled = true
		ItemButton.text = "Bought"



func _process(_delta: float) -> void:
	if music.playing:
		MusicState.shop_music_position = music.get_playback_position()
	keysLabel.text = "Keys: " + str(playerData.keys)
	
	

func _on_item_1_button_pressed() -> void:
	if playerData.keys >= playerData.item1.itemCost:
		ItemButton.disabled = true
		playerData.item1.bought = true
		playerData.keys -= playerData.item1.itemCost
		ItemButton.text = "Bought"
	pass
