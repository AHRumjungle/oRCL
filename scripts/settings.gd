extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$VBoxContainer/resetDBButton/resetDbWindow.visible = false
	$CreateNewFileDialog.visible = false
	$OpenFileDialog.visible = false
	
	
	if(DB.noDB):
		$feedBackLabel.text = "No database opened,\nopen or create a new database"
	else:
		if(DB.isAndroid):
			$feedBackLabel.text = "Current Database Path:\n" + DB.uriPath
		else:
			$feedBackLabel.text = "Current Database Path:\n" + DB.databasePath




func _on_create_new_db_button_button_down() -> void:
	$CreateNewFileDialog.visible = true


func _on_create_new_file_dialog_file_selected(path: String) -> void:
	DB.onNewDBPath(path, true)
	
	DB.appStart = true
	get_tree().change_scene_to_file(DB.appScene)

####

func _on_open_db_button_button_down() -> void:
	$OpenFileDialog.visible = true

####

func _on_open_file_dialog_file_selected(path: String) -> void:
	DB.onNewDBPath(path, false)
	
	DB.appStart = true
	get_tree().change_scene_to_file(DB.appScene)


func _on_reset_db_button_button_down() -> void:
	$VBoxContainer/resetDBButton/resetDbWindow.visible = true


func _on_reset_db_window_confirmed() -> void:
	#Will delete DB and quit
	
	#Scary!
	var query : String = "DROP TABLE RCLog; DROP TABLE RideRef; DROP TABLE Location;"
	
	if !DB.db.query(query):
		print("ERR reseting database")
	else:
		print("ALL TABLES DROPED")
		DB.initDB()
		
		DB.appStart = true
		get_tree().change_scene_to_file(DB.appScene)
