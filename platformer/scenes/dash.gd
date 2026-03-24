extends Node2D

var dash_delay = .5
var can_dash = true 

@onready var timer = $Timer

func start_dash(dash_duration) :
	timer.wait_time = 0.1
	timer.start() 
	print("timernowstart")

func is_dashing() :
	return !timer.is_stopped()


func end_dash() :
	can_dash = false 
	await (get_tree().create_timer(dash_delay).timeout) 
	can_dash = true 


func _on_timer_timeout():
	end_dash()
