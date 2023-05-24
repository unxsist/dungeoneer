extends PointLight2D

var min_energy := 0.3
var max_energy := 0.5

var target_energy := 0.5
#	# If the light's energy is close to the target energy...
#	if abs(self.energy - target_energy) < speed:
#		# ...pick a new target energy
#		target_energy = randf_range(min_energy, max_energy)
#
#	# Move the light's energy towards the target energy
#	if self.energy < target_energy:
#		self.energy = min(self.energy + speed, target_energy)
#	else:
#		self.energy = max(self.energy - speed, target_energy)

# A timer to control when to change the target energy
var timer := 0.0

func _process(delta):
	# Decrement the timer
	timer -= delta

	# If the timer is less than or equal to zero...
	if timer <= 0.0:
		# ...pick a new target energy and reset the timer
		target_energy = randf_range(min_energy, max_energy)
		self.energy = target_energy
		timer = randf_range(0.1, 0.5)  # change this range to adjust how often the light energy changes

func _ready():
	randomize()  # ensure a different sequence each run
