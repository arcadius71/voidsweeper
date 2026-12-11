extends AudioStreamPlayer

var polyAudio:AudioStreamPlayback

var loadedSongs = false
var activelyPlaying = null

var songs = {
	"maintheme" = {
		stream = preload("res://Assets/Audio/VOIDSWEEPER.wav"),
		info = {
			defaultAudio = true,	# not a boss, not a shop, is main menu or danger theme
			noTrans = true,
			
			id = "maintheme",
			danger = 0,
		},
		metadata = {
			songName = "VOIDSWEEPER",
			artist = "arcangles"
		},
		
		streamix = -1
	},
	"sweeping" = {
		stream = preload("res://Assets/Audio/SWEEPING.wav"),
		info = {
			defaultAudio = true,	# not a boss, not a shop, is main menu or danger theme
			
			id = "sweeping",
			danger = 4,
		},
		metadata = {
			songName = "SWEEPING",
			artist = "arcangles"
		},
		
		streamix = -1
	}
	# 3 "songs" in the middle
	# 1 maxdanger song (idk SWEPT) 
	
	# Boss themes
		#there arent any :3
}

func _init() -> void:
	stream = AudioStreamPolyphonic.new()
	stream.polyphony = 32

func getProperSong():
	if has_node("/root/Main"):
		return songs["sweeping"]
	else:
		return songs["maintheme"]
	
	
func tween_stream_volume(volume:float, streamix:int):
	polyAudio.set_stream_volume(streamix, volume)
	
func transition(streamA:Dictionary, AVol:float,streamB:Dictionary, BVol:float):
		var tween = create_tween()
		tween.tween_method(tween_stream_volume.bind(streamA.streamix), AVol, -100, .35) # new
		tween.parallel().tween_method(tween_stream_volume.bind(streamB.streamix), -100, BVol, .45) # old
		
		
func _process(_delta):
	if !playing: play()
	if not loadedSongs:
		loadedSongs = true	
		polyAudio = self.get_stream_playback()
		
		for song in songs:
			songs[song].streamix = polyAudio.play_stream(songs[song].stream, 0, -250, 1, 0, "music")
	#AudioStreamPlaybackPolyphonic
	
	var song = getProperSong()
	if activelyPlaying != song:
		if activelyPlaying:
			if activelyPlaying.info.noTrans or song.info.noTrans:
				polyAudio.set_stream_volume(song.streamix, -10)
				polyAudio.set_stream_volume(activelyPlaying.streamix, -100)
			else:
				transition(song, -10, activelyPlaying, -10)
		else:
			polyAudio.set_stream_volume(song.streamix, -10)
			
		activelyPlaying = song

	for son in songs:
		#print(songs[song])#, songs[song].streamix)
		if not polyAudio.is_stream_playing(songs[son].streamix):
			songs[son].streamix = polyAudio.play_stream(songs[son].stream, 0, -10 if songs[son] == song else -250, 1, 0, "music")
