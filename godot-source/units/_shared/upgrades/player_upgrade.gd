class_name PlayerUpgrade extends Upgrade
## An upgrade the player can pick. Picking it also grants enemy_modifiers to all enemies.

## The cost of taking this upgrade: applied to all enemies (untargeted), not to the target
@export var enemy_modifiers: Array[StatModifier]
