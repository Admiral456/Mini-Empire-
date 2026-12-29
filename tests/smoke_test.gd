extends SceneTree

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var packed := load("res://scenes/Main.tscn") as PackedScene
    assert(packed != null, "Main scene must load")
    var game: Node = packed.instantiate()
    root.add_child(game)
    await process_frame

    game.call("start_new_city")
    var buildings: Array = game.get("buildings")
    assert(buildings.size() == 3, "New city should have two homes and one farm")
    assert(int(game.get("population")) == 12, "Starting population should be 12")

    var initial_money := int(game.get("money"))
    var first_home: Dictionary = buildings[0]
    game.set("selected_id", int(first_home["id"]))
    game.call("upgrade_selected")
    var upgraded: Dictionary = game.call("selected_building")
    assert(int(upgraded["level"]) == 2, "Selected home should upgrade to level 2")
    assert(int(game.get("money")) < initial_money, "Upgrade should cost money")

    var missions: Array = game.get("missions")
    assert(missions.size() == 4, "Four city contracts should be available")
    game.set("daily_profit_streak", 3)
    var profit_mission: Dictionary = missions[3]
    assert(int(game.call("mission_progress", profit_mission)) == 3, "Profit streak should progress contract")
    game.call("claim_mission", 3)
    missions = game.get("missions")
    assert(bool(missions[3]["claimed"]), "Completed contract should be claimable")

    var previous_day := int(game.get("day"))
    game.call("advance_day")
    assert(int(game.get("day")) == previous_day + 1, "Economy should advance exactly one day")

    game.call("save_game", false)
    assert(FileAccess.file_exists("user://mini_empire_save.json"), "Local save file should exist")

    print("Mini Empire smoke tests passed.")
    quit(0)
