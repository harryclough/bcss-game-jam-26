class_name Projectile extends Node2D

@export var speed: float = 120.0
@export var lifetime: float = 8.0

var team: TeamData
var payload: Payload
var target: Targetable
var impact_sound: AudioStream

func setup(data: ProjectileData, pos: Vector2, rot: float, team: TeamData,
		at: Targetable = null) -> void:
	self.position = pos
	self.rotation = rot
	self.team = team
	self.target = at
	payload = data.payload
	speed = data.speed
	lifetime = data.lifetime
	impact_sound = data.impact_sound

func _play_impact() -> void:
	if impact_sound:
		Sound.play_at(impact_sound, global_position)
