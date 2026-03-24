extends Sprite2D
@onready var dash_effect = $"."


# Called when the node enters the scene tree for the first time.
func _ready():
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUART) 
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(dash_effect,"modulate:a",0.0,0.5)
	
	await tween.finished
	queue_free()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func set_property(tx_pos ,tx_scale ) :
	position = tx_pos
	scale = tx_scale
