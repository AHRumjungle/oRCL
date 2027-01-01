extends Control

var logID : int
var newRideID : int
var DT : Dictionary #Date and time from the log

@onready var queryRide = $VBoxContainer/queryRide
@onready var logNotes = $VBoxContainer/logNotes
@onready var saveLog = $VBoxContainer/saveLog
@onready var deleteLog = $VBoxContainer/deleteLog
@onready var monthSel = $VBoxContainer/HBoxContainer/month
@onready var daySel = $VBoxContainer/HBoxContainer/day
@onready var hourSel = $VBoxContainer/HBoxContainer/hour
@onready var minuteSel = $VBoxContainer/HBoxContainer/minute

func _ready() -> void:
	
	#Hide feedback label
	$feedbackLabel.visible = false
	
	#Do stuff if the log functionScene return is not empty
	if(FS.returnDict.has("logID") || DB.localPersistance.has("logID")):
		
		enableDisableFields(true)
		
		#Check if rideSelect function scene
		if(FS.returnDict.has("rideID")):
			newRideID = FS.returnDict["rideID"]
		else:
			newRideID = -1
		
		handleReturnData()
		
	else:
		logID = -1
		
		enableDisableFields(false)
		
		$queryLog.text = "No Log Selected"

####

func enableDisableFields(toggle : bool):
	if(toggle):
		#Can Edit
		logNotes.editable = true
		saveLog.disabled = false
		queryRide.disabled = false
		monthSel.disabled = false
		daySel.editable = true
		hourSel.editable = true
		minuteSel.editable = true
		deleteLog.disabled = false
	else:
		#Can NOT edit
		logNotes.editable = false
		saveLog.disabled = true
		queryRide.disabled = true
		monthSel.disabled = true
		daySel.editable = false
		hourSel.editable = false
		minuteSel.editable = false
		deleteLog.disabled = true

###

func handleReturnData () -> void:
	
	if(FS.returnDict.has("logID")):
		logID = FS.returnDict["logID"]
	elif(DB.localPersistance.has("logID")):
		logID = DB.localPersistance["logID"]
		DB.localPersistance.erase("logID")
	
	
	#Add ride name to logID button
	var query : String = "
		SELECT RideRef.name AS name, Location.shortName AS loc, RCLog.date AS date
		FROM RCLog
		INNER JOIN RideRef ON RCLog.rideID = RideRef.id
		INNER JOIN Location ON RideRef.location = Location.id
		WHERE RCLog.id = %f
	" % (logID)
		
		
	if(!DB.db.query(query)):
		printerr("ERR on ride name given log id")
		return
	
	var returnD = DB.db.query_result[0]
	
	DT = Time.get_datetime_dict_from_datetime_string(returnD["date"], false)
		
	var dateText =  str(DT["month"]) + "/" + str(DT["day"]) + "/" + str(DT["year"])
		
	$queryLog.text =  returnD["name"] + " | " + returnD["loc"] + " | " + dateText

	#Update Date/Time Feilds
	
	monthSel.select(DT["month"])
	daySel.value = DT["day"]
	hourSel.value = DT["hour"]
	minuteSel.value = DT["minute"]
	

	#Also change queryRideButton name
	if(newRideID != -1):
		
		query = "
			SELECT 
				RideRef.name AS name,
				Location.shortName AS loc
			FROM RideRef
			INNER JOIN Location ON RideRef.location = Location.id
			WHERE RideRef.id = %f
		" % newRideID
		
		if(!DB.db.query(query)):
			printerr("ERR on ride ID name query")
			return
		
		queryRide.text = DB.db.query_result[0]["name"] + " | " + DB.db.query_result[0]["loc"]
	else:
		queryRide.text = returnD["name"] + " | " + returnD["loc"]

	#Retrive Log Data as object
	
	query = "
		SELECT
			RCLog.date AS date,
			RCLog.note AS note,
			RCLog.rideID AS rideID
		FROM RCLog
		WHERE RCLog.id = %f
		LIMIT 1
	" % (logID)
	
	if(!DB.db.query(query)):
		printerr("ERR on RCLog data query")
		return
	
	if(DB.db.query_result.size() != 1):
		printerr("ERR on query return of size 0 on known log")
		return
	
	returnD = DB.db.query_result[0]
	
	logNotes.text = returnD["note"]
	
	#Remove return data. Good practice
	FS.returnDict.clear()

####

func _on_query_log_button_down() -> void:
	FS.functionScene(DB.queryLogScene)

####

func _on_save_log_button_down() -> void:
	
	var newNote = DB.sterilizeStringForQuery(logNotes.text) 
	
	
	print("Saving Log ID " + str(logID) + " With Note: " + newNote + "\n")
	
	var newTime : Dictionary = DT
	
	newTime["month"] = monthSel.selected
	newTime["day"] = daySel.value
	newTime["hour"] = hourSel.value
	newTime["minute"] = minuteSel.value
	
	var timeString = Time.get_datetime_string_from_datetime_dict(newTime, false)
	
	
	var query : String
	
	if(newRideID == -1):
		query = "
			UPDATE RCLog
			SET 
				note = \"{0}\",
				date = \"{1}\"
			WHERE id = {2}
		".format([newNote, timeString, str(logID)])
	else:
		
		print("Saving with new RideID: " + str(newRideID))
		
		query = "
			UPDATE RCLog
			SET
				note = \"{0}\",
				date = \"{1}\",
				rideID = {2}
			WHERE id = {3}
		".format([newNote, timeString, str(newRideID), str(logID)])
		
	
	if(!DB.db.query(query)):
		printerr("ERR on edit existing log query")
		
		$feedbackLabel.visible = true
		$feedbackLabel.add_theme_color_override("font_color", Color(255,0,0))
		$feedbackLabel.text = "ERR on edit existing log query"
		
		return
	else:
		enableDisableFields(false)
		
		$feedbackLabel.visible = true
		$feedbackLabel.add_theme_color_override("font_color", Color(0,255,0))
		$feedbackLabel.text = "Log Saved Successfully"
		
		#Save Database if Android
		if(DB.isAndroid):
			DB.saveToSAF()

####

func _on_query_ride_button_down() -> void:
	DB.localPersistance["logID"] = logID
	FS.functionScene(DB.queryRideScene)

####

func _on_cancel_button_button_down() -> void:
	$deleteLogConfPannel.visible = false

####

func _on_delete_log_button_down() -> void:
	$deleteLogConfPannel.visible = true

####

func _on_delete_button_button_down() -> void:
	#Deletes the currently selected log
	
	if(logID == -1):
		push_warning("Trying to delete logID of value -1")
		return
	
	
	var query = "
	DELETE FROM RCLog
	WHERE id = {0}
	".format([str(logID)])
	
	if(!DB.db.query(query)):
		printerr("ERR on log delete query")
	else:
		enableDisableFields(false)
		
		#Close Confirmation Window
		$deleteLogConfPannel.visible = false
		
		$feedbackLabel.visible = true
		$feedbackLabel.add_theme_color_override("font_color", Color(0,255,0))
		$feedbackLabel.text = "Log Deleted Successfully"
		
		#Save Database if Android
		if(DB.isAndroid):
			DB.saveToSAF()
