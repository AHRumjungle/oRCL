extends Control

#Is Function Scene

func _ready() -> void:
	searchLogs() #Search all due to no text in search box

func _on_back_button_fs_button_down() -> void:
	FS.returnToLastScene()




## Following Taken from browseLog scene. TODO: Remove that scene and make a detitcated scene for log data using this function scene

var itemListRef = [] #Needed in following function. Is the respected ID of the log relative to the list

func searchLogs() -> void:
	var searchBox : String = str($searchText.text)
	
	var query : String = "SELECT RCLog.ID, RCLog.date, RideRef.name, RCLog.note FROM RCLog INNER JOIN RideRef ON RClog.rideID = RideRef.id WHERE RideRef.name LIKE \"%"+ searchBox +"%\""
	
	#Date
	query = query + " OR RCLog.date LIKE \"%"+ searchBox +"%\""
	
	
	#Deced by most recent date
	query += "ORDER BY RClog.date DESC"
	
	
	if !DB.db.query(query):
		print("ERR in Log Search")
	
	#Clear List
	$itemList.clear()
	itemListRef.clear()
	
	#No Result
	if DB.db.query_result == []:
		$itemList.add_item("No Results")
		$itemList.set_item_disabled(0, true)
	
	for i in DB.db.query_result:
		print(i)
		itemListRef.append(int(i["id"]))
		
		var text : String = ""
		
		var DT = Time.get_datetime_dict_from_datetime_string(i["date"], false)
		
		text = text + str(DT["month"]) + "/" + str(DT["day"]) + "/" + str(DT["year"]) + " | "
		
		text = text + i["name"]
		
		#text = text + i["note"]
		
		$itemList.add_item(text)
	pass





func _on_search_button_button_down() -> void:
	searchLogs()


func _on_item_list_item_clicked(index: int, _at_position: Vector2, _mouse_button_index: int) -> void:
	print("Selected Log ID: " + str(itemListRef[index]))
	FS.returnDict = {"logID" : itemListRef[index]}
	FS.returnToLastScene()
