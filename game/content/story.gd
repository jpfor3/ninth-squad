class_name Story
## Six chapters of six missions: what is said, what must be done, what opens afterwards, and the rules for each kind of goal.
## kind: hold (parts waves), points (stand in circles), carry (bring crates home), escort (a cart), hunt (one marked rat), guard (keep a thing safe for "time" seconds), boss
const W := Vector2(330, 520)
const E := Vector2(1270, 520)
const N := Vector2(800, 270)
const S := Vector2(800, 770)
const GOAL := Color("d9a0ff")      # only goals use this colour
const CH := [
	{"title": "Station Nine", "map": 0, "after": "The first district is quiet. The Foreman had blankets in his cab, enough for forty. Nobody at command wants to talk about it.", "plot": "Rook is the last of the Eighth Squad. Marshal Ivory gives him an empty fire station, a district to win back and no reinforcements.", "missions": [
		{"name": "First Night", "type": "Hold", "kind": "hold", "parts": 3, "more": 0, "soft": 0.75, "level": 1, "goal": "Survive three waves outside the fire station.", "talk": [["ivory", "Rook. You're the only one who made it back, so the station is yours now. Hold it tonight."], ["rook", "On my own? With what?"], ["ivory", "Whatever's still in there. I can't send you anyone."]], "opens": [["bag", 4]]},
		{"name": "Empty Shelves", "type": "Salvage", "kind": "carry", "pts": [Vector2(620, 500), E, S], "home": Vector2(226, 285), "to": "station door", "level": 2, "goal": "Bring three supply crates back to the station.", "talk": [["rook", "Okay, three crates out there. They're heavy, so one at a time, and I won't be quick."]], "opens": [["slot", "body"]]},
		{"name": "Eleven Days", "type": "Rescue", "kind": "points", "pts": [E], "time": 9.0, "soft": 0.75, "crowd": 5, "friend": "boulder", "level": 2, "then": [{"kind": "run", "pts": [Vector2(226, 285)], "tell": "Bring Boulder to the station door", "most": 7, "say": ["He is free", "Walk him home to the station door."]}], "goal": "Reach Boulder and break his wall open.", "talk": [["boulder", "Hello? Is somebody there? I've been behind this wall for eleven days."], ["rook", "I hear you! Stay where you are, I'll get you out."]], "opens": [["hero", "boulder"]]},
		{"name": "The Butcher's Corner", "type": "Siege", "kind": "points", "pts": [N, E, S], "time": 6.0, "level": 3, "sign": ["sandbags"], "then": [{"kind": "points", "pts": [N], "time": 8.0, "sign": ["sandbags"], "word": "Held", "say": ["They want it back", "Hold the north barricade against the Shield rats."]}], "goal": "Take three barricades from the Shield rats.", "talk": [["boulder", "Careful, those ones have shields. Shooting them from the front does nothing."], ["rook", "So we go around them?"], ["boulder", "Or put down a mousetrap. They never look at their paws."]], "opens": [["gun", "launcher"]]},
		{"name": "Water for the Station", "type": "Escort", "kind": "escort", "pts": [W, E], "pace": 18.0, "level": 3, "stops": 14.0, "goal": "Walk the water cart across the district.", "talk": [["rook", "We need to stay next to the cart, or it stops."], ["boulder", "Fine by me. I'm not fast anyway."], ["sonjimon", "Mm? Oh, hey. Sorry, I fell asleep behind the barrels. Where are we going?"]], "last": [["rook", "Did you just pull six rats off the cart with a fishing line?"], ["sonjimon", "Was it six? I wasn't really counting."], ["boulder", "Rook, can she stay with us?"], ["sonjimon", "Do you have somewhere sunny to lie down? Then sure."]], "opens": [["hero", "sonjimon"], ["core", "fire"]]},
		{"name": "Wrecking Day", "type": "Boss", "kind": "boss", "boss": 0, "tough": 1.5, "level": 5, "goal": "Stop The Foreman before he reaches the station.", "talk": [["boulder", "Do you hear that? I think they've got a wrecking ball."], ["rook", "That thing has to get stuck sooner or later. When it does, shoot the chain."]], "last": [["boulder", "Rook, come and look at this. His cab is full of blankets. There must be forty."], ["rook", "Blankets? What does he need those for?"], ["ivory", "Good work, both of you. Now leave the machine alone. That's an order."]], "opens": [["slot", "feet"], ["trap", "glue"]]}]},
	{"title": "Night Freight", "map": 1, "after": "The trains have stopped. Sable carried the last eggs out herself and sent them north, away from the noise below.", "plot": "Trains without drivers run every night. Ash has counted them from the signal tower, and the numbers do not fit an army: most wagons carry nests and young.", "missions": [
		{"name": "Dead Timetable", "type": "Hold", "kind": "hold", "parts": 3, "more": 20, "level": 4, "train": 13.0, "mix": ["bomber", "bomber", "shield", "spitter", "spitter"], "goal": "Survive three waves. A freight train runs all the time.", "talk": [["ivory", "All their supplies come in by train. I want that line shut down."], ["rook", "There's nobody in the cabs. Who's driving them?"], ["ivory", "I don't know, and it doesn't matter. Just stop them."]], "opens": [["gun", "smg"]]},
		{"name": "Loose Couplings", "type": "Sabotage", "kind": "points", "pts": [W, N, E, S], "time": 4.0, "level": 5, "sign": ["lever_train"], "cut": true, "most": 23, "mix": ["spitter"], "squads": [["shield", "shield", "spitter", "spitter"], ["bomber", "bomber", "trooper", "trooper"]], "goal": "Cut four couplings and send the wagons rolling.", "talk": [["boulder", "There are four couplings. You cut them, and I'll keep the rats busy."], ["rook", "Shout if it gets too much."]], "opens": [["trap", "nails"], ["collar", "ninth"]]},
		{"name": "Signal Tower", "type": "Rescue", "kind": "points", "pts": [N], "time": 9.0, "friend": "ash", "level": 6, "most": 23, "mix": ["bomber", "spitter", "spitter"], "squads": [["shield", "shield", "spitter", "spitter"], ["bomber", "bomber", "bomber", "trooper"]], "then": [{"kind": "run", "pts": [Vector2(110, 525)], "front": [1500.0, -1.0, 62.0], "most": 13, "say": ["The tower falls", "Run west, along the track."]}], "goal": "Reach Ash before the tower is overrun.", "talk": [["ash", "Hello, anyone? This is the signal tower. They're on the stairs, and I ran out of tea yesterday."], ["rook", "This is Rook, Ninth Squad. We're on our way. How many are there?"], ["ash", "Rats? No idea. Trains? Ninety-one so far."]], "opens": [["hero", "ash"]]},
		{"name": "Lines Down", "type": "Relay", "kind": "points", "pts": [W, S, E, N], "time": 5.0, "sign": ["lever_volt"], "wire": true, "level": 6, "mix": ["spitter"], "squads": [["medic", "shield", "shield"], ["bomber", "trooper", "trooper"]], "goal": "Power four masts. The wire between them burns rats.", "talk": [["ash", "If you get those masts running, I can listen in on the rats. They're using our old radio channel."], ["rook", "And the wires in between?"], ["ash", "Oh, don't touch those. They'll fry anything that walks through. Rats too, luckily."]], "opens": [["core", "storm"], ["spells", ""]]},
		{"name": "Sticky Fingers", "type": "Hunt", "kind": "hunt", "target": "brute", "tough": 1.5, "level": 7, "trick": "drop", "mix": ["thief", "bomber"], "squads": [["thief", "thief", "shield"], ["spitter", "bomber", "bomber"]], "goal": "Catch the brute who took your supplies.", "talk": [["tick", "It wasn't me! Okay, it was me. But then that big guy took it all off me!"], ["rook", "Which big guy?"], ["tick", "That one! The one running away!"]], "opens": [["bag", 6], ["trap", "cheese"], ["stall", ""]]},
		{"name": "The Nursery", "type": "Boss", "kind": "boss", "boss": 2, "tough": 1.3, "level": 8, "mix": ["spitter", "bomber", "brute"], "goal": "Face the Brood Mother in the yard.", "talk": [["sable", "I've been treating the sick here, cats and rats. They all keep saying the floor is gone."], ["rook", "What does that mean?"], ["sable", "I don't know yet. But the big one in the yard has young ones with her. She won't back down."]], "last": [["sable", "She was only trying to protect them. I'll take the eggs somewhere safe, up north."], ["ash", "I finally worked out their radio messages. It's the same thing over and over. The floor is gone."], ["rook", "That's what your patients said. We need to find out what's going on down there."]], "opens": [["hero", "sable"], ["gun", "sprayer"], ["collar", "magnet"]]}]},
	{"title": "Black Water", "map": 2, "after": "The ships still float. Flint made sure of it, whatever the report to Ivory says.", "plot": "The rats are building ships. Flint was forced to weld for them. The cargo lists show food, blankets and no weapons, and Ivory still orders the ships sunk.", "missions": [
		{"name": "Low Tide", "type": "Siege", "kind": "points", "pts": [W, S, E], "time": 4.5, "level": 8, "sign": ["sandbags"], "tide": true, "goal": "Take the three piers while they are dry.", "talk": [["ivory", "Those ships must not leave the harbour. Sink them all."], ["sable", "Does she even know what's on them?"], ["rook", "I don't think she wants to. Come on, before the water's back."]], "opens": [["slot", "head"], ["gun", "harpoon"]]},
		{"name": "Wet Wires", "type": "Relay", "kind": "points", "pts": [N, W, S, E], "time": 5.0, "level": 9, "sign": ["lever_volt"], "goal": "Bring power to the crane across the dock.", "new": "umbrella", "talk": [["ash", "We need power over at that crane. And please watch the puddles, I'm serious."], ["boulder", "Why do some of them have umbrellas? It isn't even raining."], ["ash", "They bounce our shots back with them. Get behind them, or wait until they close it."]], "opens": [["core", "frost"], ["trap", "shock"]]},
		{"name": "Welder's Mark", "type": "Rescue", "kind": "points", "pts": [S], "time": 9.0, "friend": "flint", "level": 9, "then": [{"kind": "guard", "pts": [Vector2(800, 520)], "what": "engine", "thing": "mark_engine_1", "hp": 1500.0, "time": 32.0, "say": ["Flint needs a minute", "Keep the rats off the engine while he works."]}], "goal": "Free Flint from the dry dock.", "talk": [["flint", "Finally! They had me welding ships. I hid a wrench in every engine, and they only noticed at number nine."], ["boulder", "Nine? Then you'll fit right in with us."]], "opens": [["hero", "flint"], ["gun", "pistols"], ["trap", "turret"]]},
		{"name": "Iron Shopping", "type": "Salvage", "kind": "carry", "pts": [Vector2(560, 560), N, E, S], "home": Vector2(230, 280), "to": "workshop", "level": 10, "goal": "Collect four engine parts.", "new": "netter", "talk": [["flint", "Get me four engine parts and I'll build you something really nasty."], ["sable", "Watch out for the nets. The harbour rats throw them at you."], ["flint", "If one gets you, just dash. That's how I got out. The second time."]], "opens": [["bag", 8], ["core", "venom"], ["collar", "twin"]]},
		{"name": "Storm Watch", "type": "Hold", "kind": "hold", "parts": 3, "boss": 6, "level": 10, "goal": "Hold the wall for two waves, then stop the Harbour Master.", "talk": [["sonjimon", "I like the waves here. Wake me up if anything happens, okay?"], ["sable", "I've read the cargo lists. Food, blankets, medicine. You don't invade a city with that."], ["rook", "No. It looks more like they're running away from something."], ["flint", "There's a guy in a diving suit who might know. He's a bit touchy about visitors, though."]], "last": [["diver", "Get off my wall. The gate under it is leaking already."], ["sable", "What's behind the gate?"], ["diver", "Two families. The floor went, and the water came in. I've been pumping every night since."], ["rook", "All by yourself?"], ["diver", "By hand, yeah. There's nobody else."], ["flint", "By hand? No, no. I've got a motor for that. Give me an hour."]], "opens": [["gun", "nailer"], ["trap", "saw"]]},
		{"name": "Four Legs", "type": "Boss", "kind": "boss", "boss": 1, "level": 11, "goal": "Stop the Iron Colossus on the main pier.", "talk": [["flint", "So, about that thing. I may have welded it. Get the four plates off and you can hit the core."], ["rook", "You may have?"], ["flint", "They had me locked up! I did a good job, too. Sorry."]], "last": [["flint", "Hey, look in the cargo hold. Those are beds. There were families in here."], ["ivory", "Rook, the other ships are still afloat. Sink them."], ["rook", "No, Marshal. I won't do that."]], "opens": [["slot", "paws"]]}]},
	{"title": "The Crown", "map": 3, "after": "The Rift is held by cats and rats together. The Ninth takes the first watch, and for the first time in twelve years the street above is only a street.", "plot": "Ivory sealed the tunnel behind the Eighth and thousands of rats. That day the war began. Below the city, the Rat King has held the Rift shut for twelve years, and he is losing.", "missions": [
		{"name": "White Flag", "type": "Escort", "kind": "escort", "pts": [W, E], "level": 12, "watch": 12, "goal": "Walk Tick's cart to the gate. Do not shoot first.", "talk": [["vesper", "I've been looking for whoever killed the Eighth. What I found is an order, signed by Ivory."], ["rook", "Ivory? Are you sure?"], ["tick", "Can we talk on the way? I've got a white flag, and I'd like to get there before someone shoots at it."]], "opens": [["hero", "vesper"], ["gun", "railgun"], ["collar", "blood"]]},
		{"name": "Their Own Traps", "type": "Siege", "kind": "points", "pts": [N, E, S, W], "time": 6.0, "level": 12, "sign": ["wall"], "shut": true, "goal": "Take four walls. Each one shuts its gate.", "new": "digger", "talk": [["flint", "They've copied my traps! And look at that, it's not even straight."], ["vesper", "Some of them dig, too. If the ground cracks under you, move."], ["flint", "Or get him to dig into a trap. That pulls him right out. Use one of mine, though."]], "opens": [["trap", "cage"], ["collar", "bell"]]},
		{"name": "Second Spine", "type": "Relay", "kind": "points", "pts": [W, N, E], "time": 9.0, "level": 13, "sign": ["signal"], "holes": true, "goal": "Rebuild three pylons. Each one closes a rift.", "talk": [["ash", "I had it all wrong. The pylons aren't weapons. They were keeping something closed."], ["rook", "And we've been knocking them down. Great. Can we fix them?"], ["ash", "Three of them, I think. If you keep the rats off me."]], "opens": [["core", "gravity"], ["collar", "gold"]]},
		{"name": "Everyone Up", "type": "Salvage", "kind": "carry", "pts": [W, E], "to": "families", "level": 14, "then": [{"kind": "escort", "pts": [Vector2(760, 640), Vector2(120, 640)], "pace": 26.0, "say": ["Now the children", "Walk the families out through the west court."]}], "goal": "Bring two crates, then walk the families out.", "talk": [["tick", "My sister's still down there with the kids. Eleven of them. I can't carry eleven kids, Rook."], ["rook", "You don't have to. We're all going."]], "opens": [["core", "light"]]},
		{"name": "What the Rift Remembers", "type": "Hold", "kind": "hold", "parts": 3, "level": 14, "echo": true, "goal": "Hold three waves. Many rats get up once more.", "talk": [["sable", "Be careful. Some of these rats are already dead. The Rift makes them get up again."], ["rook", "How do we stop that?"], ["sable", "Put them down a second time. I'm sorry, I don't have anything better."]], "opens": [["bag", 12]]},
		{"name": "The Crown", "type": "Boss", "kind": "boss", "boss": -1, "level": 16, "goal": "Free the Rat King from the control ring.", "talk": [["king", "Must... keep it shut... Who's there?"], ["rook", "We're the Ninth Squad. We've come to get you out of that thing."], ["king", "No. If we let go, it opens. Everything falls in."], ["rook", "Then we'll help you hold it. You don't have to do it alone."]], "last": [["king", "It's quiet. We'd forgotten what that's like."], ["tick", "My sister's out! And the kids, all eleven. I counted them three times."], ["ivory", "I sealed that tunnel because I thought I was saving the city. I didn't ask who was down there. I should have."], ["boulder", "Someone still has to hold the ring tonight, right?"], ["rook", "Yeah. We'll take the first shift."]], "opens": [["hard", ""]]}]},
	{"title": "Line Nine", "map": 4, "after": "The last train has stopped. Seven old cats of the Eighth climb the stairs one by one, and Rook counts them twice. The station is going to need more beds.", "plot": "The Rift is quiet, but the rails below it hum every night. Ash counted ninety-one trains and the Ninth stopped ninety. The last one still runs, and somebody is still waving it through.", "missions": [
		{"name": "The Last Platform", "type": "Hold", "kind": "hold", "parts": 3, "level": 14, "doors": [Vector2(215, 436), Vector2(430, 436), Vector2(1165, 436), Vector2(1380, 436), Vector2(215, 632), Vector2(430, 632), Vector2(1165, 632), Vector2(1380, 632)], "goal": "Hold the lowest platform for three waves.", "talk": [["ash", "Remember the ninety-one trains? I checked again. We only stopped ninety."], ["rook", "So there's one left."], ["ash", "It's running right below us. And somebody down there is drumming, it makes the rats faster."], ["boulder", "Then let's get the drummer first."]], "new": "drummer", "opens": [["street", ""], ["collar", "clock"]]},
		{"name": "Signal Red", "type": "Sabotage", "kind": "points", "pts": [W, N, E, S], "time": 3.0, "sign": ["signal"], "back": true, "level": 14, "goal": "Switch four signals to red.", "talk": [["flint", "If we set all four signals to red, he has to brake. Any driver would."], ["sonjimon", "It's really warm down here. I could sleep here, if it wasn't for the train."], ["rook", "Please don't sleep on the tracks."]], "opens": [["bag", 14], ["gun", "saws"]]},
		{"name": "Lost Property", "type": "Salvage", "kind": "carry", "pts": [Vector2(1180, 330), W, S, Vector2(1400, 740)], "to": "platform", "level": 15, "goal": "Bring four crates back from the lost property room.", "talk": [["tick", "A whole room full of lost stuff? Why did nobody tell me about this?"], ["sable", "Rook, look at the labels. These all belong to the Eighth."], ["rook", "That's Morrow's handwriting. We're taking all of them home."]], "opens": [["gun", "siren"]]},
		{"name": "Fare Dodger", "type": "Hunt", "kind": "hunt", "target": "brute", "level": 15, "trick": "key", "tough": 0.8, "most": 11, "goal": "Catch the brute who carries the signal key.", "talk": [["vesper", "The key to the signal box is on one of the brutes. I saw it on his belt."], ["boulder", "Maybe he'll give it to us if we ask."], ["vesper", "Has that ever worked?"], ["boulder", "Not yet."]], "opens": [["collar", "echo"]]},
		{"name": "Thirteen Stops", "type": "Escort", "kind": "escort", "pts": [E, W], "level": 16, "dark": true, "goal": "Walk the lamp cart to the far end of the platform.", "talk": [["king", "We can hear his train through the wall. He was our best officer. We never got word to him."], ["rook", "He doesn't know it's over?"], ["king", "How could he? Take a lamp with you. It's dark where he is."]], "opens": [["collar", "oath"]]},
		{"name": "Final Stop", "type": "Boss", "kind": "boss", "boss": 4, "level": 18, "goal": "Make the Conductor stop the last train.", "talk": [["conductor", "Please stand back from the edge. This train does not stop here."], ["rook", "You can stop now. The war's over."], ["conductor", "Nobody has informed me of that. Please stand back."]], "last": [["conductor", "Over? Since when?"], ["rook", "For a while now. I'm sorry, somebody should have told you."], ["conductor", "Then please open the last wagon. I have seven passengers. I kept moving so the Rift wouldn't get them."], ["rook", "Seven? Wait. That's them. That's the Eighth."], ["sonjimon", "Hey. Sit down for a second, Rook. They're here now."]], "opens": [["boss", ""]]}]},
	{"title": "Lights Out", "map": 0, "after": "212 lamps burn above the ground now, one at every door with somebody behind it. The Lamplighters walk their round at dusk. The last lamp hangs over Station Nine, and it is never late.", "plot": "One street after another goes dark. Gliders carry the flames down, to a city under the city that has lost its floor. At night somebody plays a tune, and those who came up get out of bed and follow it.", "missions": [
		{"name": "Dark Crossroads", "type": "Relight", "map": 0, "dark": true, "kind": "points", "pts": [Vector2(470, 560), Vector2(800, 330), Vector2(1140, 520), Vector2(800, 740)], "time": 1.2, "sign": ["lamp"], "snuff": true, "new": "glider", "level": 17, "goal": "Light four lamps, and keep them all burning at once.", "talk": [["ash", "The whole crossroads went dark at ten. The lamps still work, but somebody's stolen the flames."], ["boulder", "How do you steal a flame?"], ["ash", "With wings, it turns out. They glide in over the roofs. Shoot them before they reach a lamp."], ["rook", "All right. Let's get the lights back on."]], "opens": [["mats", 40], ["gun", "flare"]]},
		{"name": "Sleepwalkers", "type": "Rescue", "map": 1, "dark": true, "kind": "points", "pts": [], "walk": 8, "need": 6, "time": 0.7, "word": "Awake", "level": 17, "goal": "Wake six sleepwalkers. Three must not leave the yard.", "talk": [["tick", "My sister's eldest just got up and walked out. Eyes shut! Half the street's doing it."], ["sable", "They're sleepwalking. Stay next to them for a moment and they'll wake up."], ["rook", "Do you hear that music?"], ["tick", "Yeah. We learned that song at school. It's about going home."]], "opens": [["piece", 3]]},
		{"name": "High Water", "type": "Guard", "map": 2, "dark": true, "flood": true, "kind": "guard", "pts": [Vector2(790, 520)], "what": "pump", "thing": "pump_1", "helper": true, "hp": 1700.0, "time": 80.0, "level": 18, "goal": "Keep the pump safe until both families are out.", "talk": [["diver", "Water's coming up fast. The gate will last another hour, maybe. I have to get those families out tonight."], ["flint", "The pump has my motor in it, so it'll keep up. Unless those sleepwalkers trample all over it."], ["diver", "Then you look after the pump. I'll get them out."]], "last": [["diver", "They're out, both families. There's a baby, too. It slept through the whole thing."], ["rook", "What's down there, past your gate?"], ["diver", "Lamps. Hundreds of them, all lit. And behind them there's just a hole. No floor at all."], ["sable", "And that music is leading everyone straight into it."]], "opens": [["mats", 60]]},
		{"name": "The Way Home", "type": "Boss", "map": 3, "dark": true, "kind": "boss", "boss": 5, "tough": 1.4, "level": 18, "goal": "Stop the Piper before the whole city follows him down.", "talk": [["king", "He was a music teacher. When the floor broke, he played so people could find the way out in the dark."], ["rook", "So why is he leading them back down?"], ["piper", "Haven't you seen? The lamps are on again. We can all go home."]], "last": [["piper", "There's no floor? But I saw the lamps. I saw them from the stairs."], ["sable", "Did you go all the way down?"], ["piper", "No. I think I was scared to."], ["vesper", "Who's lighting them?"], ["piper", "The two who always did. They only need three more flames, and then everyone will see it. Everyone will go."]], "opens": [["collar", "lamp"]]},
		{"name": "Three Flames", "type": "Hunt", "map": 4, "dark": true, "kind": "hunt", "targets": ["drummer", "digger", "umbrella"], "tough": 0.35, "level": 19, "goal": "Catch the three rats who carry the last flames.", "talk": [["morrow", "Morning, Rook. Who do I have to talk to around here to get some work?"], ["rook", "Captain, you should be in bed."], ["morrow", "I sat on a train for twelve years. Listen, three rats have the flames. A drummer, a digger and one with an umbrella."], ["rook", "Thanks. We'll get them. And you sit down, please."]], "opens": [["piece", 3]]},
		{"name": "The Last Lamp", "type": "Boss", "map": 0, "dark": true, "kind": "boss", "boss": 7, "tough": 1.7, "level": 20, "goal": "Stop the Lamplighters outside the fire station.", "talk": [["ash", "They didn't get their flames, so now they're coming up here. They're heading for our lamp!"], ["lamps", "Good evening. Sorry to bother you. We only need a few more, so that everyone can find their door."], ["rook", "You can't send them back there. There's no floor behind those doors."], ["lamps_b", "Oh, we never look down, dear. We've got the lamps to look after."]], "last": [["lamps", "But if we stop, how will anyone find their door?"], ["rook", "Bring the lamps up here. This is where everyone lives now."], ["lamps_b", "All 212 of them?"], ["boulder", "We'll find room. The bakery could use two."], ["king", "You used to light our street when we were little. We'd like that again."], ["sonjimon", "Could you leave the one by my bench a bit darker? I nap there."]], "opens": [["piece", 4], ["mats", 90]]}]}]
const WHO := {"ivory": ["Marshal Ivory", "talk_ivory_bust"], "tick": ["Tick", "talk_thief"], "king": ["The Rat King", "king_0"], "conductor": ["The Conductor", "talk_conductor"],
	"morrow": ["Captain Morrow", "talk_morrow"], "diver": ["The Harbour Master", "diver_1", 0.94], "piper": ["The Piper", "piper_1", 0.88], "lamps": ["The Lamplighter", "lamps_1", 0.9], "lamps_b": ["His sister", "lamps_b_1", 0.9]}
static var now := {}          # the running mission, empty in the Long Watch
static var spots: Array[Dictionary] = []
static var done := 0
static var part := 0
static var load_by: Actor     # who carries a crate
static var home := Vector2.ZERO
static var cart: Actor
static var cart_from := Vector2.ZERO
static var cart_near := true
static var cart_hit := 0.0      # until when it counts as attacked
static var mark: Actor
static var left := 0.0        # seconds to go in a guard mission
static var lanes := {}
static var fresh := []        # what the last mission opened
static var hard := false
static func id(c: int, m: int) -> String: return "%d-%d" % [c + 1, m + 1]
static func is_done(c: int, m: int) -> bool: return Save.d.done.has(id(c, m))
static func is_open(c: int, m: int) -> bool: return is_done(c, m) or (c == 0 and m == 0) or (is_done(c, m - 1) if m > 0 else is_done(c - 1, 5))
static func next_up() -> Array:
	for c in CH.size(): for m in 6: if not is_done(c, m): return [c, m]
	return [CH.size() - 1, 5]
static func begin(g, c: int, m: int, h := false) -> void:
	hard = h; now = CH[c].missions[m].duplicate(true); now.id = id(c, m); now.map = now.get("map", CH[c].map); part = 0
	if h: now.level += 8
	var p := Save.pair(false); g.start_run(p[0])
static func leave() -> void:
	for s in spots: if is_instance_valid(s.node): s.node.queue_free()
	now = {}; Beats.clear(); spots.clear(); cart = null; mark = null; load_by = null; Nights.clear()
## a free place close to p that rats and cats can reach
static func clear_spot(g, p: Vector2) -> Vector2:
	var f: PackedInt32Array = g.fill(PackedInt32Array(), [g.start_at]); var best := p; var bd := 1e9
	for y in range(2, g.GH - 2):
		for x in range(2, g.GW - 2):
			var q: Vector2 = Vector2(x + 0.5, y + 0.5) * g.CELL; var dd: float = q.distance_to(p)
			if dd < bd and f[x + y * g.GW] < 9000 and not g.solid(q, 26): bd = dd; best = q
	return best
static func setup(g) -> void:
	spots.clear(); done = 0; load_by = null; cart = null; mark = null; lanes.clear(); home = clear_spot(g, now.get("home", g.start_at))
	if now.kind in ["points", "carry"]:
		for p in now.pts:
			var q := clear_spot(g, p); var s := {"p": q, "v": 0.0, "ok": false, "got": false, "node": null}
			if now.kind == "carry" or now.has("friend"):
				s.node = Art.sprite(now.get("thing", "supply") if now.kind == "carry" else "t_cage"); s.node.position = q; g.world.add_child(s.node)
			elif now.has("sign"):      # what stands in the circle, and how it looks when it is done
				var k: String = now.sign[spots.size() % now.sign.size()]; s["pic"] = k; s.node = Art.sprite(Beats.sign_name(k, now.has("back"))); s.node.position = q + Vector2(0, -16); g.world.add_child(s.node)
			spots.append(s)
	if now.kind == "guard":      # stands where the cart would be: rats go for it, and it must last until the time is up
		var m: Array = Art.man[now.thing].duplicate(); m[4] = m[2] / Art.Z / 2; Art.man["post_1"] = m; Art.tex.erase("post_1"); var q := clear_spot(g, now.pts[0]); cart = Actor.new().setup("post", now.get("hp", 800.0 + 60 * now.level), 0, 20); cart.position = q; cart_from = q; home = q; cart_hit = 0; cart.t = 99999.0; g.world.add_child(cart); g.decoys.append(cart); left = now.time
		if not now.has("on"): for i in g.cats.size(): g.cats[i].position = clear_spot(g, q + Vector2(-30 + 60 * i, 50)); g.cam.position = g.cats[0].position
	if now.kind == "escort":
		var a := clear_spot(g, now.pts[0]); cart = Actor.new().setup("cart", 520.0 + 45 * now.level, 0, 20); cart.position = a; cart_from = a; cart_hit = 0; cart_near = true; cart.t = 99999.0; g.world.add_child(cart); g.decoys.append(cart); home = clear_spot(g, now.pts[1])
		if now.has("load"): cart.body.add_child(freight(now.load))
		if not now.has("on"): for i in g.cats.size(): g.cats[i].position = clear_spot(g, a + Vector2(-20 + 50 * i, 64)); g.cam.position = g.cats[0].position
	Beats.setup(g)
	if not now.has("on"): Nights.setup(g)
## lies on the cart; a child of its picture, so it turns and rocks along
static func freight(k: String) -> Sprite2D: var s := Art.sprite(k); s.scale = Vector2.ONE; return s
## the rats of this part
static func fill(g) -> void:
	var n: int = g.wave; g.queue.clear()
	if now.kind == "drill" or now.has("asleep") or now.has("watch"): g.total = 0; return
	if boss_now(): mix(g, Heat.count(g, 8 + n))
	elif now.kind == "hold": mix(g, Heat.count(g, now.get("more", 0) + (8 + n * 2 if g.cats.size() < 2 else mini(12 + n * 4, 64))))
	else: mix(g, Heat.count(g, 6 if g.cats.size() < 2 else mini(10 + n, 18) if now.kind == "hunt" else 10 + n))
	if now.kind == "hold" and n > 5 and not boss_now(): for i in 1 + n / 5: g.queue.insert(randi() % g.queue.size(), "elite")
	g.total = g.queue.size() + (1 if boss_now() else 0)
## a boss comes with this part: in a boss mission, or with the last wave of a hold mission that names one
static func boss_now() -> bool: return now.get("kind", "") == "boss" or now.has("boss") and part >= now.get("parts", 1)
static func mix(g, n: int) -> void:
	var bag := ["runner", "runner", "runner", "runner", "runner"]; var lv: int = g.wave
	if lv >= 2: bag.append_array(["trooper", "trooper"])
	if lv >= 3: bag.append("shield")
	for k in RatPack.KINDS: if lv >= RatPack.KINDS[k].wave: bag.append(k)
	bag.append_array(now.get("mix", [])); var pack: Array = []
	if now.has("squads") and n >= 3 and randf() < 0.75: pack = now.squads.pick_random()      # they come together, through one entrance
	for i in n: g.queue.append(pack[i] if i < pack.size() else bag.pick_random())
	Nights.join(g, n)
static func boss(g) -> Boss:
	var k: float = (1.25 if now.boss >= 0 else 1.05) * (0.95 + now.level * 0.08) * Heat.TOUGH[g.heat]
	if now.boss < 0: return King.new().start(k)
	return Bosses.create(now.boss).start(k * now.get("tough", 1.0))
static func goal_mode() -> bool: return now and now.kind in ["points", "carry", "escort", "hunt", "guard", "run"]
static func step(g, dt: float) -> void:
	if now.is_empty() or g.state != "play": return
	if not goal_mode() or done < 0: Beats.step(g, dt); return
	if not Beats.quiet() and g.queue.size() < (1 if now.has("alone") else 4) and g.rats.size() < Heat.count(g, now.most if now.has("most") else 4 if now.has("alone") else now.get("crowd", 6) if g.cats.size() < 2 else (10 + now.level / 3 if now.kind == "hunt" else 12 + mini(now.level, 11))): mix(g, 2 if now.has("alone") else 3 if g.cats.size() < 2 else 6)
	match now.kind:
		"points":
			for s in spots:
				if s.ok: continue
				var on: bool = g.cats.any(func(c): return not c.down and g.dist(c.position, s.p) < 62) and not Beats.wet(s)
				s.v = clampf(s.v + dt * (0.5 / now.time if on else 0.0 if now.has("tide") else -0.04), 0, 1)
				if s.v >= 1:
					s.ok = true; done += 1; g.play("win", -8); g.say(s.p + Vector2(0, -50), now.get("word", "Done"), Color("7ff5e6"), 18); Beats.taken(g, s)
					if s.has("pic"): Art.put(s.node, Beats.sign_name(s.pic, not now.has("back")))
					if now.has("friend"):
						g.puff(s.p, 8); s.node.queue_free(); s.node = null
						if g.cats.size() < 2: join(g, now.friend, s.p)
				if now.type in ["Relay"]: break      # masts must be done in order
		"carry":
			if load_by and load_by.down: load_by = null; for s in spots: s.got = false
			for s in spots:
				if s.ok: continue
				if s.got:
					s.node.position = load_by.position + Vector2(0, -44)
					if g.dist(load_by.position, home) < 52: s.ok = true; s.got = false; load_by = null; done += 1; s.node.queue_free(); s.node = null; g.play("win", -8); g.say(home + Vector2(0, -50), "%d of %d" % [done, spots.size()], Color("7ff5e6"), 18)
				elif load_by == null and g.dist(g.cats[0].position, s.p) < 30 and not g.cats[0].down: load_by = g.cats[0]; s.got = true; g.play("pick")
				elif s.node.position != s.p: s.p = clear_spot(g, s.node.position + Vector2(0, 44)); s.node.position = s.p
		"escort":
			if not is_instance_valid(cart) or cart.hp <= 0: g.lose(); return
			var near: bool = g.cats.any(func(c): return not c.down and g.dist(c.position, cart.position) < 120)
			cart.vel = Vector2.ZERO; cart_near = near; if cart.flash > 0: cart_hit = g.run_time + 1.2
			if near and not Beats.halted(): cart.vel = g.steer(cart, home, path(g, "cart", home)) * now.get("pace", 25.0); cart.position += cart.vel * dt; g.collide(cart, true)
			if g.dist(cart.position, home) < 45: done = 1
		"guard":
			if not is_instance_valid(cart) or cart.hp <= 0:
				if g.sim: print("the %s is lost, cats %s" % [now.what, g.cats.map(func(c): return int(c.hp))])
				g.lose(); return
			if cart.flash > 0: cart_hit = g.run_time + 1.2
			left -= dt
			if left <= 0: done = 1
		"hunt":
			if mark == null and g.run_time > Nights.due():
				var q: Array = g.gates[1]; mark = g.spawn(Nights.target(), q[0]); mark.max_hp = (2000.0 + 130 * now.level) * Nights.tough() * Heat.TOUGH[g.heat]; mark.hp = mark.max_hp; mark.elite = true; g.play("horn"); g.say(g.cats[0].position + Vector2(0, -70), "There he is", Color("ff9a5a"), 20)
			elif mark != null and (not is_instance_valid(mark) or mark.dead):
				if Nights.more(g): mark = null
				else: done = 1
	Beats.step(g, dt); if g.state != "play": return
	Nights.step(g, dt); if Nights.over(): g.lose(); return
	var need: int = now.get("need", spots.size()) if now.kind in ["points", "carry"] else 1
	if done >= need:
		if Beats.next(g): return
		done = -1; g.queue.clear(); g.play("win"); g.hud.banner("Goal reached", "The rats are pulling back.")
		if is_instance_valid(cart): g.decoys.erase(cart); cart.hp = 1
		for r in g.rats.duplicate(): g.kill(r, null, false)
static func join(g, h: String, p: Vector2) -> void:
	var c := Save.build(h); c.position = p; c.bot = true; g.fit(c); c.traps = g.max_traps(c); g.world.add_child(c); g.cats.append(c); g.say(p + Vector2(0, -64), Save.HEROES[h].name + " joins you", Color("ffcf7a"), 18)
static func path(g, key: String, to: Vector2) -> PackedInt32Array:
	if not lanes.has(key) or lanes[key][1].distance_to(to) > 25: lanes[key] = [g.fill(PackedInt32Array(), [to]), to]
	return lanes[key][0]
## where the leader should go now, INF if anywhere is fine
static func aim_for(g) -> Vector2:
	if Drill.on(): return Drill.spot
	if not goal_mode() or done < 0: return Vector2.INF
	match now.kind:
		"points", "carry":
			if now.kind == "carry" and load_by: return home
			if Nights.threat() != Vector2.INF: return Nights.threat()
			var b := Vector2.INF; var bd := 1e9
			for s in spots:
				if s.ok or s.p.x < 0 or Beats.wet(s) and spots.any(func(q): return not q.ok and q != s): continue
				var dd: float = g.cats[0].position.distance_to(s.p)
				if dd < bd: bd = dd; b = s.p
				if now.type == "Relay": break
			return b
		"guard": return cart.position if is_instance_valid(cart) and g.dist(g.cats[0].position, cart.position) > 130 else Vector2.INF      # room to move beside it
		"escort": return cart.position if is_instance_valid(cart) else Vector2.INF
		"run": return home
		"hunt": return Beats.prey(g) if is_instance_valid(mark) and not mark.dead else Vector2.INF
	return Vector2.INF
static func share(g) -> float:
	match now.kind:
		"points": var v := 0.0; for s in spots: v += s.v; return v / maxi(1, now.get("need", spots.size()))
		"carry": return float(maxi(0, done)) / spots.size() if done >= 0 else 1.0
		"escort": return clampf(cart.hp / cart.max_hp, 0, 1) if is_instance_valid(cart) else 0.0
		"guard": return clampf(1 - left / now.time, 0, 1)
		"run": return clampf(1 - (g.cats[0].position.distance_to(home) - 80) / 900.0, 0, 1)
		"hunt": return clampf(mark.hp / mark.max_hp, 0, 1) if is_instance_valid(mark) and not mark.dead else 1.0
	return 0.0
static func health() -> float: return clampf(cart.hp / cart.max_hp, 0, 1) if is_instance_valid(cart) else 0.0      # of what is guarded
static func note(g) -> String:
	if done < 0: return "Goal reached"
	if Nights.note(): return Nights.note()
	if Beats.note(): return Beats.note()
	match now.kind:
		"points": 
			if g.cats.any(func(c): return not c.down and spots.any(func(s): return not s.ok and g.dist(c.position, s.p) < 62)): return "Stay in the circle"
			return "%d of %d done. Follow the arrow." % [done, spots.size()] if not now.has("friend") else "Follow the arrow to " + Save.HEROES[now.friend].name
		"carry": return "Bring it to the " + now.get("to", "station") if load_by else "%d of %d home. Get the next crate." % [done, spots.size()]
		"escort": return "Cart under attack" if g.run_time < cart_hit else "The cart waits for you" if not cart_near else "%d m to go" % maxi(1, int(cart.position.distance_to(home) / 20)) if is_instance_valid(cart) else ""
		"guard": return ("Under attack, %d s left" if g.run_time < cart_hit else "Keep it safe for %d s") % ceili(maxf(0, left))
		"hunt": return "Bring him down" if mark else "He is close"
	return ""
static func draw_ground(g, c: CanvasItem) -> void:
	if Drill.on(): Drill.draw_ground(g, c); return
	if not goal_mode() or done < 0: return
	var rift := Color("7ff5e6"); var amb := GOAL; var pu: float = 0.5 + 0.5 * sin(g.run_time * 4)
	if now.kind == "points":
		var first := true
		for s in spots:
			if s.ok: g.oval(c, s.p, 62, Color(rift, 0.12)); continue
			var live: bool = first or now.type != "Relay"; first = false; var col := amb if live else Color("8e9b99")
			g.oval(c, s.p, 62, Color(col, 0.1 + 0.06 * pu)); g.oval(c, s.p, 62, Color(col, 0.7), 2); g.oval(c, s.p, 56, rift, 5, -PI / 2, -PI / 2 + TAU * s.v)
	elif now.kind == "carry":
		g.oval(c, home, 52, Color(rift, 0.1 + 0.08 * pu)); g.oval(c, home, 52, Color(rift, 0.8), 2)
		for s in spots: if not s.ok and not s.got: g.oval(c, s.p, 28, Color(amb, 0.25 + 0.2 * pu)); g.oval(c, s.p, 28, amb, 2)
	elif now.kind == "escort":
		g.oval(c, home, 52, Color(amb, 0.15 + 0.1 * pu)); g.oval(c, home, 52, amb, 2)
		if is_instance_valid(cart): g.oval(c, cart.position, 120, Color(rift, 0.35), 1.5)
	elif now.kind == "guard":
		if is_instance_valid(cart):      # the ring is what it can still take
			var k: float = clampf(cart.hp / cart.max_hp, 0, 1); g.oval(c, cart.position, 46, Color(amb, 0.12 + 0.08 * pu)); g.oval(c, cart.position, 46, Color(amb, 0.7), 2); g.oval(c, cart.position, 40, rift if k > 0.35 else Color("ff6a4a"), 5, -PI / 2, -PI / 2 + TAU * k)
	elif is_instance_valid(mark) and not mark.dead: g.oval(c, mark.position, 30 + 4 * pu, Color("ff6a4a"), 3)
## what would have helped, from what the player did not try
static func advice(g) -> String:
	if not g.did.has("dash"): return "Keep moving, and dash when rats surround you. You cannot be hurt while you dash."
	if not g.did.has("trap"): return "Set mousetraps where the rats run together. A trap at your paws is ready at once."
	if Nights.advice(): return Nights.advice()
	if Beats.advice(): return Beats.advice()
	if now.kind == "carry": return "Clear the street before you pick up a crate. You are slow while you carry it."
	if now.kind == "escort": return "Rats go for the cart first. Put traps in front of it."
	if now.kind == "guard": return "Rats go for the %s first. Put traps around it and shoot what comes close." % now.what
	if now.kind == "points": return "Fill a circle, step out when it gets crowded, and come back. It only drains slowly."
	if now.has("boss") and g.boss: return CHBOSS.get(now.boss, "")
	if Save.d.stash.size() > 0: return "You have armour in the stash. Wear it or raise it in the station."
	return "Do not stand still. Let the rats follow you in a line, then turn and fire."
const CHBOSS := {0: "When his ball gets stuck, shoot the chain. Without it he is far weaker.", 1: "Break his four plates first. Then the core is open.", 2: "Blow up the eggs beside her. Hatched eggs heal her.", 4: "Step out of the strips, off the row of the train, and hit him when he bows.", 5: "Hit him while he plays. When the tune breaks, he is open.", 6: "Break his air pump. Then he has to open his helmet.", 7: "Hurt the one without the flame. Stand in its way and it goes out.", -1: "Beat his guards first. Later stay off the holes, and after three lunges he is worn out."}
## the headline when a run is lost
static func lost_text(g) -> String:
	if Nights.over(): return "Three walked on"
	if now.kind == "guard" and (not is_instance_valid(cart) or cart.hp <= 0): return "The %s is lost" % now.what
	return "The cart is lost" if now.kind == "escort" and share(g) <= 0 else "The squad has fallen"
## the mission with this id ("2-3" or "rook-1"), {} if there is none
static func by_id(k: String) -> Dictionary:
	var q := k.split("-"); var list: Array = []
	if q.size() != 2 or not q[1].is_valid_int(): return {}
	if Jobs.LIST.has(q[0]): list = Jobs.LIST[q[0]].missions
	elif q[0].is_valid_int() and int(q[0]) >= 1 and int(q[0]) <= CH.size(): list = CH[int(q[0]) - 1].missions
	var i := int(q[1]) - 1; return list[i] if i >= 0 and i < list.size() else {}
## called once when a mission is won; hands out what it opens
static func finish(g) -> void:
	fresh.clear(); var first: bool = not Save.d.done.has(now.id); Save.d.done[now.id] = 2 if hard else maxi(1, Save.d.done.get(now.id, 0))
	if first: for o in now.opens: unlock(o)
	var it := Save.loot(now.level, 1 if now.has("boss") or hard else 0)
	Sets.news = Sets.opened(now.id) if first else ""; if Sets.news and it: it.set = Sets.news      # the first piece of a new set
	if it: g.bag.push_front(it)
	if first: for o in now.opens: if o[0] == "piece" and Save.d.slots: g.bag.push_front(Nights.piece(o[1]))
	Save.gain({"scrap": int((60 + 15 * now.level) * Heat.pay(g))}); Stall.roll()
	Station.xp.clear()
	for i in g.cats.size():
		var h: String = g.cats[i].kind
		if h in Save.d.heroes: Station.xp[h] = int((50 + 8 * now.level) * Heat.pay(g) * (1.0 if i == 0 else 0.6)); Save.d.xp[h] = Save.d.xp.get(h, 0) + Station.xp[h]
## a save from before an update gets what its finished missions open now
static func catch_up() -> void:
	for k in Save.d.done:
		for o in by_id(str(k)).get("opens", []):
			var list: String = {"gun": "guns", "trap": "traps", "collar": "collars", "hero": "heroes", "own": "own"}.get(o[0], "")
			if list and o[1] not in Save.d[list]: unlock(o); fresh.pop_back()
static func unlock(o: Array) -> void:
	fresh.append(o); var d := Save.d
	match o[0]:
		"hero": if o[1] not in d.heroes: d.heroes.append(o[1])
		"gun": if o[1] not in d.guns: d.guns.append(o[1])
		"trap": if o[1] not in d.traps: d.traps.append(o[1])
		"core": if o[1] not in d.els: d.els.append(o[1]); if d.core == "": d.core = o[1]
		"slot": if o[1] not in d.slots: d.slots.append(o[1]); Save.keep({"set": "runner" if o[1] != "body" else "bulwark", "slot": o[1], "rar": 1, "lvl": 0})
		"collar":
			if o[1] not in d.collars: d.collars.append(o[1])
			if d.collar.is_empty(): d.collar[Save.pair(false)[0]] = o[1]
		"bag": d.bag = maxi(d.bag, o[1])
		"spells":
			d.spells = true
			if d.spell == "" and d.els: d.spell = d.els.back()
		"hard": d.hard = true
		"own": if o[1] not in d.own: d.own.append(o[1])
		"mats": Save.gain({"leather": o[1], "powder": o[1], "plate": o[1]})
static func opens_text(o: Array) -> Array:       # [icon, name, kind]
	match o[0]:
		"hero": return ["face_" + o[1], Save.HEROES[o[1]].name, "New cat"]
		"gun": return [Arsenal.GUNS[o[1]].icon, Arsenal.GUNS[o[1]].name, "New gun"]
		"trap": return [Arsenal.TRAPS[o[1]].icon, Arsenal.TRAPS[o[1]].name, "New trap"]
		"core": return ["el_" + o[1], o[1].capitalize() + " core", "New element"]
		"slot": return ["gear_%s_%s" % ["bulwark" if o[1] == "body" else "runner", o[1]], Save.SLOTS[o[1]], "New armour slot"]
		"collar": return [Gear.COLLARS[o[1]].icon, Gear.COLLARS[o[1]].name, "New collar"]
		"bag": return ["mat_leather", "Backpack, %d places" % o[1], "Carry more armour home"]
		"stall": return ["mat_scrap", "Tick's stall", "Buy, sell and swap"]
		"street": return ["gadget_lamp", "Line Nine", "New street in the Watch"]
		"boss": return ["boss_conductor", "The Conductor", "Now also in the Watch"]
		"own": var own: Dictionary = Arsenal.GUNS[Arsenal.own_gun(o[1])]; return [own.icon, own.name, "Only for " + Save.HEROES[o[1]].name]
		"spells": return ["el_light", "Spell slot", "Cast an element"]
		"mats": return ["mat_leather", "%d of everything" % o[1], "Leather, powder and plate"]
		"piece": return ["gear_storm_body", Save.RAR[o[1]][0] + " armour", "For the set you wear"]
	return ["collar_ninth", "Hard missions", "Every mission again, with better armour"]
## pretend all missions before this one are finished (simulations and test links)
static func pretend(c: int, m: int) -> void:
	Save.d = Save.fresh()
	for i in c * 6 + m: var q: Dictionary = CH[i / 6].missions[i % 6]; Save.d.done[id(i / 6, i % 6)] = 1; for o in q.opens: unlock(o)
	for h in Save.d.heroes: Save.d.xp[h] = 45 * (c * 6 + m)
	for h in Save.d.heroes: for s in Save.d.slots: Save.wear(h, {"set": ["runner", "bulwark", "storm", "plague", "night", "rift"][(h.length() + c) % (6 if Save.d.spells else 5)], "slot": s, "rar": mini(3, c), "lvl": c})
	for i in 4 + c * 5: var it := Save.loot(c * 5 + m); if it: Save.keep(it); if i > 2: it.erase("new")
	Save.d.bank = {"scrap": 400 + 300 * c, "leather": 30, "powder": 30, "plate": 30}; fresh.clear(); Save.d.stock = {}; Stall.roll()
