extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$VBoxContainer/resetDBButton/resetDbWindow.visible = false
	$CreateNewFileDialog.visible = false
	$OpenFileDialog.visible = false
	
	
	if(DB.noDB):
		$noDBLabel.visible = true
	else:
		$noDBLabel.visible = false
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_create_new_db_button_button_down() -> void:
	$CreateNewFileDialog.visible = true


func _on_create_new_file_dialog_file_selected(path: String) -> void:
	print("Creating New DB at: " + path)
	
	DB.db.close_db()
	
	DB.db.path = path
	DB.databasePath = path
	
	if !DB.db.open_db():
			printerr("ERR opening DB")
			return
	
	DB.initDB()
	DB.saveDBPath(path)
	DB.noDB = false
	
	DB.appStart = true
	get_tree().change_scene_to_file(DB.appScene)

func _on_open_db_button_button_down() -> void:
	$OpenFileDialog.visible = true


func _on_open_file_dialog_file_selected(path: String) -> void:
	
	DB.db.close_db() #Returns warning if not open. Fix somehow?
	
	DB.db.path = path
	
	
	if !DB.db.open_db():
		printerr("ERR opening DB")
		return
		
	DB.databasePath = path
	DB.saveDBPath(path)
	DB.initDB()
	DB.noDB = false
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
