class_name DoodlePeerChannel
extends RefCounted

# Port addition: one WebRTC data channel to another player, negotiated through DoodlePeerJS.
# It answers like a WebSocketPeer so DoodleNetwork and DoodleLanServer can use it unchanged.
# The original's public STUN servers; local tests clear them.
static var ice = {"iceServers": [{"urls": ["stun:stun.l.google.com:19302", "stun:stun1.l.google.com:19302", "stun:stun.cloudflare.com:3478"]}]}
var signalling: DoodlePeerJS
var remote = ""
var connection_id = ""
var peer = WebRTCPeerConnection.new()
var channel: WebRTCDataChannel
var closed = false

static func dial(via: DoodlePeerJS, remote_id: String) -> DoodlePeerChannel:
	var link = DoodlePeerChannel.new()
	link.signalling = via
	link.remote = remote_id
	link.connection_id = "dc_" + DoodlePeerJS.random_text(12)
	if link._setup():
		link._adopt(link.peer.create_data_channel(link.connection_id, {"negotiated": false}))
		link.peer.create_offer()
	return link

static func answer(via: DoodlePeerJS, remote_id: String, offer: Dictionary) -> DoodlePeerChannel:
	var link = DoodlePeerChannel.new()
	link.signalling = via
	link.remote = remote_id
	link.connection_id = str(offer.get("connectionId", ""))
	var sdp = offer.get("sdp", {})
	if link._setup() and sdp is Dictionary:
		link.peer.set_remote_description("offer", str(sdp.get("sdp", "")))
	return link

func _setup() -> bool:
	if peer.initialize(ice) != OK:
		closed = true
		return false
	peer.session_description_created.connect(_local_description)
	peer.ice_candidate_created.connect(_local_candidate)
	peer.data_channel_received.connect(_adopt)
	return true

func _adopt(received: WebRTCDataChannel) -> void:
	if received == null:
		closed = true
		return
	channel = received
	channel.write_mode = WebRTCDataChannel.WRITE_MODE_TEXT

func _local_description(kind: String, sdp: String) -> void:
	peer.set_local_description(kind, sdp)
	signalling.send(kind.to_upper(), remote, {"sdp": {"type": kind, "sdp": sdp}, "type": "data", "connectionId": connection_id, "label": connection_id, "reliable": true, "serialization": "raw", "browser": "godot"})

func _local_candidate(media: String, index: int, candidate: String) -> void:
	signalling.send("CANDIDATE", remote, {"candidate": {"candidate": candidate, "sdpMid": media, "sdpMLineIndex": index}, "type": "data", "connectionId": connection_id})

func handle(kind: String, payload: Dictionary) -> void:
	if closed:
		return
	if kind == "ANSWER" and payload.get("sdp") is Dictionary:
		peer.set_remote_description("answer", str(payload.sdp.get("sdp", "")))
	elif kind == "CANDIDATE" and payload.get("candidate") is Dictionary:
		var candidate: Dictionary = payload.candidate
		peer.add_ice_candidate(str(candidate.get("sdpMid", "")), int(candidate.get("sdpMLineIndex", 0)), str(candidate.get("candidate", "")))

func poll() -> void:
	if not closed:
		peer.poll()

func get_ready_state() -> int:
	if closed or peer.get_connection_state() in [WebRTCPeerConnection.STATE_FAILED, WebRTCPeerConnection.STATE_CLOSED]:
		return WebSocketPeer.STATE_CLOSED
	if channel == null:
		return WebSocketPeer.STATE_CONNECTING
	# WebRTCDataChannel and WebSocketPeer number their connecting/open/closing/closed states alike.
	return channel.get_ready_state()

func send_text(text: String) -> void:
	if get_ready_state() == WebSocketPeer.STATE_OPEN:
		channel.put_packet(text.to_utf8_buffer())

func get_available_packet_count() -> int:
	return channel.get_available_packet_count() if channel != null else 0

func get_packet() -> PackedByteArray:
	return channel.get_packet()

func close(_code: int = 1000, _reason: String = "") -> void:
	closed = true
	if channel != null:
		channel.close()
	peer.close()
