class_name DoodlePeerJS
extends Node

# Port addition: a client for the public PeerJS signalling service that the original's online mode uses.
# It only introduces players; match packets travel over direct WebRTC data channels (DoodlePeerChannel).
signal opened
signal failed(reason: String)
signal message(kind: String, source: String, payload: Dictionary)

const DEFAULT_SERVER = "wss://0.peerjs.com:443/peerjs"
const ALPHABET = "abcdefghijklmnopqrstuvwxyz0123456789"
var server = DEFAULT_SERVER
var socket = WebSocketPeer.new()
var id = ""
var open = false
var waiting = 0.0
var heartbeat = 0.0

static func random_text(length: int) -> String:
	var text = ""
	for i in length:
		text += ALPHABET[randi() % ALPHABET.length()]
	return text

func connect_id(peer_id: String) -> void:
	close()
	id = peer_id
	waiting = 12.0
	if socket.connect_to_url("%s?key=peerjs&id=%s&token=%s&version=1.5.4" % [server, id.uri_encode(), random_text(10)]) != OK:
		_fail("Could not reach the online matchmaking service. Check your Internet connection.")

func close() -> void:
	open = false
	waiting = 0.0
	socket.close()
	socket = WebSocketPeer.new()

func send(kind: String, destination: String, payload: Dictionary) -> void:
	if open and socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify({"type": kind, "dst": destination, "payload": payload}))

func _fail(reason: String) -> void:
	close()
	failed.emit(reason)

func _process(delta: float) -> void:
	socket.poll()
	# The server closes right after ID-TAKEN or ERROR, so read what it sent before checking the state.
	while socket.get_available_packet_count() > 0:
		var packet = JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if not packet is Dictionary:
			continue
		var kind = str(packet.get("type", ""))
		match kind:
			"OPEN":
				open = true
				waiting = 0.0
				opened.emit()
			"ID-TAKEN":
				_fail("unavailable-id")
				return
			"ERROR", "INVALID-KEY":
				_fail("The online matchmaking service refused the connection.")
				return
			_:
				var payload = packet.get("payload", {})
				message.emit(kind, str(packet.get("src", "")), payload if payload is Dictionary else {})
	if socket.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		if open or waiting > 0:
			_fail("Lost the connection to the online matchmaking service.")
		return
	if not open:
		waiting -= delta
		if waiting <= 0:
			_fail("Could not reach the online matchmaking service. Check your Internet connection.")
			return
	heartbeat -= delta
	if open and heartbeat <= 0:
		heartbeat = 5.0
		socket.send_text(JSON.stringify({"type": "HEARTBEAT"}))
