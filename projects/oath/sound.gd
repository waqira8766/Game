extends Node

const LEVELS := {
	"click": .19, "step": .15, "land": .32, "roll": .26, "hit": .48,
	"swing": .34, "parry": .42, "alert": .33, "coin": .24, "death": .42,
	"secret": .34, "quest": .34, "leap": .21, "door": .34, "end": .42
}
var _players: Dictionary[String, AudioStreamPlayer] = {}
var _last := {}
var _gain := 1.0
var _danger := false
var _fade: Tween
var _pulse := 0.0:
	set(value):
		_pulse = value
		_players["pulse"].volume_linear = value * _gain

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for id in LEVELS.keys() + ["oath", "pulse", "wind"]:
		var looped := not LEVELS.has(id)
		var audio := load("res://score/%s.ogg" % id) as AudioStreamOggVorbis
		audio.loop = looped
		var p := AudioStreamPlayer.new()
		p.stream = audio
		p.max_polyphony = 1 if looped else 3
		if looped:
			p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		elif id != "click":
			p.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(p)
		_players[id] = p
	volume(_gain)
	if DisplayServer.get_name()=="headless":
		set_process_input(false)
		return
	for id in ["oath", "pulse", "wind"]:
		_players[id].play()
	set_process_input(OS.has_feature("web"))

func _input(event: InputEvent) -> void:
	if event.is_pressed():
		for id in ["oath", "pulse", "wind"]:
			if not _players[id].playing:
				_players[id].play()
		set_process_input(false)

func cue(id: String) -> void:
	if not LEVELS.has(id) or _gain == 0 or DisplayServer.get_name()=="headless":
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(id, -1000)) < (115 if id == "step" else 55):
		return
	_last[id] = now
	var p := _players[id]
	if id in ["step", "roll", "hit", "land", "swing", "parry", "leap"]:
		p.pitch_scale = randf_range(.89, 1.08)
	p.play()

func tension(on: bool) -> void:
	if _danger == on:
		return
	_danger = on
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(self, "_pulse", .22 if on else 0., .6 if on else 1.8)

func volume(level: float) -> void:
	_gain = clampf(level, 0., 1.)
	if _players.is_empty():
		return
	for id in LEVELS:
		_players[id].volume_linear = LEVELS[id] * _gain
	_players["oath"].volume_linear = .31 * _gain
	_players["wind"].volume_linear = .12 * _gain
	_players["pulse"].volume_linear = _pulse * _gain
