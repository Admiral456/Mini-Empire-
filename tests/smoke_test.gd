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

    var stock: Dictionary = game.get("goods")
    stock["bread"] = 20
    game.set("goods", stock)
    game.call("add_building", "shop", Vector2i(10, 7), false)

    var previous_day := int(game.get("day"))
    game.call("advance_day")
    assert(int(game.get("day")) == previous_day + 1, "Economy should advance exactly one day")
    assert(int(game.get("market_price_bread")) == 65, "High bread stock should lower the market price")
    assert(int(game.get("total_bread_sold")) == 4, "A staffed shop should sell the daily bread demand")

    var before_loan_money := int(game.get("money"))
    game.call("take_loan")
    assert(int(game.get("loan_balance")) == 25000, "Bank should issue a 25,000 Kč loan")
    assert(int(game.get("money")) == before_loan_money + 25000, "Loan should add cash to the city")

    game.call("advance_day")
    assert(int(game.get("last_interest_cost")) == 300, "Daily 1.2% interest on 25,000 Kč should be 300 Kč")

    game.call("repay_loan")
    assert(int(game.get("loan_balance")) == 0, "Loan should be repayable in a 25,000 Kč installment")

    game.call("save_game", false)
    assert(FileAccess.file_exists("user://mini_empire_save.json"), "Local save file should exist")
    var saved_money := int(game.get("money"))
    game.set("money", 1)
    assert(bool(game.call("load_game")), "Saved game should load")
    assert(int(game.get("money")) == saved_money, "Loading should restore the saved balance")

    print("Mini Empire smoke tests passed.")
    quit(0)
