extends Node

const DB_URL := "https://kindestgameever-default-rtdb.europe-west1.firebasedatabase.app"

signal compliments_loaded(list: Array)
signal request_failed(status_code: int, message: String)

func get_compliments():
	var req := HTTPRequest.new()
	add_child(req)
	req.request_completed.connect(_on_compliments_loaded.bind(req), CONNECT_ONE_SHOT)
	
	var url := "%s/compliments.json" % DB_URL
	var err := req.request(url, PackedStringArray(), HTTPClient.METHOD_GET)
	if err != OK:
		req.queue_free()
		request_failed.emit(0, "start error: %d" % err)

func _on_compliments_loaded(result: int, response_code: int, _headers: PackedStringArray, raw_body: PackedByteArray, req: HTTPRequest) -> void:
	req.queue_free()
	
	if result != HTTPRequest.RESULT_SUCCESS:
		request_failed.emit(0, "network error: %d" % result)
		return
	if response_code != 200:
		request_failed.emit(response_code, raw_body.get_string_from_utf8())
		return
	
	var parsed = JSON.parse_string(raw_body.get_string_from_utf8())
	var list: Array = []
	if parsed is Dictionary:
		for key in parsed.keys():
			var entry = parsed[key]
			if entry is Dictionary && entry.has("text"):
				list.append({
					"id": str(key),
					"text": str(entry["text"]),
					"from": str(entry.get("from", "anon"))
				})
	compliments_loaded.emit(list)
