# this is global player data needed for shop, some stuff in the player class
# like the keys variable is read from HERE, not the other way around
class_name playerData
extends Resource
@export var keys :int = 10
@export var equipped: Item = null
var boughtItems: Dictionary[String, Item] = {}
