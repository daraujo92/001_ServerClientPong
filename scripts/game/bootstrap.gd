extends Node

func _ready() -> void:
	#print(OS.get_cmdline_user_args())
	if OS.has_feature("dedicated_server") or "--server" in OS.get_cmdline_user_args():
		get_tree().change_scene_to_file.call_deferred("res://scenes/multiplayer/server_main.tscn")
	else:
		await get_tree().create_timer(1.0).timeout
		get_tree().change_scene_to_file.call_deferred("res://scenes/multiplayer/client_main.tscn")
