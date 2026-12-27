extends Node

# A robust audio architecture using AudioStreamPlayers.
# Currently uses AudioStreamGenerator to make synthetic prototype sounds,
# which can easily be replaced with .ogg or .wav files later by assigning 
# a loaded AudioStream to the players dictionary.

var players: Dictionary = {}

# Pitch mapping for prototype synthetic sounds
var synth_pitch = {
	"pickup": 880.0,
	"victory": 600.0,
	"damage": 150.0,
	"warning": 1000.0,
	"earthquake": 55.0,
	"fire": 80.0,
	"flood": 120.0,
	"meteor": 65.0,
	"game_over": 200.0
}

func _ready() -> void:
	for sound_name in synth_pitch.keys():
		var p = AudioStreamPlayer.new()
		var stream = AudioStreamGenerator.new()
		stream.mix_rate = 44100
		stream.buffer_length = 0.5
		p.stream = stream
		add_child(p)
		players[sound_name] = p

func play_sound(sound_name: String) -> void:
	if not players.has(sound_name): 
		return
		
	var p = players[sound_name] as AudioStreamPlayer
	p.play()
	
	# Generate a quick synthetic beep for the prototype
	var playback = p.get_stream_playback()
	if playback == null: 
		return
		
	var freq = synth_pitch[sound_name]
	var phase = 0.0
	var increment = freq / 44100.0
	var frames = playback.get_frames_available()
	
	for i in range(frames):
		var sample = 0.0
		var env = 1.0 - (float(i) / frames) # simple decay envelope
		
		match sound_name:
			"pickup":
				sample = sin(phase * TAU) * 0.2 * env
				phase = fmod(phase + increment, 1.0)
			"warning", "meteor":
				# Fast alternating beep
				if int(phase * 10) % 2 == 0:
					sample = sin(phase * TAU) * 0.3
				phase = fmod(phase + increment, 1.0)
			"damage", "game_over":
				# Square/saw wave for harshness
				sample = (1.0 if phase < 0.5 else -1.0) * 0.2 * env
				phase = fmod(phase + increment, 1.0)
			"earthquake", "fire", "flood":
				# Deep rumble / noise
				sample = randf_range(-0.3, 0.3)
				# Low pass filtering simulation by averaging with previous phase
				sample = (sample + sin(phase * TAU)) * 0.15
				phase = fmod(phase + increment, 1.0)
			"victory":
				# Simple arpeggio logic approximation
				var mod_freq = freq * (1.0 + float(int(phase*5) % 3) * 0.2)
				var mod_inc = mod_freq / 44100.0
				sample = sin(phase * TAU) * 0.2 * env
				phase = fmod(phase + mod_inc, 1.0)
			_:
				sample = sin(phase * TAU) * 0.2
				phase = fmod(phase + increment, 1.0)
				
		playback.push_frame(Vector2(sample, sample))
