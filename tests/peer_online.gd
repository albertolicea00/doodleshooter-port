extends SceneTree

# Online transport check: two DoodlePeerJS clients meet through a signalling server and open a
# WebRTC data channel. Uses a local PeerJS stand-in unless --live is passed (then 0.peerjs.com).
var deadline = 0

class Player extends Node:
	var player_name = "Online tester"
	var network: DoodleNetwork
	var packets: Array = []

	func _ready() -> void:
		network = DoodleNetwork.new()
		add_child(network)
		network.received.connect(func(packet): packets.append(packet))

	func has(kind: String) -> bool:
		return packets.any(func(packet): return packet.type == kind)

class MockSignalling extends Node:
	var listener = TCPServer.new()
	var clients: Dictionary = {}
	var pending: Array = []
	var rejected: Array = []

	func start() -> int:
		listener.listen(0, "127.0.0.1")
		return listener.get_local_port()

	func _process(_delta: float) -> void:
		while listener.is_connection_available():
			var socket = WebSocketPeer.new()
			socket.accept_stream(listener.take_connection())
			pending.append(socket)
		for socket in pending.duplicate():
			socket.poll()
			if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
				pending.erase(socket)
				var id = socket.get_requested_url().get_slice("id=", 1).get_slice("&", 0).uri_decode()
				if clients.has(id):
					# Like PeerJS: reply, then close once the reply is out (an immediate close drops it).
					socket.send_text(JSON.stringify({"type": "ID-TAKEN", "payload": {"msg": "ID is taken"}}))
					rejected.append({"socket": socket, "close_at": Time.get_ticks_msec() + 200})
					continue
				clients[id] = socket
				socket.send_text(JSON.stringify({"type": "OPEN"}))
		for entry in rejected.duplicate():
			entry.socket.poll()
			if Time.get_ticks_msec() > entry.close_at:
				entry.socket.close()
			if entry.socket.get_ready_state() == WebSocketPeer.STATE_CLOSED:
				rejected.erase(entry)
		for id in clients.keys():
			var socket: WebSocketPeer = clients[id]
			socket.poll()
			if socket.get_ready_state() == WebSocketPeer.STATE_CLOSED:
				clients.erase(id)
				continue
			while socket.get_available_packet_count() > 0:
				var packet = JSON.parse_string(socket.get_packet().get_string_from_utf8())
				if not packet is Dictionary or not packet.has("dst"):
					continue
				if clients.has(packet.dst):
					packet.src = id
					clients[packet.dst].send_text(JSON.stringify(packet))
				elif packet.type == "OFFER":
					socket.send_text(JSON.stringify({"type": "EXPIRE", "src": packet.dst}))

func _initialize() -> void:
	deadline = Time.get_ticks_msec() + 60000
	run.call_deferred()

func wait_for(condition: Callable, reason: String) -> void:
	while not condition.call():
		if Time.get_ticks_msec() > deadline:
			push_error("Online check timed out: " + reason)
			quit(1)
			await create_timer(10).timeout
		await process_frame

func run() -> void:
	var live = "--live" in OS.get_cmdline_user_args()
	var url = DoodlePeerJS.DEFAULT_SERVER
	if not live:
		DoodlePeerChannel.ice = {"iceServers": []}
		var mock = MockSignalling.new()
		root.add_child(mock)
		url = "ws://127.0.0.1:%d/peerjs" % mock.start()
	var prefix = "doodleshooterport-test-%s-" % DoodlePeerJS.random_text(6)
	var host = DoodlePeerJS.new()
	var guest = DoodlePeerJS.new()
	for client in [host, guest]:
		client.server = url
		root.add_child(client)
	var host_links: Array = []
	host.message.connect(func(kind, source, payload):
		if kind == "OFFER":
			host_links.append(DoodlePeerChannel.answer(host, source, payload))
		for link in host_links:
			if link.connection_id == payload.get("connectionId"):
				link.handle(kind, payload))
	host.connect_id(prefix + "HOST")
	guest.connect_id(prefix + "GUEST")
	await wait_for(func(): return host.open and guest.open, "signalling open")
	var link = DoodlePeerChannel.dial(guest, prefix + "HOST")
	var expired = []
	guest.message.connect(func(kind, source, payload):
		if kind == "EXPIRE":
			expired.append(source)
		elif payload.get("connectionId") == link.connection_id:
			link.handle(kind, payload))
	await wait_for(func():
		link.poll()
		for other in host_links:
			other.poll()
		return link.get_ready_state() == WebSocketPeer.STATE_OPEN and host_links.size() == 1 and host_links[0].get_ready_state() == WebSocketPeer.STATE_OPEN, "data channel open")
	link.send_text("{\"type\":\"hello\"}")
	await wait_for(func():
		host_links[0].poll()
		return host_links[0].get_available_packet_count() > 0, "packet delivery")
	assert(host_links[0].get_packet().get_string_from_utf8() == "{\"type\":\"hello\"}")
	if not live:
		var probe = DoodlePeerChannel.dial(guest, prefix + "MISSING")
		await wait_for(func(): probe.poll(); return expired.has(prefix + "MISSING"), "missing lobby expiry")
	link.close()
	for other in host_links:
		other.close()
	host.close()
	guest.close()
	if live:
		print("ONLINE PASS: live PeerJS signalling, WebRTC data channel, packet delivery")
		quit()
		return
	# Lobby flow as the game runs it: a public host on PUB0, a scan that lists it, a guest joining by code.
	var room = DoodleLanServer.new()
	root.add_child(room)
	assert(room.start(0, "127.0.0.1") == OK)
	var hosting = online(url, prefix)
	var codes: Array = []
	hosting.hosted.connect(func(code): codes.append(code))
	hosting.host(room, true)
	await wait_for(func(): return not codes.is_empty(), "public lobby claim")
	assert(codes[0] == "PUB0")
	room.code = codes[0]
	room.public = true
	var host_player = player()
	host_player.network.connect_lobby("ws://127.0.0.1:%d" % room.listener.get_local_port(), {"type": "host", "map": "jungle"})
	await wait_for(func(): return host_player.has("lobby"), "host lobby")
	# A second public host must skip the claimed slot.
	var other_room = DoodleLanServer.new()
	root.add_child(other_room)
	var second = online(url, prefix)
	second.hosted.connect(func(code): codes.append(code))
	second.host(other_room, true)
	await wait_for(func(): return codes.size() == 2, "second public slot")
	assert(codes[1] == "PUB1")
	second.close()
	other_room.queue_free()
	var scanner = online(url, prefix)
	var rooms: Array = []
	scanner.scanned.connect(func(found): rooms.append(found))
	scanner.scan()
	await wait_for(func(): return not rooms.is_empty(), "public lobby scan")
	assert(rooms[0].size() == 1 and rooms[0][0].code == "PUB0" and rooms[0][0].open and rooms[0][0].map == "jungle" and rooms[0][0].players == 1, "Scan must list only the open PUB0 room: %s" % str(rooms[0]))
	var joining = online(url, prefix)
	var guest_player = player()
	joining.joined.connect(func(channel, code): guest_player.network.connect_channel(channel, code, {"type": "join", "code": code}))
	joining.join("pub0")
	await wait_for(func(): return guest_player.packets.any(func(packet): return packet.type == "lobby" and packet.players.size() == 2), "guest joins over WebRTC")
	assert(guest_player.network.code == "PUB0" and guest_player.network.endpoint == "peerjs:PUB0")
	var failures: Array = []
	var lost = online(url, prefix)
	lost.failed.connect(func(reason): failures.append(reason))
	lost.join("ZZZZZ")
	await wait_for(func(): return not failures.is_empty(), "unknown code")
	assert(failures[0].begins_with("No lobby with that code"))
	for node in [hosting, scanner, joining, lost]:
		node.close()
	host_player.network.close()
	guest_player.network.close()
	room.stop()
	print("ONLINE PASS: local signalling, WebRTC data channel, packet delivery, missing lobby, public slots, lobby scan, guest join, unknown code")
	quit()

func online(url: String, prefix: String) -> DoodleOnline:
	var node = DoodleOnline.new()
	node.prefix = prefix
	root.add_child(node)
	node.signalling.server = url
	return node

func player() -> Player:
	var node = Player.new()
	root.add_child(node)
	return node
