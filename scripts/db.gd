extends Node

var db : SQLite

var uriPath : String = "" #For use in android

var databasePath : String = "res://database.db" 
#Will be the path the sqlite libary touchs. Do not use URI here

var saveFilePath : String = "res://databasePath.save"

var appStart = true #For app start popups
var noDB = false
var isAndroid = false

var persistant : Dictionary

var localPersistance : Dictionary
#For between scene data

#region Scene File Vars
const appScene : NodePath = "res://scenes/app.tscn"
const browseLogScene : NodePath = "res://scenes/browseLog.tscn"
const queryRideScene : NodePath = "res://scenes/queryRide.tscn"
const queueTimerScene : NodePath = "res://scenes/queueTimer.tscn"
const rideStatsScene : NodePath = "res://scenes/rideStats.tscn"
const statsScene : NodePath = "res://scenes/stats.tscn"
const settingsScene : NodePath = "res://scenes/settings.tscn"
const addLocationScene : NodePath = "res://scenes/addLocation.tscn"
const editLogScene : NodePath = "res://scenes/editLog.tscn"
const queryLogScene : NodePath = "res://scenes/queryLog.tscn"
#endregion

const SAFLocalDatabasePath : String = "user://database.db"

#DB Layout
#TODO Add Manufacture Table, add ride type tabel

var RCLogTable : String = "CREATE TABLE IF NOT EXISTS \"RCLog\" (\"id\"	INTEGER NOT NULL UNIQUE,\"date\"	TEXT NOT NULL,\"rideID\"	INTEGER NOT NULL,\"note\"	BLOB,PRIMARY KEY(\"id\" AUTOINCREMENT),FOREIGN KEY(\"rideID\") REFERENCES \"RideRef\"(\"id\"));"

var RideRefTable : String = "CREATE TABLE IF NOT EXISTS \"RideRef\" (\"id\"	INTEGER NOT NULL UNIQUE,\"name\"	TEXT NOT NULL,\"des\"	BLOB,\"location\"	INTEGER, \"isCredit\"	INTEGER, PRIMARY KEY(\"id\" AUTOINCREMENT),FOREIGN KEY(\"location\") REFERENCES \"Location\"(\"id\"));"

var LocationTable : String = "CREATE TABLE IF NOT EXISTS \"Location\" (\"id\"	INTEGER NOT NULL UNIQUE,\"name\"	TEXT NOT NULL,\"shortName\"	TEXT NOT NULL,PRIMARY KEY(\"id\" AUTOINCREMENT));"

# Init DB and stuff
func _ready() -> void:
	
	
	if OS.get_name() in ["Android"]:
		isAndroid = true
		saveFilePath = "user://databasePath.save" #Change res: to user: when exporting to android


	
	#Load Persistant Data
	if FileAccess.file_exists(saveFilePath):
		var file = FileAccess.open(saveFilePath, FileAccess.READ)
		var inJSONString = file.get_as_text()
		file.close()
		
		var JSONHolder = JSON.new()
		var parseError = JSONHolder.parse(inJSONString)
		
		if(parseError == OK):
			print("Loaded JSON")
			persistant = JSONHolder.data
		else:
			printerr("Failed to load JSON: " + type_convert(parseError, TYPE_STRING))
	
	if persistant == null:
		persistant = {} # Prevent error on next if
	
	#Database persistance
	if(persistant.has("dbPath")):
		onNewDBPath(str(persistant["dbPath"]), false)
		noDB = false
	else:
		print("No Saved Path, opening settings")
		noDB = true
	pass

####

func savePersistantFile() -> void:
	if persistant == null:
		persistant = {}
	
	var pJSON = JSON.new()
	
	var pJSONString = pJSON.stringify(persistant)
	
	print("Saving persistant data: " + pJSONString)
	
	var file = FileAccess.open(saveFilePath, FileAccess.WRITE)
	file.resize(0) #deletes existing data
	file.store_string(pJSONString)
	file.close()

####

# On Close
func _exit_tree() -> void:
	print("EXIT!")
	
	if(db == null):
		return
	
	if(isAndroid):
		saveToSAF()
	
	db.close_db()

####

func initDB() -> void:
		#Create tables if not exists
	if !db.query(RCLogTable):
		print("ERR creating RCLog table")
	
	if !db.query(RideRefTable):
		print("ERR creating RideRef table")
		
	if !db.query(LocationTable):
		print("ERR creating Location table")
	pass

####

func saveDBPath(path : String):
	
	persistant["dbPath"] = path
	
	savePersistantFile()
	pass

####

## Removes any possibilty for the string to escape into the SQL query. (Prevents accidental injection)
func sterilizeStringForQuery(s : String) -> String:
	
	var removeEscpaeChar = s.replace("\\", "")
	
	var quoteFix = removeEscpaeChar.replace("\"", "\'")
	
	return quoteFix

####

## Makes a local .db file in app storage for use of the libary
func makeWorkingDBFileSAF(uri : String) -> bool:
	
	var oldUri = uri
	uriPath = uri
	
	SAFPersistant(uriPath)
	
	var source = FileAccess.open(uriPath, FileAccess.READ)
	
	if (source == null):
		printerr("ERR URI source is null")
		uri = oldUri
		return false
	
	var destination = FileAccess.open(
		SAFLocalDatabasePath,
		FileAccess.WRITE
	)
	
	if (destination == null):
		printerr("ERR on local working database file")
		source.close()
		uri = oldUri
		return false
	
	var data = source.get_buffer(source.get_length())
	source.close()
	
	destination.store_buffer(data)
	destination.close()
	
	databasePath = SAFLocalDatabasePath
	
	return true

####

func saveToSAF() -> bool:
	
	if (!isAndroid || uriPath.is_empty()):
		return false
	
	if (db == null):
		printerr("SQLite database not initialized")
		return false
	
	var backupPath = "user://database_export.db"
	
	#Create consistent SQLite backup
	if (!db.backup_to(backupPath)):
		printerr("SQLite backup failed: ", db.error_message)
		return false
	
	#Read backup
	var local = FileAccess.open(backupPath, FileAccess.READ)
	
	if (local == null):
		printerr("Could not open local backup")
		return false
	
	var data = local.get_buffer(local.get_length())
	local.close()
	
	#Write to SAF
	var destination = FileAccess.open(uriPath, FileAccess.WRITE)
	
	if (destination == null):
		printerr("Could not open SAF destination")
		return false
	
	destination.store_buffer(data)
	destination.close()
	
	print("Database successfully synchronized with SAF")
	
	return true

####

func SAFPersistant(uri : String) -> void:
	var android_runtime = Engine.get_singleton("AndroidRuntime")
	var success = android_runtime.updatePersistableUriPermission(
			uri,
			true
		)

	print("Permission persisted: ", success)

####

func onNewDBPath(path: String, isNewDb: bool) -> bool:

	print("Opening DB at: ", path)

	var oldDb = databasePath

	if (db != null):
		db.close_db()
	
	if (isAndroid):
		uriPath = path
		
		if (isNewDb):
			if(!makeWorkingDBFileSAF(path)): #Will copy empty file but will have permission
				printerr("Could not copy empty new database")
				return false
			#databasePath = SAFLocalDatabasePath #Touched by above
			
			db = SQLite.new()
			db.path = databasePath
			
			if (!db.open_db()):
				printerr("Could not create local database")
				return false
			
			initDB()
			
			if (!saveToSAF()):
				printerr("Could not initialize SAF database")
				return false
		
		else:
			if (!makeWorkingDBFileSAF(path)):
				printerr("Could not import SAF database")
				return false
			
			db = SQLite.new()
			db.path = SAFLocalDatabasePath
			
			if (!db.open_db()):
				printerr("Could not open imported database")
				return false
	
	else:
		#Not Andriod
		
		databasePath = path
		
		db = SQLite.new()
		db.path = databasePath
		
		if (!db.open_db()):
			printerr("Could not open database: ", path)
			databasePath = oldDb
			return false
		
		if (!isNewDb):
			initDB()
	
	saveDBPath(path)
	noDB = false
	
	return true
