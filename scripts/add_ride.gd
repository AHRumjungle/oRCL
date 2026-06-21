extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$confLabel.visible = false
	
	#Ported but wtf did this first query do??
	DB.db.query("
	SELECT RideRef.id, RideRef.name, 
	Location.shortName AS shortLocName 
	FROM RideRef 
	INNER JOIN Location 
	ON RideRef.location = Location.id LIMIT 10")
	
	#Add Ride Location
	$addRideLoc.clear()
	
	DB.db.query("SELECT * FROM Location")
	
	var counter = 0
	for i in DB.db.query_result:
		var locname : String = str(DB.db.query_result[counter]["name"])
		var id : int = DB.db.query_result[counter]["id"]
		$addRideLoc.add_item(locname, id)
		counter = counter + 1

####

func feedBackLabel(text : String, c : Color) -> void:
	if $confLabel.visible == false: $confLabel.visible = true
	
	
	$confLabel.text = text
	$confLabel.add_theme_color_override("font_color", c)
	
####

func _on_add_ride_button_button_down() -> void:
	var ridename : String = str($addRideName.text)
	var des : String = str($addRideDes.text)
	var locID : String = str($addRideLoc.get_selected_id())
	var isCredit : String
	
	if $isCreditButton.button_pressed == true:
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
		$addRideButton.disabled = true
		
		feedBackLabel("Added Ride to DB", Color.GREEN)
		
	pass
