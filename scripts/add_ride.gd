extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$VBoxContainer/confLabel.visible = false
	
	#Ported but wtf did this first query do??
	DB.db.query("
	SELECT RideRef.id, RideRef.name, 
	Location.shortName AS shortLocName 
	FROM RideRef 
	INNER JOIN Location 
	ON RideRef.location = Location.id LIMIT 10")
	
	#Add Ride Location
	$VBoxContainer/addRideLoc.clear()
	
	DB.db.query("SELECT * FROM Location")
	
	var counter = 0
	
	if(len(DB.db.query_result) == 0):
		$VBoxContainer/addRideLoc.add_item("NO LOCATIONS", 0)
		$VBoxContainer/addRideLoc.disabled = true
		$VBoxContainer/addRideButton.disabled = true
	else:
		for i in DB.db.query_result:
			var locname : String = str(DB.db.query_result[counter]["name"])
			var id : int = DB.db.query_result[counter]["id"]
			$VBoxContainer/addRideLoc.add_item(locname, id)
			counter = counter + 1

####

func feedBackLabel(text : String, c : Color) -> void:
	if $VBoxContainer/confLabel.visible == false: $VBoxContainer/confLabel.visible = true
	
	
	$VBoxContainer/confLabel.text = text
	$VBoxContainer/confLabel.add_theme_color_override("font_color", c)
	
####

func _on_add_ride_button_button_down() -> void:
	var ridename : String = str($VBoxContainer/addRideName.text)
	var des : String = str($VBoxContainer/addRideDes.text)
	var locID : String = str($VBoxContainer/addRideLoc.get_selected_id())
	var isCredit : String
	
	if $VBoxContainer/isCreditButton.button_pressed == true:
		isCredit = "1"
	else:
		isCredit = "0"
	
	#print("ID: " + str($addRideWindow/addRideLoc.get_selected_id())) # Debug
	
	if ridename == "" or des == "" or locID == "-1":
		printerr("ERR null input")
		feedBackLabel("Cannot Have Blank Inputs", Color.RED)
		return
	
	var query : String = "
	INSERT INTO RideRef 
	(\"name\", \"des\", \"location\", \"isCredit\") 
	VALUES 
	(\""+ ridename +"\", \""+ des +"\", "+ locID +","+ isCredit +")"
	
	if !DB.db.query(query):
		printerr("ERR on add ride query")
		
		#update label
		
		feedBackLabel("Error adding ride", Color.RED)
	else:
		#disable add button
		$VBoxContainer/addRideButton.disabled = true
		$VBoxContainer/addRideName.editable = false
		$VBoxContainer/addRideDes.editable = false
		$VBoxContainer/addRideLoc.disabled = true
		$VBoxContainer/isCreditButton.disabled = true
		
		feedBackLabel("Added Ride to DB", Color.GREEN)
		
		#Save Database if Android
		if(DB.isAndroid):
			DB.saveToSAF()
