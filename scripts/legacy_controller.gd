extends CharacterBody2D

@onready var rig = $Rig
var facing := 1
var jumps := 2
var dash := 0.0
var cooldown := 0.0
var buffer := 0.0
var grace := 0.0

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_SPACE: buffer = 0.12
			KEY_SHIFT:
				if cooldown <= 0:
					dash = 0.13
					cooldown = 0.48
			KEY_R: get_tree().reload_current_scene()

func _physics_process(dt):
	var axis := int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	cooldown -= dt
	grace -= dt
	if is_on_floor():
		jumps = 2
		grace = 0.09
	elif grace <= 0:
		jumps = mini(jumps,1)
	if dash > 0:
		velocity = Vector2(1530*facing,0)
		dash -= dt
	else:
		if axis: facing = axis
		velocity.x = move_toward(clampf(velocity.x,-535,535),535*axis,4900*dt)
		velocity.y = minf(velocity.y+2450*dt,1390)
		if buffer > 0 and jumps > 0:
			velocity.y = -930 if jumps == 2 else -815
			jumps -= 1
			grace = 0
			buffer = 0
	buffer -= dt
	move_and_slide()
	position.x = clampf(position.x,48,1872)
	rig.step(dt,velocity,is_on_floor(),facing,dash>0,jumps)

