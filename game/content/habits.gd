class_name Habits
## Instincts have eight places. The same card can come again and raises its level, up to three. Four cards have a price and no levels.
## g.owned holds name -> level, so "Name" in g.owned still asks whether a card is there.
const PLACES := 8
const TOP := 3
const DEALS := {
	"Glass Jaw": ["Claw", "Your guns hit 40% harder. Every hit on you hurts 25% more."],
	"Hair Trigger": ["Eye", "You fire 30% faster. Reloading takes 40% longer."],
	"Heavy Paws": ["Hide", "60 more health for every cat. Dashes take 50% longer to return."],
	"All In": ["Snare", "Traps hit 80% harder. You carry one trap fewer."]}
## what a card is worth at level 1, 2 and 3. Cards that are not in here have one level only.
const WORTH := {
	"Pounce": [60.0, 90.0, 130.0], "Red Mist": [0.02, 0.03, 0.04], "Cornered": [1.25, 1.4, 1.55], "Slam the Door": [1.2, 1.7, 2.2],
	"Weak Knees": [2.0, 3.0, 4.0], "Empty Chamber": [3.0, 3.75, 4.5], "Long Night Eyes": [1.0, 1.35, 1.7],
	"Landing Feet": [0.5, 0.75, 1.0], "Warm Blood": [1.2, 1.8, 2.4],
	"Spare Springs": [0.0, 2.0, 4.0], "Minefield": [0.05, 0.08, 0.11], "Bad Step": [1.3, 1.45, 1.6], "Domino": [0.25, 0.4, 0.55],
	"Finish It": [0.1, 0.14, 0.18], "Second Look": [1.5, 1.75, 2.0], "Lick Wounds": [3.0, 4.5, 6.0], "Scar Tissue": [10.0, 16.0, 22.0],
	"Short Recipe": [0.67, 0.55, 0.45], "Aftertaste": [1.4, 1.6, 1.8], "Shared Prey": [1.15, 1.22, 1.3], "Rear Guard": [0.75, 0.65, 0.55], "Many Paws": [0.05, 0.08, 0.11]}
## the text from level 2 on, with what it says at level 2 and 3
const TELL := {
	"Pounce": ["A dash into a rat deals %s%% more damage.", 50, 115], "Red Mist": ["Each close kill adds %s%% damage until the wave ends.", 3, 4], "Cornered": ["With five rats close to you, fire %s%% faster.", 40, 55], "Slam the Door": ["Rats pushed into walls are stunned for %s seconds.", 1.7, 2.2],
	"Weak Knees": ["The first hit on a rat slows it for %s seconds.", 3, 4], "Empty Chamber": ["The last shot in a magazine deals %s times the damage.", 3.75, 4.5], "Long Night Eyes": ["The bonus for a long flight is %s%% bigger.", 35, 70],
	"Landing Feet": ["You cannot be hit for %s seconds after a dash.", 0.75, 1], "Warm Blood": ["You heal %s%% faster while you fight.", 50, 100],
	"Spare Springs": ["A trap that kills returns its charge and %s seconds of the next.", 2, 4], "Minefield": ["Traps grow %s%% stronger for each trap on the ground.", 8, 11], "Bad Step": ["Rats that survive a trap take %s%% more damage.", 45, 60], "Domino": ["%s in 100 traps set off their neighbour.", 40, 55],
	"Finish It": ["Rats below %s%% health die when you dash past.", 14, 18], "Second Look": ["A missed shot makes the next hit %s%% stronger.", 75, 100], "Lick Wounds": ["Standing still in cover heals you %s%% faster.", 50, 100], "Scar Tissue": ["Each boss beaten adds %s health for this run.", 16, 22],
	"Short Recipe": ["Elements need %s%% fewer hits to build up.", 45, 55], "Aftertaste": ["Ground effects last %s%% longer.", 60, 80], "Shared Prey": ["Two cats shooting one rat deal %s%% more.", 22, 30], "Rear Guard": ["The cat furthest from the rats takes %s%% less damage.", 35, 45], "Many Paws": ["Each living cat adds %s%% scrap.", 8, 11]}
static func level(g, k: String) -> int: return int(g.owned.get(k, 0))
static func top(k: String) -> int: return TOP if WORTH.has(k) else 1
## the worth of a card at its present level; ask only for cards the squad has
static func at(g, k: String) -> float: return WORTH[k][clampi(level(g, k), 1, TOP) - 1]
static func on(g, k: String) -> bool: return g.owned.has(k)
static func full(g) -> bool: return g.owned.size() >= PLACES
## may this card be offered now
static func fits(g, k: String) -> bool: return level(g, k) < top(k) if g.owned.has(k) else not full(g)
static func gain(g, k: String) -> void:
	g.owned[k] = mini(top(k), level(g, k) + 1)
	if k == "Heavy Paws": for c in g.cats: c.max_hp += 60; c.hp += 60
## the text on a card that is offered: what it does after it was picked
static func text(g, k: String) -> String:
	var n := level(g, k) + 1; return TELL[k][0] % str(TELL[k][n - 1]) if n > 1 and TELL.has(k) else g.perks[k][1]
static func tidy(g) -> void: for k in g.owned: g.owned[k] = clampi(int(g.owned[k]), 1, top(k))      # numbers that came over the wire or from an old save
