extends Node

const profile = preload("res://scenes/player/playerData.tres")

func _ready() -> void:
	profile.load_profile()
