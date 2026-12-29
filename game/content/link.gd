class_name Link
## The wire between the phones of up to four players in one network. Star shape: everybody talks to the host (slot 0), the host passes on.
## Messages are bytes, they arrive complete, in order and once. Nothing in here knows the game.
## Two ways to carry them: WebRTC between browsers (page/link.js), and TCP on this computer for tests (--host=8200, --join=8200).
const MOST := 4
static var role := ""               # "", "host" or "guest"
static var slot := 0                # who I am: 0 is the host
static var open := {}               # slot -> true while the line stands. A guest only knows slot 0
static var inbox: Array = []        # {"from": slot, "data": PackedByteArray}, also {"from": slot, "gone": true} and {"from": slot, "new": true}
static var _srv: TCPServer
static var _tcp := {}               # slot -> StreamPeerTCP
static var _buf := {}               # slot -> bytes that are not a whole message yet
static func active() -> bool: return role != ""
static func close() -> void:
	for s in _tcp: _tcp[s].disconnect_from_host()
	if _srv: _srv.stop()
	_srv = null; _tcp.clear(); _buf.clear(); open.clear(); inbox.clear(); role = ""; slot = 0
## to = slot, or -1 for everybody on the line
static func send(data: PackedByteArray, to := -1) -> void:
	for s in _tcp: if (to < 0 or to == s) and open.has(s): _tcp[s].put_u32(data.size()); _tcp[s].put_data(data)
## call once per frame, then empty the inbox
static func poll() -> void:
	if _srv and _srv.is_connection_available() and _tcp.size() < MOST - 1:
		var n := 1
		while _tcp.has(n): n += 1
		var p := _srv.take_connection(); p.set_no_delay(true); p.put_u32(n); _tcp[n] = p; _buf[n] = PackedByteArray(); open[n] = true; inbox.append({"from": n, "new": true})
	for s in _tcp.keys():
		var p: StreamPeerTCP = _tcp[s]; p.poll()
		if p.get_status() == StreamPeerTCP.STATUS_CONNECTING: continue
		if p.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			_tcp.erase(s); if open.erase(s): inbox.append({"from": s, "gone": true})
			continue
		var n := p.get_available_bytes(); if n > 0: _buf[s].append_array(p.get_data(n)[1])
		if role == "guest" and not open.has(0) and _buf[s].size() >= 4: slot = _buf[s].decode_u32(0); _buf[s] = _buf[s].slice(4); p.set_no_delay(true); open[0] = true; inbox.append({"from": 0, "new": true})
		while open.has(s) and _buf[s].size() >= 4 and _buf[s].size() >= 4 + _buf[s].decode_u32(0):
			var k: int = _buf[s].decode_u32(0); inbox.append({"from": s, "data": _buf[s].slice(4, 4 + k)}); _buf[s] = _buf[s].slice(4 + k)
## tests only: both ends on this computer
static func local_host(port: int) -> bool: close(); role = "host"; _srv = TCPServer.new(); return _srv.listen(port, "127.0.0.1") == OK
static func local_join(port: int) -> bool: close(); role = "guest"; var p := StreamPeerTCP.new(); _tcp[0] = p; _buf[0] = PackedByteArray(); return p.connect_to_host("127.0.0.1", port) == OK
