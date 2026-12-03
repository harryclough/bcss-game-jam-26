extends Node

var pool: Array[AudioStreamPlayer2D] = []

func _ready() -> void:
	for i in 16:
		var p := AudioStreamPlayer2D.new()
		p.bus = "SFX"
		add_child(p)
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		pool.append(p)

func play_at(stream: AudioStream, pos: Vector2, priority := false) -> void:
	for p in pool:
		if not p.playing:
			_pool_play(p, stream, pos)
			return
	if priority:
		var p := pool[randi_range(0, pool.size()-1)]
		_pool_play(p, stream, pos)

func _pool_play(p: AudioStreamPlayer2D, stream: AudioStream, pos: Vector2) -> void:
	p.stream = stream
	p.global_position = pos
	p.play()
