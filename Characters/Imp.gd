class_name Imp
extends CharacterBody2D

@onready var navigation_agent = $NavigationAgent2D
@export var wander_radius = 50
@export var idle_time = 2.0
@export var move_speed = 100.0
var movement_delta: float

var initial_position
var target_position
var idle_timer = 0.0

var depositing = false
var deposit_gold: Gold = null

var digging = false
var digging_tile: DigTileData = null

var claiming = false
var claiming_tile: DigTileData = null
@export var min_claim_duration: float = .1
@export var max_claim_duration: float = 5

@export var max_gold: int = 4000
var gold_carrying = 0

var picked_up = false
func pick_up():
	self.picked_up = true
	
	if is_digging():
		TileCoordinator.cancel_digging_assignment(digging_tile)
		
	if is_claiming():
		TileCoordinator.cancel_claiming_assignment(claiming_tile)
		
func drop():
	self.picked_up = false
	$AnimatedSprite2D.play("Idle")
	initial_position = position
	target_position = position
	navigation_agent.target_position = target_position
	
func can_dig():
	return gold_carrying < max_gold

func is_digging():
	return digging
	
func is_claiming():
	return claiming
	
func is_picked_up():
	return picked_up
	
func start_gold_deposit(gold: Gold):
	if depositing:
		return
		
	deposit_gold = gold
	target_position = gold.global_position
	navigation_agent.target_position = gold.global_position
	depositing = true	
	print("Move to deposit location")	
	
func stop_gold_deposit():
	depositing = false
	deposit_gold = null
	navigation_agent.target_position = position
	
func start_digging(tile: DigTileData):
	if digging: 
		return
		
	digging_tile = tile
	target_position = tile.global_pos
	navigation_agent.target_position = tile.global_pos
	digging = true
	print("Move to digging location")
	
func start_claiming(tile: DigTileData):
	if claiming:
		return
		
	claiming_tile = tile
	target_position = tile.global_pos
	navigation_agent.target_position = tile.global_pos
	claiming = true
	print("Move to claiming location")
	
func stop_digging():
	digging = false
	$AnimatedSprite2D.play("Idle")
	$Shovel.visible = false
	digging_tile = null
	navigation_agent.target_position = position

func stop_claiming():
	claiming = false
	$AnimatedSprite2D.play("Idle")
	$Claim.visible = false
	claiming_tile = null
	navigation_agent.target_position = position

func _ready():
	$AnimatedSprite2D.play("Idle")
	navigation_agent.velocity_computed.connect(Callable(_on_velocity_computed))
	initial_position = position
	target_position = initial_position
	navigation_agent.target_position = target_position	

func _process(delta):
	if gold_carrying > 0 and not digging and not claiming and not depositing:
		if GoldCoordinator.get_gold_node_for_deposit(gold_carrying) != null:
			start_gold_deposit(GoldCoordinator.get_gold_node_for_deposit(gold_carrying))
	# Check if the character has reached the target position
	elif position.distance_to(navigation_agent.get_final_position()) < 1 and not digging and not claiming and not depositing:
		# Increment the idle timer
		idle_timer += delta
		if idle_timer >= idle_time:
			# Reset the idle timer
			idle_timer = 0.0

			# Generate a random target position within the wander radius
			var random_angle = randf_range(0, 2 * PI)
			var random_distance = randf_range(0, wander_radius)
			var random_offset = Vector2(cos(random_angle), sin(random_angle)) * random_distance

			# Set the target node's position
			target_position = initial_position + random_offset
			navigation_agent.target_position = target_position
	elif navigation_agent.is_navigation_finished() and digging:
		if not can_dig():
			TileCoordinator.cancel_digging_assignment(digging_tile)
			return

		if not $Shovel.visible:
			$Shovel/AnimationPlayer.seek(randf_range(.1, .5))
			$Shovel.visible = true
			$AnimatedSprite2D.pause()		
			$AnimatedSprite2D.frame = 0
		if ($DigTimer.is_stopped()):
			$DigTimer.start()
	elif navigation_agent.is_navigation_finished() and claiming:
		if not $Claim.visible:
			$Claim/AnimationPlayer.seek(randf_range(.1, .5))
			$Claim.visible = true
		if ($ClaimTimer.is_stopped()):
			$ClaimTimer.wait_time = randf_range(min_claim_duration, max_claim_duration)
			$ClaimTimer.start()
	elif navigation_agent.is_navigation_finished() and depositing:
		GoldCoordinator.deposit_gold(deposit_gold, gold_carrying)
		gold_carrying = 0
		stop_gold_deposit()
	
func _physics_process(delta):
	if position.distance_to(navigation_agent.get_final_position()) > 1:
		movement_delta = move_speed * delta
		# Move the character towards the target position
		var direction = position.direction_to(navigation_agent.get_next_path_position())
		velocity = direction * move_speed
		navigation_agent.set_velocity(velocity)
		
func get_closest_reachable_position(location: Vector2) -> Vector2:
	var current_target = navigation_agent.target_position
	navigation_agent.target_position = location
	var final_position = navigation_agent.get_final_position()
	navigation_agent.target_position = current_target
	
	return final_position

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	self.transform.x = Vector2(-1, 0) if velocity.x < 0 else Vector2(1, 0)
	move_and_slide()

func _on_dig_timer_timeout():
	if digging and digging_tile != null:
		self.gold_carrying = TileCoordinator.drop_gold_for_imp(digging_tile, self.max_gold)
		TileCoordinator.do_damage_by_imp(digging_tile)

func _on_claim_timer_timeout():
	if claiming and claiming_tile != null:
		$ClaimParticle.restart()
		$Claim/SoundEffect.play()
		TileCoordinator.claim_tile(claiming_tile)

func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MOUSE_BUTTON_LEFT:
			CreatureCoordinator.pickup_creature(self)
