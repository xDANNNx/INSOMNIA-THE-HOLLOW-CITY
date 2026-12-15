extends RefCounted

static func entries() -> Array[String]:
	var lines: Array[String] = []
	var ar := LocalizationManager.current_locale == "ar"
	var seconds := int(GameState.puzzle_flags.get("play_seconds",0))
	lines.append(("وقت اللعب" if ar else "Play time")+"   %02d:%02d:%02d"%[seconds/3600,seconds/60%60,seconds%60])
	var cases: Array = preload("res://scripts/city_cases.gd").CASES
	for i in 8:
		var key := "street_case_"+str(i)
		if not GameState.puzzle_flags.has(key) and int(GameState.puzzle_flags.get("district_id",-1)) != i:
			continue
		var file: Array = cases[i]
		var bits := int(GameState.puzzle_flags.get(key,0))
		lines.append(file[0].get_slice("|",int(ar)))
		for n in 3:
			if bits & (1<<n):
				lines.append("• "+file[1+n].get_slice("|",int(ar)))
		if GameState.collected_evidence.has(key):
			lines.append("✓ "+file[5+file[7]].get_slice("|",int(ar)))
		else:
			lines.append("03  •  "+("افحص الأرقام ثم اتجه إلى السلم" if ar else "Inspect 1–3, then use the stairs »"))
	return lines
