# from  @jonathan-durbin's audio_manager.gd on github

extends Node

# Methods
var music_player: AudioStreamPlayer


func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)


func play_music(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return

	if music_player.stream == stream and music_player.playing:
		return

	music_player.stop()
	music_player.stream = stream
	music_player.volume_db = volume_db
	music_player.play()


func stop_music() -> void:
	music_player.stop()


func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	_play_one_shot(stream, "SFX", volume_db)


func play_ui(stream: AudioStream, volume_db: float = 0.0) -> void:
	_play_one_shot(stream, "UI", volume_db)


func _play_one_shot(stream: AudioStream, bus_name: String, volume_db: float) -> void:
	if stream == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = bus_name
	player.volume_db = volume_db
	add_child(player)

	player.finished.connect(player.queue_free)
	player.play()


func set_bus_volume(bus_name: String, volume_db: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		return

	AudioServer.set_bus_volume_db(bus_index, volume_db)


func mute_bus(bus_name: String, muted: bool) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		return

	AudioServer.set_bus_mute(bus_index, muted)
