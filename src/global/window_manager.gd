extends Node

const SETTINGS_FILE = "user://window_settings.cfg"

var window_settings = {
	"fullscreen": false,
	"borderless": false,
	"window_size": Vector2(1280, 720),
	"window_position": Vector2.ZERO,
	"vsync": true
}


func _ready():
	load_window_settings()
	apply_window_settings()
	
	# Connects signals to save automatically
	get_window().size_changed.connect(_on_window_size_changed)
	get_window().close_requested.connect(_on_window_close_requested)


func load_window_settings():
	var config = ConfigFile.new()
	if config.load(SETTINGS_FILE) == OK:
		window_settings.fullscreen = config.get_value("window", "fullscreen", false)
		window_settings.borderless = config.get_value("window", "borderless", false)
		window_settings.window_size = config.get_value("window", "size", Vector2(1280, 720))
		window_settings.window_position = config.get_value("window", "position", Vector2.ZERO)
		window_settings.vsync = config.get_value("window", "vsync", true)


func save_window_settings():
	var config = ConfigFile.new()
	config.set_value("window", "fullscreen", window_settings.fullscreen)
	config.set_value("window", "borderless", window_settings.borderless)
	config.set_value("window", "size", window_settings.window_size)
	config.set_value("window", "position", window_settings.window_position)
	config.set_value("window", "vsync", window_settings.vsync)
	config.save(SETTINGS_FILE)


func apply_window_settings():
	var window = get_window()
	
	# Windowed mode
	if window_settings.fullscreen:
		window.mode = Window.MODE_FULLSCREEN
	elif window_settings.borderless:
		window.mode = Window.MODE_WINDOWED
		window.flags = Window.FLAG_BORDERLESS
	else:
		window.mode = Window.MODE_WINDOWED
		#window.flags = 0
		#window.Flags = Window.FLAG_RESIZE_DISABLED
	
	# Size and position (only in windowed mode)
	if not window_settings.fullscreen:
		window.size = window_settings.window_size
		if window_settings.window_position != Vector2i.ZERO:
			window.position = window_settings.window_position
		else:
			# Center Windows
			var screen_size = DisplayServer.screen_get_size()
			window.position = (screen_size - window.size) / 2
	
	# VSync
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if window_settings.vsync else DisplayServer.VSYNC_DISABLED
	)


func toggle_fullscreen():
	window_settings.fullscreen = !window_settings.fullscreen
	apply_window_settings()
	save_window_settings()


func toggle_borderless():
	if not window_settings.fullscreen:
		window_settings.borderless = !window_settings.borderless
		apply_window_settings()
		save_window_settings()


func set_window_size(size: Vector2):
	if not window_settings.fullscreen:
		window_settings.window_size = size
		apply_window_settings()
		save_window_settings()


func toggle_vsync():
	window_settings.vsync = !window_settings.vsync
	apply_window_settings()
	save_window_settings()


func _on_window_size_changed():
	if not window_settings.fullscreen:
		window_settings.window_size = get_window().size
		window_settings.window_position = get_window().position


func _on_window_close_requested():
	save_window_settings()
	get_tree().quit()


func get_available_resolutions() -> Array:
	return [
		Vector2(640, 480),
		Vector2(800, 600),
		Vector2(1280, 720),
		Vector2(1366, 768),
		Vector2(1920, 1080),
		Vector2(2560, 1440),
		Vector2(3840, 2160)
	]


func is_fullscreen() -> bool:
	return window_settings.fullscreen


func is_borderless() -> bool:
	return window_settings.borderless


func is_vsync_enabled() -> bool:
	return window_settings.vsync
