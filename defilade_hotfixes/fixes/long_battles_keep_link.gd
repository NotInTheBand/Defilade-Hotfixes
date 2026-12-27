extends RefCounted
# The battle and the window of whoever hosts it are two programs, joined by a connection inside the PC. Godot 4.7.1 has a
# fault there (repaired in newer ENet, the library behind it): of a large message that arrives with a piece missing, the
# size stays counted as "waiting" for good. At 32 MB in all, that end of the connection takes in nothing any more.
# Messages that fit into one network packet never have a piece missing. So we send the large ones in pieces of our own and
# join them again at the other end. The pieces have a shape that an end without this mod can read as well. Only connections
# inside this PC are touched.

const LABEL := "Long battles don't lose their connection"
const ABOUT := "Without this, a big battle that runs for hours can freeze for the host, and then ends with \"The host stopped answering\", although nothing crashed. Changes nothing for the others in a match."
const NEEDS := {
	"res://scripts/core/net.gd": ["session", "_mp", "_peer", "_part_in/2", "Msg", "PARTS_MOST"],
	"res://scripts/core/mp_split.gd": ["i", "_outer", "_links", "_out", "_put/5"],
	"res://scripts/core/net_link_room.gd": ["full/4", "put/3"],
}
const PIECE := 1350              # with everything around it, this stays below ENet's 1392 bytes
const RAW := 3                   # how Godot marks a message that isn't its own
const HEAD := 8                  # in front of each piece: mark, kind, then number, place and count with 2 bytes each
const ROOM := 48000              # no second large message goes out while more than this would be on its way
const WAIT_MS := 400             # no word from the other end for so long: go on without it
const REST_MS := 30000           # how long we leave a link alone after pieces went over it that aren't ours

var war
var on := true
var _joins := {}                 # joined player's number -> Join
var _tree: SceneTree


# Puts messages together again. What lacks a piece is dropped, as it would be without us.
class Join:
	var number := -1
	var count := 0
	var got: Array[PackedByteArray] = []
	var kind := 0

	static func is_piece(packet: PackedByteArray, mode: int, part: int) -> bool:
		return mode != MultiplayerPeer.TRANSFER_MODE_RELIABLE and packet.size() > HEAD and packet[0] == RAW and packet[1] == part

	static func is_word(packet: PackedByteArray, mode: int, part: int) -> bool:
		return mode != MultiplayerPeer.TRANSFER_MODE_RELIABLE and packet.size() == HEAD and packet[0] == RAW \
				and packet[1] == part and packet.decode_u16(6) == 0

	# What we tell the other end: a piece that is none, with 1 at its place if that message has come to its end.
	var heard := -1
	var ended := 0

	func word() -> PackedByteArray:
		var out := PackedByteArray([RAW, kind, 0, 0, 0, 0, 0, 0])
		out.encode_u16(2, heard)
		out.encode_u16(4, ended)
		heard = -1
		return out

	func halfway() -> bool:
		return number >= 0

	# The whole message once its last piece is there, otherwise nothing.
	func take(piece: PackedByteArray) -> PackedByteArray:
		var place := piece.decode_u16(4)
		kind = piece[1]
		heard = piece.decode_u16(2)
		ended = int(place + 1 >= piece.decode_u16(6))
		if place == 0:
			number = piece.decode_u16(2)
			count = piece.decode_u16(6)
			got.clear()
		if number != piece.decode_u16(2) or count != piece.decode_u16(6) or place != got.size():
			number = -1
			return PackedByteArray()
		got.append(piece.slice(HEAD))
		if got.size() < count:
			return PackedByteArray()
		var whole := PackedByteArray([piece[0]])
		for part in got:
			whole.append_array(part)
		number = -1
		got.clear()
		return whole


# Stands between Godot's multiplayer and the connection, and does with everything else what the connection does.
class Between extends MultiplayerPeerExtension:
	var inner: ENetMultiplayerPeer
	var cutting := true
	var part := 0                # the kind that says "a piece"
	var most := 0                # never more pieces than this
	var cut := 0
	var joined := 0
	var left_out := 0
	var _way := {}               # number of the other end, once it says what came -> [[message, size, when], ...]
	var _to := 0
	var _number := 0
	var _own := {}               # number of the other end -> whether it is inside this PC
	var _rest := {}              # number of the other end -> until when we leave it alone
	var _joins := {}
	var _in: Array = []          # [packet, from, channel, mode]
	var _next := 0

	func begin(peer: ENetMultiplayerPeer) -> void:
		inner = peer
		inner.peer_connected.connect(_came)
		inner.peer_disconnected.connect(_went)

	func _came(id: int) -> void:
		peer_connected.emit(id)

	func _went(id: int) -> void:
		for kept: Dictionary in [_own, _rest, _joins, _way]:
			kept.erase(id)
		peer_disconnected.emit(id)

	func inside(id: int) -> bool:
		if not _own.has(id):
			var link := inner.get_peer(id) if id > 0 else null
			if link == null or not link.is_active():
				return false
			_own[id] = link.get_remote_address() in ["127.0.0.1", "::1"]
			# ENet leaves out messages when answers get slower. One left out piece would cost the whole message.
			if _own[id]:
				link.throttle_configure(5000, 32, 0)
		return _own[id]

	func _put_packet_script(packet: PackedByteArray) -> Error:
		var mode := inner.transfer_mode
		if mode == TRANSFER_MODE_RELIABLE:
			if packet.size() > HEAD and packet[0] == RAW and packet[1] == part:
				_rest[_to] = Time.get_ticks_msec() + REST_MS
			return inner.put_packet(packet)
		var pieces := ceili((packet.size() - 1) / float(PIECE))
		if not cutting or pieces < 2 or pieces > most or packet[0] != RAW or not inside(_to) \
				or Time.get_ticks_msec() < int(_rest.get(_to, 0)):
			return inner.put_packet(packet)
		if _no_room(packet.size()):
			left_out += 1
			return OK
		_number = (_number + 1) & 0xFFFF
		cut += 1
		var head := PackedByteArray([packet[0], part, 0, 0, 0, 0, 0, 0])
		head.encode_u16(2, _number)
		head.encode_u16(6, pieces)
		# Without ENet's own order. That one counts to 65,535 and then makes everything wait for one packet, and pieces
		# would get there within minutes. They keep their order all the same inside a PC, and Join notices if not.
		inner.transfer_mode = TRANSFER_MODE_UNRELIABLE
		var failed := OK
		for i in pieces:
			head.encode_u16(4, i)
			failed = inner.put_packet(head + packet.slice(1 + i * PIECE, 1 + (i + 1) * PIECE))
			if failed != OK:
				break
		inner.transfer_mode = mode
		return failed

	# If the other end is slow and gets more than it has room for, the rest is lost, also messages that have to arrive. After
	# too many tries with one of those ENet closes the connection. So a large message for which there is no room is left out, as
	# it would be lost. An end that never says what came gets everything.
	func _no_room(size: int) -> bool:
		if not _way.has(_to):
			return false
		var way: Array = _way[_to]
		var now := Time.get_ticks_msec()
		var on_way := 0
		for i in range(way.size() - 1, -1, -1):
			if now - way[i][2] > WAIT_MS:
				way.remove_at(i)
			else:
				on_way += way[i][1]
		if on_way > 0 and on_way + size > ROOM:
			return true
		way.append([(_number + 1) & 0xFFFF, size, now])
		return false

	# The other end says up to which message everything came or is lost.
	func _came_through(from: int, word: PackedByteArray) -> void:
		if not _way.has(from):
			_way[from] = []
		var way: Array = _way[from]
		for i in way.size():
			if way[i][0] == word.decode_u16(2):
				_way[from] = way.slice(i + word.decode_u16(4))
				return

	func _say(to: int, word: PackedByteArray) -> void:
		var channel := inner.transfer_channel
		var mode := inner.transfer_mode
		inner.set_target_peer(to)
		inner.transfer_channel = 1
		inner.transfer_mode = TRANSFER_MODE_UNRELIABLE
		inner.put_packet(word)
		inner.transfer_channel = channel
		inner.transfer_mode = mode
		inner.set_target_peer(_to)

	func _poll() -> void:
		inner.poll()
		if _next > 0:
			_in = _in.slice(_next)
			_next = 0
		while inner.get_available_packet_count() > 0:
			var from := inner.get_packet_peer()
			var channel := inner.get_packet_channel()
			var mode := inner.get_packet_mode()
			var packet := inner.get_packet()
			if Join.is_word(packet, mode, part) and inside(from):
				_came_through(from, packet)
				continue
			if Join.is_piece(packet, mode, part) and inside(from):
				if not _joins.has(from):
					_joins[from] = Join.new()
				packet = _joins[from].take(packet)
				if packet.is_empty():
					continue
				joined += 1
				mode = TRANSFER_MODE_UNRELIABLE_ORDERED
			_in.append([packet, from, channel, mode])
		for from in _joins:
			if _joins[from].heard >= 0:
				_say(from, _joins[from].word())

	func _get_available_packet_count() -> int:
		return _in.size() - _next

	func _get_packet_script() -> PackedByteArray:
		if _next >= _in.size():
			return PackedByteArray()
		_next += 1
		return _in[_next - 1][0]

	func _get_packet_peer() -> int:
		return _in[_next][1] if _next < _in.size() else 0

	func _get_packet_channel() -> int:
		return _in[_next][2] if _next < _in.size() else 0

	func _get_packet_mode() -> TransferMode:
		return _in[_next][3] if _next < _in.size() else TRANSFER_MODE_RELIABLE

	func _set_target_peer(id: int) -> void:
		_to = id
		inner.set_target_peer(id)

	func _set_transfer_channel(channel: int) -> void:
		inner.transfer_channel = channel

	func _get_transfer_channel() -> int:
		return inner.transfer_channel

	func _set_transfer_mode(mode: TransferMode) -> void:
		inner.transfer_mode = mode

	func _get_transfer_mode() -> TransferMode:
		return inner.transfer_mode

	func _is_server() -> bool:
		return inner.get_unique_id() == 1

	func _get_unique_id() -> int:
		return inner.get_unique_id()

	func _get_connection_status() -> ConnectionStatus:
		return inner.get_connection_status()

	func _is_server_relay_supported() -> bool:
		return inner.is_server_relay_supported()

	func _set_refuse_new_connections(yes: bool) -> void:
		inner.refuse_new_connections = yes

	func _is_refusing_new_connections() -> bool:
		return inner.refuse_new_connections

	func _get_max_packet_size() -> int:
		return 1 << 24

	func _disconnect_peer(id: int, now: bool) -> void:
		inner.disconnect_peer(id, now)

	func _close() -> void:
		inner.close()


func look(game) -> void:
	if _tree == null:
		_tree = game.get_tree()
		_tree.physics_frame.connect(_hand_on)   # before anything else in that step
	var session = load("res://scripts/core/net.gd").get("session")
	if not is_instance_valid(session):
		return
	var mp = session.get("_mp")
	var peer = session.get("_peer")
	if not mp is SceneMultiplayer or not peer is ENetMultiplayerPeer \
			or peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		return
	if _is_ours(mp.multiplayer_peer):
		mp.multiplayer_peer.cutting = on
	elif on and mp.multiplayer_peer == peer:
		_stand_between(mp, peer)


# Also one from before the mod was reloaded, whose script is another one.
func _is_ours(peer) -> bool:
	return peer is MultiplayerPeerExtension and "cutting" in peer


func _stand_between(mp: SceneMultiplayer, peer: ENetMultiplayerPeer) -> void:
	var between := Between.new()
	between.part = _part()
	between.most = _most()
	between.begin(peer)
	# Godot forgets who is there when its connection changes. We tell it again, and nobody else hears of it.
	var there := mp.get_peers()
	var tells := mp.server_relay
	mp.set_block_signals(true)
	mp.server_relay = false
	mp.multiplayer_peer = between
	for id in there:
		between.peer_connected.emit(id)
	mp.server_relay = tells
	mp.set_block_signals(false)


# What goes on to joined players is put together here first. They get every message whole, as without us.
func _hand_on() -> void:
	var split: Script = load("res://scripts/core/mp_split.gd")
	var it = split.get("i")
	var outer = it.get("_outer") if is_instance_valid(it) else null
	if not is_instance_valid(outer):
		_joins.clear()
		return
	if not it.can_process():
		return
	var room: Script = load("res://scripts/core/net_link_room.gd")
	var part := _part()
	var links: Dictionary = it.get("_links")
	for id in _joins.keys():
		if not links.has(id):
			_joins.erase(id)
	for id: int in links:
		var link = links[id].get("e")
		if links[id].get("up") != true or not link is ENetMultiplayerPeer:
			continue
		var until := Time.get_ticks_msec() + 3
		while true:
			link.poll()
			if link.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
				break                     # not ours to deal with
			_hand_over(it, outer, room, id, link, part)
			# The rest of a message is a moment away, and whoever reads on after us can't join it to what we have.
			if not _joins.has(id) or not _joins[id].halfway() or Time.get_ticks_msec() >= until:
				break
		if _joins.has(id) and _joins[id].heard >= 0 and link.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			link.set_target_peer(1)
			link.transfer_channel = 1
			link.transfer_mode = MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
			link.put_packet(_joins[id].word())


func _hand_over(it, outer, room: Script, id: int, link: ENetMultiplayerPeer, part: int) -> void:
	while link.get_available_packet_count() > 0:
		var channel: int = link.get_packet_channel()
		var mode: int = link.get_packet_mode()
		var packet: PackedByteArray = link.get_packet()
		if Join.is_piece(packet, mode, part):
			if not _joins.has(id):
				_joins[id] = Join.new()
			packet = _joins[id].take(packet)
			mode = MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
		# Godot's own words (7) go no further.
		if packet.is_empty() or (packet[0] & 7) == 7:
			continue
		if mode != MultiplayerPeer.TRANSFER_MODE_RELIABLE and room.call("full", outer, id, packet.size(), 2) == true:
			continue
		it.get_script().call("_put", outer, id, packet, channel, mode)
		room.call("put", outer, id, packet.size())
		it.set("_out", int(it.get("_out")) + 1)


func _part() -> int:
	return load("res://scripts/core/net.gd").get_script_constant_map()["Msg"]["PART"]


func _most() -> int:
	return load("res://scripts/core/net.gd").get_script_constant_map()["PARTS_MOST"]


func rest() -> void:
	pass                                  # a saved battle keeps nothing of this


# Switched on or off, or the mod goes. What stands between goes on joining pieces that are still on their way.
func switched(yes: bool) -> void:
	on = yes
	if yes or _tree == null:
		return
	if _tree.physics_frame.is_connected(_hand_on):
		_tree.physics_frame.disconnect(_hand_on)
	_tree = null
	_joins.clear()
	var session = load("res://scripts/core/net.gd").get("session")
	var mp = session.get("_mp") if is_instance_valid(session) else null
	if mp is SceneMultiplayer and _is_ours(mp.multiplayer_peer):
		mp.multiplayer_peer.cutting = false
