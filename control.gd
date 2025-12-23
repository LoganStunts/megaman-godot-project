extends Node

# This script will handle sending requests to the Python backend
# and receiving the AI's responses.

var http_request: HTTPRequest
@onready var main_ui = get_node("/root/MainUI")

var conversation_id: String

func _ready():
    # Create an HTTPRequest node and add it to the scene tree.
    http_request = HTTPRequest.new()
    add_child(http_request)
    # Connect the request_completed signal to our handler function.
    http_request.request_completed.connect(self._on_request_completed)
    
    # Generate a new conversation ID for this session
    conversation_id = "convo_" + str(Time.get_unix_time_from_system()) + "_" + str(randi() % 1000)


# Function to send a query to the backend.
func send_query(user_text: String):
    var url = "https://megaman-service-780533334333.us-central1.run.app/ask"
    var headers = ["Content-Type: application/json"]
    var body_dict = {
        "text": user_text,
        "conversation_id": conversation_id
    }
    var body = JSON.stringify(body_dict)
    
    # Make the POST request.
    var error = http_request.request(url, headers, HTTPClient.METHOD_POST, body)
    if error != OK:
        main_ui.update_ai_response("An error occurred in the HTTP request.")

# Function to handle the response from the backend.
func _on_request_completed(result, response_code, headers, body):
    if response_code == 200:
        var json = JSON.parse_string(body.get_string_from_utf8())
        if json.has("response"):
            var ai_response = json["response"]
            main_ui.update_ai_response(ai_response)
        elif json.has("error"):
            main_ui.update_ai_response("Error from backend: " + json["error"])
        else:
            main_ui.update_ai_response("Received an unknown JSON response.")
    else:
        main_ui.update_ai_response("Request failed with code: " + str(response_code))