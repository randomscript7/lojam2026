extends Node

@onready var score_label: Label = $Score_label

func _ready() -> void :
	print("plaque label: '", score_label.text, "' visible: ", score_label.visible, " size: ", score_label.size, " z: ", score_label.z_index)
	for i in range(GameState.lives_lost + 1) :
		score_label.text += str(i)
	
func phoned() : 
	GameState.lives_lost += 5
	
func died() : 
	GameState.lives_lost += 1
	
