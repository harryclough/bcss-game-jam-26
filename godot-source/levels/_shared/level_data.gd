class_name LevelData extends Resource

@export var name: String = "Level"
@export var planet_data: PlanetData
@export var budget_override := -1  # -1 : no override
@export var player_data: PlayerData
@export var enemies: LevelEnemies
@export var enemy_upgrades: UpgradeSet
