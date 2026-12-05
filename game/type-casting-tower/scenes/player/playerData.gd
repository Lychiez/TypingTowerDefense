class_name playerData
extends Resource

signal equipped_changed(item: Item)

const PROFILE_PATH := "user://player_profile.cfg"
const COSMETICS := {
	"TopHat": {
		"cost": 25,
		"texture": preload("res://assets/Items/Pixel Hats Pack/Large Size/hat19.png"),
	},
	"ShadesHat": {
		"cost": 100,
		"texture": preload("res://assets/Items/Pixel Hats Pack/Large Size/hat10.png"),
	},
	"CrownHat": {
		"cost": 250,
		"texture": preload("res://assets/Items/Pixel Hats Pack/Large Size/hat11.png"),
	},
}

@export var keys: int = 25
@export var equipped: Item
var boughtItems: Dictionary[String, Item] = {}

func load_profile() -> void:
	if not FileAccess.file_exists(PROFILE_PATH):
		return
	var config := ConfigFile.new()
	var error := config.load(PROFILE_PATH)
	if error != OK:
		push_warning("Could not load player profile: %s" % error_string(error))
		return

	var saved_keys: Variant = config.get_value("profile", "keys", 0)
	keys = maxi(saved_keys, 0) if saved_keys is int else 0
	var equipped_id: Variant = config.get_value("profile", "equipped", "")
	boughtItems.clear()
	equipped = null
	for item_name: String in COSMETICS:
		if config.get_value("cosmetics", item_name, false) == true:
			var item := _create_cosmetic(item_name)
			boughtItems[item_name] = item
			if item_name == equipped_id:
				equipped = item

func buy_cosmetic(item_name: String) -> bool:
	if not COSMETICS.has(item_name) or boughtItems.has(item_name):
		return false
	var cost: int = COSMETICS[item_name]["cost"]
	if keys < cost:
		return false

	keys -= cost
	boughtItems[item_name] = _create_cosmetic(item_name)
	if _save_profile() != OK:
		keys += cost
		boughtItems.erase(item_name)
		return false
	return true

func toggle_cosmetic(item_name: String) -> void:
	var item: Item = boughtItems.get(item_name)
	if item == null:
		return
	var previous := equipped
	equipped = null if equipped == item else item
	if _save_profile() != OK:
		equipped = previous
		return
	equipped_changed.emit(equipped)

func add_keys(amount: int) -> void:
	if amount > 0:
		keys += amount
		_save_profile()

func get_cosmetic_texture(item_name: String) -> Texture2D:
	return COSMETICS[item_name]["texture"]

func _create_cosmetic(item_name: String) -> Item:
	var item := Item.new()
	item.itemName = item_name
	item.itemCost = COSMETICS[item_name]["cost"]
	item.bought = true
	item.texture = get_cosmetic_texture(item_name)
	return item

func _save_profile() -> Error:
	var config := ConfigFile.new()
	config.set_value("profile", "keys", keys)
	config.set_value("profile", "equipped", equipped.itemName if equipped != null else "")
	for item_name: String in COSMETICS:
		config.set_value("cosmetics", item_name, boughtItems.has(item_name))

	var save_path := ProjectSettings.globalize_path(PROFILE_PATH)
	var temp_path := save_path + ".tmp"
	var error := config.save(temp_path)
	if error == OK:
		error = DirAccess.rename_absolute(temp_path, save_path)
	if error != OK:
		push_warning("Could not save player profile: %s" % error_string(error))
	return error
