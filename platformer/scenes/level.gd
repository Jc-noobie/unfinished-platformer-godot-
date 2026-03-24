extends Node2D

var respawn = preload("res://scenes/player.tscn")
@onready var player = $player

# Called when the node enters the scene tree for the first time.
func _ready():
	player.anim.visible = true
	player.sprite_2d.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass






func _on_death_area_body_entered(body):
	if body.has_method("player") :
		player.anim.visible = false
		player.sprite_2d.visible = true
		player.dead_anim.play("dead")
		player.velocity.y = -180
		await get_tree().create_timer(.6).timeout 
		spawn()
		player.anim.visible = true
		player.sprite_2d.visible = false
#
func spawn() :
	player.position = Vector2(200,582)
