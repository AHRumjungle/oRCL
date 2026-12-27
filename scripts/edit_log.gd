extends Control

var logID : int

func _ready() -> void:
	
	#Do stuff if the functionScene return is not empty
	if(FS.returnDict.has("logID")):
		
		$logNotes.editable = true
		$saveLog.disabled = false
		
		handleReturnData()
		
	else:
		logID = -1
		
		$logNotes.editable = false
		$saveLog.disabled = true
		
		$queryLog.text = "No Log Selected"

####

func handleReturnData () -> void:
	logID = FS.returnDict["logID"]
	
	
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
	
	var DT = Time.get_datetime_dict_from_datetime_string(returnD["date"], false)
		
	var dateText =  str(DT["month"]) + "/" + str(DT["day"]) + "/" + str(DT["year"])
		
	$queryLog.text =  returnD["name"] + " | " + returnD["loc"] + " | " + dateText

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

	$logNotes.text = returnD["note"]

####

func _on_query_log_button_down() -> void:
	FS.functionScene(DB.queryLogScene)


func _on_save_log_button_down() -> void:
	
	var newNote = $logNotes.text
	
	print("Saving Log ID " + str(logID) + " With Note: " + newNote + "\n")
	
	var query = "
	UPDATE RCLog
	SET note = \"{0}\"
	WHERE id = {1}
	".format([newNote, str(logID)])
	
	if(!DB.db.query(query)):
		printerr("ERR on edit existing log query")
		return
	else:
		$logNotes.editable = false
		$saveLog.disabled = true
