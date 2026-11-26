class_name Projectile extends Node2D

var team: TeamData
var payload: Payload
var target: Unit

func setup(pos: Vector2, rot: float, payload: Payload, team: TeamData,
		at: Unit = null):
	self.position = pos
	self.rotation = rot
	self.team = team
	self.payload = payload
	self.target = at
