extends SceneTree
## the test wire: a host and a guest in two processes started by hand, or here the host alone against raw sockets
var ok := 0; var bad := 0
func want(s: String, b: bool) -> void:
	if b: ok += 1
	else: bad += 1; print("FAILED ", s)
func _init() -> void: run.call_deferred()
func run() -> void:
	want("listens", Link.local_host(8219)); var a := StreamPeerTCP.new(); a.connect_to_host("127.0.0.1", 8219)
	for i in 20: Link.poll(); a.poll(); await create_timer(0.01).timeout
	want("slot 1", a.get_available_bytes() == 4 and a.get_u32() == 1 and Link.open.has(1)); want("told", Link.inbox.size() == 1 and Link.inbox[0].has("new")); Link.inbox.clear()
	a.put_u32(3); a.put_data(PackedByteArray([1, 2, 3])); a.put_u32(2); a.put_data(PackedByteArray([4]))
	for i in 20: Link.poll(); a.poll(); await create_timer(0.01).timeout
	want("whole ones only", Link.inbox.size() == 1 and Link.inbox[0].data == PackedByteArray([1, 2, 3])); a.put_data(PackedByteArray([5])); Link.send(PackedByteArray([9, 9]))
	for i in 20: Link.poll(); a.poll(); await create_timer(0.01).timeout
	want("the rest", Link.inbox.size() == 2 and Link.inbox[1].data == PackedByteArray([4, 5])); want("answer", a.get_available_bytes() == 6 and a.get_u32() == 2)
	Link.inbox.clear(); a.disconnect_from_host()
	for i in 20: Link.poll(); await create_timer(0.01).timeout
	want("gone", Link.inbox.size() == 1 and Link.inbox[0].has("gone") and Link.open.is_empty())
	print("%d fine, %d FAILED" % [ok, bad]); Link.close(); quit()
