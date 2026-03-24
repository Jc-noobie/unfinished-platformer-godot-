extends CharacterBody2D

var scene = preload("res://scenes/player.tscn")

#movements
@export var movement_data : PlayerMovementData
@onready var death_area = $"../death_area"

var play_dead = false

var normal_speed = 150
enum state  {IDLE , MOVE , JUMP , WALLJUMP , FALLING, DASH}
var current_state

#for jump ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
var jump_count = 0 
var max_double_jump = 1
var has_double_jumped = false
var air_jump = false
var wall_jumping = false

#for dash~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
var dash_duration = .1
var dash_speed = 1300
@onready var dash = $dash

#for gravity ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

#for wallslide ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
var is_sliding = false
var wall_slide_gravity = 500
var has_wall_jumped = false

#animation ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
@onready var coyote_jump_timer = $coyote_jump_timer
@onready var anim = $anim
@onready var dead_anim = $dead_anim
@onready var sprite_2d = $Sprite2D


func _ready():
	anim.visible = true
	sprite_2d.visible = false

	
func _physics_process(delta):
	var direction = Input.get_axis("left", "right")
	apply_gravity(delta)
	handle_jump()
	apply_acceleration(direction , delta)
	apply_friction(direction , delta)
	
	if Input.is_action_just_pressed("dash") and dash.can_dash and not dash.is_dashing():
		current_state = state.DASH
		dash.start_dash(dash_duration) 
		velocity.x += dash_speed * direction if dash.is_dashing() else movement_data.speed
			

	if is_on_wall_only() :
		handle_wall_slide(delta)
		handle_wall_jump()
	
	
	apply_air_resistance(direction , delta)
	update_animation(direction)

	var was_on_floor = is_on_floor()
	move_and_slide()
	var has_left_ledge = was_on_floor and not is_on_floor() and velocity.y >= 0 
	if has_left_ledge :
		coyote_jump_timer.start()
		

#method ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func player() :
	pass

#gravity ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func apply_gravity(delta) :
	if not is_on_floor()  :
		velocity.y += gravity * delta
		current_state = state.FALLING
		


#jump~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func handle_jump() :
	if is_on_floor() : air_jump = true 
	
	if is_on_floor() or coyote_jump_timer.time_left > 0.0:
		if Input.is_action_just_pressed("jump"):
			velocity.y = movement_data.jump_velocity

	if not is_on_floor() :
		if Input.is_action_just_pressed("jump") :
			if jump_count < max_double_jump :
				velocity.y = movement_data.jump_velocity * 0.8
				jump_count += 1 
				print(jump_count)
					 #and velocity.y < movement_data.jump_velocity / 2
	if is_on_floor() :
		jump_count = 0
		wall_jumping = false
		current_state = state.IDLE

	if Input.is_action_just_pressed("jump") and air_jump and not has_wall_jumped:
		velocity.y = movement_data.jump_velocity * 0.8
		air_jump = false


#wall jump ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func handle_wall_jump() :
	if !is_on_wall_only() : return 
	var wall_normal = get_wall_normal() 
	
	if Input.is_action_pressed("left") and wall_normal == Vector2.LEFT:
		anim.play("hang")
		velocity.x = wall_normal.x * movement_data.speed 
		velocity.y = movement_data.jump_velocity * 0.8
		has_wall_jumped = true
		wall_jumping = true 
		
		
	elif Input.is_action_pressed("right") and wall_normal == Vector2.RIGHT :
		anim.play("hang")
		velocity.x = wall_normal.x * movement_data.speed 
		velocity.y = movement_data.jump_velocity * 0.8
		has_wall_jumped = true
		wall_jumping = true

#wallslide ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func handle_wall_slide(delta) :
	if is_on_wall_only() and !is_on_floor() :
			velocity.y = (wall_slide_gravity * delta) 
			velocity.y = min(velocity.y , wall_slide_gravity)


#acceleration~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func apply_acceleration(direction , delta) :
	if direction != 0 :
		#velocity.x = movement_data.speed * direction
		velocity.x = move_toward(velocity.x ,movement_data.speed * direction , 7000 * delta)
		current_state = state.MOVE

#friction ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func apply_friction(direction , delta) :
	if direction == 0 and is_on_floor():
		velocity.x = move_toward(velocity.x, 0 , movement_data.friction * delta)
	
	

#air resistance ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func apply_air_resistance(direction , delta) :
	if direction == 0 and not is_on_floor() :
		velocity.x = move_toward(velocity.x, 0 , movement_data.air_resistance * delta) 

#animation~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
func update_animation(direction) :

	if direction != 0 :
		anim.flip_h = (direction < 0 )
		anim.play("run") 
		if direction > 0 :
			anim.position.x = 12
		else :
			anim.position.x = -12
	else :
		anim.play("idle")
	

	if not is_on_floor() :
		if velocity.y > 0 :
			anim.play("fall")
		
		elif velocity.y < 0 :
			anim.play("jump")
		
	if is_on_wall_only() :
		anim.play("hang")
	
	if play_dead :
		anim.visible = false
		sprite_2d.visible =true
		dead_anim.play("dead")
	





