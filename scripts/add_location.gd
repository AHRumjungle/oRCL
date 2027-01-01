extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$VBoxContainer/feedbackLabel.visible = false


func _on_add_loc_button_button_down() -> void:
	if($VBoxContainer/locName.text == "" or $VBoxContainer/locShort.text == ""):
		feedBackLabel("Error: Inputs Empty", Color.RED)
		return
	
	var locName = $VBoxContainer/locName.text
	var locDes = $VBoxContainer/locShort.text
	
	var query : String = "
	INSERT INTO \"Location\" (\"name\", \"shortName\") VALUES (\""+ str(locName) +"\", 
	\"" + str(locDes) + "\");"

	if !DB.db.query(query):
		print("ERR add location query")
		feedBackLabel("Error: Query Fail", Color.RED)
	else:
		$VBoxContainer/addLocButton.disabled = true
		$VBoxContainer/locName.editable = false
		$VBoxContainer/locShort.editable = false
		feedBackLabel("Location Added", Color.GREEN)
		
		#Save Database if Android
		if(DB.isAndroid):
			DB.saveToSAF()

func feedBackLabel(text : String, c : Color) -> void:
	if $VBoxContainer/feedbackLabel.visible == false: $VBoxContainer/feedbackLabel.visible = true
	
	
	$VBoxContainer/feedbackLabel.text = text
	$VBoxContainer/feedbackLabel.add_theme_color_override("font_color", c)
