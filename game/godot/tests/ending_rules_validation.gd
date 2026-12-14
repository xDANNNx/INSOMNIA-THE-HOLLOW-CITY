extends SceneTree
const Rules = preload("res://scripts/ending_rules.gd")

func _initialize() -> void:
	var cases: Array[bool] = []
	var awake := Rules.evaluate(19, 76.0, 50.0, 2, true, false)
	cases.append(Rules.choose(awake, 2.0, false, true) == "awakening")
	cases.append(Rules.choose(awake, 2.01, false, true).is_empty())
	cases.append(Rules.choose(awake, 0.0, false, true).is_empty())
	cases.append(Rules.choose(awake, 0.01, false, true) == "awakening")
	cases.append(not bool(Rules.evaluate(18, 76.0, 0.0, 0, false, false)["awakening"]))
	cases.append(not bool(Rules.evaluate(19, 75.0, 0.0, 0, false, false)["awakening"]))
	var secret := Rules.evaluate(25, 90.0, 90.0, 0, false, true)
	cases.append(Rules.choose(secret, 1.0, true, true) == "new_phantom")
	cases.append(Rules.choose(secret, 0.0, true, false).is_empty())
	cases.append(not bool(Rules.evaluate(24, 0.0, 0.0, 0, false, true)["secret"]))
	cases.append(not bool(Rules.evaluate(25, 0.0, 0.0, 1, false, true)["secret"]))
	cases.append(not bool(Rules.evaluate(25, 0.0, 0.0, 0, false, false)["secret"]))
	cases.append(Rules.deadline(Rules.evaluate(0, 0.0, 81.0, 1, false, false)) == "city_of_ash")
	cases.append(Rules.deadline(Rules.evaluate(0, 0.0, 80.0, 1, false, false)).is_empty())
	cases.append(Rules.deadline(Rules.evaluate(0, 0.0, 81.0, 1, true, false)).is_empty())
	for i in range(cases.size()):
		if not cases[i]:
			push_error("Ending rules test failed: %d" % (i + 1))
			quit(1)
			return
	print("Ending rules validation passed: %d cases" % cases.size())
	quit()
