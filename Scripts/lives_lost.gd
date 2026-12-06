extends Node

@onready var score_label: Label = $Score_label
var lives_lost = 4;

func phoned() : 
	lives_lost += 5
	score_label.text = str(lives_lost)
	
func died() : 
	lives_lost += 1
	score_label.text = str(lives_lost)
	
