extends GutTest

# scripts/oath_test.py supplies GUT and an isolated user://. Advance game time
# explicitly, so rendering speed and GUT's own process frames don't affect play.
const DT := 1.0 / 60
var g

func before_all():
	if "--qa" not in OS.get_cmdline_user_args():
		fail_test("Use scripts/oath_test.py")
		get_tree().quit(1)
		return
	g = preload("res://main.tscn").instantiate()
	add_child(g)
	g.process_mode = Node.PROCESS_MODE_DISABLED
	assert_eq(g.save_path, "user://qa.save")
	assert_eq(g.prefs_path, "user://qa.prefs")
	assert_false(g.saved)
	assert_eq(Engine.physics_ticks_per_second, 60)

func before_each():
	g.start_game()
	assert_eq(g.mode, "dialogue")
	assert_eq(g.line()[0], "Constantinople")
	g.advance()
	assert_eq(g.line()[0], "Leon")
	g.advance(true)
	assert_eq(g.mode, "play")
	assert_eq(g.hero.position, g.START)
	assert_true(g.saved)

func after_all():
	print("OATH_LOGIC_DONE play seconds: ", snappedf(g.ticks, 0.01))
	g.free()

func tick(count := 1):
	for i in count:
		g._physics_process(DT)
	g._process(DT)

func move_for(count: int, stick := Vector2.ZERO):
	for i in count:
		g.motion.tick(DT, stick)
	g.motion.animate(DT)

func test_jump_roll_vault_and_climb():
	g.relocate(Vector3(12, 0, 20))
	g.command("jump")
	move_for(24)
	assert_eq(g.hero.state, "jump")
	assert_gt(g.hero.position.y, 1.9)
	move_for(36)
	assert_true(g.motion.grounded)
	g.command("roll")
	move_for(12)
	assert_eq(g.hero.state, "roll")
	assert_lt(g.hero.position.z, 19.0)
	move_for(16)
	g.command("roll")
	assert_eq(g.motion.rolling, 0.0, "Roll cooldown")
	g.relocate(g.CRATES[0] + Vector3.BACK * 1.7)
	g.command("jump")
	move_for(15, Vector2.UP)
	assert_eq(g.hero.state, "vault")
	assert_gt(g.hero.position.y, 1.2)
	move_for(16)
	assert_true(g.motion.grounded)
	assert_lt(g.hero.position.z, 34.93)
	g.relocate(Vector3(0, 0, 34))
	g.command("jump")
	move_for(1, Vector2.UP)
	assert_eq(g.hero.state, "climb")
	move_for(110)
	assert_eq(g.hero.position.y, 8.0)
	assert_true(g.motion.grounded)

func test_roof_gap_grab_pull_up_and_drop():
	for action in ["jump", "roll"]:
		g.relocate(Vector3(0, 7, 42.2))
		g.command("sprint")
		move_for(20, Vector2.UP)
		g.command("jump")
		for i in 60:
			move_for(1, Vector2.UP)
			if g.motion.motion == "hang": break
		assert_eq(g.hero.state, "hang", str(g.hero.position))
		g.command(action)
		move_for(70)
		assert_eq(g.hero.position.y, 8.0 if action == "jump" else 0.0)
		assert_true(g.motion.grounded)

func test_lure_detection_blend_escape_and_silent_strike():
	var a = g.watch.guards[0]
	g.relocate(g.watch.crowd[0].home)
	tick()
	assert_true(g.watch.blend)
	g.relocate(a.home + Vector3.LEFT * 6)
	g.yaw = -PI / 2
	g.command("lure")
	var lure = g.watch.lure
	assert_eq(a.state, "investigate")
	assert_eq(a.seen, lure)
	g.yaw = PI
	g.command("lure")
	assert_eq(g.watch.lure, lure, "Lure cooldown")
	tick(15)
	assert_lt(a.node.position.distance_to(lure), a.home.distance_to(lure))
	g.relocate(a.node.position + Vector3.FORWARD)
	tick(35)
	assert_eq(a.state, "combat")
	assert_eq(g.watch.alert, 1.0)
	g.command("silent")
	assert_true(g.watch.slash_target.is_empty())
	# Stay within the active 42-unit radius while hiding.
	g.relocate(g.hay[4])
	g.command("use")
	tick(300)
	assert_false(g.hero.visible)
	assert_lt(g.watch.alert, 1.0)
	assert_ne(a.state, "combat")
	g.command("use")
	assert_false(g.motion.hidden)
	g.relocate(a.node.position + Vector3.BACK)
	g.command("sneak")
	var coins = g.data.coins
	g.command("silent")
	tick(9)
	assert_eq(a.hp, 0)
	assert_eq(a.node.state, "dead")
	assert_eq(g.data.coins, coins + 2)
	assert_lt(g.watch.alert, 1.0)

func test_shop_inventory_pause_save_death_retry():
	g.relocate(g.SHOPS[0])
	g.command("use")
	assert_eq(g.mode, "shop")
	assert_false(g.buy(1))
	assert_true(g.buy(0))
	assert_eq(g.data.coins, 1)
	assert_eq(g.data.salves, 3)
	g.data.coins = 100
	for i in [1, 2, 3]:
		assert_true(g.buy(i))
		assert_false(g.buy(i))
	assert_eq(g.data.coins, 46)
	assert_eq(g.max_hp(), 8)
	g.screen("play")
	g.data.hp = 2
	for menu in ["pause", "map", "inventory"]:
		g.command(menu)
		assert_eq(g.mode, menu)
		var before = g.ticks
		g.command("heal")
		tick(15)
		assert_eq(g.data.hp, 2)
		assert_eq(g.ticks, before)
		if g.ui.has_method("select"):
			g.ui.select("heal" if menu == "inventory" else "back")
		else:
			g.screen("play")
			if menu == "inventory": g.command("heal")
		assert_eq(g.mode, "play")
	assert_eq(g.data.hp, 8)
	g.command("heal")
	assert_eq(g.data.hp, 8)
	assert_eq(g.data.salves, 2)
	g.yaw = 0.75
	g.checkpoint()
	var saved = g.data.duplicate(true)
	var enemy = g.watch.guards[0].node
	g.relocate(enemy.position + Vector3.FORWARD)
	g.data.hp = 1
	tick(180)
	assert_eq(g.mode, "dead")
	assert_eq(g.hero.state, "dead")
	if g.ui.has_method("select"):
		g.ui.select("retry")
		assert_gt(g.watch.invincible, 0.0)
	else:
		g.start_game(true)
	assert_eq(g.mode, "play")
	assert_eq_deep(g.data, saved)
	assert_eq(g.hero.position, g.SHOPS[0])
	assert_eq(g.yaw, 0.75)
	assert_true(enemy.is_queued_for_deletion())
	assert_eq(g.watch.guards.size(), 12)
	assert_eq(g.watch.crowd.size(), 24)
	assert_eq(g.watch.alert, 0.0)
	g.command("jump")
	tick(12)
	g.checkpoint()
	assert_eq(g.read_file(g.save_path).pos, saved.pos, "Airborne save keeps safe location")

func test_distant_hay_shelter():
	var a = g.watch.guards[0]
	g.relocate(a.home + Vector3.FORWARD)
	tick(35)
	assert_eq(a.state, "combat")
	var timer = a.time
	g.relocate(g.hay[1])
	g.command("use")
	tick(600)
	assert_true(g.motion.hidden)
	assert_eq(g.data.hp, 6)
	assert_lt(g.watch.alert, 1.0)
	print("Distant hay, combat timer before/after 10 s: ", timer, " / ", a.time)
	g.relocate(g.hay[4])
	g.command("use")
	tick()
	print("Re-enter active radius while hidden: state=", a.state, ", alert=", g.watch.alert)
	assert_eq(a.state,"patrol")
	assert_lt(g.watch.alert,1.0)

func test_boundaries_and_camera_two_minutes():
	# Run the full play loop from the starting roof, including AI and orbit.
	for i in 120:
		g.yaw = i * 0.1
		tick(60)
		assert_true(g.camera.position.is_finite())
	assert_eq(g.mode, "play")
	assert_eq(g.data.hp, 6)
	for door in [0, 2, 1, 3]:
		g.relocate(g.DOORS[door])
		g.command("use")
		assert_eq(g.zone, [1, 2, 0, 0][door])
		var edge = g.motion.bounds(g.hero.position + Vector3.RIGHT * 300)
		g.relocate(edge)
		move_for(45, Vector2.RIGHT)
		assert_eq(g.hero.position.x, edge.x)

func collect(count: int):
	for i in count:
		var p = g.story.secrets[i].pos
		g.relocate(p)
		assert_eq(g.motion.height(p), p.y)
		var coins = g.data.coins
		g.command("use")
		assert_eq(g.mode, "secret")
		assert_eq(g.data.coins, coins + 8)
		assert_false(g.secrets[i].visible)
		g.screen("play")
		g.command("use")
		assert_eq(g.data.coins, coins + 8, "No repeat reward")
		assert_eq(g.mode, "play")
	g.start_game(true)
	assert_eq(g.data.found.size(), count)
	for i in count: assert_false(g.secrets[i].visible)

func fight_guards():
	g.relocate(g.START)
	tick(40) # The prior finisher's cooldown pauses during dialogue.
	if g.step().type == "rescue":
		g.relocate(g.step().pos)
		g.command("use")
		assert_eq(g.mode, "play", "Cannot free a guarded captive")
	assert_eq(g.watch.mission.size(), 2)
	for a in g.watch.mission:
		g.relocate(a.node.position + Vector3.RIGHT * 0.5)
		g.command("silent")
		tick(9)
		assert_eq(a.hp, 0)
		g.relocate(g.START)
		tick(40)
	assert_true(g.watch.defeated())
	if g.step().type == "rescue":
		g.relocate(g.step().pos)
		g.command("use")

func fight_boss():
	var a = g.watch.mission[0]
	assert_eq(a.variant, 0 if g.index == 9 else 1)
	g.relocate(g.START)
	tick(40)
	# Clear nearby patrols before entering the duel. They can otherwise join
	# while the player waits through several attack cycles.
	for guard in g.watch.guards:
		if guard.boss or guard.hp <= 0 or guard.home.distance_to(a.home) > 16: continue
		g.relocate(guard.node.position + Vector3.BACK * 0.6)
		g.command("silent")
		tick(9)
		assert_eq(guard.hp, 0)
		g.relocate(g.START)
		tick(40)
	var p = a.home + Vector3.BACK * 1.5
	g.relocate(p)
	g.command("silent")
	assert_true(g.watch.slash_target.is_empty(), "Boss cannot be assassinated")
	g.command("attack")
	tick(9)
	assert_eq(a.hp, 7)
	var rolls = 0
	var counters = 0
	for i in 1000:
		if g.mode != "play": break
		if a.wind > 0 and a.wind < 0.17:
			if a.red and g.motion.rolling <= 0:
				rolls += 1
				g.command("roll")
				tick(30)
				assert_eq(g.data.hp, 6, "Dodge red")
				g.relocate(p)
			elif not a.red and g.watch.shield <= 0:
				g.command("parry")
		if g.watch.counter > 0:
			counters += 1
			var hp = a.hp
			g.command("attack")
			tick(8)
			assert_eq(a.hp, maxi(0, hp - 3), "Parry counter")
		tick()
	assert_gt(rolls, 0)
	assert_eq(counters, 3)
	assert_eq(a.hp, 0)
	assert_eq(g.data.hp, 6)

func objective(s):
	var zone = g.region(s.pos)
	if zone != g.zone:
		var door = g.waypoint()
		assert_true(door in g.DOORS)
		g.relocate(door)
		g.command("use")
		assert_eq(g.zone, zone)
		tick()
	assert_eq(g.motion.height(s.pos), s.pos.y, s.title)
	match s.type:
		"fight", "rescue": fight_guards()
		"boss": fight_boss()
		"leap":
			g.relocate(g.waypoint())
			g.command("jump")
			tick(45)
			assert_eq(g.hero.state, "dive")
			tick(48)
			assert_lt(g.hero.position.distance_to(s.pos), 0.001)
			assert_true(g.motion.landed_leap)
		"reach", "sneak":
			g.relocate(s.pos)
			g.command("sneak")
			tick()
		_:
			g.relocate(s.pos)
			if s.type == "steal":
				g.watch.alert = 1.0
				g.command("use")
				assert_eq(g.mode, "play")
				g.command("sneak")
				tick()
			assert_eq(g.interaction, "mission")
			g.command("use")

func campaign(warning: int, witness: int, gate: int, fragments: int, title: String):
	var flags = {"warning":warning, "witness":witness, "gate":gate}
	collect(fragments)
	assert_eq(g.story.steps.size(), 24)
	for i in 24:
		assert_eq(g.index, i)
		var s = g.step()
		objective(s)
		assert_eq(g.mode, "dialogue", s.title)
		if g.mode != "dialogue": return
		assert_eq(g.scene_kind, "step")
		match s.title:
			"Seller's Fee": assert_true(["Beds still warm", "Hear those pans"][warning] in g.line()[1])
			"An Honest Hand": assert_true(["keepers are safe", "keepers were taken"][warning] in g.line()[1])
			"Wash Day": assert_eq(g.line()[0], ["Nikos", "Irene"][witness])
			"The Reckoning": assert_true(["last of her girls", "first boat"][witness] in g.messages[1][1])
		var coins = g.data.coins
		for j in g.messages.size():
			assert_ne(g.line()[1], "")
			g.advance()
		if s.has("flag"):
			assert_eq(g.mode, "choice")
			g.choose(flags[s.flag])
			assert_eq(g.data.flags[s.flag], flags[s.flag])
		assert_eq(g.data.coins, coins + 5)
		assert_eq(g.read_file(g.save_path).index, mini(23, i + 1))
		if i == 15:
			g.start_game(true)
			assert_eq(g.zone, 1)
			assert_eq(g.data.flags.witness, witness)
		if i < 23: assert_eq(g.mode, "play")
	assert_eq(g.scene_kind, "ending")
	assert_eq(g.result.title, title)
	assert_true(["laundry crews", "sends him pears"][witness] in g.result.lines[3][1])
	assert_eq("Anna Zoe" in g.result.lines.back()[1], fragments == 8)
	g.advance(true)
	assert_eq(g.mode, "ending")
	g.start_game(true)
	assert_eq(g.mode, "ending")
	assert_eq(g.result.title, title)
	assert_eq_deep(g.data.flags, flags)
	print("Route: 24 steps, ", flags, ", fragments=", fragments, ", ending=", g.result.title)

func test_listed_names_overrides_all_fragments():
	campaign(1, 0, 0, 8, "Three Fares")

func test_quiet_four_fragments():
	campaign(0, 1, 1, 4, "The Return Tide")

func test_ward_without_fragments():
	campaign(1, 1, 1, 0, "The Long Rope")

func test_five_fragment_threshold():
	campaign(0, 0, 1, 5, "The Lower Landing")

func test_all_fragments():
	campaign(1, 0, 1, 8, "The Lower Landing")
