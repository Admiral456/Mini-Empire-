extends SceneTree

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var packed := load("res://scenes/Main.tscn") as PackedScene
    if packed == null:
        push_error("Main scene failed to load.")
        quit(1)
        return
    var game: Node = packed.instantiate()
    root.add_child(game)
    await process_frame
    if not game.has_method("start_new_city"):
        push_error("Main scene script failed to load; aborting smoke tests.")
        quit(1)
        return

    print("SMOKE: seasonal environment")
    game.set("day", 1)
    assert(int(game.call("season_index")) == 0, "Day 1 should be spring")
    assert(String(game.call("season_name")) == "JARO", "Spring label should match")
    game.set("day", 24)
    assert(int(game.call("season_index")) == 1, "Day 24 should be summer")
    game.set("day", 48)
    assert(int(game.call("season_index")) == 2, "Day 48 should be autumn")
    game.set("day", 72)
    assert(int(game.call("season_index")) == 3, "Day 72 should be winter")
    game.set("day", 1)

    print("SMOKE: initial city")
    game.call("start_new_city")
    var buildings: Array = game.get("buildings")
    assert(buildings.size() == 3, "New city should have two homes and one farm")
    assert(int(game.get("population")) == 12, "Starting population should be 12")

    print("SMOKE: building upgrade")
    var initial_money := int(game.get("money"))
    var first_home: Dictionary = buildings[0]
    game.set("selected_id", int(first_home["id"]))
    game.call("upgrade_selected")
    var upgraded: Dictionary = game.call("selected_building")
    assert(int(upgraded["level"]) == 2, "Selected home should upgrade to level 2")
    assert(int(game.get("money")) < initial_money, "Upgrade should cost money")

    print("SMOKE: city contracts")
    var missions: Array = game.get("missions")
    assert(missions.size() == 4, "Four city contracts should be available")
    game.set("daily_profit_streak", 3)
    var profit_mission: Dictionary = missions[3]
    assert(int(game.call("mission_progress", profit_mission)) == 3, "Profit streak should progress contract")
    game.call("claim_mission", 3)
    missions = game.get("missions")
    assert(bool(missions[3]["claimed"]), "Completed contract should be claimable")

    print("SMOKE: market and bakery")
    var stock: Dictionary = game.get("goods")
    stock["bread"] = 20
    game.set("goods", stock)
    game.call("add_building", "shop", Vector2i(10, 7), false)

    var previous_day := int(game.get("day"))
    game.call("advance_day")
    assert(int(game.get("day")) == previous_day + 1, "Economy should advance exactly one day")
    assert(int(game.get("market_price_bread")) == 65, "High bread stock should lower the market price")
    assert(int(game.get("total_bread_sold")) == 4, "A staffed shop should sell the daily bread demand")

    print("SMOKE: bank loan")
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

 
    print("SMOKE: live traffic routes")
    var route: Array = game.call("find_road_path", Vector2i(1, 8), Vector2i(16, 8))
    assert(route.size() == 16, "Traffic route should follow all 16 connected road tiles")
    var roads: Dictionary = game.get("roads")
    for route_tile in route:
        assert(roads.has(route_tile), "Every traffic waypoint must be an existing road tile")
    var traffic: Array = game.get("cars")
    assert(traffic.size() >= 7, "City should create several traffic types")
    for vehicle in traffic:
        var vehicle_path: Array = vehicle["path"]
        assert(vehicle_path.size() >= 2, "Every spawned vehicle should receive a valid road route")
        for road_tile in vehicle_path:
            assert(roads.has(road_tile), "Vehicle may only drive on built roads")

    print("SMOKE: construction stages")
    var residents_before_construction := int(game.get("population"))
    game.call("add_building", "office", Vector2i(11, 7), true)
    var buildings_after_office: Array = game.get("buildings")
    var new_office: Dictionary = buildings_after_office[buildings_after_office.size() - 1]
    assert(int(new_office["build_remaining_days"]) == 4, "Office should start with four construction days")
    assert(int(game.get("population")) == residents_before_construction, "Construction must not create population before completion")
    game.call("advance_construction")
    assert(int(new_office["build_remaining_days"]) == 3, "Construction should advance one day at a time")
    game.call("advance_construction")
    game.call("advance_construction")
    game.call("advance_construction")
    assert(int(new_office["build_remaining_days"]) == 0, "Office should finish after four construction days")
    assert(load("res://assets/buildings/restaurant.svg") != null, "Restaurant artwork should be present locally")
    assert(load("res://assets/buildings/office.svg") != null, "Office artwork should be present locally")

    print("Mini Empire smoke tests passed.")
    quit(0)
