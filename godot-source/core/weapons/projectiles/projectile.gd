class_name Projectile extends Node2D

@export var speed: float = 120.0
@export var lifetime: float = 8.0

var team: TeamData
var payload: Payload
var target: Targetable

func setup(pos: Vector2, rot: float, payload: Payload, team: TeamData,
		at: Targetable = null):
	self.position = pos
	self.rotation = rot
	self.team = team
	self.payload = payload
	self.target = at
