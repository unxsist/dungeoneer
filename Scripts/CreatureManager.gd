class_name CreatureManager
extends Node

# Manages the creatures in game
var creatures = []

func register_creature(creature):
    creatures.append(creature)

func get_creature_count(className: CreatureManager):
    var count = 0
    for c in creatures:
        if c is className:
            count += 1
    return count