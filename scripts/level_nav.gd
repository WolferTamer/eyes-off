extends Node

var main = {
	"Entrance": ["Main"],
	"Main": ["UpperMain", "Right", "Entrance"],
	"UpperMain": ["Left", "MidUp"],
	"Left": ["UpperMain"],
	"MidUp": ["UpperMain"],
	"Right": ["Main", "RightUp"],
	"RightUp": ["Right"]
}
