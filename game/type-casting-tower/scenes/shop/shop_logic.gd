extends Control

@onready var itemNames: Array[String] = ["TopHat", "SantaHat", "CrownHat"]
@onready var itemBuyList : VBoxContainer = $"MarginContainer2/VBoxContainer"
@onready var itemEquipList : VBoxContainer = $"MarginContainer3/VBoxContainer"
@onready var music: AudioStreamPlayer = $AudioStreamPlayer
@onready var playerData = preload("res://scenes/player/playerData.tres")

# shop item labels (in order they apepar on screen)
@onready 	var keysLabel: Label = $keys_label

# Buy buttons (in order they appear on screen)
@onready	var ItemButton: Button = $"MarginContainer2/VBoxContainer/item #1 button"
@onready var santaBuyButton: Button = $"MarginContainer2/VBoxContainer/santaBuyButton"
@onready var crownBuyButton: Button = $"MarginContainer2/VBoxContainer/crownBuyButton"

# equip buttons (in order they appear on screen)
@onready var equipButton: Button = $"MarginContainer3/VBoxContainer/equip button"
@onready var santaEquipButton: Button = $"MarginContainer3/VBoxContainer/santaHatEquipButton"
@onready var crownEquipButton: Button = $"MarginContainer3/VBoxContainer/crownHatEquipButton"

# item preview sprite
@onready var itemPrevSprite: Sprite2D = $"itemPreview"
# button styles for when equipped and non equipped
@onready var equipStyle := StyleBoxFlat.new()
@onready var notEquiStyle := StyleBoxFlat.new()

func _ready() -> void:
	music.play(MusicState.shop_music_position)
	# connect buy and equip button signals to their respective functions
	equipButton.pressed.connect(_on_equip_button_pressed.bind(equipButton))
	santaBuyButton.pressed.connect(_on_santa_buy_button_pressed.bind(santaBuyButton))
	santaEquipButton.pressed.connect(_on_santa_hat_equip_button_pressed)
	crownBuyButton.pressed.connect(_on_crown_buy_button_pressed.bind(crownBuyButton))
	crownEquipButton.pressed.connect(_on_crown_hat_equip_button_pressed)
	# check for bought items
	refreshListings()

func refreshListings() -> void:
	var i : int = 0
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
		print("checking if we have :" + itemNames[i])
		var exists = playerData.boughtItems.get(itemNames[i])
		i +=1
		if exists == null:
			print("Item is not bought yet")
			child.disabled = true # cant equip items we haven't bought yet
			child.visible = true
			child.modulate.a = 0.0
		elif exists.equipped == true :
			print("Item bought and equipped")
			child.modulate.a = 1.0
			child.disabled = false
			child.visible = true
			child.text = "EQUIPPED"
			equipStyle.set_border_width_all(4)
			equipStyle.border_color = Color.WHITE
			equipStyle.bg_color = Color(0,0,0,1.0)
			child.add_theme_stylebox_override("normal", equipStyle)
		elif exists.equipped == false :
			print("Item bought but not equipped")
			child.modulate.a = 1.0
			child.disabled = false
			child.visible = true
			child.text = "EQUIP"
			child.remove_theme_stylebox_override("normal")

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
		item1.itemSprite = Sprite2D.new() # create sprite for hat
		item1.itemSprite.texture = load("res://assets/Items/Pixel Hats Pack/Small Size/hat19.png") # load texture image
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
			for boughtItem in playerData.boughtItems.values():
				if boughtItem.itemName != itemNames[0]:
					boughtItem.equipped = false
	refreshListings()
	pass


func _on_santa_buy_button_pressed(button: Button) -> void:
	if playerData.keys >= 5:
		playerData.keys -= 5
		button.disabled = true
		button.text = "BOUGHT!"
		var item : Item = Item.new()
		item.bought = true
		item.equipped = false
		item.itemName = itemNames[1]
		item.itemSprite = Sprite2D.new()
		item.itemSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat3.png")
		playerData.boughtItems.set(itemNames[1], item)
		print("successfully inserted into dict!")
		refreshListings()	
		
	pass


func _on_santa_hat_equip_button_pressed() -> void:
	var item = playerData.boughtItems.get(itemNames[1])
	if item.equipped == true:
		item.equipped = false
	else:
		item.equipped = true
		for boughtItem in playerData.boughtItems.values():
			if boughtItem.itemName != itemNames[1]:
				boughtItem.equipped = false
	refreshListings()
	pass # Replace with function body.


func _on_crown_buy_button_pressed(button: Button) -> void:
	if playerData.keys >= 7:
		playerData.keys -= 7
		button.disabled = true
		button.text = "BOUGHT!"
		var item : Item = Item.new()
		item.bought = true
		item.equipped = false
		item.itemName = itemNames[2]
		item.itemSprite = Sprite2D.new()
		item.itemSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat11.png")
		playerData.boughtItems.set(itemNames[2], item)
		refreshListings()
	pass # Replace with function body.


func _on_crown_hat_equip_button_pressed() -> void:
	var item = playerData.boughtItems.get(itemNames[2])
	if item.equipped == true:
		item.equipped = false
	else:
		item.equipped = true
		for boughtItem in playerData.boughtItems.values():
			if boughtItem.itemName != itemNames[2]:
				boughtItem.equipped = false
	refreshListings()
	pass # Replace with function body.

# when mouse is hovering the top hat buy button
func _on_item_1_button_mouse_entered() -> void:
	itemPrevSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat19.png")
	itemPrevSprite.visible = true
	pass # Replace with function body.

#  when mouse stops hovering TopHat buy button
func _on_item_1_button_mouse_exited() -> void:
	itemPrevSprite.visible = false
	pass # Replace with function body.

# when mouse is hovering santa hat button
func _on_santa_buy_button_mouse_entered() -> void:
	itemPrevSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat3.png")
	itemPrevSprite.visible = true
	pass # Replace with function body.

# when mouse stops hovering santa hat buy button
func _on_santa_buy_button_mouse_exited() -> void:
	itemPrevSprite.visible = false
	pass # Replace with function body.

# when mouse hovers crown buy button
func _on_crown_buy_button_mouse_entered() -> void:
	itemPrevSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat11.png")
	itemPrevSprite.visible = true
	pass # Replace with function body.

# when mouse exits the crown buy button
func _on_crown_buy_button_mouse_exited() -> void:
	itemPrevSprite.visible = false
	pass # Replace with function body.

# when hovering the TopHat equip button
func _on_equip_button_mouse_entered() -> void:
	var item : Item = playerData.boughtItems.get(itemNames[0])
	if item != null:	
		if item.equipped:
			equipButton.add_theme_stylebox_override("hover", equipStyle)
		else:
			equipButton.remove_theme_stylebox_override("hover")
	itemPrevSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat19.png")
	itemPrevSprite.visible = true
	pass # Replace with function body.

# when mouse leaves topHat equip button
func _on_equip_button_mouse_exited() -> void:
	itemPrevSprite.visible = false
	pass # Replace with function body.


# when hovering santa hatt equip button
func _on_santa_hat_equip_button_mouse_entered() -> void:
	var item : Item = playerData.boughtItems.get(itemNames[1])
	if item != null:	
		if item.equipped:
			santaEquipButton.add_theme_stylebox_override("hover", equipStyle)
		else:
			santaEquipButton.remove_theme_stylebox_override("hover")
	itemPrevSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat3.png")
	itemPrevSprite.visible = true
	pass # Replace with function body.

# when mouse leaves santa hat equip button
func _on_santa_hat_equip_button_mouse_exited() -> void:
	itemPrevSprite.visible = true
	pass # Replace with function body.

# when hovering the crown hat eqequip button
func _on_crown_hat_equip_button_mouse_entered() -> void:
	var item : Item = playerData.boughtItems.get(itemNames[2])
	if item != null:	
		if item.equipped:
			crownEquipButton.add_theme_stylebox_override("hover", equipStyle)
		else:
			crownEquipButton.remove_theme_stylebox_override("hover")
	itemPrevSprite.texture = load("res://assets/Items/Pixel Hats Pack/Large Size/hat11.png")
	itemPrevSprite.visible = true
	pass # Replace with function body.

# when mouse leaves crown hat equip button
func _on_crown_hat_equip_button_mouse_exited() -> void:
	itemPrevSprite.visible = false
	pass # Replace with function body.
