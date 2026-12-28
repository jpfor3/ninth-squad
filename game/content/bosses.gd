class_name Bosses
## i = 0 for wave 5, 1 for wave 10, ... : Foreman, Iron Colossus, Brood Mother, and round again with more health
static func make(i: int) -> Boss:
	var k := 1.0 + i * 1.1
	match i % 3:
		1: return Colossus.new().start(k)
		2: return Brood.new().start(k)
	return Boss.new().start(k)
