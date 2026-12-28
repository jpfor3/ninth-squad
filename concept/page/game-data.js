const GAME={
 "title": "Ninth Squad",
 "elements": [
  {
   "id": "fire",
   "name": "Fire",
   "status": "Burning",
   "does": "Damage over time that spreads to rats standing close.",
   "color": "#ff7a2a"
  },
  {
   "id": "frost",
   "name": "Frost",
   "status": "Frozen",
   "does": "Slows, then freezes. Frozen rats shatter on a heavy hit.",
   "color": "#8fdcff"
  },
  {
   "id": "storm",
   "name": "Storm",
   "status": "Shocked",
   "does": "Hits jump to the next rat. Stuns machines.",
   "color": "#ffd94a"
  },
  {
   "id": "venom",
   "name": "Venom",
   "status": "Poisoned",
   "does": "Stacks up to 10 times. Stops healing.",
   "color": "#a4e04a"
  },
  {
   "id": "gravity",
   "name": "Gravity",
   "status": "Pulled",
   "does": "Drags rats together and lifts light ones.",
   "color": "#b58cff"
  },
  {
   "id": "light",
   "name": "Light",
   "status": "Marked",
   "does": "Marked rats take 15% more damage from the whole squad.",
   "color": "#fff0b8"
  }
 ],
 "guns": [
  {
   "id": "pistols",
   "name": "Twin pistols",
   "role": "Mobile, high critical hits",
   "damage": 18,
   "rate": 5.0,
   "range": 60
  },
  {
   "id": "shotgun",
   "name": "Shotgun",
   "role": "Close range, heavy push",
   "damage": 96,
   "rate": 1.1,
   "range": 35
  },
  {
   "id": "smg",
   "name": "SMG",
   "role": "Fast fire, applies effects quickly",
   "damage": 11,
   "rate": 11.0,
   "range": 50
  },
  {
   "id": "railgun",
   "name": "Railgun",
   "role": "Pierces a whole line",
   "damage": 240,
   "rate": 0.45,
   "range": 100
  },
  {
   "id": "launcher",
   "name": "Rocket launcher",
   "role": "Area damage, breaks armour",
   "damage": 150,
   "rate": 0.7,
   "range": 75
  },
  {
   "id": "sprayer",
   "name": "Sprayer",
   "role": "Short cone, leaves ground effects",
   "damage": 9,
   "rate": 14.0,
   "range": 30
  },
  {
   "id": "nailer",
   "name": "Nailer",
   "role": "Pins rats to the ground or to walls",
   "damage": 32,
   "rate": 3.4,
   "range": 55,
   "fusions": {
    "fire": [
     "Rivet Forge",
     "Nails glow and ignite whoever steps near them."
    ],
    "frost": [
     "Icicle Driver",
     "A pinned rat freezes and blocks the way."
    ],
    "storm": [
     "Fence Line",
     "Current runs between all nails in the ground."
    ],
    "venom": [
     "Rusty Nail",
     "Poison grows as long as the nail stays in."
    ],
    "gravity": [
     "Magnet Nails",
     "Pulling the nails back drags the rats along."
    ],
    "light": [
     "Constellation",
     "Three pinned rats mark everything between them."
    ]
   },
   "needs_art": true
  },
  {
   "id": "harpoon",
   "name": "Harpoon",
   "role": "Hooks one rat and pulls it, or pulls you to something heavy",
   "damage": 150,
   "rate": 0.75,
   "range": 65,
   "fusions": {
    "fire": [
     "Fuse Rope",
     "The rope burns towards the rat and explodes."
    ],
    "frost": [
     "Ice Anchor",
     "The hooked rat freezes and becomes a wrecking weight."
    ],
    "storm": [
     "Copper Line",
     "Everything that touches the rope is shocked."
    ],
    "venom": [
     "Barb",
     "Poison flows for as long as the rope holds."
    ],
    "gravity": [
     "Wrecking Throw",
     "The hooked rat orbits you before it flies off."
    ],
    "light": [
     "Lighthouse",
     "The hooked rat lights up and marks its neighbours."
    ]
   },
   "needs_art": true
  },
  {
   "id": "siren",
   "name": "Siren",
   "role": "Hold to charge a wide sound wave that stops attacks",
   "damage": 70,
   "rate": 1.5,
   "range": 40,
   "fusions": {
    "fire": [
     "Furnace Howl",
     "The wave carries fire from burning rats to the next."
    ],
    "frost": [
     "Dead Air",
     "Shots inside the wave freeze and drop."
    ],
    "storm": [
     "Feedback",
     "The sound returns from walls as lightning."
    ],
    "venom": [
     "Sickroom",
     "Poisoned rats cough and infect their neighbours."
    ],
    "gravity": [
     "Low Note",
     "A long charge pulls, a short one pushes."
    ],
    "light": [
     "Dawn Call",
     "Marked rats drop their weapons for a moment."
    ]
   },
   "needs_art": true
  }
 ],
 "fusions": {
  "pistols": {
   "fire": [
    "Matchsticks",
    "Every sixth shot ignites. Critical hits spread the flames."
   ],
   "frost": [
    "Cold Snap",
    "Both guns on one rat freeze it instantly."
   ],
   "storm": [
    "Live Wires",
    "A current runs between your last two targets."
   ],
   "venom": [
    "Fang and Fang",
    "Critical hits add two poison stacks."
   ],
   "gravity": [
    "Boomerang Rounds",
    "Shots curve back and hit a second time."
   ],
   "light": [
    "Quickdraw Halo",
    "A killed marked rat reloads both guns."
   ]
  },
  "shotgun": {
   "fire": [
    "Dragon's Cough",
    "Pellets leave a burning cone on the ground."
   ],
   "frost": [
    "Shatterbox",
    "Freezes at close range. The next blast shatters the group."
   ],
   "storm": [
    "Thunderclap",
    "The blast stuns everything around you."
   ],
   "venom": [
    "Sick Buckshot",
    "Rats killed up close burst into poison clouds."
   ],
   "gravity": [
    "Event Horizon",
    "Pulls rats in first, then fires."
   ],
   "light": [
    "Daybreaker",
    "Each pellet marks. Five marks blind a rat."
   ]
  },
  "smg": {
   "fire": [
    "Hot Lead",
    "The longer you fire, the hotter the bullets."
   ],
   "frost": [
    "Sleet",
    "Constant fire builds a slowing field."
   ],
   "storm": [
    "Chainstorm",
    "Bullets jump to four more rats."
   ],
   "venom": [
    "Needle Rain",
    "Stacks poison faster than any other weapon."
   ],
   "gravity": [
    "Orbit",
    "Missed bullets circle you as a shield."
   ],
   "light": [
    "Searchlight",
    "Holding fire on one rat keeps raising its damage taken."
   ]
  },
  "railgun": {
   "fire": [
    "Branding Iron",
    "Leaves a wall of fire along the shot."
   ],
   "frost": [
    "Glacier Line",
    "Raises an ice wall that blocks rats."
   ],
   "storm": [
    "Skybolt",
    "Lightning strikes every rat that was pierced."
   ],
   "venom": [
    "Syringe",
    "Moves all poison stacks to the last rat hit."
   ],
   "gravity": [
    "Long Pull",
    "Drags a whole line of rats to the end point."
   ],
   "light": [
    "Verdict",
    "A marked elite below 15% health dies at once."
   ]
  },
  "launcher": {
   "fire": [
    "Inferno",
    "Burning wall for five seconds."
   ],
   "frost": [
    "Cryo Shell",
    "Freezes the edge of the blast, crushes the centre."
   ],
   "storm": [
    "Storm Cell",
    "Leaves a cloud that keeps striking."
   ],
   "venom": [
    "Plague Mortar",
    "A gas cloud that grows with each kill inside."
   ],
   "gravity": [
    "Black Parcel",
    "A small black hole, then the explosion."
   ],
   "light": [
    "Sunfall",
    "Marks everything in view and heals cats in the light."
   ]
  },
  "sprayer": {
   "fire": [
    "Wildfire",
    "The ground burns. Dash through it to gain speed."
   ],
   "frost": [
    "Black Ice",
    "Rats slide into each other and into hazards."
   ],
   "storm": [
    "Arc Mist",
    "Wet mist carries shocks through the whole cone."
   ],
   "venom": [
    "Exterminator",
    "Poison pools that never expire until used. Up to six per cat."
   ],
   "gravity": [
    "Undertow",
    "A stream that drags rats backwards."
   ],
   "light": [
    "Holy Water",
    "Heals cats and burns rats in the same cone."
   ]
  },
  "nailer": {
   "fire": [
    "Rivet Forge",
    "Nails glow and ignite whoever steps near them."
   ],
   "frost": [
    "Icicle Driver",
    "A pinned rat freezes and blocks the way."
   ],
   "storm": [
    "Fence Line",
    "Current runs between all nails in the ground."
   ],
   "venom": [
    "Rusty Nail",
    "Poison grows as long as the nail stays in."
   ],
   "gravity": [
    "Magnet Nails",
    "Pulling the nails back drags the rats along."
   ],
   "light": [
    "Constellation",
    "Three pinned rats mark everything between them."
   ]
  },
  "harpoon": {
   "fire": [
    "Fuse Rope",
    "The rope burns towards the rat and explodes."
   ],
   "frost": [
    "Ice Anchor",
    "The hooked rat freezes and becomes a wrecking weight."
   ],
   "storm": [
    "Copper Line",
    "Everything that touches the rope is shocked."
   ],
   "venom": [
    "Barb",
    "Poison flows for as long as the rope holds."
   ],
   "gravity": [
    "Wrecking Throw",
    "The hooked rat orbits you before it flies off."
   ],
   "light": [
    "Lighthouse",
    "The hooked rat lights up and marks its neighbours."
   ]
  },
  "siren": {
   "fire": [
    "Furnace Howl",
    "The wave carries fire from burning rats to the next."
   ],
   "frost": [
    "Dead Air",
    "Shots inside the wave freeze and drop."
   ],
   "storm": [
    "Feedback",
    "The sound returns from walls as lightning."
   ],
   "venom": [
    "Sickroom",
    "Poisoned rats cough and infect their neighbours."
   ],
   "gravity": [
    "Low Note",
    "A long charge pulls, a short one pushes."
   ],
   "light": [
    "Dawn Call",
    "Marked rats drop their weapons for a moment."
   ]
  }
 },
 "reactions": [
  [
   "fire",
   "frost",
   "Steam Burst",
   "A hot cloud blinds rats. They miss every shot."
  ],
  [
   "fire",
   "storm",
   "Overload",
   "An explosion that throws light rats away."
  ],
  [
   "fire",
   "venom",
   "Gas Fire",
   "Poison ignites and deals all its damage at once."
  ],
  [
   "fire",
   "gravity",
   "Firestorm",
   "A spinning column of flame that moves."
  ],
  [
   "fire",
   "light",
   "Flare",
   "Marks every rat on screen for three seconds."
  ],
  [
   "frost",
   "storm",
   "Superconduct",
   "Removes armour completely for six seconds."
  ],
  [
   "frost",
   "venom",
   "Black Frost",
   "Shattered rats spread their poison."
  ],
  [
   "frost",
   "gravity",
   "Comet",
   "Frozen rats become throwable projectiles."
  ],
  [
   "frost",
   "light",
   "Prism",
   "Shots split in frozen rats and hit three more."
  ],
  [
   "storm",
   "venom",
   "Nerve Shock",
   "Rats attack each other for four seconds."
  ],
  [
   "storm",
   "gravity",
   "Ball Lightning",
   "A slow orb that shocks everything it passes."
  ],
  [
   "storm",
   "light",
   "Beacon",
   "The next lightning strike hits all marked rats."
  ],
  [
   "venom",
   "gravity",
   "Plague Well",
   "Pulls rats into one pool. Stacks are shared."
  ],
  [
   "venom",
   "light",
   "Purge",
   "Consumes poison and heals the squad."
  ],
  [
   "gravity",
   "light",
   "Singularity",
   "Collapses marked rats into one point. Long cooldown."
  ]
 ],
 "heroes": [
  {
   "id": "rook",
   "name": "Rook",
   "role": "Leader",
   "gun": "shotgun",
   "passive": "Rats killed at close range drop more scrap.",
   "ult": "Hold the Line: the squad cannot die for four seconds."
  },
  {
   "id": "ash",
   "name": "Ash",
   "role": "Attacker",
   "gun": "smg",
   "passive": "Every reaction raises fire rate for five seconds.",
   "ult": "Overclock: no reloads, double element build-up."
  },
  {
   "id": "boulder",
   "name": "Boulder",
   "role": "Tank",
   "gun": "launcher",
   "passive": "Standing still builds a shield.",
   "ult": "Bunker: drops a wall that rats must attack first."
  },
  {
   "id": "vesper",
   "name": "Vesper",
   "role": "Sniper",
   "gun": "railgun",
   "passive": "Hits on a weak point return ammo.",
   "ult": "Dead Silence: time slows for rats, not for cats."
  },
  {
   "id": "sable",
   "name": "Sable",
   "role": "Medic",
   "gun": "sprayer",
   "passive": "Healing also removes poison and burns.",
   "ult": "Second Wind: brings back every fallen cat."
  },
  {
   "id": "flint",
   "name": "Flint",
   "role": "Engineer",
   "gun": "pistols",
   "passive": "Carries two gadgets instead of one.",
   "ult": "Scrapstorm: turns loose scrap into turrets."
  }
 ],
 "mobs": [
  {
   "id": "runner",
   "name": "Runner",
   "wave": 1,
   "threat": 1,
   "acts": "Attacks in packs and tries to surround you.",
   "counter": "Area damage or a tight corridor.",
   "drop": "leather"
  },
  {
   "id": "trooper",
   "name": "Trooper",
   "wave": 2,
   "threat": 2,
   "acts": "Keeps its distance and shoots in bursts.",
   "counter": "Break line of sight, then flank.",
   "drop": "powder"
  },
  {
   "id": "shield",
   "name": "Shield rat",
   "wave": 3,
   "threat": 2,
   "acts": "Blocks all shots from the front and covers others.",
   "counter": "Hit from behind, or pull the shield with Gravity.",
   "drop": "plate"
  },
  {
   "id": "bomber",
   "name": "Bomber",
   "wave": 4,
   "threat": 3,
   "acts": "Runs at you and explodes.",
   "counter": "Shoot it inside its own group.",
   "drop": "powder"
  },
  {
   "id": "thief",
   "name": "Pickpocket",
   "wave": 6,
   "threat": 2,
   "acts": "Steals an item from your backpack and runs. The safe pocket is safe.",
   "counter": "Kill it before it escapes. If it gets away, it returns as a bounty target.",
   "drop": "any"
  },
  {
   "id": "spitter",
   "name": "Spitter",
   "wave": 7,
   "threat": 3,
   "acts": "Leaves acid pools that close off space.",
   "counter": "Fire burns the pools away.",
   "drop": "gland"
  },
  {
   "id": "brute",
   "name": "Brute",
   "wave": 8,
   "threat": 4,
   "acts": "Charges and smashes cover.",
   "counter": "Dash aside so it hits a wall and is stunned.",
   "drop": "sinew"
  },
  {
   "id": "medic",
   "name": "Field medic",
   "wave": 9,
   "threat": 3,
   "acts": "Heals and revives other rats.",
   "counter": "Venom stops healing. Kill it first.",
   "drop": "vial"
  },
  {
   "id": "sparker",
   "name": "Sparker",
   "wave": 11,
   "threat": 3,
   "acts": "Connects nearby rats with a shared shield.",
   "counter": "Step between them to cut the link.",
   "drop": "coil"
  },
  {
   "id": "tunneler",
   "name": "Tunneler",
   "wave": 12,
   "threat": 3,
   "acts": "Digs under cover and comes up behind you.",
   "counter": "Watch the cracks. Frost locks it underground.",
   "drop": "claw"
  },
  {
   "id": "sniper",
   "name": "Sniper",
   "wave": 13,
   "threat": 4,
   "acts": "Aims with a laser, then fires one heavy shot.",
   "counter": "Break the laser with cover or a dash.",
   "drop": "lens"
  },
  {
   "id": "glider",
   "name": "Glider",
   "wave": 16,
   "threat": 3,
   "acts": "Flies over walls and drops grenades.",
   "counter": "Storm brings it down at once.",
   "drop": "rotor"
  },
  {
   "id": "flarerat",
   "name": "Flare rat",
   "acts": "Fires a signal. After four seconds a new group arrives there.",
   "counter": "Shoot it while it aims at the sky.",
   "drop": "powder",
   "needs_art": true
  },
  {
   "id": "netter",
   "name": "Netter",
   "acts": "Throws a net that blocks dashing.",
   "counter": "Fire burns nets. A teammate can cut you free.",
   "drop": "leather",
   "needs_art": true
  },
  {
   "id": "wheelrat",
   "name": "Wheel crew",
   "acts": "Rolls through the street inside a cable drum and bounces off walls.",
   "counter": "Push it with Gravity or a shotgun and it hits its own side.",
   "drop": "coil",
   "needs_art": true
  },
  {
   "id": "sapper",
   "name": "Sapper",
   "acts": "Closes streets with wire and mines during the wave.",
   "counter": "Lead other rats across the mines.",
   "drop": "plate",
   "needs_art": true
  }
 ],
 "elites": [
  [
   "Armoured",
   "Must be cracked before it takes damage"
  ],
  [
   "Splitting",
   "Breaks into three Runners"
  ],
  [
   "Vampiric",
   "Heals from every hit on a cat"
  ],
  [
   "Commander",
   "Rats around it move and shoot faster"
  ],
  [
   "Frenzied",
   "Faster with every bit of health lost"
  ],
  [
   "Rift-touched",
   "Immune to one element, weak to its opposite"
  ],
  [
   "Bell-bearer",
   "Every hit on it calls Runners. Kill it with few heavy shots"
  ],
  [
   "Mirrored",
   "Throws the first spell back. Bait it with a weak one"
  ],
  [
   "Tethered",
   "Two elites share health while the rope between them holds"
  ],
  [
   "Hoarder",
   "Grows with each drop it eats and returns everything"
  ],
  [
   "Grounded",
   "Cannot be pulled, pushed or lifted"
  ],
  [
   "Last Order",
   "Its death gives nearby rats a shield for three seconds"
  ]
 ],
 "bosses": [
  {
   "id": "foreman",
   "name": "The Foreman",
   "wave": 5,
   "look": "A huge rat in a hard hat with a wrecking ball.",
   "fight": "Swings the ball in wide circles. It gets stuck in walls.",
   "weak": "The chain. Break it and he fights with his fists.",
   "part": "Wrecker's Link"
  },
  {
   "id": "brood",
   "name": "Brood Mother",
   "wave": 10,
   "look": "A bloated queen on a nest of pipes.",
   "fight": "Lays eggs across the arena. Hatched rats feed her.",
   "weak": "Eggs close to her: blow them up beside her.",
   "part": "Royal Gland"
  },
  {
   "id": "colossus",
   "name": "Iron Colossus",
   "wave": 15,
   "look": "A four-legged walker driven by a rat.",
   "fight": "Shells, stomps and a sweeping beam.",
   "weak": "Four armour plates, then the glowing core.",
   "part": "Colossus Heart"
  },
  {
   "id": "conductor",
   "name": "The Conductor",
   "wave": 20,
   "look": "A thin rat in a long coat with two tesla batons.",
   "fight": "Leads lightning in a rhythm. Safe spots follow the beat.",
   "weak": "Overload his pylons with Frost and Storm.",
   "part": "Storm Baton"
  },
  {
   "id": "king",
   "name": "The Rat King",
   "wave": 25,
   "look": "Dozens of rats fused around one crown.",
   "fight": "Splits up, copies your squad's weapons and joins again.",
   "weak": "The rat that wears the crown. It keeps changing.",
   "part": "Broken Crown"
  },
  {
   "id": "switchman",
   "name": "The Switchman",
   "look": "A wiry rat in a signal coat with a track lever taller than he is.",
   "fight": "Changes the tracks and sends trains at you. The lamps show which line comes next.",
   "weak": "His lever. Break it and the last train hits him.",
   "part": "Track Lever",
   "needs_art": true
  },
  {
   "id": "morrow",
   "name": "Captain Morrow",
   "look": "An old grey cat in a torn Eighth Squad coat with a storm lamp.",
   "fight": "Uses cover, dashes and three different fusions. He stops attacking if you stop, for a moment.",
   "weak": "His lamp. Without it he loses you in the dark.",
   "part": "Morrow's Lamp",
   "needs_art": true
  },
  {
   "id": "foreman_switchman",
   "name": "Family Men",
   "look": "The Foreman and The Switchman together.",
   "fight": "The wrecking ball rides on the wagons. Each covers the other's opening.",
   "weak": "Lead the ball into the lever.",
   "part": "Joined Link",
   "needs_art": false
  },
  {
   "id": "ivory",
   "name": "Marshal Ivory",
   "look": "A white cat in the cabin of a white Colossus.",
   "fight": "Commands guards, calls strikes on marked ground and shuts the arena in sections.",
   "weak": "The control mast on the walker. Without it the guards leave.",
   "part": "Ivory's Seal",
   "needs_art": true,
   "art_note": "Pilot is new, the walker is a recoloured Iron Colossus."
  },
  {
   "id": "hollow",
   "name": "The Hollow Squad",
   "look": "Four dark echoes of your own cats.",
   "fight": "They use your guns, cores and collars from this run.",
   "weak": "They repeat your habits. Change your tactics.",
   "part": "Empty Tag",
   "needs_art": false
  }
 ],
 "materials": [
  {
   "id": "scrap",
   "name": "Scrap",
   "tier": 0,
   "use": "Money during a run: streets, repairs, crates",
   "from": "Every rat"
  },
  {
   "id": "leather",
   "name": "Tail leather",
   "tier": 1,
   "use": "Light armour",
   "from": "Runner"
  },
  {
   "id": "powder",
   "name": "Gunpowder",
   "tier": 1,
   "use": "Gun levels, gadgets",
   "from": "Trooper, Bomber"
  },
  {
   "id": "plate",
   "name": "Plate shard",
   "tier": 1,
   "use": "Heavy armour",
   "from": "Shield rat"
  },
  {
   "id": "gland",
   "name": "Acid gland",
   "tier": 2,
   "use": "Plague gear, Venom cores",
   "from": "Spitter"
  },
  {
   "id": "sinew",
   "name": "Brute sinew",
   "tier": 2,
   "use": "Heavy armour, launcher",
   "from": "Brute"
  },
  {
   "id": "vial",
   "name": "Stim vial",
   "tier": 2,
   "use": "Healing gadgets",
   "from": "Field medic"
  },
  {
   "id": "coil",
   "name": "Copper coil",
   "tier": 2,
   "use": "Spell gear, Storm cores",
   "from": "Sparker"
  },
  {
   "id": "claw",
   "name": "Digging claw",
   "tier": 2,
   "use": "Gloves and boots",
   "from": "Tunneler"
  },
  {
   "id": "lens",
   "name": "Sniper lens",
   "tier": 3,
   "use": "Critical gear, railgun",
   "from": "Sniper"
  },
  {
   "id": "rotor",
   "name": "Micro rotor",
   "tier": 3,
   "use": "Dash gear, drones",
   "from": "Glider"
  },
  {
   "id": "rift",
   "name": "Rift shard",
   "tier": 4,
   "use": "Rarity upgrades and strong elements",
   "from": "Elites"
  },
  {
   "id": "part",
   "name": "Boss part",
   "tier": 5,
   "use": "Relic gear",
   "from": "Bosses"
  }
 ],
 "rarities": [
  [
   "Worn",
   "#9aa5a6",
   0
  ],
  [
   "Solid",
   "#7fc46a",
   1
  ],
  [
   "Rare",
   "#4fa8e8",
   2
  ],
  [
   "Epic",
   "#c07af0",
   3
  ],
  [
   "Relic",
   "#ff9a3c",
   4
  ]
 ],
 "slots": [
  [
   "head",
   "Head"
  ],
  [
   "body",
   "Vest"
  ],
  [
   "paws",
   "Gloves"
  ],
  [
   "feet",
   "Boots"
  ]
 ],
 "sets": [
  {
   "id": "runner",
   "name": "Alley Runner",
   "style": "Light and fast",
   "color": "#c8583a",
   "mats": [
    "leather",
    "claw",
    "rotor"
   ],
   "two": "Dash recharges 30% faster",
   "four": "Every dash leaves a decoy that rats attack",
   "pieces": {
    "head": [
     "Runner hood",
     12,
     "Speed +4%"
    ],
    "body": [
     "Courier vest",
     26,
     "One more backpack slot"
    ],
    "paws": [
     "Grip wraps",
     9,
     "Reload +15%"
    ],
    "feet": [
     "Rooftop boots",
     11,
     "Dash distance +20%"
    ]
   }
  },
  {
   "id": "bulwark",
   "name": "Bulwark",
   "style": "Heavy protection",
   "color": "#6f8a5c",
   "mats": [
    "plate",
    "sinew",
    "powder"
   ],
   "two": "Shield of 60 after each wave",
   "four": "Blocked damage is released as a shockwave",
   "pieces": {
    "head": [
     "Riot helmet",
     28,
     "No stun"
    ],
    "body": [
     "Plated carrier",
     62,
     "Health +40"
    ],
    "paws": [
     "Breaker gauntlets",
     20,
     "Melee breaks armour"
    ],
    "feet": [
     "Anchor boots",
     24,
     "Cannot be pushed"
    ]
   }
  },
  {
   "id": "storm",
   "name": "Stormweaver",
   "style": "Spells and reactions",
   "color": "#4a9ab8",
   "mats": [
    "coil",
    "lens",
    "rift"
   ],
   "two": "Spell cooldown 20% shorter",
   "four": "Each reaction triggers a second time at half strength",
   "pieces": {
    "head": [
     "Coil headset",
     14,
     "Element build-up +20%"
    ],
    "body": [
     "Capacitor coat",
     30,
     "Energy +30"
    ],
    "paws": [
     "Conductor gloves",
     10,
     "Spell damage +12%"
    ],
    "feet": [
     "Grounded boots",
     13,
     "Immune to shock"
    ]
   }
  },
  {
   "id": "plague",
   "name": "Plaguewalker",
   "style": "Poison and life steal",
   "color": "#8a9a3c",
   "mats": [
    "gland",
    "vial",
    "leather"
   ],
   "two": "Heal 2% of poison damage",
   "four": "Rats that die poisoned come back to fight for you",
   "pieces": {
    "head": [
     "Filter mask",
     16,
     "Immune to gas and acid"
    ],
    "body": [
     "Rubber coat",
     34,
     "Poison lasts 40% longer"
    ],
    "paws": [
     "Tainted claws",
     11,
     "Melee poisons"
    ],
    "feet": [
     "Sludge waders",
     15,
     "Poison pools speed you up"
    ]
   }
  },
  {
   "id": "night",
   "name": "Nightstalker",
   "style": "Critical hits and stealth",
   "color": "#5a5a80",
   "mats": [
    "lens",
    "claw",
    "leather"
   ],
   "two": "Critical chance +12%",
   "four": "A critical kill hides you for two seconds",
   "pieces": {
    "head": [
     "Night goggles",
     13,
     "Shows weak points"
    ],
    "body": [
     "Shadow cloak",
     24,
     "Rats notice you later"
    ],
    "paws": [
     "Steady gloves",
     9,
     "Critical damage +25%"
    ],
    "feet": [
     "Silent soles",
     10,
     "First shot from hiding always crits"
    ]
   }
  },
  {
   "id": "tagged",
   "name": "Tagged",
   "style": "Turning rats against each other",
   "mats": [
    "leather",
    "vial",
    "coil"
   ],
   "two": "The first Runner you see each wave fights for you",
   "four": "Up to three beaten elites follow you, one trait each",
   "pieces": {
    "head": [
     "Tag-reader hood",
     15,
     "Shows elite traits early"
    ],
    "body": [
     "Keeper's coat",
     29,
     "Allied rats have 30% more health"
    ],
    "paws": [
     "Handler's gloves",
     10,
     "Medkits also heal allies"
    ],
    "feet": [
     "Quiet clogs",
     13,
     "Allied rats return to you after a dash"
    ]
   },
   "found": "Chapter 8, first clear",
   "needs_art": true
  },
  {
   "id": "riftwalker",
   "name": "Riftwalker",
   "style": "Changing elements in a fight",
   "mats": [
    "rift",
    "rotor",
    "gland"
   ],
   "two": "Your two cores swap places when you dash",
   "four": "Every swap makes the next reaction free of its pause",
   "pieces": {
    "head": [
     "Split visor",
     14,
     "Shows which reaction comes next"
    ],
    "body": [
     "Edge mantle",
     27,
     "Spells cost 10 less energy"
    ],
    "paws": [
     "Fault gloves",
     11,
     "First shot after a swap applies both elements"
    ],
    "feet": [
     "Offset boots",
     12,
     "Dash through thin walls"
    ]
   },
   "found": "The Long Watch, wave 35",
   "needs_art": true
  }
 ],
 "collars": [
  [
   "bell",
   "Cracked bell",
   "More elites come to you, and they drop more"
  ],
  [
   "ninth",
   "Ninth tag",
   "Survive one deadly hit per wave"
  ],
  [
   "magnet",
   "Magnet collar",
   "Collects drops from far away"
  ],
  [
   "blood",
   "Red ribbon",
   "More damage the less health you have"
  ],
  [
   "twin",
   "Twin tag",
   "Your gun fusion also applies to your gadget"
  ],
  [
   "gold",
   "Gilded collar",
   "Salvage gives 25% more materials, armour -10%"
  ],
  [
   "clock",
   "Stopped watch",
   "Your spell has two charges but recharges only when you kill"
  ],
  [
   "echo",
   "Echo tag",
   "Your last Instinct counts twice, your first not at all"
  ],
  [
   "chain",
   "Broken chain",
   "No gadget slot, but both cores are 25% stronger"
  ],
  [
   "oath",
   "Oath band",
   "You cannot be revived. You also cost no lives and hit much harder"
  ]
 ],
 "gadgets": [
  [
   "turret",
   "Scrap turret",
   "Fires your current fusion"
  ],
  [
   "decoy",
   "Squeaky decoy",
   "Lures rats for five seconds"
  ],
  [
   "medkit",
   "Field kit",
   "Heals the squad in a circle"
  ],
  [
   "drone",
   "Mule drone",
   "Carries 4 extra items"
  ],
  [
   "barrier",
   "Folding wall",
   "Blocks a street"
  ],
  [
   "bell",
   "Alarm bell",
   "Ring it to pull all rats to one place, elites too"
  ],
  [
   "hook",
   "Rope hook",
   "Pulls a fallen cat or a crate to you"
  ],
  [
   "lamp",
   "Storm lamp",
   "Shots through its light take on the lamp owner's spell core"
  ]
 ],
 "mods": [
  [
   "Long barrel",
   "Range +25%"
  ],
  [
   "Drum magazine",
   "Magazine +60%, slower reload"
  ],
  [
   "Hair trigger",
   "Fire rate +15%, more spread"
  ],
  [
   "Splitter",
   "One more projectile"
  ],
  [
   "Resonator",
   "Element build-up +30%"
  ],
  [
   "Salvager",
   "More drops from kills with this gun"
  ],
  [
   "Recoil spring",
   "Each shot pushes you back a little. Use it to escape"
  ],
  [
   "Tracer round",
   "The first shot shows bots where to fire"
  ],
  [
   "Hollow tip",
   "More damage to rats without armour, less to armour"
  ],
  [
   "Core tap",
   "Your spell recharges when you empty the magazine"
  ],
  [
   "Quiet barrel",
   "Rats further away do not react to your shots"
  ],
  [
   "Tag punch",
   "Elites killed with this gun drop one more ear tag"
  ],
  [
   "Bayonet",
   "Rats that touch you take damage and are pushed away"
  ],
  [
   "Slow match",
   "Shots explode after half a second instead of on impact"
  ]
 ],
 "evolved": [
  {
   "name": "Winter's End",
   "from": "Shotgun + Frost, level 10",
   "needs": "Colossus Heart",
   "does": "Every shatter freezes the next group, up to five times."
  },
  {
   "name": "Grid Collapse",
   "from": "SMG + Storm, level 10",
   "needs": "Storm Baton",
   "does": "Chains return to you and charge a free lightning strike."
  },
  {
   "name": "Ground Zero",
   "from": "Rocket launcher + Gravity, level 10",
   "needs": "Wrecker's Link",
   "does": "The black hole follows your aim before it explodes."
  },
  {
   "name": "Patient Zero",
   "from": "Sprayer + Venom, level 10",
   "needs": "Royal Gland",
   "does": "Poison jumps to a new rat whenever its host dies."
  },
  {
   "name": "Last Judgement",
   "from": "Railgun + Light, level 10",
   "needs": "Broken Crown",
   "does": "Shots pierce walls and hit every marked rat on the map."
  },
  {
   "name": "House Fire",
   "from": "Shotgun + Fire, level 10",
   "needs": "Joined Link",
   "does": "Burning ground connects into one fire that grows with every kill.",
   "needs_art": false
  },
  {
   "name": "Four Winds",
   "from": "Twin pistols + Gravity, level 10",
   "needs": "Track Lever",
   "does": "Bullets circle until you dash, then all strike one target.",
   "needs_art": false
  },
  {
   "name": "Quiet Ward",
   "from": "Sprayer + Light, level 10",
   "needs": "Morrow's Lamp",
   "does": "The cone leaves light that revives cats slowly.",
   "needs_art": false
  },
  {
   "name": "Court Martial",
   "from": "Nailer + Storm, level 10",
   "needs": "Ivory's Seal",
   "does": "Nailed elites pull lightning away from the squad.",
   "needs_art": false
  },
  {
   "name": "Undertaker",
   "from": "Harpoon + Venom, level 10",
   "needs": "Empty Tag",
   "does": "A killed rat stays on the rope and fights as a weapon.",
   "needs_art": false
  },
  {
   "name": "All Clear",
   "from": "Siren + Frost, level 10",
   "needs": "Storm Baton",
   "does": "A full charge freezes shots, rats and hazards for two seconds.",
   "needs_art": false
  }
 ],
 "maps": [
  [
   "Crossroads",
   "Waves 1-5",
   "Cars explode, streets can be opened"
  ],
  [
   "Rail yard",
   "Waves 6-10",
   "Trains cross the arena and hit everyone"
  ],
  [
   "Harbour",
   "Waves 11-15",
   "Water carries Storm, cranes drop containers"
  ],
  [
   "Sewers",
   "Waves 16-20",
   "Dark tunnels, gas that burns"
  ],
  [
   "Rat citadel",
   "Waves 21-25",
   "Traps you can turn against the rats"
  ]
 ],
 "builds": [
  {
   "name": "Ice breaker",
   "hero": "rook",
   "gun": "shotgun",
   "el": "frost",
   "set": "bulwark",
   "collar": "bell",
   "how": "Draw a crowd, freeze it, shatter it. The shockwave clears the rest."
  },
  {
   "name": "Power station",
   "hero": "ash",
   "gun": "smg",
   "el": "storm",
   "set": "storm",
   "collar": "twin",
   "how": "Chains apply Shocked everywhere. A teammate's Frost removes all armour."
  },
  {
   "name": "Patient hunter",
   "hero": "vesper",
   "gun": "railgun",
   "el": "light",
   "set": "night",
   "collar": "blood",
   "how": "Mark an elite, vanish after the kill, repeat from another roof."
  },
  {
   "name": "Plague doctor",
   "hero": "sable",
   "gun": "sprayer",
   "el": "venom",
   "set": "plague",
   "collar": "ninth",
   "how": "Poison half the street. The dead rats fight for you, and Purge heals the squad."
  },
  {
   "name": "Demolition crew",
   "hero": "boulder",
   "gun": "launcher",
   "el": "gravity",
   "set": "bulwark",
   "collar": "gold",
   "how": "Pull everything into one point, then fire once."
  },
  {
   "name": "Scavenger",
   "hero": "flint",
   "gun": "pistols",
   "el": "fire",
   "set": "runner",
   "collar": "magnet",
   "how": "Never stop moving. More slots, more loot, and turrets do the work."
  },
  {
   "name": "The Landlord",
   "hero": "flint",
   "gun": "launcher",
   "el": "gravity",
   "set": "bulwark",
   "collar": "magnet",
   "trap": "snap",
   "how": "Fill the crossroads with mousetraps between waves. Drag the crowd across them with the launcher."
  }
 ],
 "spells": {
  "rule": "Your spell core sets the element, the form sets the shape. Forms open at Rift lab levels 1, 2 and 3.",
  "forms": [
   "Jar: thrown at a point",
   "Ring: spreads around you",
   "Line: a barrier across the street"
  ],
  "needs_art": false,
  "list": [
   {
    "element": "fire",
    "form": "Jar",
    "name": "Ember Jar",
    "effect": "Breaks into three small fires."
   },
   {
    "element": "fire",
    "form": "Ring",
    "name": "Burn Circle",
    "effect": "Pushes rats out and ignites them."
   },
   {
    "element": "fire",
    "form": "Line",
    "name": "Fire Break",
    "effect": "A strip of flame that rats refuse to cross."
   },
   {
    "element": "frost",
    "form": "Jar",
    "name": "Hail Jar",
    "effect": "Freezes the centre and slows the edge."
   },
   {
    "element": "frost",
    "form": "Ring",
    "name": "Cold Ring",
    "effect": "Freezes every shot flying towards you."
   },
   {
    "element": "frost",
    "form": "Line",
    "name": "Ice Rail",
    "effect": "Cats slide along it, rats fall on it."
   },
   {
    "element": "storm",
    "form": "Jar",
    "name": "Spark Jar",
    "effect": "Strikes the three strongest rats nearby."
   },
   {
    "element": "storm",
    "form": "Ring",
    "name": "Static Ring",
    "effect": "Shocks each rat that touches you for four seconds."
   },
   {
    "element": "storm",
    "form": "Line",
    "name": "Tripwire",
    "effect": "Stuns the first ten rats that cross."
   },
   {
    "element": "venom",
    "form": "Jar",
    "name": "Bile Jar",
    "effect": "Doubles the poison already on a rat."
   },
   {
    "element": "venom",
    "form": "Ring",
    "name": "Miasma",
    "effect": "A cloud that moves with you."
   },
   {
    "element": "venom",
    "form": "Line",
    "name": "Acid Gutter",
    "effect": "Eats armour off every rat that walks through."
   },
   {
    "element": "gravity",
    "form": "Jar",
    "name": "Sinkhole",
    "effect": "Holds a group in place for three seconds."
   },
   {
    "element": "gravity",
    "form": "Ring",
    "name": "Weightless",
    "effect": "Lifts light rats, who take double damage in the air."
   },
   {
    "element": "gravity",
    "form": "Line",
    "name": "Slipstream",
    "effect": "Speeds up cats and their shots, slows rat shots."
   },
   {
    "element": "light",
    "form": "Jar",
    "name": "Flashbulb",
    "effect": "Blinds rats that look at it."
   },
   {
    "element": "light",
    "form": "Ring",
    "name": "Halo",
    "effect": "Clears harmful effects from cats nearby."
   },
   {
    "element": "light",
    "form": "Line",
    "name": "Sunbeam",
    "effect": "Shots that cross it always mark their target."
   }
  ]
 },
 "instincts": {
  "rule": "Pick one of three after each wave. They last for the run. Taking three from the same family adds that family's bonus.",
  "needs_art": false,
  "families": [
   [
    "Claw",
    "Close kills refill your dash"
   ],
   [
    "Eye",
    "Every tenth shot always crits"
   ],
   [
    "Spark",
    "Spells recharge 15% faster"
   ],
   [
    "Hide",
    "A small shield returns after five seconds without damage"
   ],
   [
    "Pack",
    "Bonuses also reach the nearest cat at half strength"
   ],
   [
    "Snare",
    "Two more traps on the ground, and one more charge"
   ]
  ],
  "list": [
   {
    "family": "Claw",
    "name": "Pounce",
    "effect": "A dash into a rat deals heavy damage."
   },
   {
    "family": "Claw",
    "name": "Sharp Turn",
    "effect": "After a dash, your next shot pushes twice as hard."
   },
   {
    "family": "Claw",
    "name": "Red Mist",
    "effect": "Each close kill adds 2% damage until the wave ends."
   },
   {
    "family": "Claw",
    "name": "Cornered",
    "effect": "With five rats close to you, fire 25% faster."
   },
   {
    "family": "Claw",
    "name": "Finish It",
    "effect": "Rats below 10% health die when you dash past."
   },
   {
    "family": "Claw",
    "name": "Slam the Door",
    "effect": "Rats pushed into walls are stunned."
   },
   {
    "family": "Eye",
    "name": "Tunnel Vision",
    "effect": "The narrower your aim, the more damage."
   },
   {
    "family": "Eye",
    "name": "Second Look",
    "effect": "A missed shot makes the next one stronger."
   },
   {
    "family": "Eye",
    "name": "Ricochet",
    "effect": "Critical hits bounce to one more rat."
   },
   {
    "family": "Eye",
    "name": "Weak Knees",
    "effect": "The first hit on a rat slows it."
   },
   {
    "family": "Eye",
    "name": "Long Night Eyes",
    "effect": "Shots deal more damage the further they fly."
   },
   {
    "family": "Eye",
    "name": "Empty Chamber",
    "effect": "The last shot in a magazine deals triple damage."
   },
   {
    "family": "Spark",
    "name": "Loose Current",
    "effect": "Spells also trigger your gun core once."
   },
   {
    "family": "Spark",
    "name": "Overflow",
    "effect": "A fully recharged spell leaks its element into your shots."
   },
   {
    "family": "Spark",
    "name": "Short Recipe",
    "effect": "Reactions need one hit less to build up."
   },
   {
    "family": "Spark",
    "name": "Aftertaste",
    "effect": "Ground effects last 40% longer."
   },
   {
    "family": "Spark",
    "name": "Residue",
    "effect": "Reactions leave a pickup that recharges your spell."
   },
   {
    "family": "Spark",
    "name": "Borrowed Core",
    "effect": "Each wave, your spell uses a random second element."
   },
   {
    "family": "Hide",
    "name": "Thick Fur",
    "effect": "The first hit in each wave does nothing."
   },
   {
    "family": "Hide",
    "name": "Lick Wounds",
    "effect": "Standing in cover heals slowly."
   },
   {
    "family": "Hide",
    "name": "Bad Temper",
    "effect": "Taking damage empties your spell cooldown by half."
   },
   {
    "family": "Hide",
    "name": "Landing Feet",
    "effect": "You cannot be hit for half a second after a dash."
   },
   {
    "family": "Hide",
    "name": "Scar Tissue",
    "effect": "Each boss beaten adds 10 health for this run."
   },
   {
    "family": "Hide",
    "name": "Stubborn",
    "effect": "Harmful effects end twice as fast on you."
   },
   {
    "family": "Pack",
    "name": "Shared Prey",
    "effect": "Two cats shooting one rat deal 15% more."
   },
   {
    "family": "Pack",
    "name": "Call and Answer",
    "effect": "Your reaction speeds up the next cat's spell."
   },
   {
    "family": "Pack",
    "name": "Rear Guard",
    "effect": "The last cat in the group takes less damage."
   },
   {
    "family": "Pack",
    "name": "Strays",
    "effect": "Bots gain one random Instinct after each boss."
   },
   {
    "family": "Pack",
    "name": "Hand-me-down",
    "effect": "Healing yourself also heals the nearest cat."
   },
   {
    "family": "Pack",
    "name": "Many Paws",
    "effect": "Each living cat adds 5% scrap."
   },
   {
    "family": "Snare",
    "name": "Spare Springs",
    "effect": "A trap that kills returns its charge."
   },
   {
    "family": "Snare",
    "name": "Long Throw",
    "effect": "Thrown traps fly twice as far and arm at once."
   },
   {
    "family": "Snare",
    "name": "Minefield",
    "effect": "Traps grow 5% stronger for each trap on the ground."
   },
   {
    "family": "Snare",
    "name": "Bad Step",
    "effect": "Rats that survive a trap take 30% more damage."
   },
   {
    "family": "Snare",
    "name": "Exit Plan",
    "effect": "Your dash drops a small mousetrap behind you."
   },
   {
    "family": "Snare",
    "name": "Domino",
    "effect": "One in four traps sets off its neighbour."
   }
  ]
 },
 "regiments": {
  "rule": "A regiment gives every rat type one shared change, a coat colour and a badge. A street shows its regiment before you enter.",
  "needs_art": false,
  "list": [
   {
    "name": "Rail Guard",
    "effect": "Rats arrive in straight, fast columns.",
    "counter": "Pierce the column from the end of the street."
   },
   {
    "name": "Dockhands",
    "effect": "Rats throw crates and rebuild cover.",
    "counter": "Explosions turn their cover into shrapnel."
   },
   {
    "name": "Sump Crew",
    "effect": "Dead rats leave a small gas cloud that burns.",
    "counter": "Fire clears it, but not when you stand inside."
   },
   {
    "name": "Collared",
    "effect": "A controller elite gives them all the same target.",
    "counter": "Break the controller's mast and they scatter."
   },
   {
    "name": "Crown Watch",
    "effect": "Shots at one rat are partly taken by its neighbours.",
    "counter": "Pull them apart, or use area damage."
   },
   {
    "name": "Echoes",
    "effect": "A killed rat gets up once if its echo is not hit.",
    "counter": "Any reaction ends the echo at once."
   }
  ]
 },
 "crossed": {
  "rule": "Two pieces of one set and two of another keep both small bonuses and add a third.",
  "needs_art": false,
  "list": [
   {
    "set_a": "runner",
    "set_b": "bulwark",
    "name": "Battering Ram",
    "effect": "Dashing with a full shield knocks rats down."
   },
   {
    "set_a": "runner",
    "set_b": "storm",
    "name": "Live Courier",
    "effect": "Each dash leaves a short electric trail."
   },
   {
    "set_a": "runner",
    "set_b": "plague",
    "name": "Carrier",
    "effect": "Your dash passes poison to all rats you cross."
   },
   {
    "set_a": "runner",
    "set_b": "night",
    "name": "Rooftop Ghost",
    "effect": "The first shot after a dash comes from hiding."
   },
   {
    "set_a": "bulwark",
    "set_b": "storm",
    "name": "Lightning Rod",
    "effect": "Blocked hits charge your spell."
   },
   {
    "set_a": "bulwark",
    "set_b": "plague",
    "name": "Quarantine",
    "effect": "Rats that hit your shield are poisoned."
   },
   {
    "set_a": "bulwark",
    "set_b": "night",
    "name": "Ambush Post",
    "effect": "After two seconds without moving, your next shot crits."
   },
   {
    "set_a": "storm",
    "set_b": "plague",
    "name": "Bad Weather",
    "effect": "Reactions add three poison stacks."
   },
   {
    "set_a": "storm",
    "set_b": "night",
    "name": "Eye of the Storm",
    "effect": "Critical hits build up elements twice as fast."
   },
   {
    "set_a": "plague",
    "set_b": "night",
    "name": "Slow Murder",
    "effect": "Poisoned rats do not notice you."
   }
  ]
 },
 "benefits": {
  "rule": "Rare gear has one, Epic two, Relic two plus its own power. Rerolls cost ear tags.",
  "needs_art": false,
  "list": [
   {
    "slot": "head",
    "effect": "Elites are visible through walls"
   },
   {
    "slot": "head",
    "effect": "Bosses show their next attack slightly earlier"
   },
   {
    "slot": "head",
    "effect": "Weak points are 15% larger"
   },
   {
    "slot": "head",
    "effect": "Healing ends blindness"
   },
   {
    "slot": "head",
    "effect": "Every third Instinct pick offers one more choice"
   },
   {
    "slot": "head",
    "effect": "Pickpockets are marked when they arrive"
   },
   {
    "slot": "body",
    "effect": "Start each wave with a small shield"
   },
   {
    "slot": "body",
    "effect": "Explosions hurt you 25% less"
   },
   {
    "slot": "body",
    "effect": "Below half health, armour counts 20% more"
   },
   {
    "slot": "body",
    "effect": "The safe pocket holds one more item"
   },
   {
    "slot": "body",
    "effect": "Spells recharge while you are being revived"
   },
   {
    "slot": "body",
    "effect": "Regain 5 health for each elite killed"
   },
   {
    "slot": "paws",
    "effect": "Critical hits have a small chance to refill the gun"
   },
   {
    "slot": "paws",
    "effect": "Gadgets are placed instantly"
   },
   {
    "slot": "paws",
    "effect": "Broken armour stays broken longer"
   },
   {
    "slot": "paws",
    "effect": "Picking up cores and barrels is twice as fast"
   },
   {
    "slot": "paws",
    "effect": "The first magazine of each wave deals 15% more"
   },
   {
    "slot": "paws",
    "effect": "Bosses drop one more common material"
   },
   {
    "slot": "feet",
    "effect": "Acid and fire on the ground hurt half as much"
   },
   {
    "slot": "feet",
    "effect": "Dash through Shield rats"
   },
   {
    "slot": "feet",
    "effect": "Move faster while the gun reloads"
   },
   {
    "slot": "feet",
    "effect": "Collect drops while dashing from twice the distance"
   },
   {
    "slot": "feet",
    "effect": "Water never slows you"
   },
   {
    "slot": "feet",
    "effect": "Two short dashes instead of one long one"
   }
  ]
 },
 "newmaps": [
  {
   "name": "Roundhouse",
   "kind": "Rail yard variant",
   "feature": "A turntable rotates the whole centre. Steam hides cats and rats.",
   "needs_art": false
  },
  {
   "name": "St. Agnes Hospital",
   "kind": "New",
   "feature": "Long corridors, glass roofs, oxygen tanks that explode.",
   "needs_art": true
  },
  {
   "name": "Flooded Crossroads",
   "kind": "Crossroads variant",
   "feature": "Ground breaks away. Water carries Storm and puts out Fire.",
   "needs_art": false
  },
  {
   "name": "Command Tower",
   "kind": "New",
   "feature": "Small floors, a moving lift and searchlights you can turn.",
   "needs_art": true
  },
  {
   "name": "The Mouth",
   "kind": "Citadel variant",
   "feature": "The edge of the Rift. Gravity changes direction for some seconds.",
   "needs_art": false
  },
  {
   "name": "Harbour at low tide",
   "kind": "Harbour variant",
   "feature": "New paths across the mud, but Tunnelers love it.",
   "needs_art": false
  }
 ],
 "story": {
  "premise": "The people left Harrow twelve years ago, after an accident in the Deepworks, a power plant under the city. The cats stayed. Now armed rats come up from below and take street after street. Eight squads have been sent against them and none reported back. Rook, the only survivor of the Eighth, is ordered to form a ninth.",
  "why_the_rats_attack": "The accident tore open the Rift, and it is spreading through the tunnels. The rats were bred and tagged to maintain the plant. Their nests are being swallowed one by one. They are not conquering the city, they are fleeing into it.",
  "characters": [
   {
    "name": "Rook",
    "role": "Leads the Ninth. Believes he abandoned his old squad.",
    "needs_art": false
   },
   {
    "name": "Marshal Ivory",
    "role": "Commands the last cats of Harrow by radio. Calm, exact, and hiding something.",
    "needs_art": true
   },
   {
    "name": "Tick",
    "role": "A young Pickpocket who robs the squad, gets caught and changes sides. Uses the thief drawing.",
    "needs_art": false
   },
   {
    "name": "Captain Morrow",
    "role": "Led the Eighth Squad. Listed as dead.",
    "needs_art": true
   },
   {
    "name": "The Conductor",
    "role": "A plant engineer called Wick. His pylons are the only thing slowing the Rift.",
    "needs_art": false
   },
   {
    "name": "The Rat King",
    "role": "Dozens of rats who joined themselves to the old control ring to hold the Rift shut.",
    "needs_art": false
   }
  ],
  "mission_types": [
   {
    "type": "Hold",
    "rules": "Survive a set number of waves."
   },
   {
    "type": "Salvage",
    "rules": "Collect marked parts and carry them to the exit. Carrying slows you down."
   },
   {
    "type": "Rescue",
    "rules": "Reach a prisoner before the timer ends, then get out together."
   },
   {
    "type": "Siege",
    "rules": "Break three barricades and take the position behind them."
   },
   {
    "type": "Escort",
    "rules": "Protect a slow cart along a street. It moves only while a cat is near."
   },
   {
    "type": "Sabotage",
    "rules": "Plant charges at several points in any order. Alarms rise with each one."
   },
   {
    "type": "Hunt",
    "rules": "Track one named elite through its guards. It flees twice."
   },
   {
    "type": "Breakout",
    "rules": "Start surrounded and reach the exit while the area closes."
   },
   {
    "type": "Infiltrate",
    "rules": "Avoid light cones. If you are seen, reinforcements come, but the mission goes on."
   },
   {
    "type": "Relay",
    "rules": "Connect power points in order and defend the line between them."
   },
   {
    "type": "Convoy",
    "rules": "Fight on or beside a moving vehicle that must not stop."
   },
   {
    "type": "Boss",
    "rules": "One boss fight with breakable parts."
   }
  ],
  "unlock_rule": "Each mission gives at most one unlock. Each new system is used in the next mission. Heroes arrive with their own gun, and the next gun unlock lets everybody use it.",
  "chapters": [
   {
    "n": 1,
    "title": "Station Nine",
    "map": "Crossroads",
    "map_needs_art": false,
    "plot": "Rook holds an empty fire station with one shotgun. Marshal Ivory gives him a district to win back and no reinforcements. Under a wrecked bus he finds Boulder, who has guarded a dead street for eleven days.",
    "new_rats": [
     "runner",
     "trooper",
     "shield"
    ],
    "missions": [
     {
      "name": "First Night",
      "type": "Hold",
      "goal": "Survive three waves outside the fire station."
     },
     {
      "name": "Empty Shelves",
      "type": "Salvage",
      "goal": "Bring four supply crates back to the station."
     },
     {
      "name": "Eleven Days",
      "type": "Rescue",
      "goal": "Reach Boulder before his wall breaks."
     },
     {
      "name": "The Butcher's Corner",
      "type": "Siege",
      "goal": "Take three barricades from the Shield rats."
     },
     {
      "name": "Water for the Station",
      "type": "Escort",
      "goal": "Push the water cart two blocks home."
     },
     {
      "name": "Wrecking Day",
      "type": "Boss",
      "goal": "Stop The Foreman before he reaches the station."
     }
    ],
    "boss": "foreman",
    "unlocks": [
     {
      "after_mission": 0,
      "kind": "building",
      "name": "Locker room",
      "why_now": "It is the one lit room of the station and stores what you bring back."
     },
     {
      "after_mission": 0,
      "kind": "hero",
      "name": "Rook",
      "why_now": "You start with one cat so the controls are the only thing to learn."
     },
     {
      "after_mission": 0,
      "kind": "gun",
      "name": "Shotgun",
      "why_now": "It is easy to aim and strong up close."
     },
     {
      "after_mission": 1,
      "kind": "backpack",
      "name": "Backpack, 4 slots",
      "why_now": "You have seen the first drops and now have somewhere to put them."
     },
     {
      "after_mission": 2,
      "kind": "armour_slot",
      "name": "Vest",
      "why_now": "One armour slot teaches wearing and comparing."
     },
     {
      "after_mission": 3,
      "kind": "hero",
      "name": "Boulder",
      "why_now": "A tough partner arrives when the groups become larger."
     },
     {
      "after_mission": 4,
      "kind": "gun",
      "name": "Rocket launcher",
      "why_now": "It answers the Shield rats you just fought."
     },
     {
      "after_mission": 5,
      "kind": "building",
      "name": "Workshop",
      "why_now": "You own enough materials to raise your first levels."
     },
     {
      "after_mission": 6,
      "kind": "element",
      "name": "Fire",
      "why_now": "The first boss gives the first core, so guns can now be fused."
     }
    ]
   },
   {
    "n": 2,
    "title": "Night Freight",
    "map": "Rail yard",
    "map_needs_art": false,
    "plot": "Trains without drivers run every night, full of rats and cable. Ash is alone in the signal tower and has counted every one. The numbers do not fit an army: most wagons carry nests and young.",
    "new_rats": [
     "bomber",
     "thief",
     "brute"
    ],
    "missions": [
     {
      "name": "Dead Timetable",
      "type": "Hold",
      "goal": "Survive four waves between passing trains."
     },
     {
      "name": "Loose Couplings",
      "type": "Sabotage",
      "goal": "Cut the couplings on four wagons."
     },
     {
      "name": "Signal Tower",
      "type": "Rescue",
      "goal": "Reach Ash before the tower burns down."
     },
     {
      "name": "Express",
      "type": "Convoy",
      "goal": "Ride the freight train to the yard and keep it moving."
     },
     {
      "name": "Lines Down",
      "type": "Relay",
      "goal": "Power the radio mast and guard the cable."
     },
     {
      "name": "Sticky Fingers",
      "type": "Hunt",
      "goal": "Catch the Pickpocket who took your supplies."
     },
     {
      "name": "End of the Line",
      "type": "Boss",
      "goal": "Defeat The Switchman on his own tracks."
     }
    ],
    "boss": "switchman",
    "unlocks": [
     {
      "after_mission": 0,
      "kind": "trap",
      "name": "Trap slot and Mousetrap mine",
      "why_now": "The station cellar is full of old mousetraps. Boulder adds the powder."
     },
     {
      "after_mission": 1,
      "kind": "system",
      "name": "Instincts",
      "why_now": "Longer missions need a choice after each wave."
     },
     {
      "after_mission": 2,
      "kind": "armour_slot",
      "name": "Boots",
      "why_now": "Trains make movement matter."
     },
     {
      "after_mission": 3,
      "kind": "hero",
      "name": "Ash",
      "why_now": "A fast attacker makes Fire spread quickly."
     },
     {
      "after_mission": 4,
      "kind": "gun",
      "name": "SMG",
      "why_now": "It shows how fire rate builds up an element."
     },
     {
      "after_mission": 5,
      "kind": "building",
      "name": "Radio room",
      "why_now": "You know the basics, so friends can join and bots take orders."
     },
     {
      "after_mission": 6,
      "kind": "backpack",
      "name": "Backpack, 6 slots",
      "why_now": "Pickpockets now make a full backpack a risk."
     },
     {
      "after_mission": 7,
      "kind": "building",
      "name": "Watchtower",
      "why_now": "Two bosses are beaten. Street Watch opens as the first endless mode."
     }
    ]
   },
   {
    "n": 3,
    "title": "What the Pipes Feed",
    "map": "Roundhouse",
    "map_needs_art": false,
    "plot": "The trains end in a locomotive shed that has become a nursery. Sable has been treating wounded cats and wounded rats there. She asks why nobody at command wants to hear what the rats say in their fever: the floor is gone.",
    "new_rats": [
     "spitter",
     "medic"
    ],
    "missions": [
     {
      "name": "Steam and Teeth",
      "type": "Hold",
      "goal": "Hold the turntable for five waves."
     },
     {
      "name": "Warm Eggs",
      "type": "Sabotage",
      "goal": "Shut four heating valves under the nest."
     },
     {
      "name": "Clean Water",
      "type": "Escort",
      "goal": "Bring the filter cart through the acid."
     },
     {
      "name": "No Lights",
      "type": "Infiltrate",
      "goal": "Reach the clinic without raising the alarm."
     },
     {
      "name": "House Call",
      "type": "Rescue",
      "goal": "Get Sable and two patients out."
     },
     {
      "name": "The Medicine Train",
      "type": "Salvage",
      "goal": "Collect six crates before the shed floods with gas."
     },
     {
      "name": "Shed Doors",
      "type": "Breakout",
      "goal": "Fight through the shed before the doors close."
     },
     {
      "name": "The Nursery",
      "type": "Boss",
      "goal": "Destroy the nest of the Brood Mother."
     }
    ],
    "boss": "brood",
    "unlocks": [
     {
      "after_mission": 1,
      "kind": "building",
      "name": "Training yard",
      "why_now": "You now have favourite cats, so their skill trees open."
     },
     {
      "after_mission": 2,
      "kind": "element",
      "name": "Storm",
      "why_now": "It jumps through the dense groups around the nest."
     },
     {
      "after_mission": 3,
      "kind": "armour_slot",
      "name": "Helmet",
      "why_now": "Acid from above gives the head slot a purpose."
     },
     {
      "after_mission": 4,
      "kind": "slot",
      "name": "Safe pocket, 2 slots",
      "why_now": "Street Watch loot is now worth protecting."
     },
     {
      "after_mission": 5,
      "kind": "hero",
      "name": "Sable",
      "why_now": "Longer fights need a medic."
     },
     {
      "after_mission": 6,
      "kind": "gun",
      "name": "Sprayer",
      "why_now": "Its cone suits the crowded shed."
     },
     {
      "after_mission": 7,
      "kind": "system",
      "name": "Ultimate",
      "why_now": "You know every basic action and can handle one strong one."
     },
     {
      "after_mission": 8,
      "kind": "element",
      "name": "Venom",
      "why_now": "The Brood Mother's gland becomes a core that stops healing."
     }
    ],
    "map_note": "Rail yard variant: indoor, night, steam. Uses existing drawings with new colours."
   },
   {
    "n": 4,
    "title": "Black Water",
    "map": "Harbour",
    "map_needs_art": false,
    "plot": "The rats are building ships. Flint, a harbour mechanic, was forced to weld for them and leaves a wrench in every engine. The cargo lists show food, blankets and no weapons. Ivory orders the ships sunk.",
    "new_rats": [
     "sparker",
     "glider"
    ],
    "missions": [
     {
      "name": "Low Tide",
      "type": "Siege",
      "goal": "Take the three piers."
     },
     {
      "name": "Wet Wires",
      "type": "Relay",
      "goal": "Bring power to the crane across the flooded dock."
     },
     {
      "name": "Welder's Mark",
      "type": "Rescue",
      "goal": "Free Flint from the dry dock."
     },
     {
      "name": "Iron Shopping",
      "type": "Salvage",
      "goal": "Collect engine parts under falling containers."
     },
     {
      "name": "Storm Watch",
      "type": "Hold",
      "goal": "Hold the harbour wall against Gliders for five waves."
     },
     {
      "name": "Manifest",
      "type": "Infiltrate",
      "goal": "Copy the cargo list from the harbour office."
     },
     {
      "name": "Four Legs",
      "type": "Boss",
      "goal": "Stop the Iron Colossus on the main pier."
     }
    ],
    "boss": "colossus",
    "unlocks": [
     {
      "after_mission": 1,
      "kind": "slot",
      "name": "Spell slot",
      "why_now": "You own three cores but can fuse only one. The second place opens, limited to your gun's element for one mission."
     },
     {
      "after_mission": 2,
      "kind": "building",
      "name": "Rift lab",
      "why_now": "Water and Storm show what mixing does. All cores now work in both places and reactions begin."
     },
     {
      "after_mission": 3,
      "kind": "hero",
      "name": "Flint",
      "why_now": "An engineer arrives where machines are the threat."
     },
     {
      "after_mission": 4,
      "kind": "gun",
      "name": "Twin pistols",
      "why_now": "Their critical hits are a new way to start reactions."
     },
     {
      "after_mission": 5,
      "kind": "slot",
      "name": "Gadget slot",
      "why_now": "Flint builds the first Field kit. Bots carry one too."
     },
     {
      "after_mission": 6,
      "kind": "backpack",
      "name": "Backpack, 8 slots",
      "why_now": "Cores, collars and gadgets now compete for space."
     },
     {
      "after_mission": 7,
      "kind": "element",
      "name": "Frost",
      "why_now": "The Colossus core cools instead of burning. Superconduct needs it."
     }
    ]
   },
   {
    "n": 5,
    "title": "Ward Eight",
    "map": "St. Agnes Hospital",
    "map_needs_art": true,
    "plot": "Tick, the Pickpocket from the yard, offers the squad a way into the hospital in exchange for his life. Vesper is already on the roof, hunting whoever killed the Eighth. They find the Eighth alive. Captain Morrow says rats did not break the squad. Ivory sent them below, they saw the Rift, and she sealed the tunnel behind them, with thousands of rats inside. That was the day the war began.",
    "new_rats": [
     "tunneler",
     "sniper"
    ],
    "missions": [
     {
      "name": "Visiting Hours",
      "type": "Hold",
      "goal": "Hold the ambulance yard for five waves."
     },
     {
      "name": "Broken Lift",
      "type": "Escort",
      "goal": "Move the generator cart to the east wing."
     },
     {
      "name": "Red Dot",
      "type": "Hunt",
      "goal": "Find the Sniper who is hunting Vesper."
     },
     {
      "name": "Glass Roof",
      "type": "Infiltrate",
      "goal": "Cross the roof garden below the searchlights."
     },
     {
      "name": "A Rat's Word",
      "type": "Convoy",
      "goal": "Trust Tick and drive the ambulance through the lines."
     },
     {
      "name": "Closed Files",
      "type": "Relay",
      "goal": "Restore power to the archive."
     },
     {
      "name": "Eight Beds",
      "type": "Boss",
      "goal": "Survive Captain Morrow until he listens."
     }
    ],
    "boss": "morrow",
    "unlocks": [
     {
      "after_mission": 1,
      "kind": "armour_slot",
      "name": "Gloves",
      "why_now": "The fourth and last armour slot completes the outfit."
     },
     {
      "after_mission": 2,
      "kind": "system",
      "name": "Set bonuses",
      "why_now": "All four slots are open, so matching pieces starts to matter."
     },
     {
      "after_mission": 3,
      "kind": "hero",
      "name": "Vesper",
      "why_now": "The last cat joins, and her sights show weak points."
     },
     {
      "after_mission": 4,
      "kind": "gun",
      "name": "Railgun",
      "why_now": "Long corridors are made for a piercing shot."
     },
     {
      "after_mission": 5,
      "kind": "building",
      "name": "Tick's stall",
      "why_now": "Tick joins the base and brings bounties and spare parts."
     },
     {
      "after_mission": 6,
      "kind": "system",
      "name": "Rarity upgrades",
      "why_now": "You have enough rift shards to raise an item for the first time."
     },
     {
      "after_mission": 7,
      "kind": "element",
      "name": "Light",
      "why_now": "Morrow's lamp becomes a core. The truth is out as well."
     }
    ],
    "twist": "The Marshal sealed the tunnels, abandoned the Eighth and caused the war. The rats are refugees."
   },
   {
    "n": 6,
    "title": "The Conductor's Score",
    "map": "Sewers",
    "map_needs_art": false,
    "plot": "Rook confronts Ivory. She does not deny it, and says the seal saved Harrow. Then she names one last target: The Conductor, whose pylons power the rat army. The squad hates the order and follows it. When he falls, the pylons go silent, and Tick starts to scream. They were not weapons. They held the Rift back.",
    "new_rats": [
     "flarerat"
    ],
    "missions": [
     {
      "name": "Downstream",
      "type": "Breakout",
      "goal": "Leave the canal before the water rises."
     },
     {
      "name": "Burning Air",
      "type": "Sabotage",
      "goal": "Vent four gas chambers without a spark."
     },
     {
      "name": "Old Friends",
      "type": "Rescue",
      "goal": "Bring two soldiers of the Eighth out of a collapsed tunnel."
     },
     {
      "name": "Metronome",
      "type": "Relay",
      "goal": "Cross the pylon hall in time with the lightning."
     },
     {
      "name": "Numbered",
      "type": "Salvage",
      "goal": "Collect ten ear tags from the old workers' hall."
     },
     {
      "name": "Dark Water",
      "type": "Hunt",
      "goal": "Find the Commander elite who guards the lower gate."
     },
     {
      "name": "Last Movement",
      "type": "Boss",
      "goal": "Defeat The Conductor."
     }
    ],
    "boss": "conductor",
    "unlocks": [
     {
      "after_mission": 1,
      "kind": "building",
      "name": "Collar wall",
      "why_now": "Six heroes and four sets are open. One rule-changing collar now tells them apart."
     },
     {
      "after_mission": 2,
      "kind": "building",
      "name": "Infirmary",
      "why_now": "The Eighth needs beds, and longer missions make healing upgrades useful."
     },
     {
      "after_mission": 3,
      "kind": "gun",
      "name": "Nailer",
      "why_now": "The old workers' tool pins rats where a reaction needs them."
     },
     {
      "after_mission": 4,
      "kind": "system",
      "name": "Weapon mods",
      "why_now": "Your first gun has reached level 3 by now."
     },
     {
      "after_mission": 5,
      "kind": "backpack",
      "name": "Backpack, 10 slots",
      "why_now": "Mods are small, but there are many of them."
     },
     {
      "after_mission": 6,
      "kind": "system",
      "name": "Contracts",
      "why_now": "Tick can now offer rules with a price for finished missions."
     },
     {
      "after_mission": 7,
      "kind": "element",
      "name": "Gravity",
      "why_now": "The dying pylon leaves the last core. It is a piece of the Rift."
     }
    ],
    "twist": "The squad itself has just broken the last barrier."
   },
   {
    "n": 7,
    "title": "Sinking Streets",
    "map": "Flooded Crossroads",
    "map_needs_art": false,
    "plot": "The Rift opens under the first district. Streets drop, water rises, and rats and cats run in the same direction. The Foreman and The Switchman stand in the way because they are covering their own families. The squad stops fighting for the city and starts fighting for time.",
    "new_rats": [
     "netter",
     "wheelrat"
    ],
    "missions": [
     {
      "name": "Home Is Gone",
      "type": "Breakout",
      "goal": "Leave the fire station before the street sinks."
     },
     {
      "name": "Both Sides",
      "type": "Escort",
      "goal": "Lead a cart of cats and rats to high ground."
     },
     {
      "name": "Loose Ground",
      "type": "Hold",
      "goal": "Hold five waves on ground that breaks away."
     },
     {
      "name": "Every Boat",
      "type": "Salvage",
      "goal": "Collect hulls for the evacuation."
     },
     {
      "name": "Rolling Drums",
      "type": "Siege",
      "goal": "Take the hill from the wheel crews."
     },
     {
      "name": "One Road Out",
      "type": "Convoy",
      "goal": "Bring the last bus across the bridge."
     },
     {
      "name": "Family Men",
      "type": "Boss",
      "goal": "Stop The Foreman and The Switchman together without killing them."
     }
    ],
    "boss": "foreman_switchman",
    "unlocks": [
     {
      "after_mission": 1,
      "kind": "gun",
      "name": "Harpoon",
      "why_now": "Flint builds it to pull people out of the water. It pulls rats too."
     },
     {
      "after_mission": 2,
      "kind": "system",
      "name": "Crossed sets",
      "why_now": "You own parts of several sets. Two and two now has its own bonus."
     },
     {
      "after_mission": 4,
      "kind": "backpack",
      "name": "Backpack, 12 slots",
      "why_now": "The final size, just before the largest missions."
     },
     {
      "after_mission": 3,
      "kind": "trap",
      "name": "Sticky charge",
      "why_now": "Loose ground needs a charge that holds on."
     },
     {
      "after_mission": 5,
      "kind": "system",
      "name": "Evolved weapons",
      "why_now": "A gun can be level 10 now, and you hold several boss parts."
     },
     {
      "after_mission": 7,
      "kind": "gun",
      "name": "Siren",
      "why_now": "The Foreman gives you his works siren to warn both sides."
     }
    ],
    "map_note": "Crossroads variant with water, cracks and tilted streets. Uses existing drawings.",
    "boss_note": "Endless and later chapters treat this pair as one fight. No new drawing."
   },
   {
    "n": 8,
    "title": "White Tower",
    "map": "Command Tower",
    "map_needs_art": true,
    "plot": "Ivory plans to drop the tower and the whole district into the Rift to close it, with everyone still on the evacuation road. She has put control collars on captured rats and uses them as guards. Morrow takes the front gate so the Ninth can reach her. She fights for the right reason in the worst way.",
    "new_rats": [
     "sapper"
    ],
    "missions": [
     {
      "name": "Chain of Command",
      "type": "Siege",
      "goal": "Take the outer gate with Captain Morrow."
     },
     {
      "name": "Off the Leash",
      "type": "Sabotage",
      "goal": "Break five control collar masts."
     },
     {
      "name": "Quiet Floor",
      "type": "Infiltrate",
      "goal": "Reach the map room past the tower guards."
     },
     {
      "name": "Countdown",
      "type": "Relay",
      "goal": "Cut power to the charges in the right order."
     },
     {
      "name": "The Marshal's Hand",
      "type": "Hunt",
      "goal": "Take the firing key from Ivory's best guard."
     },
     {
      "name": "Forty Floors",
      "type": "Convoy",
      "goal": "Defend the lift all the way up."
     },
     {
      "name": "Resignation",
      "type": "Boss",
      "goal": "Bring down Marshal Ivory and her White Colossus."
     }
    ],
    "boss": "ivory",
    "unlocks": [
     {
      "after_mission": 2,
      "kind": "system",
      "name": "Saved loadouts",
      "why_now": "You own enough gear to switch between complete builds."
     },
     {
      "after_mission": 4,
      "kind": "system",
      "name": "Daily and weekly orders",
      "why_now": "The tower radio now sends new orders each day."
     },
     {
      "after_mission": 7,
      "kind": "system",
      "name": "Relic crafting",
      "why_now": "Ivory's seal opens the armoury, where boss parts become Relic gear."
     },
     {
      "after_mission": 1,
      "kind": "trap",
      "name": "Cage trap",
      "why_now": "The Tagged are more use alive."
     }
    ]
   },
   {
    "n": 9,
    "title": "The Crown",
    "map": "Rat citadel",
    "map_needs_art": false,
    "plot": "The Rat King was never a ruler. He is what became of the volunteers who joined themselves to the control ring to hold the Rift shut. After twelve years they no longer know who they are, and they are losing. The squad must free them and take their place.",
    "new_rats": [],
    "missions": [
     {
      "name": "White Flag",
      "type": "Escort",
      "goal": "Walk Tick to the citadel gate under fire."
     },
     {
      "name": "Their Own Traps",
      "type": "Siege",
      "goal": "Take the lower walls by turning the traps around."
     },
     {
      "name": "The Quiet Choir",
      "type": "Infiltrate",
      "goal": "Pass the sleeping halls without waking the choir."
     },
     {
      "name": "Second Spine",
      "type": "Relay",
      "goal": "Rebuild three pylons with Wick's notes."
     },
     {
      "name": "Everyone Up",
      "type": "Rescue",
      "goal": "Bring the last families out of the lower nests."
     },
     {
      "name": "What the Rift Remembers",
      "type": "Hold",
      "goal": "Hold six waves of echoes."
     },
     {
      "name": "Eight and Nine",
      "type": "Breakout",
      "goal": "Fight to the crown room beside the Eighth Squad."
     },
     {
      "name": "The Crown",
      "type": "Boss",
      "goal": "Free the Rat King from the control ring."
     }
    ],
    "boss": "king",
    "unlocks": [
     {
      "after_mission": 2,
      "kind": "system",
      "name": "Mutators",
      "why_now": "You know all rules, so you may now bend them in Street Watch."
     },
     {
      "after_mission": 5,
      "kind": "system",
      "name": "Hard missions",
      "why_now": "Finished chapters return with a second goal and better drops."
     },
     {
      "after_mission": 8,
      "kind": "system",
      "name": "The Long Watch",
      "why_now": "The Rift can no longer be shut, only held. The full endless mode begins."
     }
    ]
   }
  ],
  "ending": "The ring breaks and the King falls apart into forty confused, living rats. The rebuilt pylons hold, but only while somebody defends them. Every night the Rift sends echoes of all it has swallowed: rats, machines, bosses, even earlier versions of the squad. Cats and rats share Harrow by day. At dusk the Ninth goes down to the edge. That is the Long Watch.",
  "other_unlocks": [
   {
    "kind": "set",
    "id": "runner",
    "found": "Chapter 2 drops"
   },
   {
    "kind": "set",
    "id": "bulwark",
    "found": "Chapter 1 drops"
   },
   {
    "kind": "set",
    "id": "storm",
    "found": "Chapter 4 drops"
   },
   {
    "kind": "set",
    "id": "plague",
    "found": "Chapter 3 drops"
   },
   {
    "kind": "set",
    "id": "night",
    "found": "Chapter 5 drops"
   },
   {
    "kind": "gadget",
    "id": "medkit",
    "found": "Chapter 4, with the gadget slot"
   },
   {
    "kind": "gadget",
    "id": "turret",
    "found": "Flint, hero level 3"
   },
   {
    "kind": "gadget",
    "id": "decoy",
    "found": "Tick's stall, level 1"
   },
   {
    "kind": "gadget",
    "id": "mine",
    "found": "Bounty Aunt Fuse"
   },
   {
    "kind": "gadget",
    "id": "drone",
    "found": "Chapter 6, first clear"
   },
   {
    "kind": "gadget",
    "id": "barrier",
    "found": "Chapter 7, first clear"
   },
   {
    "kind": "gadget",
    "id": "bell",
    "found": "Later update"
   },
   {
    "kind": "gadget",
    "id": "hook",
    "found": "Later update"
   },
   {
    "kind": "gadget",
    "id": "lamp",
    "found": "Later update"
   },
   {
    "kind": "collar",
    "id": "ninth",
    "found": "Chapter 6, with the Collar wall"
   },
   {
    "kind": "collar",
    "id": "bell",
    "found": "Street Watch, wave 10"
   },
   {
    "kind": "collar",
    "id": "magnet",
    "found": "Tick's stall, level 2"
   },
   {
    "kind": "collar",
    "id": "blood",
    "found": "Hard chapter 3"
   },
   {
    "kind": "collar",
    "id": "twin",
    "found": "Contract Strangers"
   },
   {
    "kind": "collar",
    "id": "gold",
    "found": "Bounty Patch"
   },
   {
    "kind": "collar",
    "id": "clock",
    "found": "Later update"
   },
   {
    "kind": "collar",
    "id": "echo",
    "found": "Later update"
   },
   {
    "kind": "collar",
    "id": "chain",
    "found": "Later update"
   },
   {
    "kind": "collar",
    "id": "oath",
    "found": "Later update"
   }
  ],
  "mod_unlocks": "The first three mods come with the Weapon mods system in chapter 6. All others drop from Commander elites, contracts and bounties."
 },
 "endless": {
  "name": "The Long Watch",
  "unlock": "Street Watch opens after chapter 2: one district, 15 waves, three bosses. Each finished chapter adds its district. The Long Watch, without a last wave, opens after chapter 9.",
  "structure": [
   "A section is five waves: four normal waves and one boss, about six to seven minutes.",
   "After each normal wave you pick one of three Instincts. One wave in each section contains an event.",
   "After each boss the squad reaches a camp. Repair, use the squad crate, and send up to two items home.",
   "Each player then leaves with everything or stays. A bot replaces a player who leaves.",
   "Those who stay choose between two streets. Each shows its district, regiment, mutator and reward before you decide.",
   "Waves 1 to 25 follow the five old districts in order. After that, any district can come up, including The Mouth.",
   "Once you have beaten a boss wave, you may start ten waves before it with a crate of matching Instincts. Skipped waves give no loot."
  ],
  "scaling": [
   "Rats gain 8% health per wave up to wave 30, then 4%.",
   "Rat damage rises 3% per wave and stops rising at wave 40, so one hit never ends a healthy cat.",
   "The number of living rats stays capped. Later waves replace simple rats with specialists and elites.",
   "Elites carry one trait from wave 6, two from wave 20 and three from wave 40.",
   "From wave 30, one mutator stays active for good every ten waves.",
   "Each extra player adds 60% to total rat health, not to their number.",
   "Drops improve by one rarity step at waves 10, 20 and 35."
  ],
  "events": [
   {
    "name": "Cable Fire",
    "effect": "A burning cable crosses the street. Both sides can be lured into it."
   },
   {
    "name": "Last Train",
    "effect": "A train passes every 20 seconds. Its open wagon holds a crate for whoever jumps on."
   },
   {
    "name": "Tick's Tip",
    "effect": "Tick marks one rat with a full bag. It leaves in 40 seconds."
   },
   {
    "name": "Lost Patrol",
    "effect": "An echo of the Eighth Squad fights beside you for one wave."
   },
   {
    "name": "Power Cut",
    "effect": "All lamps go out. Muzzle flashes and Light are the only way to see far."
   },
   {
    "name": "Broken Main",
    "effect": "The street floods. Storm reaches further, fire pools go out."
   },
   {
    "name": "Nest Below",
    "effect": "Three holes open. Close them with an explosion or fight extra Runners."
   },
   {
    "name": "Wage Day",
    "effect": "Rats drop double scrap, but Pickpockets come in pairs."
   },
   {
    "name": "Truce Bell",
    "effect": "No shots for ten seconds. Whoever fires first draws all elites."
   },
   {
    "name": "Falling Crane",
    "effect": "A container falls every few seconds on the marked spot. Armour under it cracks."
   },
   {
    "name": "Doctor's Round",
    "effect": "Four Field medics share one heal beam. Break it to get a full squad heal."
   },
   {
    "name": "Borrowed Time",
    "effect": "The Rift slows everything except dashes for one wave."
   },
   {
    "name": "Ear to the Ground",
    "effect": "Tunnelers attack only the cat that moves most."
   },
   {
    "name": "The Collector",
    "effect": "One elite picks up all loot on the ground. Kill it and everything returns improved."
   }
  ],
  "mutators": [
   {
    "name": "Thin Air",
    "effect": "Dash recharges 40% slower",
    "reward": "+20% materials"
   },
   {
    "name": "Old Grudges",
    "effect": "Rats killed twice in this run return as elites",
    "reward": "+1 rift shard per section"
   },
   {
    "name": "Glass Whiskers",
    "effect": "Cats and rats both deal 40% more damage",
    "reward": "+25% materials"
   },
   {
    "name": "Quiet Guns",
    "effect": "Guns deal 30% less, spells 40% more",
    "reward": "Better core drops"
   },
   {
    "name": "Empty Hands",
    "effect": "No gadgets",
    "reward": "+1 item at each camp"
   },
   {
    "name": "Rust Rain",
    "effect": "Armour protects 25% less",
    "reward": "+30% Plate shards and Brute sinew"
   },
   {
    "name": "Locked Streets",
    "effect": "No street can be opened with scrap",
    "reward": "Double scrap at the section's end"
   },
   {
    "name": "Short Fuse",
    "effect": "Every fifth rat explodes when it dies",
    "reward": "+30% Gunpowder"
   },
   {
    "name": "Two Shadows",
    "effect": "Each boss brings a weaker copy",
    "reward": "One extra boss part"
   },
   {
    "name": "Cold Paws",
    "effect": "Standing still for three seconds freezes you",
    "reward": "+1 Instinct choice after the boss"
   },
   {
    "name": "Bad Medicine",
    "effect": "Healing is 50% weaker",
    "reward": "Guaranteed Rare armour"
   },
   {
    "name": "Long Night",
    "effect": "You see only half as far",
    "reward": "+40% Sniper lenses and Micro rotors"
   },
   {
    "name": "Heavy Bags",
    "effect": "Each full backpack slot costs 1% speed",
    "reward": "One extra item sent home at the camp"
   },
   {
    "name": "Same Again",
    "effect": "Only one regiment appears, at double strength",
    "reward": "Regiment badge for the collection"
   },
   {
    "name": "Single Element",
    "effect": "Only your gun core works, your spell is silent",
    "reward": "Your next evolved weapon needs one level less in this run"
   },
   {
    "name": "Stolen Orders",
    "effect": "Rats fire your last spell back at you once per wave",
    "reward": "+30 ear tags"
   },
   {
    "name": "No Second Chance",
    "effect": "Fallen cats return only at the camp",
    "reward": "Drops one rarity better"
   },
   {
    "name": "Hungry Rift",
    "effect": "The arena shrinks slowly during each wave",
    "reward": "+2 rift shards per section"
   }
  ],
  "milestones": [
   {
    "wave": 5,
    "reward": "First camp crate and 20 ear tags"
   },
   {
    "wave": 10,
    "reward": "Pattern for one crossed set you have not found"
   },
   {
    "wave": 15,
    "reward": "Watch lantern for the base, lights up with each new record"
   },
   {
    "wave": 20,
    "reward": "Choice of one Epic collar"
   },
   {
    "wave": 25,
    "reward": "Broken Crown, if you do not own one yet"
   },
   {
    "wave": 30,
    "reward": "Permanent fourth Instinct choice at the first pick"
   },
   {
    "wave": 35,
    "reward": "Set pattern: Riftwalker"
   },
   {
    "wave": 40,
    "reward": "Echo colours for the heroes used"
   },
   {
    "wave": 50,
    "reward": "The Hollow Squad appears. First win gives the ninth-life badge"
   },
   {
    "wave": 60,
    "reward": "Second extra benefit reroll per week"
   },
   {
    "wave": 75,
    "reward": "Name on the wall of the fire station"
   },
   {
    "wave": 100,
    "reward": "Title: Keeper of Harrow"
   }
  ],
  "boss_rules": [
   "The first five sections use the bosses in story order. Later sections draw from every boss you have met.",
   "From wave 30 a boss borrows one part from another, for example a Foreman with the Conductor's batons.",
   "From wave 55 two bosses come together, but share one health bar and never attack at the same moment.",
   "Breaking all parts before the kill gives a second boss part.",
   "Every fiftieth wave is The Hollow Squad: echoes using your own guns, cores and collars.",
   "The same boss never appears in two sections in a row."
  ],
  "leaderboard": "Three separate lists: solo, squad and Weekly Watch, which gives everybody the same district order, mutators and gear. Friends first, then all players. Only runs from wave 1 count, and the server checks times and damage.",
  "rewards_loop": "Endless gives materials, rift shards, boss parts and ear tags. Materials raise slots, shards raise rarity, boss parts make Relic gear and evolved weapons, ear tags reroll extra benefits. Better gear opens harder streets, and harder streets drop the parts for the next build.",
  "why_return": [
   "The street choice makes every run a different plan.",
   "Weekly Watch is fair for new and old players because the gear is fixed.",
   "Sending items home gives each section a result, even if the run ends badly.",
   "Hero skill resets are free, so a new find is a reason to try a new cat.",
   "The bestiary, echo colours and records fill up at your own speed. Nothing expires."
  ]
 },
 "base": [
  {
   "name": "Locker room",
   "does": "Stores gear and shows your squad.",
   "opens": "From the start",
   "levels": [
    "40 storage places",
    "70 places and item filters",
    "110 places and saved loadouts"
   ]
  },
  {
   "name": "Workshop",
   "does": "Raises slot and gun levels, salvages gear, fits mods.",
   "opens": "Chapter 1",
   "levels": [
    "Levels up to 3",
    "Levels up to 6 and salvage returns more",
    "Levels up to 9 and mods",
    "Level 10 and evolved weapons"
   ]
  },
  {
   "name": "Radio room",
   "does": "Connects co-op and gives orders to bots.",
   "opens": "Chapter 2",
   "levels": [
    "Room code for two players, order: stay close",
    "Four players, orders: hold and collect",
    "Bots use their gadget and combine elements with you",
    "Choose the bots' complete loadout"
   ]
  },
  {
   "name": "Watchtower",
   "does": "Starts endless modes and shows records.",
   "opens": "Chapter 2",
   "levels": [
    "Street Watch",
    "Regiments are shown before the start",
    "Mutators",
    "The Long Watch and Weekly Watch"
   ]
  },
  {
   "name": "Training yard",
   "does": "Holds skill trees and a firing range.",
   "opens": "Chapter 3",
   "levels": [
    "First two skills of each branch",
    "Third skill and free resets",
    "Fourth skill",
    "Test bosses you have already beaten"
   ]
  },
  {
   "name": "Rift lab",
   "does": "Holds cores, spell forms and rarity upgrades.",
   "opens": "Chapter 4",
   "levels": [
    "Jar spells and the reaction notebook",
    "Ring spells and Rare gear",
    "Line spells and Epic gear",
    "Relic gear and rerolls"
   ]
  },
  {
   "name": "Tick's stall",
   "does": "Offers bounties and swaps for ear tags.",
   "opens": "Chapter 5",
   "levels": [
    "Three bounties a day",
    "Swap three materials for one you need",
    "Contracts",
    "One chosen mod, collar or gadget pattern each week"
   ]
  },
  {
   "name": "Collar wall",
   "does": "Keeps collars and the squad's memories.",
   "opens": "Chapter 6",
   "levels": [
    "Choose one collar",
    "A collar gains one rank after 100 waves",
    "Shows the hero stories"
   ]
  },
  {
   "name": "Infirmary",
   "does": "Prepares the squad for the next run.",
   "opens": "Chapter 6",
   "levels": [
    "Start with 10% more health",
    "The first revive is twice as fast",
    "Start each run with a Field kit in the squad crate"
   ]
  }
 ],
 "hero_growth": {
  "rook": {
   "story": "Rook left the Eighth behind on an order, and only learns in the hospital that the order was a lie.",
   "branches": [
    {
     "branch": "Point Blank",
     "skills": [
      {
       "name": "Foot in the Door",
       "effect": "Rats hit at close range cannot attack for half a second."
      },
      {
       "name": "Both Barrels",
       "effect": "The first shot after a reload fires twice."
      },
      {
       "name": "Clear the Room",
       "effect": "A kill at close range pushes the next rat away."
      },
      {
       "name": "No Way Past",
       "effect": "Every tenth close kill makes the next shot hit all around you."
      }
     ]
    },
    {
     "branch": "Command",
     "skills": [
      {
       "name": "On Me",
       "effect": "Cats close to you reload 15% faster."
      },
      {
       "name": "Call the Target",
       "effect": "Holding the gun button on a rat makes bots attack it."
      },
      {
       "name": "Pick Them Up",
       "effect": "You revive others 40% faster and may move while doing it."
      },
      {
       "name": "Longer Line",
       "effect": "Hold the Line lasts one second longer per fallen squad member."
      }
     ]
    },
    {
     "branch": "Scavenger's Eye",
     "skills": [
      {
       "name": "Loose Change",
       "effect": "Elites drop twice the scrap."
      },
      {
       "name": "Known Streets",
       "effect": "The first street in each section costs half."
      },
      {
       "name": "Spare Shells",
       "effect": "Picking up scrap refills one shell."
      },
      {
       "name": "Last Station",
       "effect": "Below 30% health, scrap heals you a little."
      }
     ]
    }
   ]
  },
  "ash": {
   "story": "Ash records every shot to find out which one failed to save her brother.",
   "branches": [
    {
     "branch": "Tempo",
     "skills": [
      {
       "name": "Warm Barrel",
       "effect": "Fire rate rises the longer you hold the trigger."
      },
      {
       "name": "Running Load",
       "effect": "Dashing reloads a third of the magazine."
      },
      {
       "name": "No Pause",
       "effect": "Rats killed during a reload finish it."
      },
      {
       "name": "Redline",
       "effect": "Overclock lasts longer with every ten kills."
      }
     ]
    },
    {
     "branch": "Chemistry",
     "skills": [
      {
       "name": "Second Opinion",
       "effect": "Your reactions last one second longer."
      },
      {
       "name": "Quick Mix",
       "effect": "Your spell recharges 10% with each reaction."
      },
      {
       "name": "Clean Notes",
       "effect": "The second different reaction on a group deals 30% more."
      },
      {
       "name": "Full Table",
       "effect": "Three different reactions in ten seconds make your next spell free."
      }
     ]
    },
    {
     "branch": "Signals",
     "skills": [
      {
       "name": "Open Channel",
       "effect": "You see the health of rats behind walls."
      },
      {
       "name": "Cross Talk",
       "effect": "Elements you apply count longer for the squad."
      },
      {
       "name": "Crowd Count",
       "effect": "Damage rises with the number of rats close to you."
      },
      {
       "name": "Signal Lost",
       "effect": "Below 20% health, Shocked rats lose sight of you."
      }
     ]
    }
   ]
  },
  "boulder": {
   "story": "Boulder was a baker who defended his street alone because nobody told him that everyone had left.",
   "branches": [
    {
     "branch": "Wall",
     "skills": [
      {
       "name": "Deep Roots",
       "effect": "Your standing shield builds twice as fast behind cover."
      },
      {
       "name": "Shared Cover",
       "effect": "Cats behind you take 15% less damage."
      },
      {
       "name": "Brick by Brick",
       "effect": "Blocked hits slowly repair the shield."
      },
      {
       "name": "House of Stone",
       "effect": "Bunker has a gap that only cats can shoot through."
      }
     ]
    },
    {
     "branch": "Payload",
     "skills": [
      {
       "name": "Wide Load",
       "effect": "Explosions are 15% larger."
      },
      {
       "name": "Second Crater",
       "effect": "Every third rocket leaves a crater that slows rats."
      },
      {
       "name": "Shaped Charge",
       "effect": "Armour breaks at half the usual damage."
      },
      {
       "name": "Moving Day",
       "effect": "Rats thrown against walls take the blast again."
      }
     ]
    },
    {
     "branch": "Presence",
     "skills": [
      {
       "name": "Loud Voice",
       "effect": "Rats close to you prefer you as a target."
      },
      {
       "name": "Bread First",
       "effect": "Healing you receive is 20% stronger."
      },
      {
       "name": "Heavy Steps",
       "effect": "Walking pushes Runners aside."
      },
      {
       "name": "Not Today",
       "effect": "Once per section you stay standing with one health."
      }
     ]
    }
   ]
  },
  "vesper": {
   "story": "Vesper hunts the killer of the Eighth, and has to put the rifle down when she finds them alive.",
   "branches": [
    {
     "branch": "Long Shot",
     "skills": [
      {
       "name": "Steady Breath",
       "effect": "Standing still for one second adds 20% to the next shot."
      },
      {
       "name": "Through and Through",
       "effect": "Damage rises with each rat you pierce."
      },
      {
       "name": "Cold Barrel",
       "effect": "The first shot at a full-health elite always finds a weak point."
      },
      {
       "name": "One Line",
       "effect": "Piercing five rats reloads the gun."
      }
     ]
    },
    {
     "branch": "Hunter",
     "skills": [
      {
       "name": "Reading Tracks",
       "effect": "Elites appear at the edge of the screen before they arrive."
      },
      {
       "name": "Named Bullet",
       "effect": "Your last target takes 10% more damage until it dies."
      },
      {
       "name": "Trophy",
       "effect": "An elite kill gives critical chance until the next camp."
      },
      {
       "name": "Patience",
       "effect": "Dead Silence ends early and returns half its charge if you do not fire."
      }
     ]
    },
    {
     "branch": "Rooftops",
     "skills": [
      {
       "name": "Soft Landing",
       "effect": "After a dash, rats lose you for one second."
      },
      {
       "name": "High Ground",
       "effect": "Standing on crates or cars adds range."
      },
      {
       "name": "Zip Line",
       "effect": "Dash twice as far towards cover."
      },
      {
       "name": "Gone",
       "effect": "Killing the rat closest to you resets the dash."
      }
     ]
    }
   ]
  },
  "sable": {
   "story": "Sable treated rats and cats in the same room, and was struck from the list of doctors for it.",
   "branches": [
    {
     "branch": "Field Medicine",
     "skills": [
      {
       "name": "Clean Hands",
       "effect": "Healing a cat protects it from elements for two seconds."
      },
      {
       "name": "Triage",
       "effect": "Healing is twice as strong on cats below 30%."
      },
      {
       "name": "Walking Ward",
       "effect": "Dashing through a cat heals it."
      },
      {
       "name": "Ninth Pulse",
       "effect": "Second Wind also refills everybody's magazine."
      }
     ]
    },
    {
     "branch": "Bad Doses",
     "skills": [
      {
       "name": "Overdose",
       "effect": "Rats with ten stacks of poison stop moving."
      },
      {
       "name": "Side Effects",
       "effect": "Poisoned rats deal 15% less damage."
      },
      {
       "name": "Sample",
       "effect": "Killing a poisoned medic gives a Stim vial."
      },
      {
       "name": "Shared Needle",
       "effect": "Your poison also counts as the squad's element for reactions."
      }
     ]
    },
    {
     "branch": "House Rules",
     "skills": [
      {
       "name": "Do No Harm",
       "effect": "The longer you avoid damage, the stronger you heal."
      },
      {
       "name": "Waiting Room",
       "effect": "Your ground effects slow rats at the edge."
      },
      {
       "name": "Night Shift",
       "effect": "You heal slowly between waves."
      },
      {
       "name": "Last Patient",
       "effect": "The last standing cat gets 40% protection while you are down."
      }
     ]
    }
   ]
  },
  "flint": {
   "story": "Flint put a flaw into every ship he was forced to weld, and hopes that no family was on board.",
   "branches": [
    {
     "branch": "Machines",
     "skills": [
      {
       "name": "Spare Parts",
       "effect": "Gadgets recharge 15% faster."
      },
      {
       "name": "Better Wiring",
       "effect": "Turrets use your gun core at full strength."
      },
      {
       "name": "Walkabout",
       "effect": "Gadgets can be picked up and placed again."
      },
      {
       "name": "Assembly Line",
       "effect": "Every third gadget comes out as two."
      }
     ]
    },
    {
     "branch": "Sabotage",
     "skills": [
      {
       "name": "Loose Screw",
       "effect": "Machines take 25% more damage from you."
      },
      {
       "name": "Wrong Fuse",
       "effect": "Shocked machines fire at rats for two seconds."
      },
      {
       "name": "Hollow Hull",
       "effect": "Broken boss parts explode."
      },
      {
       "name": "Company Property",
       "effect": "Broken barricades become your cover."
      }
     ]
    },
    {
     "branch": "Scrap Heap",
     "skills": [
      {
       "name": "Magnet Paw",
       "effect": "You collect scrap from further away."
      },
      {
       "name": "Quick Patch",
       "effect": "Fifty collected scrap repairs your shield."
      },
      {
       "name": "Two Guns, One Plan",
       "effect": "Swapping gadgets makes the next six pistol shots critical."
      },
      {
       "name": "Big Finish",
       "effect": "Scrapstorm turrets explode at the end."
      }
     ]
    }
   ]
  }
 },
 "side_content": {
  "bounties": {
   "rule": "Three open per day. A target appears during normal play and stays until you find it.",
   "list": [
    {
     "name": "Patch",
     "target": "Pickpocket who sells stolen helmets",
     "reward": "Tick's half price for one day"
    },
    {
     "name": "Old Marta",
     "target": "Brute who carries a street lamp",
     "reward": "Brute sinew"
    },
    {
     "name": "The Accountant",
     "target": "Trooper who always counts his shots",
     "reward": "Gunpowder"
    },
    {
     "name": "Three-Tail",
     "target": "Splitting elite, all parts must die together",
     "reward": "Rift shard"
    },
    {
     "name": "Sister Drip",
     "target": "Spitter with a clean apron",
     "reward": "Acid gland"
    },
    {
     "name": "Two-Stop",
     "target": "Runner no one has caught in the rail yard",
     "reward": "Tail leather"
    },
    {
     "name": "Lantern Joe",
     "target": "Sniper who shoots only at light",
     "reward": "Sniper lens"
    },
    {
     "name": "The Twins of Pier 4",
     "target": "Tethered Sparkers",
     "reward": "Copper coil"
    },
    {
     "name": "Doorman",
     "target": "Shield rat who guards one single door",
     "reward": "Plate shard"
    },
    {
     "name": "Aunt Fuse",
     "target": "Bomber who walks slowly",
     "reward": "Gadget pattern"
    },
    {
     "name": "Low Tide Lenny",
     "target": "Tunneler in the harbour mud",
     "reward": "Digging claw"
    },
    {
     "name": "Captain Kite",
     "target": "Glider who drops leaflets, then grenades",
     "reward": "Micro rotor"
    },
    {
     "name": "Mister Quiet",
     "target": "Field medic with a stolen siren",
     "reward": "Stim vial"
    },
    {
     "name": "The Understudy",
     "target": "Commander who copies The Conductor",
     "reward": "Mod pattern"
    },
    {
     "name": "Number One",
     "target": "The first rat ever tagged, now an echo",
     "reward": "Collar rank"
    }
   ]
  },
  "contracts": {
   "rule": "Optional rules for finished missions. You choose the price and the reward grows with it.",
   "list": [
    {
     "name": "Travel Light",
     "rule": "Backpack limited to four slots",
     "reward": "+30% materials"
    },
    {
     "name": "One Life Left",
     "rule": "The squad has one life",
     "reward": "Rift shard"
    },
    {
     "name": "Old Tools",
     "rule": "Guns count as level 1",
     "reward": "Mod pattern"
    },
    {
     "name": "No Medicine",
     "rule": "No healing",
     "reward": "Stim vials and ear tags"
    },
    {
     "name": "Beat the Whistle",
     "rule": "Finish in half the usual time",
     "reward": "Rare item of your choice of slot"
    },
    {
     "name": "Quiet Paws",
     "rule": "At most one alarm",
     "reward": "Nightstalker piece"
    },
    {
     "name": "Clean Streets",
     "rule": "Leave no drop on the ground",
     "reward": "+50% common materials"
    },
    {
     "name": "Leave Them Standing",
     "rule": "Spare every rat that flees",
     "reward": "Tagged piece"
    },
    {
     "name": "Same Colours",
     "rule": "All cats wear the same set",
     "reward": "Piece of that set"
    },
    {
     "name": "Strangers",
     "rule": "Each cat uses another element",
     "reward": "Core of your choice"
    }
   ]
  },
  "daily": {
   "rule": "Three orders a day. Unfinished orders wait for up to a week, so a missed day costs nothing.",
   "examples": [
    "Cause ten reactions you have not used today",
    "Break two boss parts with a gadget",
    "Finish one mission with the hero you play least",
    "Hunt one bounty",
    "Salvage five items in endless camps"
   ]
  },
  "weekly": {
   "rule": "Weekly Watch: the same streets, gear and mutators for everybody. Best of unlimited tries counts.",
   "weeks": [
    {
     "name": "Thin Ice",
     "rule": "Everybody plays Frost, floors are slippery"
    },
    {
     "name": "Payday",
     "rule": "Scrap is the only way to deal more damage"
    },
    {
     "name": "Six of One",
     "rule": "Each wave is a single rat type"
    },
    {
     "name": "Borrowed Guns",
     "rule": "Your gun changes after every wave"
    },
    {
     "name": "Closed Doors",
     "rule": "One street, no new areas"
    },
    {
     "name": "Bosses Only",
     "rule": "Five bosses, no normal waves"
    },
    {
     "name": "Lights Out",
     "rule": "Only elements light the map"
    },
    {
     "name": "Two by Two",
     "rule": "All elites are tethered"
    }
   ]
  },
  "collections": [
   {
    "name": "Ear tags of the First Hundred",
    "goal": "Hidden numbered tags in all districts",
    "reward": "Tagged colours"
   },
   {
    "name": "Letters from the Eighth",
    "goal": "Nine letters about the days below",
    "reward": "Eighth Squad coat colours"
   },
   {
    "name": "Deepworks blueprints",
    "goal": "Twelve sheets that explain the plant",
    "reward": "A room decoration that moves"
   },
   {
    "name": "Station wall photos",
    "goal": "One photo per hero story step",
    "reward": "Hero portrait frames"
   },
   {
    "name": "Fusion notebook",
    "goal": "Use each gun with each element",
    "reward": "Core colours"
   },
   {
    "name": "Reaction chart",
    "goal": "Cause every reaction",
    "reward": "Spell colours"
   },
   {
    "name": "Regiment badges",
    "goal": "Defeat each regiment with a full mutator",
    "reward": "Badge shelf"
   },
   {
    "name": "Street names",
    "goal": "Find the sign in every map",
    "reward": "Weekly map choice"
   }
  ],
  "bestiary": {
   "rule": "Each rat and boss has four pages. A page helps you in the fight and never adds raw damage.",
   "pages": [
    [
     "1 kill",
     "Drawing, drop and habits"
    ],
    [
     "50 kills or 1 boss win",
     "Counter is shown on screen"
    ],
    [
     "250 kills or 5 boss wins",
     "Drop can be chosen as a daily target"
    ],
    [
     "Defeat it in each regiment",
     "Its story and a colour for the base"
    ]
   ]
  },
  "achievements": [
   {
    "name": "Nine of Nine",
    "goal": "Finish a section without losing a life"
   },
   {
    "name": "Not a Scratch",
    "goal": "Beat a boss without damage"
   },
   {
    "name": "Cable Guy",
    "goal": "Shock 30 rats with one shot"
   },
   {
    "name": "His Own Medicine",
    "goal": "Kill a Field medic with poison"
   },
   {
    "name": "Return to Sender",
    "goal": "Defeat a rat with an item it stole"
   },
   {
    "name": "Moving Target",
    "goal": "Win a mission without standing still for two seconds"
   },
   {
    "name": "Pacifist Driver",
    "goal": "Finish a Convoy without firing"
   },
   {
    "name": "Wrong Platform",
    "goal": "Hit ten rats with one train"
   },
   {
    "name": "Clean Break",
    "goal": "Break every part of all bosses"
   },
   {
    "name": "Family Friend",
    "goal": "Finish Family Men without a fallen cat"
   },
   {
    "name": "Stand Down",
    "goal": "Hold fire until Captain Morrow speaks"
   },
   {
    "name": "Full Notebook",
    "goal": "Use all fusions"
   },
   {
    "name": "Mixed Drinks",
    "goal": "Cause five different reactions in one wave"
   },
   {
    "name": "Odd Couple",
    "goal": "Win with every crossed set"
   },
   {
    "name": "Naked Truth",
    "goal": "Beat The Foreman without armour"
   },
   {
    "name": "Bot Whisperer",
    "goal": "Reach wave 15 with three bots"
   },
   {
    "name": "Good Neighbour",
    "goal": "Put 50 items into squad crates"
   },
   {
    "name": "Close Call",
    "goal": "Win with the whole squad below 10% health"
   },
   {
    "name": "Paper Trail",
    "goal": "Find all letters from the Eighth"
   },
   {
    "name": "Pocket Watch",
    "goal": "Send home an item at each of five camps"
   },
   {
    "name": "Night Owl",
    "goal": "Reach wave 50"
   },
   {
    "name": "Keeper",
    "goal": "Reach wave 100"
   },
   {
    "name": "Six Friends",
    "goal": "Finish all hero stories"
   },
   {
    "name": "Home Again",
    "goal": "Repair every room of the fire station"
   }
  ],
  "hero_stories": "Each hero has three short solo missions, open at hero levels 5, 10 and 15. They reuse existing maps and end with a choice that changes the hero's portrait line at the base."
 },
 "progression": {
  "hours": [
   [
    "Chapter 1",
    "30 to 45 minutes"
   ],
   [
    "Story",
    "9 to 12 hours"
   ],
   [
    "All story, hero stories and hard chapters",
    "about 25 hours"
   ],
   [
    "One hero at level 18 with a complete build",
    "15 to 20 hours"
   ],
   [
    "All six heroes",
    "about 60 hours"
   ],
   [
    "Collections and wave 100",
    "100 hours and more"
   ]
  ],
  "hours_basis": "64 missions of about six minutes are 6.5 hours. Repeats and time at the base add the rest. Check against real test players.",
  "currencies": [
   [
    "Scrap",
    "Only inside a run: streets, repairs and crates"
   ],
   [
    "Materials",
    "Raise slots, guns and rooms. Each rat type drops its own"
   ],
   [
    "Rift shards",
    "Raise rarity. Come from elites"
   ],
   [
    "Ear tags",
    "Tick's stall and rerolls. Come from bounties, events and orders"
   ]
  ],
  "currency_note": "Boss parts are unique ingredients, not a currency. Nothing limits how long you may play.",
  "upgrade_costs": "Levels 1 to 10 for four armour slots and nine gun types are shared by all heroes. Aim for one level every one or two sessions, and never more than three runs for a single level.",
  "anti_grind": [
   "Choose one material per day that drops twice",
   "Swap three materials for one at Tick's stall",
   "Every fifth elite without a rift shard is guaranteed to drop one",
   "The first win against a boss always gives its part"
  ],
  "sessions": [
   [
    "5 minutes",
    "One story mission, bounty or endless section. Always at least one unlock, level or item sent home."
   ],
   [
    "15 minutes",
    "Two or three missions, or two endless sections with a street choice. Usually one new part of a build."
   ],
   [
    "40 minutes",
    "Five or six endless sections, up to about wave 25 to 30, or a complete chapter evening. Enough for a boss part and a full build with ten or more Instincts."
   ]
  ]
 },
 "release_plan": [
  {
   "stage": "First playable",
   "goal": "Prove that shooting, looting and one upgrade are fun on a real phone.",
   "contains": [
    "Chapter 1 with 6 missions",
    "Rook and Boulder as a bot",
    "Shotgun and Rocket launcher, Fire",
    "Runner, Trooper, Shield rat and The Foreman",
    "Backpack with 4 slots, Vest, Workshop",
    "Local save with resume"
   ],
   "gate": "Do not build more until 40 rats run smoothly on a mid-range Android phone and an older iPhone, and testers start a second run on their own."
  },
  {
   "stage": "First release",
   "goal": "A complete small game.",
   "chapters": [
    1,
    2,
    3,
    4
   ],
   "contains": [
    "Chapters 1 to 4 with 28 missions",
    "5 heroes, 5 guns, 4 elements",
    "20 fusions and 6 reactions",
    "Jar spells, 15 of the 30 Instincts",
    "Street Watch in four districts, with a simple friends list of records",
    "Bots, then online co-op for two players",
    "Cloud save with recovery code"
   ],
   "gate": "Four-player co-op only after two players are stable."
  },
  {
   "stage": "Update 1: Ward Eight",
   "goal": "The twist and deeper builds.",
   "chapters": [
    5,
    6
   ],
   "contains": [
    "Chapters 5 and 6",
    "Vesper, Railgun, Nailer, Light and Gravity",
    "Set bonuses, collars, mods, bounties and contracts",
    "Four-player co-op",
    "Remaining Instincts and Ring spells"
   ],
   "gate": "Balance check of all fusions with recorded runs."
  },
  {
   "stage": "Update 2: The Crown",
   "goal": "The ending and the full endless mode.",
   "chapters": [
    7,
    8,
    9
   ],
   "contains": [
    "Chapters 7 to 9",
    "Harpoon, Siren, crossed sets, evolved weapons, Relic gear and the two new sets",
    "Mutators, hard missions, The Long Watch",
    "Weekly Watch with leaderboard",
    "Line spells"
   ],
   "gate": "Server checks for records are working."
  },
  {
   "stage": "Later",
   "goal": "Add variety without new systems.",
   "contains": [
    "Hero stories",
    "New regiments, mutators, events and weekly rules, mostly text and numbers",
    "Extra gadgets and collars",
    "Possible seventh hero",
    "Barricade defence as a separate mode"
   ],
   "gate": "Only what players actually use."
  }
 ],
 "totals": {
  "counted_by": "script",
  "chapters": 9,
  "missions": 64,
  "mission_types": 12,
  "owned_at_start": 3,
  "story_unlocks": 56,
  "hero_skills": 72,
  "guns": 9,
  "elements": 6,
  "fusions": 54,
  "spells": 18,
  "gun_core_spell_combinations": 972,
  "reactions": 15,
  "rat_types": 16,
  "regiments": 6,
  "rat_and_regiment_variants": 96,
  "elite_traits": 12,
  "bosses": 10,
  "maps": 11,
  "armour_sets": 7,
  "crossed_sets": 10,
  "extra_benefits": 24,
  "instincts": 36,
  "collars": 10,
  "gadgets": 8,
  "weapon_mods": 14,
  "evolved_weapons": 11,
  "endless_events": 14,
  "mutators": 18,
  "milestones": 12,
  "base_buildings": 9,
  "base_levels": 33,
  "bounties": 15,
  "contracts": 10,
  "weekly_rules": 8,
  "collections": 8,
  "achievements": 24,
  "rule_changes": 24,
  "new_drawings_needed": {
   "guns": 3,
   "mobs": 4,
   "bosses": 3,
   "maps": 2,
   "collars": 4,
   "gadgets": 3,
   "armour_pieces": 8,
   "total": 27
  },
  "traps": 12,
  "charged_traps": 72,
  "trap_combos": 8
 },
 "traps": {
  "rules": [
   [
    "Set or throw",
    "Tap to set a trap at your paws: armed at once and 50% stronger. Drag to throw it up to eight metres: it arms after one second."
   ],
   [
    "The belt",
    "You carry one trap type with its own number of charges. A charge returns every eight seconds, and you can pick up unused traps."
   ],
   [
    "Eight on the ground",
    "Each cat can have eight traps out. Setting a ninth folds the oldest one back into the belt."
   ],
   [
    "Charge it",
    "Shoot any friendly trap with an element and it takes that element instead of going off. Squad mates can charge yours."
   ],
   [
    "From below",
    "Traps ignore shields and front armour. That makes them the best answer to Shield rats."
   ],
   [
    "Clear colours",
    "Your squad's traps have a cyan edge and never hurt cats. Rat mines blink red."
   ]
  ],
  "list": [
   {
    "id": "snap",
    "name": "Mousetrap mine",
    "kind": "Mine",
    "charges": 6,
    "chapter": 2,
    "does": "The bar snaps shut on the first rat and holds it. One second later the charge under the board explodes.",
    "up": [
     "Double spring: snaps a second time before it explodes",
     "Bait plate: rats within three metres walk towards it"
    ]
   },
   {
    "id": "glue",
    "name": "Glue board",
    "kind": "Ground",
    "charges": 4,
    "chapter": 2,
    "does": "A sticky square that stops small rats and slows big ones. Lasts twelve seconds.",
    "up": [
     "Wide pour: twice the area",
     "Tar mix: burns three times as long when lit"
    ]
   },
   {
    "id": "nails",
    "name": "Nail strip",
    "kind": "Ground",
    "charges": 4,
    "chapter": 3,
    "does": "Rolls out across a street. Rats that cross it bleed, and Wheel crews burst.",
    "up": [
     "Long roll: closes a whole street",
     "Rusty nails: bleeding also stops healing"
    ]
   },
   {
    "id": "cheese",
    "name": "Cheese bomb",
    "kind": "Bait",
    "charges": 3,
    "chapter": 3,
    "does": "Rats rush to it and bite. It explodes when six are feeding, or after five seconds.",
    "up": [
     "Strong cheese: elites fall for it too",
     "Crumbs: leaves three small baits behind"
    ]
   },
   {
    "id": "wire",
    "name": "Blast wire",
    "kind": "Line",
    "charges": 4,
    "chapter": 4,
    "does": "Set two posts. The first rat through the wire sets off a blast along the whole line.",
    "up": [
     "Second wire: works twice",
     "High wire: also catches Gliders"
    ]
   },
   {
    "id": "jump",
    "name": "Jump mine",
    "kind": "Mine",
    "charges": 4,
    "chapter": 4,
    "does": "Throws rats into the air. They take 50% more damage until they land.",
    "up": [
     "Springboard: cats can use it to leap",
     "Hard landing: rats hurt whoever they fall on"
    ]
   },
   {
    "id": "shock",
    "name": "Shock post",
    "kind": "Line",
    "charges": 4,
    "chapter": 5,
    "does": "Current runs between all posts close to each other. More posts make a bigger fence.",
    "up": [
     "High voltage: stuns machines",
     "Battery: lasts until the wave ends"
    ]
   },
   {
    "id": "plate",
    "name": "Scatter plate",
    "kind": "Mine",
    "charges": 3,
    "chapter": 5,
    "does": "Faces the way you look and fires a wide fan of steel when a rat comes near.",
    "up": [
     "Two faces: also fires backwards",
     "Reload tray: fires three times"
    ]
   },
   {
    "id": "yarn",
    "name": "Wire yarn",
    "kind": "Thrown",
    "charges": 3,
    "chapter": 6,
    "does": "A ball of steel wire that rolls down the street and ties up to eight rats together.",
    "up": [
     "Tight knot: damage to one tied rat reaches all",
     "Heavy ball: pushes Brutes"
    ]
   },
   {
    "id": "saw",
    "name": "Lid saw",
    "kind": "Thrown",
    "charges": 3,
    "chapter": 6,
    "does": "A sharpened tin lid that bounces between walls for six seconds.",
    "up": [
     "Clean edge: gets faster with every bounce",
     "Magnet: comes back to your belt"
    ]
   },
   {
    "id": "sticky",
    "name": "Sticky charge",
    "kind": "Thrown",
    "charges": 3,
    "chapter": 7,
    "does": "Sticks to a rat, a boss part or a wall. Press again to set it off.",
    "up": [
     "Cluster: carry on throwing, then fire all at once",
     "Breaker: triple damage to boss parts"
    ]
   },
   {
    "id": "cage",
    "name": "Cage trap",
    "kind": "Mine",
    "charges": 1,
    "chapter": 8,
    "does": "Locks up one elite for six seconds. Finish it inside and it drops one more item.",
    "up": [
     "Two doors: holds two rats",
     "Live catch: a caged rat becomes a bounty reward"
    ]
   }
  ],
  "elements": {
   "fire": "Leaves a burning pool after it goes off.",
   "frost": "Freezes every rat in range.",
   "storm": "Sets off the next trap within five metres.",
   "venom": "Releases a cloud that adds five stacks.",
   "gravity": "Drags rats in first, then goes off.",
   "light": "Marks everything it hits. Sappers cannot see it."
  },
  "combos": [
   {
    "a": "cheese",
    "b": "snap",
    "name": "Dinner bell",
    "effect": "Rats running for the bait cross a ring of mousetraps."
   },
   {
    "a": "glue",
    "b": "saw",
    "name": "Cutting board",
    "effect": "The lid stays inside the glue and cuts until it stops."
   },
   {
    "a": "jump",
    "b": "plate",
    "name": "Clay pigeons",
    "effect": "Scatter plates turn upwards and hit rats in the air."
   },
   {
    "a": "shock",
    "b": "nails",
    "name": "Live rail",
    "effect": "Current runs through the nail strip along its full length."
   },
   {
    "a": "yarn",
    "b": "sticky",
    "name": "Wrecking ball",
    "effect": "The knot of rats explodes as one."
   },
   {
    "a": "wire",
    "b": "snap",
    "name": "House of springs",
    "effect": "The wire sets off every mousetrap along its line."
   },
   {
    "a": "cage",
    "b": "cheese",
    "name": "Live bait",
    "effect": "A caged elite calls others to its side."
   },
   {
    "a": "glue",
    "b": "wire",
    "name": "Fuse line",
    "effect": "The blast lights the glue and the fire runs both ways."
   }
  ],
  "rats": [
   [
    "sapper",
    "Digs up traps and sets them again for the rats. Light hides them."
   ],
   [
    "tunneler",
    "Passes below everything. A Jump mine throws it out of the ground."
   ],
   [
    "glider",
    "Flies over. Only a high Blast wire catches it."
   ],
   [
    "wheelrat",
    "Rolls over mines and sets them off. A Nail strip stops it."
   ],
   [
    "brute",
    "Tears free of one mousetrap. Three at once pin it down."
   ],
   [
    "thief",
    "Steals cheese before your backpack."
   ]
  ],
  "instincts": [
   {
    "family": "Snare",
    "name": "Spare Springs",
    "effect": "A trap that kills returns its charge."
   },
   {
    "family": "Snare",
    "name": "Long Throw",
    "effect": "Thrown traps fly twice as far and arm at once."
   },
   {
    "family": "Snare",
    "name": "Minefield",
    "effect": "Traps grow 5% stronger for each trap on the ground."
   },
   {
    "family": "Snare",
    "name": "Bad Step",
    "effect": "Rats that survive a trap take 30% more damage."
   },
   {
    "family": "Snare",
    "name": "Exit Plan",
    "effect": "Your dash drops a small mousetrap behind you."
   },
   {
    "family": "Snare",
    "name": "Domino",
    "effect": "One in four traps sets off its neighbour."
   }
  ],
  "family": [
   "Snare",
   "Two more traps on the ground, and one more charge"
  ],
  "build": {
   "name": "The Landlord",
   "hero": "flint",
   "gun": "launcher",
   "el": "gravity",
   "set": "bulwark",
   "collar": "magnet",
   "trap": "snap",
   "how": "Fill the crossroads with mousetraps between waves. Drag the crowd across them with the launcher."
  }
 }
};
