extends RefCounted
## Pure rules from STORY_BIBLE.md; no scene or save mutation.

static func evaluate(clues: int, trust: float, influence: float, alerts: int, vance_persuaded: bool, stealth_complete: bool) -> Dictionary:
	return {
		"secret": alerts == 0 and clues >= 25 and stealth_complete,
		"awakening": clues > 18 and trust > 75.0,
		"tragic": influence > 80.0 and not vance_persuaded
	}

static func choose(flags: Dictionary, seconds: float, secret_pressed: bool, interact_pressed: bool) -> String:
	if seconds <= 0.0:
		return ""
	if bool(flags.get("secret", false)) and secret_pressed:
		return "new_phantom"
	if bool(flags.get("awakening", false)) and seconds <= 2.0 and interact_pressed:
		return "awakening"
	return ""

static func deadline(flags: Dictionary) -> String:
	return "city_of_ash" if bool(flags.get("tragic", false)) else ""
