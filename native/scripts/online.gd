class_name DoodleOnline
extends Node

# Port addition: serverless online lobbies, like the original. Lobby codes are PeerJS ids, public
# lobbies claim well-known slots (PUB0..PUB15), and the hosting device runs the room authority
# (DoodleLanServer) for guests connected over WebRTC. The id prefix keeps port lobbies apart from
# the original's web lobbies, which use a different protocol.
signal hosted(code: String)
signal joined(channel: DoodlePeerChannel, code: String)
signal scanned(rooms: Array)
signal failed(reason: String)

const PREFIX = "doodleshooterport-"
const PUBLIC_SLOTS = 16
const CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"  # pragma: allowlist secret
const SCAN_TIMEOUT = 11.0
const NO_WEBRTC = "Online play needs the WebRTC library, which is missing from this build."
var prefix = PREFIX
var signalling: DoodlePeerJS
var server: DoodleLanServer
var links: Dictionary = {}
var mode = ""
var public = false
var code = ""
var attempts = 0
var dial_target = ""
var scan_links: Dictionary = {}
var rooms: Array = []
var scan_time = 0.0

static func available() -> bool:
	# The engine's WebRTCPeerConnection fails to initialize unless the GDExtension supplies one.
	return WebRTCPeerConnection.new().initialize({}) == OK

static func make_code() -> String:
	var text = ""
	for i in 5:
		text += CODE_ALPHABET[randi() % CODE_ALPHABET.length()]
	return text

func _ready() -> void:
	signalling = DoodlePeerJS.new()
	add_child(signalling)
	signalling.opened.connect(_opened)
	signalling.failed.connect(_signalling_failed)
	signalling.message.connect(_message)

func close() -> void:
	mode = ""
	for link in links.values():
		link.close()
	links.clear()
	_end_scan()
	signalling.close()

# Host a lobby; the room authority accepts each guest's channel as a peer.
func host(room_server: DoodleLanServer, is_public: bool) -> void:
	if not available():
		failed.emit(NO_WEBRTC)
		return
	close()
	mode = "host"
	server = room_server
	public = is_public
	attempts = 0
	_claim_next()

func _claim_next() -> void:
	code = ("PUB%d" % attempts) if public else make_code()
	attempts += 1
	signalling.connect_id(prefix + code)

func join(lobby_code: String) -> void:
	if not available():
		failed.emit(NO_WEBRTC)
		return
	close()
	mode = "join"
	code = lobby_code.strip_edges().to_upper()
	signalling.connect_id(prefix + "g" + DoodlePeerJS.random_text(14))

# Ask every public slot about its room without joining any of them.
func scan() -> void:
	if not available():
		failed.emit(NO_WEBRTC)
		return
	close()
	mode = "scan"
	signalling.connect_id(prefix + "g" + DoodlePeerJS.random_text(14))

func _opened() -> void:
	match mode:
		"host":
			hosted.emit(code)
		"join":
			var link = DoodlePeerChannel.dial(signalling, prefix + code)
			links[link.connection_id] = link
			dial_target = link.remote
			joined.emit(link, code)
		"scan":
			rooms.clear()
			scan_time = SCAN_TIMEOUT
			for slot in PUBLIC_SLOTS:
				var link = DoodlePeerChannel.dial(signalling, prefix + "PUB%d" % slot)
				links[link.connection_id] = link
				scan_links[link.connection_id] = {"link": link, "code": "PUB%d" % slot, "done": false, "asked": false}

func _signalling_failed(reason: String) -> void:
	if mode == "host" and reason == "unavailable-id":
		if attempts < (PUBLIC_SLOTS if public else 3):
			_claim_next()
			return
		reason = "All public lobbies are busy. Host a private one." if public else "Could not reserve a lobby code. Try again."
	elif reason == "unavailable-id":
		reason = "Could not reserve a lobby code. Try again."
	# An open match keeps its WebRTC channels; only new players lose the way in.
	if mode == "host" and not links.is_empty():
		return
	var was = mode
	mode = ""
	if was != "":
		failed.emit(reason)

func _message(kind: String, source: String, payload: Dictionary) -> void:
	var id = str(payload.get("connectionId", ""))
	if kind == "OFFER" and mode == "host" and is_instance_valid(server) and not links.has(id):
		var link = DoodlePeerChannel.answer(signalling, source, payload)
		links[id] = link
		server.add_peer(link)
	elif kind == "EXPIRE":
		for key in links.keys():
			if links[key].remote == source:
				links[key].close()
		if mode == "join" and source == dial_target:
			mode = ""
			failed.emit("No lobby with that code. Check the code with your friend.")
	elif links.has(id) and links[id].remote == source:
		links[id].handle(kind, payload)

func _end_scan() -> void:
	for entry in scan_links.values():
		entry.link.close()
		links.erase(entry.link.connection_id)
	scan_links.clear()
	scan_time = 0.0

func _process(delta: float) -> void:
	for key in links.keys():
		var link: DoodlePeerChannel = links[key]
		# The room authority polls its own peers.
		if mode != "host":
			link.poll()
		if link.get_ready_state() == WebSocketPeer.STATE_CLOSED and not scan_links.has(key):
			links.erase(key)
	if mode != "scan" or scan_time <= 0:
		return
	scan_time -= delta
	var pending = 0
	for entry in scan_links.values():
		if entry.done:
			continue
		var state = entry.link.get_ready_state()
		if state == WebSocketPeer.STATE_CLOSED:
			entry.done = true
			continue
		pending += 1
		if state != WebSocketPeer.STATE_OPEN:
			continue
		if not entry.asked:
			entry.asked = true
			entry.link.send_text(JSON.stringify({"type": "info"}))
		while entry.link.get_available_packet_count() > 0:
			var packet = JSON.parse_string(entry.link.get_packet().get_string_from_utf8())
			if packet is Dictionary and packet.get("type") == "info":
				entry.done = true
				packet.code = entry.code
				rooms.append(packet)
	if pending == 0 or scan_time <= 0:
		var found = rooms.duplicate()
		found.sort_custom(func(a, b): return int(a.get("players", 0)) > int(b.get("players", 0)))
		mode = ""
		_end_scan()
		signalling.close()
		scanned.emit(found)
