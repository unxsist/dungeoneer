extends PointLight2D

var min_energy := 0.3
var max_energy := 0.5

var speed := 0.005

var target_energy := 0.5

func _process(delta):
	# If the light's energy is close to the target energy...
	if abs(self.energy - target_energy) < speed:
		# ...pick a new target energy
		target_energy = randf_range(min_energy, max_energy)

	# Move the light's energy towards the target energy
	if self.energy < target_energy:
		self.energy = min(self.energy + speed, target_energy)
	else:
		self.energy = max(self.energy - speed, target_energy)


