extends CanvasModulate

var lastDepth = -1

# Each entry: [depth_start, depth_end, color_start, color_end]
var bands = [
	[0,    500,    Color8(255, 255, 255), Color8(205, 234, 247)],
	[500,  1000,   Color8(205, 234, 247), Color8(155, 172, 199)],
	[1000, 2500,   Color8(155, 172, 199), Color8(111, 116, 158)],
	[2500, 4000,   Color8(111, 116, 158), Color8(52,  57,  99)],
	[4000, 6036,   Color8(52,  57,  99),  Color8(15,  13,  41)],
	[6036, 150000, Color8(15,  13,  41),  Color8(0,   0,   0)],
]

func DepthEffects():
	if lastDepth != GameData.depth:
		lastDepth = GameData.depth
		color = getDepthColor(lastDepth)

func getDepthColor(depth: int) -> Color:
	var clamped_depth = clamp(depth, 0, 150000)

	for band in bands:
		var band_start: int = band[0]
		var band_end: int = band[1]
		var color_start: Color = band[2]
		var color_end: Color = band[3]

		if clamped_depth <= band_end:
			var t = float(clamped_depth - band_start) / float(band_end - band_start)
			t = clamp(t, 0.0, 1.0)
			var eased_t = t * t # quad-in equivalent
			var result = color_start.lerp(color_end, eased_t)
			result.a = color.a # preserve existing alpha
			return result

	# Fallback: depth beyond last band
	var last_color: Color = bands[-1][3]
	last_color.a = color.a
	return last_color

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	DepthEffects()
