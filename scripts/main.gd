extends Control

# Mini Empire - offline izometricka ekonomicka strategie.
# Vsechny herni zdroje jsou lokalni; hra neotevira web ani nepotrebuje internet.

const MAP_W := 18
const MAP_H := 16
const TILE_W := 46.0
const TILE_H := 24.0
const MAP_RECT := Rect2(14, 88, 940, 530)
const PANEL_RECT := Rect2(970, 88, 296, 530)
const TOOLBAR_Y := 630.0
const SAVE_PATH := "user://mini_empire_save.json"
const LOAN_STEP := 25000
const LOAN_LIMIT := 100000
const DAILY_LOAN_RATE := 0.012

const TOOLS := [
    {"id":"select","label":"VYBRAT","cost":""},
    {"id":"home","label":"DŮM","cost":"12 000 Kč"},
    {"id":"farm","label":"FARMA","cost":"18 000 Kč"},
    {"id":"shop","label":"OBCHOD","cost":"25 000 Kč"},
    {"id":"bakery","label":"PEKÁRNA","cost":"30 000 Kč"},
    {"id":"restaurant","label":"RESTAURACE","cost":"32 000 Kč"},
    {"id":"warehouse","label":"SKLAD","cost":"22 000 Kč"},
    {"id":"factory","label":"TOVÁRNA","cost":"48 000 Kč"},
    {"id":"office","label":"KANCELÁŘE","cost":"55 000 Kč"},
    {"id":"power","label":"ELEKTRÁRNA","cost":"40 000 Kč"},
    {"id":"road","label":"SILNICE","cost":"250 Kč"}
]

const DEFS := {
    "home":{"name":"Rodinný dům","cost":12000,"maintenance":90,"income":260,"workers":0,"unlock":1,"asset":"house_l1","description":"Přivádí obyvatele a zvyšuje daňové příjmy."},
    "farm":{"name":"Farma","cost":18000,"maintenance":230,"income":620,"workers":3,"unlock":1,"asset":"farm","description":"Vyrábí obilí a vytváří pracovní místa."},
    "shop":{"name":"Místní obchod","cost":25000,"maintenance":360,"income":1050,"workers":4,"unlock":2,"asset":"shop","description":"Prodává zboží obyvatelům města."},
    "bakery":{"name":"Pekárna","cost":30000,"maintenance":430,"income":1450,"workers":5,"unlock":2,"asset":"bakery","description":"Zpracovává obilí na chléb."},
    "restaurant":{"name":"Restaurace","cost":32000,"maintenance":620,"income":1800,"workers":7,"unlock":3,"asset":"restaurant","description":"Prodává jídlo a služby rostoucímu městu."},
    "warehouse":{"name":"Logistický sklad","cost":22000,"maintenance":260,"income":520,"workers":3,"unlock":3,"asset":"warehouse","description":"Zlepšuje distribuci a obchodní kapacitu."},
    "factory":{"name":"Továrna","cost":48000,"maintenance":780,"income":2350,"workers":8,"unlock":3,"asset":"factory","description":"Průmyslový podnik s vysokými náklady i výnosy."},
    "office":{"name":"Kancelářská budova","cost":55000,"maintenance":880,"income":2600,"workers":10,"unlock":4,"asset":"office","description":"Vytváří kvalifikovaná pracovní místa a stabilní příjmy."},
    "power":{"name":"Elektrárna","cost":40000,"maintenance":690,"income":240,"workers":4,"unlock":4,"asset":"power_plant","description":"Dodává energii podnikům ve městě."}
}

const ASSET_PATHS := {
    "house_l1":"res://assets/buildings/house_l1.svg",
    "house_l2":"res://assets/buildings/house_l2.svg",
    "apartment":"res://assets/buildings/apartment.svg",
    "farm":"res://assets/buildings/farm.svg",
    "shop":"res://assets/buildings/shop.svg",
    "bakery":"res://assets/buildings/bakery.svg",
    "restaurant":"res://assets/buildings/restaurant.svg",
    "warehouse":"res://assets/buildings/warehouse.svg",
    "factory":"res://assets/buildings/factory.svg",
    "office":"res://assets/buildings/office.svg",
    "power_plant":"res://assets/buildings/power_plant.svg"
}

var textures: Dictionary = {}
var buildings: Array[Dictionary] = []
var roads: Dictionary = {}
var cars: Array[Dictionary] = []
var next_id := 1
var money := 72000
var day := 1
var player_level := 1
var player_xp := 0
var population := 0
var balance := 0
var goods := {"wheat":0,"bread":0}
var active_tool := "select"
var selected_id := -1
var paused := false
var speed := 1
var zoom := 1.0
var camera_pan := Vector2.ZERO
var tick := 0.0
var toast := ""
var toast_timer := 0.0
var pointer_down := false
var drag_start := Vector2.ZERO
var last_pointer := Vector2.ZERO
var dragged := false
var style_cache: Dictionary = {}
var panel_mode := "city"
var missions: Array[Dictionary] = []
var daily_profit_streak := 0
var total_bread_sold := 0
var bread_demand_today := 0
var bread_sold_today := 0
var market_price_bread := 95
var last_revenue := 0
var last_expenses := 0
var last_power_supply := 0
var last_power_need := 0
var loan_balance := 0
var last_interest_cost := 0

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    for key in ASSET_PATHS:
        var texture := load(ASSET_PATHS[key]) as Texture2D
        if texture != null:
            textures[key] = texture
    start_new_city()
    load_game()
    set_process(true)

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        save_game(false)

func start_new_city() -> void:
    buildings.clear()
    roads.clear()
    next_id = 1
    money = 72000
    day = 1
    player_level = 1
    player_xp = 0
    balance = 0
    goods = {"wheat":0,"bread":0}
    daily_profit_streak = 0
    total_bread_sold = 0
    bread_demand_today = 0
    bread_sold_today = 0
    market_price_bread = 95
    last_revenue = 0
    last_expenses = 0
    last_power_supply = 0
    last_power_need = 0
    loan_balance = 0
    last_interest_cost = 0
    panel_mode = "city"
    init_missions()
    for x in range(1,17):
        roads[Vector2i(x,8)] = true
    for y in range(3,14):
        roads[Vector2i(9,y)] = true
    for x in range(9,17):
        roads[Vector2i(x,12)] = true
    add_building("home",Vector2i(5,7),false)
    add_building("home",Vector2i(12,7),false)
    add_building("farm",Vector2i(14,11),false)
    init_traffic()
    refresh_population()
    notify("Green Valley – začínáš budovat své impérium.")

func init_missions()->void:
    missions=[
        {"id":"homes","title":"Nová čtvrť","description":"Měj ve městě 4 obytné domy.","target":4,"reward":8500,"xp":55,"claimed":false},
        {"id":"shop","title":"První obchod","description":"Postav svůj první místní obchod.","target":1,"reward":12000,"xp":70,"claimed":false},
        {"id":"bread","title":"Vlastní výroba","description":"Prodej celkem 12 bochníků chleba.","target":12,"reward":15000,"xp":90,"claimed":false},
        {"id":"profit","title":"Zdravé finance","description":"Udrž kladnou bilanci 3 dny za sebou.","target":3,"reward":10000,"xp":70,"claimed":false}
    ]

func build_duration(kind:String)->int:
    match kind:
        "home":
            return 1
        "farm","shop":
            return 2
        "bakery","restaurant","warehouse":
            return 3
        "factory","office","power":
            return 4
    return 2

func add_building(kind: String, tile: Vector2i, award: bool = true) -> void:
    var duration:=build_duration(kind) if award else 0
    buildings.append({
        "id":next_id,"type":kind,"x":tile.x,"y":tile.y,"level":1,"staff":0,
        "build_remaining_days":duration,"build_initial_days":duration
    })
    next_id += 1
    if award:
        award_xp(26)

func _process(delta: float) -> void:
    if not paused:
        tick += delta * float(speed)
        if tick >= 10.0:
            tick = 0.0
            advance_day()
        advance_traffic(delta*float(speed))
    if toast_timer > 0.0:
        toast_timer -= delta
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("#14232c"),true)
    draw_world()
    draw_header()
    draw_inspector()
    draw_toolbar()
    draw_toast()

func draw_world() -> void:
    draw_panel(MAP_RECT,Color("#263f43"),Color("#56736d"))
    draw_rect(Rect2(MAP_RECT.position+Vector2(4,4),MAP_RECT.size-Vector2(8,8)),Color("#9bc86e"),true)
    for y in range(MAP_H):
        for x in range(MAP_W):
            var tile := Vector2i(x,y)
            var center := tile_to_screen(tile)
            var hw := TILE_W*zoom*0.5
            var hh := TILE_H*zoom*0.5
            var diamond := PackedVector2Array([center+Vector2(0,-hh),center+Vector2(hw,0),center+Vector2(0,hh),center+Vector2(-hw,0)])
            var shade := float((x*13+y*7)%8)/100.0
            draw_colored_polygon(diamond,seasonal_ground_color(shade))
            draw_polyline(PackedVector2Array([diamond[0],diamond[1],diamond[2],diamond[3],diamond[0]]),Color(0.20,0.36,0.22,0.22),0.7)
            if roads.has(tile):
                draw_road(center,hw,hh)
            elif not occupied(tile):
                if (x*17+y*11)%31==4:
                    draw_tree(center+Vector2(0,-2*zoom),0.75+float((x+y)%3)*0.12)
                draw_seasonal_detail(center,x,y)
    draw_vehicles()
    var ordered := buildings.duplicate()
    ordered.sort_custom(func(a:Dictionary,b:Dictionary)->bool: return int(a["x"])+int(a["y"])<int(b["x"])+int(b["y"]))
    for b in ordered:
        draw_building(b)
    draw_string(ThemeDB.fallback_font,Vector2(34,119),"GREEN VALLEY  /  MĚSTSKÁ ZÓNA",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f8ffe9"))
    draw_button(Rect2(866,99,38,34),"−",true,Color("#294b51"))
    draw_button(Rect2(911,99,38,34),"+",true,Color("#294b51"))
    draw_string(ThemeDB.fallback_font,Vector2(936,599),"18 × 16 POLÍ",HORIZONTAL_ALIGNMENT_RIGHT,-1,11,Color("#f5ffe7"))

func draw_road(center:Vector2,hw:float,hh:float)->void:
    var inset := Vector2(hw*0.91,hh*0.86)
    var p := PackedVector2Array([center+Vector2(0,-inset.y),center+Vector2(inset.x,0),center+Vector2(0,inset.y),center+Vector2(-inset.x,0)])
    draw_colored_polygon(p,Color("#58656a"))
    draw_polyline(PackedVector2Array([p[0],p[1],p[2],p[3],p[0]]),Color("#d3d0c0"),1.4*zoom)
    draw_line(center+Vector2(-hw*0.42,-hh*0.21),center+Vector2(hw*0.42,hh*0.21),Color("#e8cb75"),1.5*zoom)

func season_index()->int:
    return int(day/24)%4

func seasonal_ground_color(shade:float=0.0)->Color:
    var base:Color
    match season_index():
        0:
            base=Color("#91c86f")
        1:
            base=Color("#83b95d")
        2:
            base=Color("#b6a36a")
        _:
            base=Color("#b7c5c2")
    return Color(clampf(base.r+shade,0.0,1.0),clampf(base.g+shade,0.0,1.0),clampf(base.b+shade*0.5,0.0,1.0),1.0)

func seasonal_tree_colors()->Array[Color]:
    match season_index():
        0:
            return [Color("#55a34f"),Color("#7acb68"),Color("#f0a8c0")]
        1:
            return [Color("#398c42"),Color("#55a94a"),Color("#80bf57")]
        2:
            return [Color("#a94f32"),Color("#d18a3d"),Color("#e4b85b")]
        _:
            return [Color("#6c9290"),Color("#9eb8b6"),Color("#e3eeee")]

func draw_seasonal_detail(center:Vector2,x:int,y:int)->void:
    var season:=season_index()
    var seed_value:=(x*19+y*23)%17
    if season==0 and seed_value<2:
        draw_circle(center+Vector2(float(seed_value*5-3),-3)*zoom,2.0*zoom,Color("#f4d3e2"))
    elif season==2 and seed_value<3:
        var leaf_color:=Color("#c46a35") if seed_value==0 else Color("#e0ad49")
        draw_ellipse(center+Vector2(float(seed_value*4-4),2)*zoom,Vector2(3,1.5)*zoom,leaf_color)
    elif season==3 and seed_value<4:
        draw_circle(center+Vector2(float(seed_value*4-5),-2)*zoom,2.2*zoom,Color(0.92,0.97,0.98,0.85))

func draw_tree(center:Vector2,s:float)->void:
    s *= zoom
    var colors:=seasonal_tree_colors()
    draw_ellipse(center+Vector2(1,7)*s,Vector2(9,3)*s,Color(0.18,0.25,0.16,0.28))
    draw_rect(Rect2(center+Vector2(-2,-8)*s,Vector2(4,14)*s),Color("#79583d"),true)
    draw_circle(center+Vector2(-4,-13)*s,9*s,colors[0])
    draw_circle(center+Vector2(5,-16)*s,9*s,colors[1])
    draw_circle(center+Vector2(0,-22)*s,8*s,colors[0])
    draw_circle(center+Vector2(-5,-16)*s,2.4*s,colors[2])
    if season_index()==3:
        draw_arc(center+Vector2(0,-17)*s,8*s,3.3,5.9,18,Color("#eef5f5"),2.5*s)

func draw_ellipse(center:Vector2,radii:Vector2,color:Color)->void:
    var pts := PackedVector2Array()
    for i in range(20):
        var a := TAU*float(i)/20.0
        pts.append(center+Vector2(cos(a)*radii.x,sin(a)*radii.y))
    draw_colored_polygon(pts,color)

func draw_building(b:Dictionary)->void:
    var kind:String = b["type"]
    var level := int(b["level"])
    var center := tile_to_screen(Vector2i(int(b["x"]),int(b["y"])))
    if int(b.get("build_remaining_days",0))>0:
        draw_construction_site(center,b)
        return
    var key:String = DEFS[kind]["asset"]
    if kind=="home":
        key = "house_l1" if level==1 else ("house_l2" if level==2 else "apartment")
    var tex:Texture2D = textures.get(key)
    if tex==null:
        return
    var max_size := Vector2(146,132)*zoom
    if kind=="factory" or kind=="power":
        max_size = Vector2(158,136)*zoom
    var factor := minf(max_size.x/float(tex.get_width()),max_size.y/float(tex.get_height()))
    var target := Vector2(tex.get_size())*factor*(1.0+float(level-1)*0.04)
    var rect := Rect2(center.x-target.x*0.5,center.y-target.y+8*zoom,target.x,target.y)
    if int(b["id"])==selected_id:
        var hw := TILE_W*zoom*0.55
        var hh := TILE_H*zoom*0.65
        draw_polyline(PackedVector2Array([center+Vector2(0,-hh),center+Vector2(hw,0),center+Vector2(0,hh),center+Vector2(-hw,0),center+Vector2(0,-hh)]),Color("#ffe28d"),2.8*zoom)
    draw_texture_rect(tex,rect,false)
    draw_level_additions(kind,level,center)
    var badge := Vector2(center.x+31*zoom,center.y-target.y+14*zoom)
    draw_circle(badge,11*zoom,Color("#243f4b"))
    draw_arc(badge,11*zoom,0,TAU,24,Color("#ffd36e"),2.2*zoom)
    draw_string(ThemeDB.fallback_font,badge+Vector2(-4*zoom,4*zoom),str(level),HORIZONTAL_ALIGNMENT_CENTER,-1,10*zoom,Color.WHITE)

func road_tile_list()->Array:
    var result:Array=[]
    for tile in roads.keys():
        result.append(tile)
    return result

func road_access_tiles()->Array:
    var result:Array=[]
    for b in buildings:
        var origin:=Vector2i(int(b["x"]),int(b["y"]))
        for offset in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
            var road_tile:Vector2i=origin+Vector2i(offset)
            if roads.has(road_tile) and not result.has(road_tile):
                result.append(road_tile)
    if result.size()<2:
        result=road_tile_list()
    return result

func find_road_path(start:Vector2i,goal:Vector2i)->Array:
    if not roads.has(start) or not roads.has(goal):
        return []
    var queue:Array=[start]
    var visited:Dictionary={start:true}
    var previous:Dictionary={}
    var found:=false
    while not queue.is_empty():
        var current:Vector2i=queue.pop_front()
        if current==goal:
            found=true
            break
        for offset in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
            var next:Vector2i=current+offset
            if roads.has(next) and not visited.has(next):
                visited[next]=true
                previous[next]=current
                queue.append(next)
    if not found:
        return []
    var path:Array=[goal]
    var cursor:Vector2i=goal
    var safety_limit:=roads.size()+1
    while cursor!=start and safety_limit>0:
        if not previous.has(cursor):
            return []
        cursor=previous[cursor]
        path.push_front(cursor)
        safety_limit-=1
    if cursor!=start:
        return []
    return path

func create_traffic_route()->Array:
    var access:=road_access_tiles()
    if access.size()<2:
        return []
    for attempt in range(16):
        var start:Vector2i=access[randi_range(0,access.size()-1)]
        var goal:Vector2i=access[randi_range(0,access.size()-1)]
        if start==goal:
            continue
        var path:=find_road_path(start,goal)
        if path.size()>=3:
            return path
    var tiles:=road_tile_list()
    if tiles.size()>=3:
        for i in range(tiles.size()):
            var path:=find_road_path(tiles[0],tiles[i])
            if path.size()>=3:
                return path
    return []

func make_vehicle(kind:String,color:Color,vehicle_speed:float)->Dictionary:
    var path:=create_traffic_route()
    return {"path":path,"progress":0.0,"speed":vehicle_speed,"color":color,"kind":kind}

func init_traffic()->void:
    cars.clear()
    randomize()
    cars.append(make_vehicle("car",Color("#d94f42"),2.4))
    cars.append(make_vehicle("car",Color("#247fc3"),2.1))
    cars.append(make_vehicle("taxi",Color("#e6b23d"),2.6))
    cars.append(make_vehicle("van",Color("#f3eee1"),1.8))
    cars.append(make_vehicle("truck",Color("#b94c3e"),1.35))
    cars.append(make_vehicle("bus",Color("#4f9d79"),1.5))
    cars.append(make_vehicle("delivery",Color("#d6a64c"),1.7))

func advance_traffic(delta:float)->void:
    for i in range(cars.size()):
        var car:Dictionary=cars[i]
        var path:Array=car.get("path",[])
        if path.size()<2:
            car["path"]=create_traffic_route()
            car["progress"]=0.0
            continue
        var progress:=float(car["progress"])
        if not vehicle_is_blocked(i,car):
            progress+=delta*float(car["speed"])
        if progress>=float(path.size()-1):
            car["path"]=create_traffic_route()
            car["progress"]=0.0
        else:
            car["progress"]=progress
        cars[i]=car

func vehicle_is_blocked(vehicle_index:int,car:Dictionary)->bool:
    var path:Array=car.get("path",[])
    if path.size()<2:
        return false
    for other_index in range(cars.size()):
        if other_index==vehicle_index:
            continue
        var other:Dictionary=cars[other_index]
        var other_path:Array=other.get("path",[])
        if other_path.size()<2:
            continue
        if other_path[0]==path[0] and other_path[other_path.size()-1]==path[path.size()-1]:
            var gap:=float(other.get("progress",0.0))-float(car.get("progress",0.0))
            if gap>0.0 and gap<0.85:
                return true
    return false

func draw_construction_site(center:Vector2,b:Dictionary)->void:
    var hw:=TILE_W*zoom*0.48
    var hh:=TILE_H*zoom*0.52
    var pad:=PackedVector2Array([
        center+Vector2(0,-hh),center+Vector2(hw,0),
        center+Vector2(0,hh),center+Vector2(-hw,0)
    ])
    draw_colored_polygon(pad,Color("#b79a69"))
    draw_polyline(PackedVector2Array([pad[0],pad[1],pad[2],pad[3],pad[0]]),Color("#f0d79d"),1.4*zoom)
    draw_colored_polygon(PackedVector2Array([
        center+Vector2(-24,-8)*zoom,center+Vector2(16,-26)*zoom,
        center+Vector2(34,-16)*zoom,center+Vector2(-6,4)*zoom
    ]),Color("#c8b07c"))
    var post_color:=Color("#e8c66d")
    for x_offset in [-23.0,22.0]:
        draw_line(center+Vector2(x_offset,-48)*zoom,center+Vector2(x_offset,4)*zoom,post_color,3.0*zoom)
    draw_line(center+Vector2(-23,-48)*zoom,center+Vector2(22,-48)*zoom,post_color,3.0*zoom)
    draw_line(center+Vector2(-23,-30)*zoom,center+Vector2(22,-30)*zoom,post_color,2.0*zoom)
    draw_line(center+Vector2(-23,-48)*zoom,center+Vector2(22,-30)*zoom,Color("#f2e5c4"),1.2*zoom)
    draw_line(center+Vector2(22,-48)*zoom,center+Vector2(-23,-30)*zoom,Color("#f2e5c4"),1.2*zoom)
    draw_rect(Rect2(center+Vector2(-8,-20)*zoom,Vector2(16,24)*zoom),Color("#a8b7b1"),true)
    draw_rect(Rect2(center+Vector2(-5,-16)*zoom,Vector2(10,18)*zoom),Color("#718b86"),true)
    draw_rect(Rect2(center+Vector2(-27,13)*zoom,Vector2(54,5)*zoom),Color("#263f43"),true)
    var initial:=maxi(1,int(b.get("build_initial_days",1)))
    var remaining:=int(b.get("build_remaining_days",0))
    var progress:=clampf(1.0-float(remaining)/float(initial),0.0,1.0)
    draw_rect(Rect2(center+Vector2(-25,14)*zoom,Vector2(50*progress,3)*zoom),Color("#80d28a"),true)
    draw_string(ThemeDB.fallback_font,center+Vector2(0,-56)*zoom,"STAVBA",HORIZONTAL_ALIGNMENT_CENTER,68*zoom,9*zoom,Color("#fff0c4"))
    if int(b["id"])==selected_id:
        draw_polyline(PackedVector2Array([pad[0],pad[1],pad[2],pad[3],pad[0]]),Color("#ffe28d"),2.5*zoom)

func draw_level_additions(kind:String,level:int,center:Vector2)->void:
    if level<2:
        return
    var s:=zoom
    var accent:=Color("#e9c16d")
    match kind:
        "farm":
            var field_origin:=center+Vector2(31,20)*s
            for row in range(mini(level,5)):
                var offset:=float(row)*4.0
                draw_line(field_origin+Vector2(-4,offset),field_origin+Vector2(19,offset-12),Color("#9c7139"),1.8*s)
                draw_line(field_origin+Vector2(-4,offset+2),field_origin+Vector2(19,offset-10),Color("#e2bd55"),1.0*s)
            if level>=4:
                draw_circle(center+Vector2(42,1)*s,4*s,Color("#d44e3d"))
                draw_rect(Rect2(center+Vector2(37,-2)*s,Vector2(10,5)*s),Color("#e3b34d"),true)
        "shop":
            var awning:=center+Vector2(26,-29)*s
            draw_rect(Rect2(awning,Vector2(31,7)*s),Color("#f2e7cb"),true)
            for stripe in range(4):
                draw_rect(Rect2(awning+Vector2(float(stripe)*8,0)*s,Vector2(4,7)*s),Color("#d64f3f"),true)
            draw_rect(Rect2(center+Vector2(33,-43)*s,Vector2(18,8)*s),Color("#4f96a5"),true)
            if level>=4:
                draw_circle(center+Vector2(45,-25)*s,3*s,accent)
        "bakery":
            draw_rect(Rect2(center+Vector2(30,-58)*s,Vector2(8,24)*s),Color("#b74d3e"),true)
            draw_rect(Rect2(center+Vector2(28,-61)*s,Vector2(12,4)*s),Color("#e7e2d4"),true)
            for puff in range(mini(level,3)):
                draw_circle(center+Vector2(34+float(puff)*5,-67-float(puff)*5)*s,3.2*s,Color(0.9,0.93,0.86,0.55))
        "restaurant":
            var terrace:=center+Vector2(27,18)*s
            draw_colored_polygon(PackedVector2Array([
                terrace,terrace+Vector2(28,-15)*s,
                terrace+Vector2(40,-8)*s,terrace+Vector2(12,8)*s
            ]),Color("#d3ad78"))
            for table in range(mini(level,3)):
                var p:=terrace+Vector2(12+float(table)*10,-4-float(table)*5)*s
                draw_circle(p,3.8*s,Color("#f6e8cb"))
                draw_line(p+Vector2(-4,0)*s,p+Vector2(4,0)*s,Color("#85644c"),1.0*s)
            draw_rect(Rect2(center+Vector2(19,-30)*s,Vector2(29,6)*s),Color("#f2d9a8"),true)
            draw_line(center+Vector2(21,-30)*s,center+Vector2(47,-30)*s,Color("#c34f43"),2.0*s)
        "warehouse":
            for crate in range(mini(level,4)):
                var p:=center+Vector2(36+float(crate%2)*9,12-float(crate/2)*8)*s
                draw_rect(Rect2(p,Vector2(8,7)*s),Color("#b47b43"),true)
                draw_line(p,p+Vector2(8,7)*s,Color("#e0bb77"),1.0*s)
            if level>=4:
                draw_rect(Rect2(center+Vector2(40,-27)*s,Vector2(17,9)*s),Color("#e7e4d7"),true)
        "factory":
            draw_rect(Rect2(center+Vector2(38,-62)*s,Vector2(8,34)*s),Color("#b64c3e"),true)
            draw_rect(Rect2(center+Vector2(36,-64)*s,Vector2(12,5)*s),Color("#e5e0d2"),true)
            for puff in range(mini(level,3)):
                draw_circle(center+Vector2(42+float(puff)*5,-72-float(puff)*6)*s,3.5*s,Color(0.75,0.82,0.8,0.50))
            if level>=4:
                draw_colored_polygon(PackedVector2Array([
                    center+Vector2(30,14)*s,center+Vector2(52,2)*s,
                    center+Vector2(52,16)*s,center+Vector2(30,28)*s
                ]),Color("#7e9695"))
        "office":
            draw_colored_polygon(PackedVector2Array([
                center+Vector2(34,-3)*s,center+Vector2(52,-13)*s,
                center+Vector2(52,29)*s,center+Vector2(34,39)*s
            ]),Color("#6c9eac"))
            for row in range(mini(level,4)):
                draw_line(center+Vector2(38,5+float(row)*7)*s,center+Vector2(48,-1+float(row)*7)*s,Color("#d9f4f2"),1.4*s)
            draw_line(center+Vector2(21,-59)*s,center+Vector2(21,-73)*s,Color("#d6d3c3"),1.8*s)
            draw_circle(center+Vector2(21,-75)*s,2.8*s,accent)
        "power":
            for tower in range(mini(level,3)):
                var p:=center+Vector2(34+float(tower)*11,-3-float(tower)*5)*s
                draw_colored_polygon(PackedVector2Array([
                    p,p+Vector2(8,-5)*s,p+Vector2(12,13)*s,p+Vector2(2,17)*s
                ]),Color("#91c2bd"))
                draw_line(p+Vector2(2,6)*s,p+Vector2(9,8)*s,Color("#e5f1de"),1.0*s)
    if level>=5:
        draw_circle(center+Vector2(-38,-48)*s,3.0*s,accent)
        draw_circle(center+Vector2(-31,-52)*s,2.0*s,Color("#fff0bd"))

func draw_vehicles()->void:
    for car in cars:
        var route:Array=car.get("path",[])
        if route.size()<2:
            continue
        var scaled:=clampf(float(car["progress"]),0.0,float(route.size()-1)-0.001)
        var idx:=mini(int(floor(scaled)),route.size()-2)
        var t:=scaled-float(idx)
        var a:=tile_to_screen(route[idx])
        var b:=tile_to_screen(route[idx+1])
        draw_car(a.lerp(b,t),(b-a).angle(),car["color"],car["kind"])

func draw_car(pos:Vector2,angle:float,body:Color,kind:String)->void:
    var length:=30.0
    var width:=15.0
    if kind=="van":
        length=37.0
        width=17.0
    elif kind=="truck" or kind=="delivery":
        length=45.0
        width=18.0
    elif kind=="bus":
        length=48.0
        width=19.0
    draw_set_transform(pos+Vector2(1,4)*zoom,angle,Vector2(zoom,zoom))
    draw_ellipse(Vector2.ZERO,Vector2(length*0.58,width*0.72),Color(0.08,0.12,0.13,0.35))
    for wx in [-length*0.28,length*0.28]:
        for wy in [-width*0.53,width*0.53]:
            draw_rect(Rect2(Vector2(wx-3.7,wy-2.8),Vector2(7.4,5.6)),Color("#20282c"),true)
    var hull:=PackedVector2Array([Vector2(length*0.56,0),Vector2(length*0.38,-width*0.52),Vector2(-length*0.38,-width*0.52),Vector2(-length*0.54,-width*0.24),Vector2(-length*0.54,width*0.24),Vector2(-length*0.38,width*0.52),Vector2(length*0.38,width*0.52)])
    draw_colored_polygon(hull,body.darkened(0.24))
    var top:=PackedVector2Array([Vector2(length*0.45,0),Vector2(length*0.27,-width*0.40),Vector2(-length*0.28,-width*0.40),Vector2(-length*0.41,0),Vector2(-length*0.28,width*0.40),Vector2(length*0.27,width*0.40)])
    draw_colored_polygon(top,body)
    if kind=="truck" or kind=="delivery":
        var cargo_color:=Color("#eee9dc") if kind=="truck" else Color("#d7c19a")
        draw_rect(Rect2(Vector2(-length*0.42,-width*0.40),Vector2(length*0.43,width*0.80)),cargo_color,true)
        draw_colored_polygon(PackedVector2Array([Vector2(length*0.44,0),Vector2(length*0.22,-width*0.35),Vector2(-length*0.10,-width*0.35),Vector2(-length*0.10,width*0.35),Vector2(length*0.22,width*0.35)]),body)
    else:
        var cabin:=PackedVector2Array([Vector2(length*0.25,0),Vector2(length*0.10,-width*0.32),Vector2(-length*0.24,-width*0.32),Vector2(-length*0.34,0),Vector2(-length*0.24,width*0.32),Vector2(length*0.10,width*0.32)])
        draw_colored_polygon(cabin,Color("#d5edf0"))
        if kind=="bus":
            draw_line(Vector2(-length*0.05,-width*0.30),Vector2(-length*0.05,width*0.30),Color("#6b919a"),1.0)
            draw_line(Vector2(-length*0.28,-width*0.26),Vector2(-length*0.28,width*0.26),Color("#6b919a"),1.0)
        else:
            draw_line(Vector2(-length*0.04,-width*0.28),Vector2(-length*0.04,width*0.28),Color("#6b919a"),1.0)
    draw_circle(Vector2(length*0.48,-width*0.24),1.9,Color("#fff0b0"))
    draw_circle(Vector2(length*0.48,width*0.24),1.9,Color("#fff0b0"))
    draw_circle(Vector2(-length*0.46,-width*0.24),1.8,Color("#ec5d55"))
    draw_circle(Vector2(-length*0.46,width*0.24),1.8,Color("#ec5d55"))
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

func draw_header()->void:
    draw_panel(Rect2(12,10,1256,66),Color("#1b303a"),Color("#496773"))
    draw_circle(Vector2(49,43),23,Color("#dfb76d"))
    draw_circle(Vector2(49,43),19,Color("#f4d28d"))
    draw_string(ThemeDB.fallback_font,Vector2(40,51),"M",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("#263b42"))
    draw_string(ThemeDB.fallback_font,Vector2(82,37),"MINI EMPIRE",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f6f5e9"))
    draw_string(ThemeDB.fallback_font,Vector2(82,56),"BUILD  ·  PRODUCE  ·  EXPAND",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#a7c0bd"))
    draw_stat(310,"POKLADNA",fmt_money(money),Color("#f5f2e7"),130)
    draw_stat(452,"DENNÍ BILANCE",("+" if balance>=0 else "−")+fmt_money(abs(balance)),Color("#7de0a7") if balance>=0 else Color("#ff8b82"),155)
    draw_stat(620,"OBYVATELÉ",str(population),Color("#f4f3e8"),100)
    draw_stat(732,"ÚROVEŇ","Lv. "+str(player_level)+" · "+str(player_xp)+"/"+str(xp_next()),Color("#f5d47d"),185)
    draw_stat(936,"DEN / OBDOBÍ",str(day)+" · "+season_name(),Color("#e9d18c"),120)
    draw_button(Rect2(1080,22,44,42),"Ⅱ" if not paused else "▶",true,Color("#294550"))
    draw_button(Rect2(1130,22,48,42),str(speed)+"×",true,Color("#294550"))
    draw_button(Rect2(1184,22,72,42),"ULOŽIT",true,Color("#d8b872"))

func draw_stat(x:float,label:String,value:String,color:Color,width:float)->void:
    draw_line(Vector2(x-8,19),Vector2(x-8,66),Color("#49616a"),1.0)
    draw_string(ThemeDB.fallback_font,Vector2(x,34),label,HORIZONTAL_ALIGNMENT_LEFT,width,9,Color("#a2b9ba"))
    draw_string(ThemeDB.fallback_font,Vector2(x,57),value,HORIZONTAL_ALIGNMENT_LEFT,width,15,color)

func draw_inspector()->void:
    draw_panel(PANEL_RECT,Color("#1c3038"),Color("#49646a"))
    draw_inspector_tabs()
    if panel_mode=="missions":
        draw_mission_panel()
    elif panel_mode=="finance":
        draw_finance_panel()
    else:
        draw_city_panel()

func draw_inspector_tabs()->void:
    var tabs: Array = [
        {"id":"city","label":"MĚSTO","x":984.0},
        {"id":"missions","label":"ÚKOLY","x":1068.0},
        {"id":"finance","label":"FINANCE","x":1152.0}
    ]
    for tab in tabs:
        var active:bool=panel_mode==tab["id"]
        draw_button(Rect2(float(tab["x"]),98,78,30),tab["label"],true,Color("#d9b66f") if active else Color("#29434b"))

func draw_city_panel()->void:
    var b:=selected_building()
    if b.is_empty():
        draw_string(ThemeDB.fallback_font,Vector2(992,158),"GREEN VALLEY",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#f5f4e8"))
        draw_string(ThemeDB.fallback_font,Vector2(992,187),"Městská úroveň "+str(player_level),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#f3d37e"))
        draw_rect(Rect2(992,202,250,11),Color("#344a50"),true)
        draw_rect(Rect2(992,202,250.0*float(player_xp)/float(xp_next()),11),Color("#e3b85e"),true)
        text_line(992,246,"Obyvatelé",str(population))
        text_line(992,278,"Počet budov",str(buildings.size()))
        text_line(992,310,"Obilí / chléb",str(goods["wheat"])+" / "+str(goods["bread"]))
        draw_string(ThemeDB.fallback_font,Vector2(992,382),"DALŠÍ ODEMČENÍ",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#a8c0bd"))
        draw_string(ThemeDB.fallback_font,Vector2(992,413),unlock_hint(),HORIZONTAL_ALIGNMENT_LEFT,250,13,Color("#f4e4b7"))
        draw_string(ThemeDB.fallback_font,Vector2(992,477),"Vyber budovu na mapě pro",HORIZONTAL_ALIGNMENT_LEFT,250,12,Color("#a9c1bc"))
        draw_string(ThemeDB.fallback_font,Vector2(992,498),"detail, provoz a vylepšení.",HORIZONTAL_ALIGNMENT_LEFT,250,12,Color("#a9c1bc"))
        draw_button(Rect2(992,548,250,46),"DALŠÍ DEN  ›",true,Color("#75bb73"))
    else:
        var kind:String=b["type"]
        var def:Dictionary=DEFS[kind]
        var lvl:=int(b["level"])
        var remaining_build:=int(b.get("build_remaining_days",0))
        draw_string(ThemeDB.fallback_font,Vector2(992,157),def["name"],HORIZONTAL_ALIGNMENT_LEFT,250,19,Color("#f5f4e8"))
        draw_string(ThemeDB.fallback_font,Vector2(992,186),"ÚROVEŇ  "+str(lvl)+" / 5",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f2cd77"))
        var status_text:String= "STAVBA · zbývá "+str(remaining_build)+" dní" if remaining_build>0 else String(def["description"])
        draw_string(ThemeDB.fallback_font,Vector2(992,224),status_text,HORIZONTAL_ALIGNMENT_LEFT,250,12,Color("#f0c879") if remaining_build>0 else Color("#a8bebb"))
        var mult:=1.0+float(lvl-1)*0.35
        text_line(992,302,"Příjem / den",fmt_money(int(def["income"]*mult)))
        text_line(992,334,"Údržba / den",fmt_money(int(def["maintenance"]*lvl)))
        text_line(992,366,"Pracovní místa",str(int(def["workers"])*lvl) if kind!="home" else "—")
        if kind=="home":
            text_line(992,398,"Obyvatelé",str(6+(lvl-1)*4))
        else:
            text_line(992,398,"Zaměstnáno",str(int(b.get("staff",0)))+" / "+str(int(def["workers"])*lvl))
        draw_button(Rect2(992,452,250,48),"VYLEPŠIT · "+fmt_money(upgrade_cost(b)),lvl<5 and money>=upgrade_cost(b) and remaining_build==0,Color("#75bb73"))
        draw_button(Rect2(992,510,250,42),"ZBOURAT · VRÁTÍ 25 %",true,Color("#a8574e"))
        draw_string(ThemeDB.fallback_font,Vector2(992,574),"Úrovně mění vzhled i výkon.",HORIZONTAL_ALIGNMENT_LEFT,250,11,Color("#a8bebb"))

func draw_mission_panel()->void:
    draw_string(ThemeDB.fallback_font,Vector2(992,157),"MĚSTSKÉ ZAKÁZKY",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f5f4e8"))
    draw_string(ThemeDB.fallback_font,Vector2(992,179),"Plň cíle a získávej odměny.",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#a8bebb"))
    for i in range(missions.size()):
        var mission:Dictionary=missions[i]
        var y:=190.0+float(i)*99.0
        draw_panel(Rect2(984,y,268,92),Color("#263d43"),Color("#466068"))
        draw_string(ThemeDB.fallback_font,Vector2(994,y+19),String(mission["title"]),HORIZONTAL_ALIGNMENT_LEFT,160,12,Color("#f5dfac"))
        draw_string(ThemeDB.fallback_font,Vector2(994,y+36),String(mission["description"]),HORIZONTAL_ALIGNMENT_LEFT,160,10,Color("#b2c4bd"))
        var progress_value:=mini(mission_progress(mission),int(mission["target"]))
        var progress_text:=str(progress_value)+" / "+str(mission["target"])
        draw_string(ThemeDB.fallback_font,Vector2(994,y+54),progress_text,HORIZONTAL_ALIGNMENT_LEFT,150,10,Color("#e5eee0"))
        draw_rect(Rect2(994,y+61,155,7),Color("#40565a"),true)
        draw_rect(Rect2(994,y+61,155.0*float(progress_value)/float(mission["target"]),7),Color("#80c47a"),true)
        draw_string(ThemeDB.fallback_font,Vector2(994,y+82),"ODMĚNA  "+fmt_money(int(mission["reward"]))+"  ·  "+str(mission["xp"])+" XP",HORIZONTAL_ALIGNMENT_LEFT,166,9,Color("#e6c77e"))
        var claimed:bool=bool(mission.get("claimed",false))
        var complete:bool=progress_value>=int(mission["target"])
        var label: String="HOTOVO" if claimed else ("VYZVED" if complete else "ZAMČENO")
        draw_button(mission_claim_rect(i),label,complete and not claimed,Color("#75bb73"))

func draw_finance_panel()->void:
    draw_string(ThemeDB.fallback_font,Vector2(992,157),"EKONOMICKÝ PŘEHLED",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#f5f4e8"))
    draw_string(ThemeDB.fallback_font,Vector2(992,180),"Poslední uzavřený den",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#a8bebb"))
    text_line(992,218,"Tržby",fmt_money(last_revenue))
    text_line(992,246,"Provozní náklady",fmt_money(last_expenses))
    text_line(992,274,"Čistá bilance",fmt_money(balance))
    text_line(992,302,"Bankovní dluh",fmt_money(loan_balance))
    text_line(992,330,"Denní úrok",fmt_money(last_interest_cost))
    draw_line(Vector2(992,346),Vector2(1242,346),Color("#49646a"),1.0)
    draw_string(ThemeDB.fallback_font,Vector2(992,373),"KAPACITY MĚSTA",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#a8c0bd"))
    text_line(992,398,"Pracovní síla",str(int(float(population)*0.48)))
    text_line(992,426,"Požadovaná energie",str(last_power_need)+" MW")
    text_line(992,454,"Výroba energie",str(last_power_supply)+" MW")
    draw_line(Vector2(992,470),Vector2(1242,470),Color("#49646a"),1.0)
    draw_string(ThemeDB.fallback_font,Vector2(992,496),"TRH A ZÁSOBY",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#a8c0bd"))
    text_line(992,520,"Cena chleba",str(market_price_bread)+" Kč")
    text_line(992,546,"Prodáno celkem",str(total_bread_sold))
    draw_button(Rect2(992,566,120,38),"ÚVĚR +25k",loan_balance+LOAN_STEP<=LOAN_LIMIT,Color("#568f9c"))
    draw_button(Rect2(1120,566,122,38),"SPLATIT 25k",loan_balance>0 and money>=mini(LOAN_STEP,loan_balance),Color("#75bb73"))

func mission_claim_rect(index:int)->Rect2:
    return Rect2(1164,240.0+float(index)*99.0,78,35)

func mission_progress(mission:Dictionary)->int:
    match String(mission["id"]):
        "homes":
            return count_buildings("home")
        "shop":
            return count_buildings("shop")
        "bread":
            return total_bread_sold
        "profit":
            return daily_profit_streak
    return 0

func count_buildings(kind:String)->int:
    var total:=0
    for b in buildings:
        if String(b["type"])==kind:
            total+=1
    return total

func claim_mission(index:int)->void:
    if index<0 or index>=missions.size():
        return
    var mission:Dictionary=missions[index]
    if bool(mission.get("claimed",false)):
        return
    if mission_progress(mission)<int(mission["target"]):
        notify("Tato zakázka ještě není splněná.")
        return
    mission["claimed"]=true
    money+=int(mission["reward"])
    award_xp(int(mission["xp"]))
    notify("Zakázka splněna · +"+fmt_money(int(mission["reward"]))+" · +"+str(mission["xp"])+" XP")
    save_game(false)

func draw_city_panel_unused_placeholder()->void:
    pass

func text_line(x:float,y:float,label:String,value:String)->void:
    draw_string(ThemeDB.fallback_font,Vector2(x,y),label,HORIZONTAL_ALIGNMENT_LEFT,140,12,Color("#9fb5b4"))
    draw_string(ThemeDB.fallback_font,Vector2(x+140,y),value,HORIZONTAL_ALIGNMENT_RIGHT,110,12,Color("#f5f4e8"))

func draw_toolbar()->void:
    draw_panel(Rect2(12,TOOLBAR_Y,1256,78),Color("#1c3038"),Color("#49646a"))
    var w:=102.0
    for i in range(TOOLS.size()):
        var item:Dictionary=TOOLS[i]
        var rect:=Rect2(18.0+float(i)*112.0,638,w,60)
        var unlocked:bool=item["id"] in ["select","road","home","farm"] or player_level>=unlock_level(item["id"])
        var active:bool=active_tool==item["id"]
        var fill:Color=Color("#d9b66f") if active else (Color("#263f47") if unlocked else Color("#202f35"))
        draw_panel(rect,fill,Color("#d3b86e") if active else Color("#405a61"))
        var fg:Color=Color("#26353a") if active else (Color("#edf3e6") if unlocked else Color("#71817f"))
        draw_string(ThemeDB.fallback_font,Vector2(rect.position.x+7,rect.position.y+25),item["label"],HORIZONTAL_ALIGNMENT_CENTER,rect.size.x-14,10,fg)
        var sub:String=item["cost"]
        if not unlocked:
            sub="ZAMČENO · LV "+str(unlock_level(item["id"]))
        draw_string(ThemeDB.fallback_font,Vector2(rect.position.x+7,rect.position.y+47),sub,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x-14,8,fg.lightened(0.15))

func draw_toast()->void:
    if toast_timer<=0.0 or toast.is_empty():
        return
    var r:=Rect2(270,570,700,42)
    draw_panel(r,Color("#203b3d"),Color("#d6bd78"))
    draw_string(ThemeDB.fallback_font,Vector2(r.position.x+12,r.position.y+26),toast,HORIZONTAL_ALIGNMENT_CENTER,r.size.x-24,13,Color("#f7f3e5"))

func draw_panel(rect:Rect2,fill:Color,border:Color)->void:
    var key:=str(fill)+"|"+str(border)
    var box:StyleBoxFlat=style_cache.get(key)
    if box==null:
        box=StyleBoxFlat.new()
        box.bg_color=fill
        box.border_color=border
        box.set_border_width_all(1)
        box.set_corner_radius_all(12)
        style_cache[key]=box
    draw_style_box(box,rect)

func draw_button(rect:Rect2,label:String,enabled:bool,base:Color)->void:
    var fill:Color=base if enabled else base.darkened(0.28)
    draw_panel(rect,fill,fill.lightened(0.26))
    draw_string(ThemeDB.fallback_font,rect.position+Vector2(7,rect.size.y*0.64),label,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x-14,12,Color("#fff8e6") if enabled else Color("#a5afaa"))

func tile_to_screen(tile:Vector2i)->Vector2:
    var origin:=Vector2(484,132)+camera_pan
    return origin+Vector2(float(tile.x-tile.y)*TILE_W*0.5,float(tile.x+tile.y)*TILE_H*0.5)*zoom

func screen_to_tile(point:Vector2)->Vector2i:
    var p:Vector2=(point-Vector2(484,132)-camera_pan)/zoom
    var gx:=p.x/TILE_W+p.y/TILE_H
    var gy:=p.y/TILE_H-p.x/TILE_W
    return Vector2i(roundi(gx),roundi(gy))

func occupied(tile:Vector2i)->bool:
    if roads.has(tile):
        return true
    for b in buildings:
        if int(b["x"])==tile.x and int(b["y"])==tile.y:
            return true
    return false

func near_road(tile:Vector2i)->bool:
    for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
        if roads.has(tile+o):
            return true
    return false

func building_at(tile:Vector2i)->Dictionary:
    for b in buildings:
        if int(b["x"])==tile.x and int(b["y"])==tile.y:
            return b
    return {}

func building_at_point(point:Vector2)->Dictionary:
    for i in range(buildings.size()-1,-1,-1):
        var b:Dictionary=buildings[i]
        var kind:String=b["type"]
        var key:String=DEFS[kind]["asset"]
        var lvl:=int(b["level"])
        if kind=="home":
            key="house_l1" if lvl==1 else ("house_l2" if lvl==2 else "apartment")
        var tex:Texture2D=textures.get(key)
        if tex==null:
            continue
        var center:=tile_to_screen(Vector2i(int(b["x"]),int(b["y"])))
        var size2:=Vector2(146,132)*zoom
        if kind=="factory" or kind=="power":
            size2=Vector2(158,136)*zoom
        var factor:=minf(size2.x/float(tex.get_width()),size2.y/float(tex.get_height()))
        var s:=Vector2(tex.get_size())*factor
        var r:=Rect2(center.x-s.x*0.5,center.y-s.y+8*zoom,s.x,s.y)
        if r.has_point(point):
            return b
    return {}

func selected_building()->Dictionary:
    for b in buildings:
        if int(b["id"])==selected_id:
            return b
    return {}

func _input(event:InputEvent)->void:
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        if event.pressed:
            pointer_begin(event.position)
        else:
            pointer_end(event.position)
    elif event is InputEventMouseMotion and pointer_down:
        pointer_move(event.position)
    elif event is InputEventScreenTouch:
        if event.pressed:
            pointer_begin(event.position)
        else:
            pointer_end(event.position)
    elif event is InputEventScreenDrag and pointer_down:
        pointer_move(event.position)

func pointer_begin(point:Vector2)->void:
    if ui_click(point):
        pointer_down=false
        return
    if MAP_RECT.has_point(point):
        pointer_down=true
        drag_start=point
        last_pointer=point
        dragged=false

func pointer_move(point:Vector2)->void:
    if not pointer_down:
        return
    if point.distance_to(drag_start)>8.0:
        dragged=true
    if dragged:
        camera_pan+=point-last_pointer
        last_pointer=point

func pointer_end(point:Vector2)->void:
    if not pointer_down:
        return
    if not dragged:
        world_click(point)
    pointer_down=false

func ui_click(point:Vector2)->bool:
    if Rect2(866,99,38,34).has_point(point):
        zoom=maxf(0.65,zoom*0.90)
        return true
    if Rect2(911,99,38,34).has_point(point):
        zoom=minf(1.35,zoom*1.10)
        return true
    if Rect2(1080,22,44,42).has_point(point):
        paused=not paused
        save_game(false)
        return true
    if Rect2(1130,22,48,42).has_point(point):
        speed=1 if speed==3 else speed+1
        return true
    if Rect2(1184,22,72,42).has_point(point):
        save_game()
        return true
    if point.y>=638 and point.y<=700:
        var idx:=int((point.x-18.0)/112.0)
        if idx>=0 and idx<TOOLS.size():
            var tool:String=TOOLS[idx]["id"]
            if tool in ["select","road","home","farm"] or player_level>=unlock_level(tool):
                active_tool=tool
                if tool=="select":
                    selected_id=-1
            else:
                notify("Odemkneš na úrovni "+str(unlock_level(tool))+".")
            return true
    if PANEL_RECT.has_point(point):
        if Rect2(984,98,78,30).has_point(point):
            panel_mode="city"
            return true
        if Rect2(1068,98,78,30).has_point(point):
            panel_mode="missions"
            selected_id=-1
            return true
        if Rect2(1152,98,78,30).has_point(point):
            panel_mode="finance"
            selected_id=-1
            return true
        if panel_mode=="missions":
            for i in range(missions.size()):
                if mission_claim_rect(i).has_point(point):
                    claim_mission(i)
                    return true
        elif panel_mode=="finance":
            if Rect2(992,566,120,38).has_point(point):
                take_loan()
                return true
            if Rect2(1120,566,122,38).has_point(point):
                repay_loan()
                return true
        elif panel_mode=="city":
            var b:=selected_building()
            if b.is_empty():
                if Rect2(992,548,250,46).has_point(point):
                    advance_day()
                    return true
            else:
                if Rect2(992,452,250,48).has_point(point):
                    upgrade_selected()
                    return true
                if Rect2(992,510,250,42).has_point(point):
                    demolish_selected()
                    return true
    return false

func world_click(point:Vector2)->void:
    var tile:=screen_to_tile(point)
    if tile.x<0 or tile.y<0 or tile.x>=MAP_W or tile.y>=MAP_H:
        return
    var found:=building_at_point(point)
    if found.is_empty():
        found=building_at(tile)
    if active_tool=="select":
        selected_id=int(found["id"]) if not found.is_empty() else -1
        panel_mode="city"
        return
    if active_tool=="road":
        if occupied(tile):
            notify("Toto políčko je obsazené.")
            return
        if not near_road(tile):
            notify("Novou silnici musíš napojit na existující síť.")
            return
        if money<250:
            notify("Na silnici nemáš dost peněz.")
            return
        money-=250
        roads[tile]=true
        award_xp(2)
        notify("Silnice napojena do dopravní sítě · −250 Kč")
        return
    if occupied(tile):
        notify("Toto políčko je obsazené.")
        return
    if not near_road(tile):
        notify("Budova musí sousedit se silnicí.")
        return
    if not DEFS.has(active_tool):
        return
    if player_level<unlock_level(active_tool):
        notify("Tato budova se odemkne na úrovni "+str(unlock_level(active_tool))+".")
        return
    var def:Dictionary=DEFS[active_tool]
    if money<int(def["cost"]):
        notify("Na stavbu nemáš dost peněz.")
        return
    money-=int(def["cost"])
    add_building(active_tool,tile,true)
    refresh_population()
    selected_id=next_id-1
    notify(def["name"]+" postavena · +26 XP")

func upgrade_selected()->void:
    var b:=selected_building()
    if b.is_empty():
        return
    if int(b.get("build_remaining_days",0))>0:
        notify("Nejdříve dokonči stavbu.")
        return
    var lvl:=int(b["level"])
    if lvl>=5:
        notify("Budova už má maximální úroveň.")
        return
    var cost:=upgrade_cost(b)
    if money<cost:
        notify("Na vylepšení nemáš dost peněz.")
        return
    money-=cost
    b["level"]=lvl+1
    if b["type"]=="home":
        b["residents"]=6+(int(b["level"])-1)*4
    refresh_population()
    award_xp(42)
    notify("Vylepšeno na úroveň "+str(b["level"])+" · +42 XP")

func demolish_selected()->void:
    var b:=selected_building()
    if b.is_empty():
        return
    var refund:=int(int(DEFS[b["type"]]["cost"])*int(b["level"])*0.25)
    money+=refund
    buildings.erase(b)
    selected_id=-1
    refresh_population()
    notify("Budova zbourána · vráceno "+fmt_money(refund))

func take_loan()->void:
    if loan_balance+LOAN_STEP>LOAN_LIMIT:
        notify("Dosáhl jsi limitu bankovního úvěru.")
        return
    loan_balance+=LOAN_STEP
    money+=LOAN_STEP
    notify("Banka poskytla úvěr "+fmt_money(LOAN_STEP)+". Úrok 1,2 % za den.")
    save_game(false)

func repay_loan()->void:
    if loan_balance<=0:
        notify("Nemáš žádný bankovní dluh.")
        return
    var payment:=mini(LOAN_STEP,loan_balance)
    if money<payment:
        notify("Na splátku nemáš dost hotovosti.")
        return
    money-=payment
    loan_balance-=payment
    notify("Splaceno "+fmt_money(payment)+".")
    save_game(false)

func upgrade_cost(b:Dictionary)->int:
    var base:=int(DEFS[b["type"]]["cost"])
    return int(round(float(base)*(0.55+float(int(b["level"]))*0.48)))

func unlock_level(kind:String)->int:
    return int(DEFS[kind]["unlock"]) if DEFS.has(kind) else 1

func award_xp(amount:int)->void:
    player_xp+=amount
    while player_xp>=xp_next():
        player_xp-=xp_next()
        player_level+=1
        notify("NOVÁ ÚROVEŇ! Dosáhl jsi úrovně "+str(player_level)+".")

func xp_next()->int:
    return 90+player_level*65

func unlock_hint()->String:
    if player_level<2:
        return "Úroveň 2: obchod a pekárna"
    if player_level<3:
        return "Úroveň 3: restaurace, továrna a sklad"
    if player_level<4:
        return "Úroveň 4: kanceláře a elektrárna"
    return "Další výzvy čekají!"

func refresh_population()->void:
    population=0
    for b in buildings:
        if b["type"]=="home" and int(b.get("build_remaining_days",0))<=0:
            population+=6+(int(b["level"])-1)*4

func advance_construction()->void:
    var completed:Array=[]
    for b in buildings:
        var remaining:=int(b.get("build_remaining_days",0))
        if remaining>0:
            remaining-=1
            b["build_remaining_days"]=remaining
            if remaining<=0:
                completed.append(String(DEFS[b["type"]]["name"]))
    if not completed.is_empty():
        notify("Dokončeno: "+", ".join(completed)+".")

func advance_day()->void:
    day+=1
    advance_construction()
    refresh_population()
    var labor:=int(float(population)*0.48)
    var power_supply:=0
    var power_need:=0
    for b in buildings:
        if int(b.get("build_remaining_days",0))>0:
            continue
        if b["type"]=="power":
            power_supply+=12*int(b["level"])
        else:
            power_need+=2*int(b["level"])
    var power_factor:=1.0 if power_supply>=power_need else maxf(0.45,float(power_supply)/maxf(1.0,float(power_need)))
    bread_demand_today=maxi(1,ceili(float(population)*0.22))
    market_price_bread=clampi(95+(bread_demand_today-int(goods["bread"]))*4,65,165)
    bread_sold_today=0
    var remaining_bread_demand:=bread_demand_today
    var revenue:=population*13
    var expenses:=0
    var workers_used:=0
    for b in buildings:
        if int(b.get("build_remaining_days",0))>0:
            continue
        var kind:String=b["type"]
        var def:Dictionary=DEFS[kind]
        var lvl:=int(b["level"])
        expenses+=int(def["maintenance"])*lvl
        if kind=="home":
            continue
        var needed:=int(def["workers"])*lvl
        var staffed:=mini(needed,maxi(0,labor-workers_used))
        workers_used+=staffed
        b["staff"]=staffed
        var staffing:=1.0 if needed==0 else float(staffed)/float(needed)
        if staffing<0.5:
            continue
        var multiplier:=1.0+float(lvl-1)*0.35
        var income:=int(float(def["income"])*multiplier*staffing*power_factor)
        if kind=="shop":
            income+=int(float(population)*9.0*staffing*power_factor)
            var sold:=mini(int(goods["bread"]),remaining_bread_demand)
            goods["bread"]-=sold
            remaining_bread_demand-=sold
            bread_sold_today+=sold
            total_bread_sold+=sold
            income+=sold*market_price_bread
        elif kind=="farm":
            goods["wheat"]=mini(int(goods["wheat"])+4*lvl,100)
        elif kind=="bakery":
            var used:=mini(int(goods["wheat"]),3*lvl)
            goods["wheat"]-=used
            goods["bread"]=mini(int(goods["bread"])+used,100)
        elif kind=="restaurant":
            income+=int(float(population)*8.0*staffing*power_factor)
        revenue+=income
    expenses+=int(power_need*7)
    last_interest_cost=int(round(float(loan_balance)*DAILY_LOAN_RATE))
    expenses+=last_interest_cost
    balance=revenue-expenses
    money+=balance
    last_revenue = revenue
    last_expenses = expenses
    last_power_supply = power_supply
    last_power_need = power_need
    if balance>0:
        daily_profit_streak += 1
        award_xp(4)
    else:
        daily_profit_streak = 0
    if money< -12000:
        money=-12000
        paused=true
        notify("Pozor: město je v platební neschopnosti.")
    else:
        notify("Den "+str(day)+" dokončen · bilance "+("+" if balance>=0 else "−")+fmt_money(abs(balance)))
    save_game(false)
    if day%8==0:
        notify("Tržní poptávka se zvýšila.")

func save_game(show_message:bool=true)->void:
    var road_data:Array=[]
    for tile in roads:
        road_data.append([tile.x,tile.y])
    var payload:Dictionary={
        "money":money,"day":day,"player_level":player_level,"player_xp":player_xp,
        "balance":balance,"goods":goods,"roads":road_data,"buildings":buildings,"next_id":next_id,
        "missions":missions,"daily_profit_streak":daily_profit_streak,"total_bread_sold":total_bread_sold,
        "market_price_bread":market_price_bread,"last_revenue":last_revenue,"last_expenses":last_expenses,
        "last_power_supply":last_power_supply,"last_power_need":last_power_need,
        "loan_balance":loan_balance,"last_interest_cost":last_interest_cost
    }
    var file:=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
    if file==null:
        notify("Uložení se nezdařilo.")
        return
    file.store_string(JSON.stringify(payload))
    file.close()
    if show_message:
        notify("Postup uložen přímo v zařízení.")

func load_game()->bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
    var file:=FileAccess.open(SAVE_PATH,FileAccess.READ)
    if file==null:
        return false
    var parsed:Variant=JSON.parse_string(file.get_as_text())
    file.close()
    if not parsed is Dictionary:
        return false
    var data:Dictionary=parsed
    money=int(data.get("money",money))
    day=int(data.get("day",day))
    player_level=int(data.get("player_level",player_level))
    player_xp=int(data.get("player_xp",0))
    balance=int(data.get("balance",0))
    goods=data.get("goods",goods)
    daily_profit_streak=int(data.get("daily_profit_streak",0))
    total_bread_sold=int(data.get("total_bread_sold",0))
    market_price_bread=int(data.get("market_price_bread",95))
    last_revenue=int(data.get("last_revenue",0))
    last_expenses=int(data.get("last_expenses",0))
    last_power_supply=int(data.get("last_power_supply",0))
    last_power_need=int(data.get("last_power_need",0))
    loan_balance=int(data.get("loan_balance",0))
    last_interest_cost=int(data.get("last_interest_cost",0))
    if data.has("missions"):
        missions.clear()
        for mission_data in data.get("missions",[]):
            if mission_data is Dictionary:
                missions.append(mission_data)
        if missions.is_empty():
            init_missions()
    buildings.clear()
    for b in data.get("buildings",[]):
        buildings.append(b)
    roads.clear()
    for row in data.get("roads",[]):
        if row.size()>=2:
            roads[Vector2i(int(row[0]),int(row[1]))]=true
    next_id=int(data.get("next_id",buildings.size()+1))
    for b in buildings:
        if not b.has("build_remaining_days"):
            b["build_remaining_days"]=0
            b["build_initial_days"]=0
    refresh_population()
    init_traffic()
    return true

func notify(message:String)->void:
    toast=message
    toast_timer=3.0

func season_name()->String:
    var list:=["JARO","LÉTO","PODZIM","ZIMA"]
    return list[season_index()]

func fmt_money(value:int)->String:
    var raw:=str(abs(value))
    var out:=""
    while raw.length()>3:
        out=" "+raw.substr(raw.length()-3,3)+out
        raw=raw.substr(0,raw.length()-3)
    return ("−" if value<0 else "")+raw+out+" Kč"
