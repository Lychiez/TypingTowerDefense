extends Control
@onready var itemNames: Array[String] = ["Item #1"]
@onready var itemBuyList : VBoxContainer = $"MarginContainer2/VBoxContainer"
@onready var itemEquipList : VBoxContainer = $"MarginContainer3/VBoxContainer"
@onready var music: AudioStreamPlayer = $AudioStreamPlayer
@onready var playerData = preload("res://scenes/player/playerData.tres")
@onready 	var keysLabel: Label = $keys_label
@onready	var ItemButton: Button = $"MarginContainer2/VBoxContainer/item #1 button"
@onready var equipButton:Button = $"MarginContainer3/VBoxContainer/equip button"
func _ready() -> void:
	music.play(MusicState.shop_music_position)
	# check for bought items
	refreshListings()
	equipButton.pressed.connect(_on_equip_button_pressed.bind(equipButton))

func refreshListings() -> void:
	var i :int = 0
	var children = itemBuyList.get_children()
	for child in children:
		var exists = playerData.boughtItems.get(itemNames[i])
		i+=1
		# if we dont have item
		if exists == null :
			child.text = "BUY!"
		elif  exists.bought :
			child.text = "BOUGHT"
			child.disabled = true
	i = 0 # reset counter for equip loop
	children = itemEquipList.get_children()
	# check to see what items are equipped
	for child in children:
		var exists = playerData.boughtItems.get(itemNames[i])
		i +=1
		if exists == null:
			child.disabled = true # cant equip items we haven't bought yet
			child.visible = false
		elif exists.equipped == true :
			child.disabled = false
			child.visible = true
			child.text = "EQUIPPED"
		elif exists.equipped == false :
			child.disabled = false
			child.visible = true
			child.text = "EQUIP"

func _process(_delta: float) -> void:
	if music.playing:
		MusicState.shop_music_position = music.get_playback_position()
	keysLabel.text = "Keys: " + str(playerData.keys)
	
	

func _on_item_1_button_pressed() -> void:
	if playerData.keys >= 2:
		playerData.keys -= 2
		ItemButton.disabled = true
		ItemButton.text = "BOUGHT!"
		var item1: Item = Item.new()
		item1.bought = true
		item1.equipped = false
		item1.itemName = itemNames[0]
		playerData.boughtItems.set(itemNames[0], item1)
		print("successfully inserted into dict!")
		refreshListings()	
	pass

func _on_equip_button_pressed (button: Button) -> void :
	var item = playerData.boughtItems.get(itemNames[0])
	if  item.equipped == true:
		item.equipped = false
	else:
			item.equipped = true
	refreshListings()
	pass
