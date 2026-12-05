extends Node

var profile: playerData = preload("res://scenes/player/playerData.tres")

func _ready() -> void:
	profile.load_profile()
