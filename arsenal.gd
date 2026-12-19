extends RefCounted

# Interval in seconds, range in metres, aim tolerance in logical pixels.
const GUNS = [
	["Relay carbine", 1, .18, 10.5, 17],
	["Rivet SMG", 1, .085, 6., 16],
	["Pile driver", 3, .52, 10.5, 12],
	["Breach cannon", 3, .36, 4.8, 38],
	["Arc pistol", 2, .26, 8., 22],
	["Needler", 1, .125, 10.5, 10],
]
const MODS = [
	["Standard", ""],
	["Overclock", "20% faster cycling"],
	["Hardpoint", "+1 damage"],
	["Tracker", "+10 aim width"],
	["Salvager", "+1 XP per kill"],
	["Siphon", "+2 suit per kill"],
	["Magnet", "Double XP reach"],
]

static func build(index, mod_id):
	var base = GUNS[index]
	return {
		"name": base[0], "mod_name": MODS[mod_id][0], "effect": MODS[mod_id][1],
		"damage": base[1]+int(mod_id==2),
		"interval": base[2]*(.8 if mod_id==1 else 1.),
		"reach": base[3], "width": base[4]+10*int(mod_id==3),
		"bonus": int(mod_id==4), "heal": 2*int(mod_id==5),
		"pickup": 5. if mod_id==6 else 2.5,
	}
