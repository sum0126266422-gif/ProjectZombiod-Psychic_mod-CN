-- =====================================================================
--  \229\191\171\230\141\183\230\172\132\229\146\140\231\134\177\233\141\181   Project Zomboid B42 -- \229\131\133\229\150\174\230\169\159
--
--  \230\175\143\228\184\128\230\160\188\229\143\175\228\187\165\230\148\190\228\184\137\231\168\174\230\157\177\232\165\191\239\188\154
--    \231\137\169\229\147\129    \229\173\152\231\137\169\229\147\129\233\161\158\229\158\139\239\188\136\229\173\151\231\172\166\228\184\178\239\188\137\227\128\130\230\140\137\228\184\139\229\142\187\229\176\177\231\148\168\239\188\154\230\173\166\229\153\168\230\139\191\229\156\168\230\137\139\228\184\138\227\128\129\229\134\141\230\140\137\230\148\182\232\181\183\239\188\140\233\163\159\231\137\169\229\144\131\239\188\140\230\176\180\229\150\157\239\188\140\232\151\165\229\144\131\239\188\140\232\161\163\230\156\141\231\169\191......
--    \230\153\186\232\131\189\230\160\188  { s = "eat" }  \232\135\170\229\139\149\229\190\158\232\186\171\228\184\138\230\140\145\230\156\128\229\144\136\233\129\169\231\154\132\239\188\154\230\156\128\229\165\189\231\154\132\232\191\145\230\136\176\230\173\166\229\153\168\227\128\129\231\143\190\229\156\168\232\169\178\229\144\131\231\154\132\233\163\159\231\137\169\227\128\129\232\169\178\229\140\133\231\180\174\231\154\132\229\130\183\229\143\163......
--    \229\139\149\228\189\156\230\160\188  { a = "god" }  \229\159\183\232\161\140\231\134\177\233\141\181\229\136\151\232\161\168\232\163\161\231\154\132\229\139\149\228\189\156\239\188\154\233\150\139\233\151\156\228\189\156\229\188\138\227\128\129\230\140\135\230\143\174\233\154\138\228\188\141\227\128\129\228\191\174\232\187\138......
--
--  \228\184\128\229\133\177 4 \233\160\129\239\188\140\230\175\143\233\160\129 10 \230\160\188\239\188\136\230\149\184\229\173\151\233\141\181 1-9 \229\146\140 0\239\188\137\227\128\130\230\187\190\232\188\170\227\128\129\231\134\177\233\141\181\227\128\129\229\183\166\233\130\138\231\154\132\229\176\143\230\150\185\229\161\138\231\191\187\233\160\129\239\188\155\228\185\159\232\131\189\229\144\140\230\153\130\233\161\175\231\164\186\229\133\169\232\161\140\239\188\140
--  \228\184\138\233\157\162\228\184\128\232\161\140\231\148\168 Alt + \230\149\184\229\173\151\227\128\130\229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\233\187\152\232\170\141\230\140\170\229\136\176\229\183\166\228\184\139\232\167\146\239\188\140\231\169\186\232\145\151\231\154\132\230\160\188\229\173\144\231\133\167\232\136\138\232\181\176\229\142\159\231\137\136\227\128\130
-- =====================================================================
local ET = EndTrainer
if not ET or not ET.util then return end
local U = ET.util
local say, warn, data, now, clamp, trim = U.say, U.warn, U.data, U.now, U.clamp, U.trim
local forEachItem = U.forEachItem
local floor, max, min, abs = math.floor, math.max, math.min, math.abs

local Q = {}
ET.quick = Q
ET.QB_SLOTS = 10
Q.PAGES = 4
function ET.qbKeyLabel(i) return i == 10 and "0" or tostring(i) end

-- =====================================================================
-- \229\139\149\228\189\156\239\188\136\231\134\177\233\141\181\229\146\140\229\191\171\230\141\183\230\172\132\229\133\177\231\148\168\239\188\137
--   { id, \229\144\141\229\173\151, \229\129\154\228\187\128\233\186\188, cat = \229\136\134\233\161\158, short = \230\160\188\229\173\144\228\184\138\230\150\185\231\154\132\231\159\173\229\144\141, icon = \231\148\168\229\147\170\228\187\182\231\137\169\229\147\129\231\154\132\232\178\188\229\156\150, on = \233\150\139\232\145\151\230\178\146\230\156\137 }
-- =====================================================================
Q.ActionCats = { { "cheat", "\228\189\156\229\188\138" }, { "me", "\228\186\186\231\137\169" }, { "team", "\233\154\138\228\188\141" }, { "gear", "\231\137\169\229\147\129" },
                 { "car", "\232\187\138\232\188\155" }, { "world", "\228\184\150\231\149\140" }, { "ui", "\231\149\140\233\157\162" } }
-- \230\178\146\229\139\190\228\191\174\230\148\185\229\153\168\230\153\130\239\188\140\229\191\171\230\141\183\230\172\132\229\143\170\232\131\189\231\148\168\228\184\141\231\174\151\228\189\156\229\188\138\231\154\132\229\139\149\228\189\156
function Q.allowed(a) return ET.has("trainer") or a.free == true end
ET.HotkeyActions = {}
Q.actionById = {}
local function act(cat, id, text, short, icon, fn, on)
    local a = { id, text, fn, cat = cat, short = short, icon = icon, on = on }
    table.insert(ET.HotkeyActions, a)
    Q.actionById[id] = a
end
Q.addAction = act

local function cheat(id, cheatId, short, icon)
    local c = ET._cheatById(cheatId)
    if not c then return end
    act("cheat", id, c.text, short, icon, function(p)
        ET.setCheat(p, c, not ET.cheatOn(p, cheatId))
        say(p, c.text .. (ET.cheatOn(p, cheatId) and " \233\150\139" or " \233\151\156"))
    end, function(p) return ET.cheatOn(p, cheatId) end)
end
local function buff(id, buffId, text, short, icon)
    act("cheat", id, text, short, icon, function(p)
        local d = data(p)
        d.buffs = d.buffs or {}
        d.buffs[buffId] = not d.buffs[buffId]
        say(p, text .. (d.buffs[buffId] and " \233\150\139" or " \233\151\156"))
    end, function(p) local b = data(p).buffs; return b ~= nil and b[buffId] == true end)
end
local function withCar(fn)
    return function(p)
        local v = ET.currentVehicle(p)
        if v then fn(p, v) else warn(p, "\230\151\129\233\130\138\230\178\146\230\156\137\232\187\138") end
    end
end
local function openPage(id) return function(p) ET.openPage(p, id) end end

-- \228\189\156\229\188\138
cheat("god", "GodMod", "\228\184\138\229\184\157", "Base.Necklace_Crucifix")
cheat("invis", "Invisible", "\233\154\177\232\186\171", "Base.Hat_BalaclavaFull")
cheat("zdont", "ZombiesDontAttack", "\228\184\141\229\146\172\230\136\145", "Base.Hat_RiotHelmet")
cheat("ammo", "UnlimitedAmmo", "\229\189\136\232\151\165", "Base.Bullets9mmBox")
cheat("endur", "UnlimitedEndurance", "\232\128\144\229\138\155", "Base.DumbBell")
cheat("carry", "UnlimitedCarry", "\232\178\160\233\135\141", "Base.Bag_BigHikingBag")
cheat("fast", "FastMove", "\229\191\171\232\183\145", "Base.Shoes_RedTrainers")
cheat("instant", "TimedActionInstant", "\231\158\172\233\150\147", "Base.AlarmClock2")
cheat("noclip", "NoClip", "\231\169\191\231\137\134", "Base.Doorknob")
act("cheat", "buildmode", "\229\187\186\231\175\137\230\168\161\229\188\143", "\229\187\186\231\175\137", "Base.Hammer",
    function(p) ET.setBuildMode(p, not ET.buildModeOn(p)) end, function(p) return ET.buildModeOn(p) end)
buff("oneHit", "oneHit", "\228\184\128\230\147\138\229\191\133\230\174\186", "\229\191\133\230\174\186", "Base.Katana")
buff("esp", "zombieESP", "\230\174\173\229\177\141\233\171\152\228\186\174", "\233\171\152\228\186\174", "Base.x8Scope")
act("cheat", "aim", "\229\136\135\230\143\155\231\158\132\230\186\150\230\168\161\229\188\143", "\231\158\132\230\186\150", "Base.x2Scope",
    function(p) ET.setAimMode(p, (ET.getAimMode(p) + 1) % 3) end, function(p) return ET.getAimMode(p) > 0 end)
-- \228\186\186\231\137\169
act("me", "heal", "\229\174\140\229\133\168\230\178\187\231\153\146", "\230\178\187\231\153\146", "Base.FirstAidKit", function(p) ET.healAll(p) end)
act("me", "needs", "\230\129\162\229\190\169\231\139\128\230\133\139\239\188\136\233\164\147\230\184\180\231\180\175\231\173\137\239\188\137", "\231\139\128\230\133\139", "Base.PillsVitamins", function(p) ET.resetNeeds(p) end)
act("me", "full", "\228\184\128\233\141\181\230\187\191\231\139\128\230\133\139", "\230\187\191\231\139\128\230\133\139", "Base.Antibiotics", function(p) ET.fullStatus(p) end)
act("me", "clean", "\230\180\151\228\185\190\230\183\168\232\186\171\233\171\148\229\146\140\232\161\163\230\156\141", "\230\180\151\230\190\161", "Base.Soap2", function(p) ET.cleanBody(p) end)
act("me", "dry", "\229\188\132\228\185\190\232\186\171\233\171\148\229\146\140\232\161\163\230\156\141", "\229\188\132\228\185\190", "Base.BathTowel", function(p) ET.dryOff(p) end)
act("me", "wornFix", "\228\191\174\229\165\189\232\186\171\228\184\138\231\169\191\231\154\132\232\161\163\230\156\141", "\232\163\156\232\161\163", "Base.Needle", function(p) ET.repairWorn(p) end)
act("me", "teleMouse", "\229\130\179\233\128\129\229\136\176\233\188\160\230\168\153\228\189\141\231\189\174", "\229\130\179\233\128\129", "Base.CompassDirectional", function(p) ET.teleportToMouse(p) end)
act("me", "respawnHere", "\230\138\138\233\128\153\232\163\161\232\168\173\231\130\186\229\190\169\230\180\187\233\187\158", "\229\190\169\230\180\187\233\187\158", "Base.Pillow", function(p) ET.setRespawn(p, nil) end)
act("me", "goRespawn", "\229\130\179\233\128\129\229\136\176\229\190\169\230\180\187\233\187\158", "\229\155\158\229\174\182", "Base.Key1", function(p)
    local r = ET.gconf().respawn
    if r then ET.teleport(p, floor(r.x), floor(r.y), r.z) else warn(p, "\233\130\132\230\178\146\232\168\173\229\190\169\230\180\187\233\187\158") end
end)
-- \233\154\138\228\188\141
local function npc(fn) return function(p) if ET.npc then fn(p, ET.npc) end end end
act("team", "recall", "\229\143\172\229\155\158\230\137\128\230\156\137\233\154\138\229\147\161", "\229\143\172\229\155\158", "Base.Whistle", function(p) ET.recallAll(p) end)
act("team", "tFollow", "\229\133\168\233\171\148\232\183\159\233\154\168", "\232\183\159\233\154\168", "Base.Shoes_ArmyBoots", npc(function(p, N) N.commandAll(p, "follow") end))
act("team", "tStay", "\229\133\168\233\171\148\229\190\133\229\145\189", "\229\190\133\229\145\189", "Base.Hat_PeakedCapArmy", npc(function(p, N) N.commandAll(p, "stay") end))
act("team", "tGuard", "\229\133\168\233\171\148\229\174\136\232\161\155\239\188\136\229\174\136\229\156\168\229\142\159\229\156\176\233\153\132\232\191\145\239\188\137", "\229\174\136\232\161\155", "Base.Hat_Army", npc(function(p, N) N.commandAll(p, "guard") end))
act("team", "tRoam", "\229\133\168\233\171\148\232\135\170\231\148\177\230\180\187\229\139\149", "\233\150\146\233\128\155", "Base.Hat_BaseballCap", npc(function(p, N) N.commandAll(p, "roam") end))
local function mouseSquare(p)
    local z = floor(p:getZ())
    return screenToIsoX(0, getMouseX(), getMouseY(), z), screenToIsoY(0, getMouseX(), getMouseY(), z), z
end
act("team", "tGo", "\233\154\138\228\188\141\229\142\187\233\188\160\230\168\153\230\140\135\231\154\132\229\156\176\230\150\185", "\233\129\142\229\142\187", "Base.Map", npc(function(p, N)
    local x, y, z = mouseSquare(p)
    N.teamGo(p, x, y, z, false)
end))
act("team", "tHold", "\233\154\138\228\188\141\229\174\136\228\189\143\233\188\160\230\168\153\230\140\135\231\154\132\229\156\176\230\150\185", "\229\174\136\233\130\163\232\163\161", "Base.Sandbag", npc(function(p, N)
    local x, y, z = mouseSquare(p)
    N.teamGo(p, x, y, z, true)
end))
act("team", "tFight", "\229\133\168\233\171\148\233\150\139\231\129\171 / \229\129\156\231\129\171", "\233\150\139\231\129\171", "Base.Pistol", npc(function(p, N)
    local on = not Q.teamFights(p)
    for _, f in ipairs(ET.followers(p)) do if N.isMine(f) then f.fight = on end end
    say(p, on and "\229\133\168\233\171\148\239\188\154\232\166\139\229\136\176\230\174\173\229\177\141\229\176\177\230\137\147" or "\229\133\168\233\171\148\229\129\156\231\129\171\239\188\154\228\184\141\228\184\187\229\139\149\230\148\187\230\147\138")
end), function(p) return Q.teamFights(p) end)
act("team", "tHeal", "\229\133\168\233\154\138\230\178\187\231\153\130\239\188\136\229\130\183\227\128\129\233\164\147\227\128\129\230\184\180\227\128\129\231\180\175\239\188\137", "\230\178\187\233\154\138\229\143\139", "Base.Bandage", npc(function(p, N)
    local n = 0
    for _, o in ipairs(N.live) do if N.isMine(o.f) and N.healOne(o) then n = n + 1 end end
    say(p, "\230\178\187\229\165\189\228\186\134 " .. n .. " \229\128\139\228\186\186")
end))
act("team", "soldiers", "\229\143\172\229\150\154\229\163\171\229\133\181\239\188\136\230\140\137\229\163\171\229\133\181\233\160\129\231\154\132\232\168\173\231\189\174\239\188\137", "\229\163\171\229\133\181", "Base.Hat_SPHhelmet", function(p)
    ET.summonSoldiers(p, data(p).soldierOpts or { count = 5, outfit = 1, weapon = 1 })
end)
act("team", "pTeam", "\230\137\147\233\150\139\227\128\140\230\136\145\231\154\132\233\154\138\228\188\141\227\128\141\233\160\129", "\233\154\138\228\188\141", "Base.Clipboard", openPage("follow"))
-- \231\137\169\229\147\129
act("gear", "refill", "\232\163\157\230\187\191\230\137\139\228\184\138\230\167\141\231\154\132\229\189\136\229\140\163", "\232\163\157\230\187\191", "Base.556Clip", function(p) ET.refillGun(p) end)
act("gear", "giveAmmo", "\231\181\166\230\137\139\228\184\138\231\154\132\230\167\141\228\184\128\230\137\185\229\189\136\232\151\165", "\231\181\166\229\189\136\232\151\165", "Base.556Box", function(p) ET.giveAmmoForHeld(p) end)
act("gear", "repair", "\228\191\174\229\165\189\230\137\139\230\140\129\231\137\169\229\147\129", "\228\191\174\229\165\189", "Base.DuctTape", function(p) ET.repairHeld(p) end)
act("gear", "repairAll", "\228\191\174\229\165\189\232\186\171\228\184\138\229\133\168\233\131\168\231\137\169\229\147\129", "\229\133\168\228\191\174\229\165\189", "Base.Toolbox", function(p) ET.repairAll(p) end)
act("gear", "dup", "\232\164\135\232\163\189\230\137\139\230\140\129\231\137\169\229\147\129", "\232\164\135\232\163\189", "Base.SheetPaper2", function(p) ET.duplicateHeld(p) end)
act("gear", "fresh", "\232\186\171\228\184\138\233\163\159\231\137\169\232\174\138\230\150\176\233\174\174", "\228\191\157\233\174\174", "Base.Apple", function(p) ET.freshFood(p) end)
act("gear", "loot", "\230\144\156\229\136\174 15 \230\160\188\229\133\167\231\154\132\229\174\185\229\153\168", "\230\144\156\229\136\174", "Base.Bag_DuffelBag", function(p) ET.lootNearby(p, 15) end)
act("gear", "pickup", "\230\146\191\232\181\183 10 \230\160\188\229\133\167\229\156\176\228\184\138\231\154\132\231\137\169\229\147\129", "\230\146\191\230\157\177\232\165\191", "Base.Garbagebag", function(p) ET.pickupGround(p, 10) end)
act("gear", "stack", "\229\173\152\233\128\178\233\153\132\232\191\145\231\174\177\229\173\144\239\188\136\231\174\177\229\173\144\232\163\161\229\183\178\230\156\137\229\144\140\230\172\190\231\154\132\239\188\137", "\229\173\152\231\174\177\229\173\144", "Base.Bag_ToolBag", function(p) ET.stackNearby(p, 7, false) end)
act("gear", "stackKind", "\230\140\137\231\168\174\233\161\158\229\173\152\233\128\178\233\153\132\232\191\145\231\174\177\229\173\144", "\230\173\184\233\161\158", "Base.Briefcase", function(p) ET.stackNearby(p, 7, true) end)
act("gear", "pBooks", "\230\137\147\233\150\139\227\128\140\230\155\184\231\177\141 \194\183 \233\133\141\230\150\185\227\128\141\233\160\129", "\230\155\184\231\177\141", "Base.MechanicMag1", openPage("books"))
act("gear", "pFind", "\230\137\147\233\150\139\227\128\140\233\153\132\232\191\145\230\137\190\230\157\177\232\165\191\227\128\141\233\160\129", "\230\137\190\230\157\177\232\165\191", "Base.MagnifyingGlass", openPage("find"))
act("gear", "pItems", "\230\137\147\233\150\139\227\128\140\229\133\168\233\131\168\231\137\169\229\147\129\227\128\141\233\160\129", "\231\137\169\229\147\129", "Base.Newspaper", openPage("items"))
-- \232\187\138\232\188\155
act("car", "carRepair", "\228\191\174\229\165\189\231\149\182\229\137\141\232\187\138\232\188\155", "\228\191\174\232\187\138", "Base.Wrench", function(p) ET.vehicleRepair(p) end)
act("car", "carFuel", "\231\149\182\229\137\141\232\187\138\232\188\155\229\138\160\230\187\191\230\178\185", "\229\138\160\230\178\185", "Base.PetrolCan", function(p) ET.vehicleFuel(p) end)
act("car", "carMax", "\231\149\182\229\137\141\232\187\138\232\188\155\228\184\128\233\141\181\230\187\191\233\133\141", "\230\187\191\233\133\141", "Base.EngineParts", function(p) ET.maxOutVehicle(p) end)
act("car", "carKey", "\231\181\166\231\149\182\229\137\141\232\187\138\232\188\155\231\154\132\233\145\176\229\140\153", "\233\145\176\229\140\153", "Base.CarKey", function(p) ET.vehicleKey(p) end)
act("car", "carLight", "\233\150\139 / \233\151\156\232\187\138\231\135\136", "\232\187\138\231\135\136", "Base.CarBattery1", withCar(function(p, v)
    v:setHeadlightsOn(not v:getHeadlightsOn())
end))
act("car", "carWash", "\230\180\151\232\187\138", "\230\180\151\232\187\138", "Base.Sponge", withCar(function(p, v) ET.washVehicle(v); say(p, "\232\187\138\230\180\151\228\185\190\230\183\168\228\186\134") end))
act("car", "carUnlock", "\233\150\139\231\149\182\229\137\141\232\187\138\232\188\155\231\154\132\233\142\150", "\233\150\139\232\187\138\233\142\150", "Base.Screwdriver", withCar(function(p, v)
    ET.unlockVehicle(v, false); say(p, "\232\187\138\233\150\128\229\146\140\229\190\140\229\130\153\231\174\177\233\131\189\233\150\139\228\186\134")
end))
act("car", "wrecks", "\230\184\133\230\142\137 40 \230\160\188\229\133\167\231\135\146\230\175\128\227\128\129\230\146\158\230\175\128\231\154\132\232\187\138", "\230\184\133\230\174\152\233\170\184", "Base.ScrapMetal", function(p) ET.clearWrecks(p, 40) end)
act("car", "pVehicle", "\230\137\147\233\150\139\227\128\140\232\187\138\232\188\155\227\128\141\233\160\129", "\232\187\138\232\188\155", "Base.CarBatteryCharger", openPage("vehicle"))
-- \228\184\150\231\149\140
act("world", "kill30", "\230\147\138\230\174\186 30 \230\160\188\229\133\167\231\154\132\230\174\173\229\177\141", "\230\184\133\229\160\180", "Base.PipeBomb", function(p) ET.killZombies(p, 30) end)
act("world", "freeze30", "\229\135\141\231\181\144 30 \230\160\188\229\133\167\231\154\132\230\174\173\229\177\141", "\229\135\141\231\181\144", "Base.Icecream", function(p) ET.freezeZombies(p, 30, true) end)
act("world", "unfreeze", "\232\167\163\229\135\141\230\174\173\229\177\141", "\232\167\163\229\135\141", "Base.Lighter", function(p) ET.freezeZombies(p, 60, false) end)
act("world", "corpses", "\230\184\133\230\142\137 30 \230\160\188\229\133\167\231\154\132\229\177\141\233\171\148", "\230\184\133\229\177\141\233\171\148", "Base.Shovel", function(p) ET.clearCorpses(p, 30) end)
act("world", "blood", "\230\147\166\230\142\137 30 \230\160\188\229\133\167\231\154\132\232\161\128\232\183\161", "\230\147\166\232\161\128", "Base.Mop", function(p) ET.cleanBlood(p, 30) end)
act("world", "unlock", "\230\137\147\233\150\139 10 \230\160\188\229\133\167\231\154\132\233\142\150", "\233\150\139\233\142\150", "Base.KeyRing", function(p) ET.unlockNearby(p, 10) end)
act("world", "fire", "\230\146\178\230\187\133 30 \230\160\188\229\133\167\231\154\132\231\129\171", "\230\187\133\231\129\171", "Base.Extinguisher", function(p) ET.extinguish(p, 30) end)
act("world", "noon", "\232\170\191\229\136\176\228\184\173\229\141\136 12 \233\187\158", "\228\184\173\229\141\136", "Base.LightBulb", function(p) ET.setHour(p, 12) end)
act("world", "night", "\232\170\191\229\136\176\229\141\138\229\164\156 0 \233\187\158", "\229\141\138\229\164\156", "Base.Candle", function(p) ET.setHour(p, 0) end)
act("world", "rain", "\229\129\156\230\173\162\228\184\139\233\155\168", "\233\155\168\229\129\156", "Base.UmbrellaBlack", function(p) ET.stopWeather(p) end)
act("world", "farmWater", "\231\181\166 15 \230\160\188\229\133\167\231\154\132\228\189\156\231\137\169\230\190\134\230\176\180", "\230\190\134\230\176\180", "Base.WateredCan", function(p) ET.more.farmDo(p, "water", 15) end)
act("world", "farmHarvest", "\230\148\182\231\141\178 15 \230\160\188\229\133\167\230\136\144\231\134\159\231\154\132\228\189\156\231\137\169", "\230\148\182\231\141\178", "Base.HandScythe", function(p) ET.more.farmDo(p, "harvest", 15) end)
act("world", "trees", "\231\160\141\229\128\146 5 \230\160\188\229\133\167\231\154\132\230\168\185", "\231\160\141\230\168\185", "Base.Axe", function(p) ET.more.fellTrees(p, 5) end)
-- \231\149\140\233\157\162
act("ui", "save", "\231\171\139\229\141\179\229\173\152\230\170\148", "\229\173\152\230\170\148", "Base.Disc_Retail", function(p) ET.saveNow(p) end)
act("ui", "info", "\233\161\175\231\164\186 / \233\154\177\232\151\143\228\191\161\230\129\175\233\157\162\230\157\191", "\233\157\162\230\157\191", "Base.Notebook", function(p)
    local u = ET.ui(p); u.infoHud = not u.infoHud; ET.showInfoHud(p, u.infoHud)
end, function(p) return ET.ui(p).infoHud == true end)
act("ui", "qbHud", "\233\161\175\231\164\186 / \233\154\177\232\151\143\229\191\171\230\141\183\230\172\132", "\229\191\171\230\141\183\230\172\132", "Base.Belt2", function(p)
    local q = ET.qb(p); q.show = not q.show; ET.qbShowHud(p, q.show)
end)
act("ui", "qbNext", "\229\191\171\230\141\183\230\172\132\228\184\139\228\184\128\233\160\129", "\228\184\139\228\184\128\233\160\129", "Base.Book", function(p) Q.setPage(p, ET.qb(p).page + 1) end)
act("ui", "qbPrev", "\229\191\171\230\141\183\230\172\132\228\184\138\228\184\128\233\160\129", "\228\184\138\228\184\128\233\160\129", "Base.Book", function(p) Q.setPage(p, ET.qb(p).page - 1) end)
for i = 1, Q.PAGES do
    act("ui", "qbP" .. i, "\229\191\171\230\141\183\230\172\132\231\172\172 " .. i .. " \233\160\129", "\231\172\172" .. i .. "\233\160\129", "Base.Book", function(p) Q.setPage(p, i) end)
end

function Q.teamFights(p)
    for _, f in ipairs(ET.followers(p)) do if ET.npc.isMine(f) and f.fight then return true end end
    return false
end

-- =====================================================================
-- \231\134\177\233\141\181\239\188\136\233\151\156\230\142\137\228\191\174\230\148\185\229\153\168\231\170\151\229\143\163\230\153\130\231\148\159\230\149\136\239\188\137\227\128\130\229\143\175\228\187\165\229\184\182 Ctrl / Alt / Shift\239\188\154\229\173\152\230\136\144 \233\141\181 + 1000 \195\151 \231\181\132\229\144\136
-- =====================================================================
local MOD_CTRL, MOD_ALT, MOD_SHIFT = 1000, 2000, 4000
local function isModKey(k)
    return k == Keyboard.KEY_LCONTROL or k == Keyboard.KEY_RCONTROL or k == Keyboard.KEY_LMENU or k == Keyboard.KEY_RMENU
        or k == Keyboard.KEY_LSHIFT or k == Keyboard.KEY_RSHIFT
end
local function mods()
    return (isCtrlKeyDown() and MOD_CTRL or 0) + (isAltKeyDown() and MOD_ALT or 0) + (isShiftKeyDown() and MOD_SHIFT or 0)
end

function ET.hotkeys(player)
    local d = data(player)
    if not d.hotkeys then
        d.hotkeys = {}
        -- \232\136\138\231\137\136\230\156\172\231\154\132\227\128\140Home \233\141\181\229\130\179\233\128\129\229\136\176\233\188\160\230\168\153\228\189\141\231\189\174\227\128\141\233\150\139\233\151\156\233\129\183\231\167\187\233\129\142\228\190\134
        if d.mouseTele then d.hotkeys.teleMouse = (Keyboard and Keyboard.KEY_HOME) or 199 end
    end
    return d.hotkeys
end

function ET.keyName(code)
    if not code then return "\230\156\170\232\168\173\231\189\174" end
    local m = floor(code / 1000)
    local key = code - m * 1000
    local s = ""
    if m % 2 == 1 then s = s .. "Ctrl+" end
    if floor(m / 2) % 2 == 1 then s = s .. "Alt+" end
    if floor(m / 4) % 2 == 1 then s = s .. "Shift+" end
    local n = getKeyName(key)
    return s .. ((n and n ~= "") and n or ("\233\141\181 " .. key))
end

-- \232\191\148\229\155\158 true \232\161\168\231\164\186\233\128\153\229\128\139\233\141\181\232\162\171\231\134\177\233\141\181\231\148\168\230\142\137\228\186\134
function ET.handleHotkey(player, key)
    local hk = ET.hotkeys(player)
    local function run(code)
        local hit = false
        for _, a in ipairs(ET.HotkeyActions) do
            if hk[a[1]] == code then hit = true; Q.runAction(player, a) end
        end
        return hit
    end
    local m = mods()
    if m > 0 and run(key + m) then return true end
    return run(key)                -- \232\183\145\230\173\165\230\153\130\230\140\137\232\145\151 Shift\239\188\140\230\178\146\230\156\137\231\181\132\229\144\136\233\141\181\229\176\177\230\140\137\230\153\174\233\128\154\233\141\181\231\174\151
end

function Q.runAction(player, a)
    if not Q.allowed(a) then
        if ET.needKey() then ET.askKey(function() Q.runAction(player, a) end) else warn(player, ET.locked() and "\233\128\153\229\128\139\229\143\170\230\156\137\230\156\141\228\184\187\229\146\140\231\174\161\231\144\134\229\147\161\232\131\189\231\148\168" or "\233\128\153\229\128\139\232\166\129\229\156\168\230\168\161\231\181\132\232\163\161\229\139\190\228\184\138\227\128\140\228\191\174\230\148\185\229\153\168\227\128\141\230\137\141\232\131\189\231\148\168") end
        return
    end
    local ok, err = pcall(a[3], player)
    if not ok then
        print("[EndTrainer] \229\139\149\228\189\156 " .. a[2] .. ": " .. tostring(err))
        warn(player, "\227\128\140" .. a[2] .. "\227\128\141\230\178\146\229\129\154\230\136\144\239\188\140\232\169\179\230\131\133\232\166\139 console.txt")
    end
end

-- \231\134\177\233\141\181\233\160\129\231\173\137\229\190\133\230\140\137\233\141\181\230\153\130\232\170\191\231\148\168\239\188\155\232\191\148\229\155\158 true = \230\148\182\229\136\176\228\186\134
function ET.captureKey(player, key, toggleKey)
    local id = ET.bindWait
    if not id then return false end
    if isModKey(key) then return true end                  -- \229\143\170\230\140\137\228\186\134 Ctrl / Alt / Shift\239\188\154\231\185\188\231\186\140\231\173\137
    ET.bindWait = nil
    if key ~= Keyboard.KEY_ESCAPE and key ~= toggleKey then
        local code = key + mods()
        if Q.keyIndex(code) and ET.qb(player).takeover then
            warn(player, "\230\149\184\229\173\151\233\141\181\230\173\184\229\191\171\230\141\183\230\172\132\231\148\168\239\188\140\230\143\155\228\184\128\229\128\139\233\141\181\239\188\136\230\136\150\232\128\133\229\138\160\228\184\138 Ctrl / Shift\239\188\137")
        else
            local hk = ET.hotkeys(player)
            for k, v in pairs(hk) do if v == code then hk[k] = nil end end   -- \228\184\128\229\128\139\233\141\181\229\143\170\231\182\129\228\184\128\229\128\139\229\138\159\232\131\189
            hk[id] = code
            local a = Q.actionById[id]
            say(player, (a and a[2] or id) .. "\239\188\154" .. ET.keyName(code))
        end
    end
    if ET.window then ET.window:showPage(ET.page) end
    return true
end

-- =====================================================================
-- \231\137\169\229\147\129\231\154\132\232\178\188\229\156\150\229\146\140\229\144\141\229\173\151
-- =====================================================================
local function scriptOf(fullType)
    local ok, s = pcall(function() return getScriptManager():FindItem(fullType) end)
    return ok and s or nil
end

Q.nameCache = {}
function ET.qbName(fullType)
    local n = Q.nameCache[fullType]
    if n then return n end
    local s = scriptOf(fullType)
    n = s and s:getDisplayName() or fullType
    Q.nameCache[fullType] = n
    return n
end

ET.qbTexCache = ET.qbTexCache or {}
function ET.qbTexture(fullType)
    if not fullType then return nil end
    if type(fullType) == "function" then return fullType() end         -- \231\143\190\229\143\150\231\154\132\232\178\188\229\156\150
    if type(fullType) ~= "string" then return fullType end             -- \231\155\180\230\142\165\231\181\166\231\154\132\232\178\188\229\156\150
    local c = ET.qbTexCache[fullType]
    if c ~= nil then return c or nil end
    local e = { full = fullType, script = scriptOf(fullType) }
    if e.script then
        e.icon = e.script:getIcon()
        local ift = e.script:getIconsForTexture()
        if ift and not ift:isEmpty() then e.icon = ift:get(0) end
    end
    local tex = e.script and ET.itemTexture(e) or nil
    ET.qbTexCache[fullType] = tex or false
    return tex
end

-- =====================================================================
-- \232\168\173\231\189\174\227\128\130\230\175\143\233\160\129\231\154\132\230\160\188\229\173\144\239\188\154pages[\233\160\129].slots[\230\160\188] = \231\137\169\229\147\129\233\161\158\229\158\139 / { s = \230\153\186\232\131\189\230\160\188 } / { a = \229\139\149\228\189\156 }
-- =====================================================================
local function S(id) return { s = id } end
local function A(id) return { a = id } end
Q.Templates = {
    { "\231\148\159\229\173\152", "\232\191\145\230\136\176\227\128\129\230\167\141\227\128\129\230\143\155\229\189\136\227\128\129\230\138\149\230\147\178\227\128\129\229\144\131\227\128\129\229\150\157\227\128\129\229\140\133\231\180\174\227\128\129\229\144\131\232\151\165\227\128\129\230\137\139\233\155\187\227\128\129\231\169\186\230\137\139",
      { S "melee", S "gun", S "reload", S "throw", S "eat", S "drink", S "bandage", S "pills", S "light", S "hands" } },
    { "\233\154\138\228\188\141", "\232\183\159\233\154\168\227\128\129\229\190\133\229\145\189\227\128\129\229\174\136\232\161\155\227\128\129\229\142\187\233\188\160\230\168\153\232\153\149\227\128\129\229\174\136\228\189\143\233\188\160\230\168\153\232\153\149\227\128\129\229\143\172\229\155\158\227\128\129\233\150\139\231\129\171/\229\129\156\231\129\171\227\128\129\229\133\168\233\154\138\230\178\187\231\153\130\227\128\129\229\143\172\229\150\154\229\163\171\229\133\181\227\128\129\233\154\138\228\188\141\233\160\129",
      { A "tFollow", A "tStay", A "tGuard", A "tGo", A "tHold", A "recall", A "tFight", A "tHeal", A "soldiers", A "pTeam" } },
    { "\228\189\156\229\188\138", "\228\184\138\229\184\157\227\128\129\233\154\177\232\186\171\227\128\129\231\132\161\233\153\144\229\189\136\232\151\165\227\128\129\231\132\161\233\153\144\232\128\144\229\138\155\227\128\129\229\191\171\232\183\145\227\128\129\231\169\191\231\137\134\227\128\129\228\184\128\230\147\138\229\191\133\230\174\186\227\128\129\230\187\191\231\139\128\230\133\139\227\128\129\230\184\133\229\160\180\227\128\129\229\130\179\233\128\129\229\136\176\233\188\160\230\168\153",
      { A "god", A "invis", A "ammo", A "endur", A "fast", A "noclip", A "oneHit", A "full", A "kill30", A "teleMouse" } },
    { "\233\150\139\232\187\138", "\228\191\174\232\187\138\227\128\129\229\138\160\230\178\185\227\128\129\230\187\191\233\133\141\227\128\129\232\187\138\231\135\136\227\128\129\230\180\151\232\187\138\227\128\129\233\150\139\232\187\138\233\142\150\227\128\129\233\145\176\229\140\153\227\128\129\232\187\138\232\188\155\233\160\129",
      { A "carRepair", A "carFuel", A "carMax", A "carLight", A "carWash", A "carUnlock", A "carKey", A "pVehicle" } },
    { "\229\185\185\230\180\187", "\231\160\141\230\168\185\227\128\129\231\156\139\230\155\184\227\128\129\230\137\139\233\155\187\227\128\129\229\187\186\231\175\137\230\168\161\229\188\143\227\128\129\228\191\174\229\165\189\230\137\139\230\140\129\227\128\129\228\191\174\229\165\189\229\133\168\233\131\168\227\128\129\230\144\156\229\136\174\227\128\129\230\146\191\230\157\177\232\165\191\227\128\129\233\150\139\233\142\150\227\128\129\228\191\157\233\174\174",
      { S "chop", S "read", S "light", A "buildmode", A "repair", A "repairAll", A "loot", A "pickup", A "unlock", A "fresh" } },
}
local function copySlots(list)
    local t = {}
    for i, e in pairs(list) do t[i] = type(e) == "table" and { s = e.s, a = e.a } or e end
    return t
end

function ET.qb(player)
    local d = data(player)
    local q = d.quickbar
    if not q then q = { show = true, takeover = true, autoSpawn = false }; d.quickbar = q end
    if q.v ~= 4 then
        -- \232\136\138\231\137\136\229\143\170\230\156\137\228\184\128\233\160\129\239\188\154\229\142\159\228\190\134\231\182\129\229\165\189\231\154\132\230\157\177\232\165\191\230\148\190\229\156\168\231\172\172 1 \233\160\129\239\188\140\229\190\140\233\157\162\229\185\190\233\160\129\229\133\136\230\148\190\229\165\189\229\184\184\231\148\168\231\154\132
        if not q.vanillaV3 then q.vanillaPos = "left"; q.x, q.y = nil, nil end
        q.vanillaPos = q.vanillaPos or "left"
        local first = {}
        for i, ft in pairs(q.slots or {}) do if type(ft) == "string" then first[i] = ft end end
        q.pages = {
            { name = "\229\184\184\231\148\168", slots = first },
            { name = "\233\154\138\228\188\141", slots = copySlots(Q.Templates[2][3]) },
            { name = "\228\189\156\229\188\138", slots = copySlots(Q.Templates[3][3]) },
            { name = "\229\185\185\230\180\187", slots = copySlots(Q.Templates[5][3]) },
        }
        if not ET.has("trainer") then for i = 2, 4 do q.pages[i] = { name = "\231\172\172 " .. i .. " \233\160\129", slots = {} } end end
        q.page = 1
        q.slots, q.vanillaV2, q.vanillaV3, q.hideVanilla, q.posV2 = nil, nil, nil, nil, nil
        q.size, q.alpha, q.rows, q.lock = 52, 100, 1, false
        q.v = 4
    end
    return q
end

-- \230\179\168\230\132\143\239\188\154\233\128\153\229\128\139\233\129\138\230\136\178\231\154\132 Lua \232\163\161 -1 % 5 \231\173\137\230\150\188 -1\239\188\136\229\146\140\230\153\174\233\128\154 Lua \228\184\141\228\184\128\230\168\163\239\188\137\239\188\140\230\137\128\228\187\165\229\133\136\229\138\160\228\184\128\229\156\136\229\134\141\229\143\150\228\189\153
local function wrapPage(n) return (n - 1 + Q.PAGES * 20) % Q.PAGES + 1 end
Q.wrapPage = wrapPage
-- row 1 = \231\149\182\229\137\141\233\160\129\239\188\140row 2 = \228\184\138\233\157\162\233\130\163\228\184\128\232\161\140\239\188\136\228\184\139\228\184\128\233\160\129\239\188\137
function Q.pageOf(q, row) return wrapPage(q.page + (row or 1) - 1) end
function Q.slots(q, row) return q.pages[Q.pageOf(q, row)].slots end

function Q.setPage(player, n)
    local q = ET.qb(player)
    q.page = wrapPage(n)
    if ET.qbHud then ET.qbHud.lastInfo = 0; ET.qbHud.toastAt = now() end
    if not ET.qbHud then say(player, "\229\191\171\230\141\183\230\172\132\231\172\172 " .. q.page .. " \233\160\129\239\188\154" .. q.pages[q.page].name) end
end

-- \229\191\171\230\141\183\230\172\132\228\184\138\230\148\190\232\145\151\231\154\132\231\137\169\229\147\129\233\161\158\229\158\139\239\188\136\230\149\180\231\144\134\231\174\177\229\173\144\230\153\130\231\149\153\229\156\168\232\186\171\228\184\138\239\188\137
function Q.itemTypes(player)
    local out = {}
    for _, pg in ipairs(ET.qb(player).pages) do
        for i = 1, ET.QB_SLOTS do if type(pg.slots[i]) == "string" then table.insert(out, pg.slots[i]) end end
    end
    return out
end

-- \228\184\128\230\160\188\232\163\161\230\148\190\231\154\132\230\157\177\232\165\191\229\143\171\228\187\128\233\186\188
function Q.entryName(e)
    if type(e) == "string" then return ET.qbName(e) end
    if e and e.s and Q.smartById[e.s] then return "\230\153\186\232\131\189\230\160\188\239\188\154" .. Q.smartById[e.s].text end
    if e and e.a and Q.actionById[e.a] then return Q.actionById[e.a][2] end
    return "\239\188\136\231\169\186\239\188\137"
end

-- \230\148\190\233\128\178\231\149\182\229\137\141\233\160\129\231\172\172\228\184\128\229\128\139\231\169\186\230\160\188\239\188\155\230\187\191\228\186\134\229\176\177\229\145\138\232\168\180\231\142\169\229\174\182
function Q.bindFree(player, id)
    local s = Q.slots(ET.qb(player))
    for i = 1, ET.QB_SLOTS do if s[i] == nil then ET.qbSet(player, i, { a = id }); return i end end
    warn(player, "\229\191\171\230\141\183\230\172\132\233\128\153\228\184\128\233\160\129\230\187\191\228\186\134\239\188\140\229\133\136\230\184\133\230\142\137\228\184\128\230\160\188\230\136\150\232\128\133\230\143\155\228\184\128\233\160\129")
end

function ET.qbSet(player, i, entry, page, quiet)
    local q = ET.qb(player)
    q.pages[page or q.page].slots[i] = entry
    if ET.qbHud then ET.qbHud.lastInfo = 0 end
    if quiet then return end
    if entry then say(player, "\229\191\171\230\141\183\233\141\181 " .. ET.qbKeyLabel(i) .. "\239\188\154" .. Q.entryName(entry))
    else say(player, "\229\191\171\230\141\183\233\141\181 " .. ET.qbKeyLabel(i) .. " \229\183\178\230\184\133\231\169\186") end
end

-- =====================================================================
-- \232\186\171\228\184\138\231\154\132\230\157\177\232\165\191\239\188\136\228\184\128\230\172\161\230\142\131\229\174\140\239\188\140\229\164\167\229\174\182\229\133\177\231\148\168\239\188\137
-- =====================================================================
local function classify(it)
    if instanceof(it, "HandWeapon") then
        if it:isRanged() then return "gun" end
        if it:getPhysicsObject() ~= nil or it:getExplosionRange() > 0 or it:getFireRange() > 0 or it:getSmokeRange() > 0 then return "throw" end
        return "melee"
    end
    if instanceof(it, "Food") then
        if it:getType() == "Antibiotics" then return "pill" end
        if it:hasTag(ItemTag.SMOKABLE) then return "smoke" end
        return "food"
    end
    if it:isCanBandage() then return "bandage" end
    if it:hasTag(ItemTag.CONSUMABLE) and instanceof(it, "DrainableComboItem") then return "pill" end
    if instanceof(it, "Radio") then return "radio" end
    if instanceof(it, "Moveable") then return "moveable" end
    if it:canBeActivated() and it:getLightStrength() > 0 then return "light" end
    if it:getMaxAmmo() > 0 then return "mag" end
    if it:getFluidContainer() then return "fluid" end
    if it:IsMap() then return "map" end
    if instanceof(it, "Literature") then return "book" end
    if instanceof(it, "InventoryContainer") then return "bag" end
    if it:IsClothing() then return "clothes" end
    return "other"
end
Q.classify = classify

local function condOf(it)
    local mx = it:getConditionMax()
    return mx > 0 and it:getCondition() / mx or 1
end

-- \229\144\140\228\184\128\231\168\174\231\137\169\229\147\129\230\156\137\229\165\189\229\185\190\228\187\182\230\153\130\231\148\168\229\147\170\228\187\182\239\188\154\230\137\139\228\184\138\231\154\132 > \230\178\146\229\163\158\231\154\132 > \230\178\146\231\136\155\231\154\132 / \230\156\137\230\176\180\231\154\132 > \232\128\144\228\185\133\233\171\152\231\154\132
local function rank(it, ix)
    local s = condOf(it)
    if it == ix.h1 or it == ix.h2 then s = s + 100 end
    if it:isBroken() then s = s - 50 end
    if instanceof(it, "Food") then
        if it:isRotten() then s = s - 20 elseif not it:isFresh() then s = s + 1 end      -- \229\191\171\229\163\158\231\154\132\229\133\136\229\144\131
    else
        local fc = it:getFluidContainer()
        if fc then s = s + (fc:isEmpty() and -10 or fc:getAmount()) end
        if it:IsDrainable() then s = s + it:getCurrentUsesFloat() end
    end
    return s
end

-- \230\173\184\233\161\158\229\143\170\231\156\139\231\137\169\229\147\129\233\161\158\229\158\139\239\188\140\229\144\140\228\184\128\231\168\174\230\173\184\228\184\128\230\172\161\229\176\177\232\168\152\228\189\143\239\188\155\229\144\140\230\172\190\232\163\161\230\140\145\229\147\170\228\187\182\239\188\140\231\148\168\229\136\176\230\153\130\230\137\141\230\175\148\232\188\131\227\128\130\232\131\140\229\140\133\232\163\161\230\156\137\229\185\190\229\141\131\228\187\182\230\157\177\232\165\191\228\185\159\230\142\131\229\190\151\229\139\149
local KIND, BAG = {}, {}
local function learn(it, ft)
    KIND[ft] = not it:isHidden() and classify(it)
    BAG[ft] = instanceof(it, "InventoryContainer")
    return KIND[ft]
end

function Q.scan(p)
    local n, cls, first, more = {}, {}, {}, {}
    local ix = { n = n, cls = cls, h1 = p:getPrimaryHandItem(), h2 = p:getSecondaryHandItem() }
    local function walk(cont)
        local items = cont:getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            local ft = it:getFullType()
            local c = KIND[ft]
            if c == nil then c = learn(it, ft) end
            if c then
                local k = n[ft]
                if not k then n[ft], first[ft] = 1, it
                else
                    n[ft] = k + 1
                    local m = more[ft]
                    if not m then m = {}; more[ft] = m end
                    m[#m + 1] = it
                end
                local l = cls[c]
                if not l then l = {}; cls[c] = l end
                l[#l + 1] = it
            end
            if BAG[ft] then walk(it:getInventory()) end
        end
    end
    walk(p:getInventory())
    ix.by = setmetatable({}, { __index = function(t, ft)
        local b = first[ft]
        if not b then return nil end
        local m = more[ft]
        if m then
            local bs = rank(b, ix)
            for _, it in ipairs(m) do
                local r = rank(it, ix)
                if r > bs then b, bs = it, r end
            end
        end
        t[ft] = b
        return b
    end })
    return ix
end

function ET.qbCount(player, fullType)
    local n = 0
    forEachItem(player:getInventory(), function(it) if it:getFullType() == fullType then n = n + 1 end end)
    return n
end

local function best(list, score)
    local b, bs = nil, nil
    for _, it in ipairs(list or {}) do
        local s = score(it)
        if s and (not bs or s > bs) then b, bs = it, s end
    end
    return b
end

-- =====================================================================
-- \229\144\132\231\168\174\230\157\177\232\165\191\230\128\142\233\186\188\231\148\168
-- =====================================================================
-- \229\142\159\231\137\136\229\143\179\233\141\181\232\143\156\229\150\174\239\188\136ISInventoryPaneContextMenu\239\188\137\229\156\168\233\129\138\230\136\178\230\150\135\228\187\182\229\164\190\232\163\161\230\175\148\228\191\174\230\148\185\229\153\168\230\153\154\232\188\137\229\133\165\239\188\140\228\184\141\232\131\189\229\156\168\233\128\153\232\163\161\229\133\136\229\173\152\232\181\183\228\190\134\239\188\140\231\148\168\229\136\176\230\153\130\230\137\141\229\143\150
local function moodle(p, m) return p:getMoodles():getMoodleLevel(m) end
local function busy(p)
    local q = ISTimedActionQueue.queues[p]
    return q ~= nil and #q.queue > 0
end

-- \231\189\144\233\160\173\227\128\129\230\177\189\230\176\180\233\128\153\233\161\158\232\166\129\229\133\136\230\137\147\233\150\139\231\154\132\239\188\154\232\191\148\229\155\158\232\131\189\228\184\141\232\131\189\230\137\147\233\150\139\239\188\136\233\133\141\230\150\185\239\188\137
local function openingRecipe(p, it)
    local name = it:getOpeningRecipe()
    local r = name and getScriptManager():getCraftRecipe(name)
    if not r then return nil end
    local logic = HandcraftLogic.new(p, nil, nil)
    logic:setContainers(ISInventoryPaneContextMenu.getContainers(p))
    logic:setRecipeFromContextClick(r, it)
    return logic:canPerformCurrentRecipe() and r or nil
end

local function hungerOf(it) return -it:getHungerChange() end

-- part\239\188\154\229\144\131\229\164\154\229\176\145\239\188\1361 / 0.5 / 0.25\239\188\137\239\188\140\228\184\141\229\175\171 = \230\140\137\231\143\190\229\156\168\230\156\137\229\164\154\233\164\147\228\190\134\229\144\131\239\188\140\228\184\141\230\181\170\232\178\187
local function eat(p, it, part)
    local pn = p:getPlayerNum()
    if moodle(p, MoodleType.FOOD_EATEN) >= 3 then warn(p, "\229\164\170\233\163\189\228\186\134\239\188\140\229\144\131\228\184\141\228\184\139"); return end
    local recipe
    if it:getScriptItem():isCantEat() then
        recipe = openingRecipe(p, it)
        if not recipe then warn(p, "\230\137\147\228\184\141\233\150\139 " .. it:getDisplayName() .. "\239\188\136\231\188\186\233\150\139\231\189\144\229\153\168\228\185\139\233\161\158\231\154\132\229\183\165\229\133\183\239\188\137"); return end
    end
    if not part then
        part = 1
        local h, want = hungerOf(it), p:getStats():get(CharacterStat.HUNGER)
        if h > 0.02 then
            if want < 0.05 then say(p, "\231\143\190\229\156\168\228\184\141\233\164\147"); return end
            part = want >= h * 0.75 and 1 or (want >= h * 0.375 and 0.5 or 0.25)
        end
    end
    ISInventoryPaneContextMenu.eatItem(it, part, pn, recipe, recipe and part * 100 or nil)
end

local function badWater(fc) return fc:isTainted() or fc:contains(Fluid.TaintedWater) end
-- \232\131\189\228\184\141\232\131\189\229\150\157\239\188\154\232\191\148\229\155\158 \232\131\189/\228\184\141\232\131\189, \229\142\159\229\155\160
local function drinkable(p, it)
    local fc = it:getFluidContainer()
    if fc:isEmpty() then return false, "\230\152\175\231\169\186\231\154\132" end
    if fc:getCapacity() > 3 then return false, "\229\164\170\229\164\167\228\186\134\239\188\140\228\184\141\232\131\189\231\171\175\232\181\183\228\190\134\229\150\157" end
    local f = fc:getPrimaryFluid()
    if not f or not (f:isCategory(FluidCategory.Beverage) or fc:isWaterSource()) then return false, "\232\163\161\233\157\162\228\184\141\230\152\175\229\150\157\231\154\132" end
    if fc:isPoisonous() then return false, "\230\156\137\230\175\146\239\188\140\228\184\141\232\131\189\229\150\157" end
    if badWater(fc) then return false, "\230\176\180\228\184\141\228\185\190\230\183\168\239\188\140\229\150\157\228\186\134\230\156\131\231\148\159\231\151\133\239\188\136\229\143\179\233\141\181\229\143\175\228\187\165\231\161\172\229\150\157\239\188\137" end
    return true
end
Q.drinkable = drinkable
local function drink(p, it, part, force)
    local fc = it:getFluidContainer()
    local ok, why = drinkable(p, it)
    if not ok and not (force and not fc:isEmpty()) then warn(p, it:getDisplayName() .. why); return end
    local recipe = it:isSealed() and openingRecipe(p, it) or nil
    if not fc:canPlayerEmpty() and not recipe then warn(p, "\230\137\147\228\184\141\233\150\139 " .. it:getDisplayName()); return end
    if not part then
        local thirst = p:getStats():get(CharacterStat.THIRST)
        if thirst < 0.05 and fc:isWaterSource() then say(p, "\231\143\190\229\156\168\228\184\141\230\184\180"); return end
        part = fc:isWaterSource() and clamp(thirst * 2 / max(0.01, fc:getAmount()), 0.05, 1) or 1
    end
    ISInventoryPaneContextMenu.onDrinkFluid(it, part, p, recipe, it)
end

local function takePill(p, it)
    if it:getType() == "Antibiotics" then ISInventoryPaneContextMenu.eatItem(it, 1, p:getPlayerNum())
    else ISInventoryPaneContextMenu.takePill(it, p:getPlayerNum()) end
end

-- \230\156\128\232\169\178\232\153\149\231\144\134\231\154\132\229\130\183\229\143\163\227\128\130\230\178\146\230\156\137\230\150\176\229\130\183\229\143\163\230\153\130\239\188\140\230\137\190\231\185\131\229\184\182\232\135\159\228\186\134\231\154\132
local function wound(p)
    local part, s = ET.npc.woundPart(p)
    if part and s >= 2 then return part, false end
    local parts = p:getBodyDamage():getBodyParts()
    for i = 0, parts:size() - 1 do
        local b = parts:get(i)
        if b:bandaged() and b:isBandageDirty() then return b, true end
    end
end
local function countWounds(p)
    local n = 0
    local parts = p:getBodyDamage():getBodyParts()
    for i = 0, parts:size() - 1 do
        local b = parts:get(i)
        if (not b:bandaged() and (b:bleeding() or b:deepWounded() or b:bitten() or b:isCut() or b:scratched()))
            or (b:bandaged() and b:isBandageDirty()) then n = n + 1 end
    end
    return n
end
local function bandage(p, it)
    local part, dirty = wound(p)
    if not part then say(p, "\230\178\146\230\156\137\232\166\129\229\140\133\231\180\174\231\154\132\229\130\183\229\143\163"); return end
    if dirty then ISTimedActionQueue.add(ISApplyBandage:new(p, p, nil, part, false)) end
    ISInventoryPaneContextMenu.applyBandage(it, part, p:getPlayerNum())
end

local function toggleLight(p, it)
    if it:isActivated() then ISInventoryPaneContextMenu.onActivateItem(it, p:getPlayerNum()); return end
    if it:IsDrainable() and it:getCurrentUsesFloat() <= 0 then warn(p, it:getDisplayName() .. "\230\178\146\233\155\187\228\186\134"); return end
    if p:isHandItem(it) or p:isAttachedItem(it) or it:isWorn() then ISInventoryPaneContextMenu.onActivateItem(it, p:getPlayerNum()); return end
    ISInventoryPaneContextMenu.equipWeapon(it, false, false, p:getPlayerNum(), true)            -- \230\139\191\229\156\168\229\137\175\230\137\139\228\184\166\230\137\147\233\150\139
end

local function loadMag(p, it)
    if it:getCurrentAmmoCount() >= it:getMaxAmmo() then
        local g = p:getPrimaryHandItem()
        if g and instanceof(g, "HandWeapon") and g:getMagazineType() == it:getFullType() and not g:isContainsClip() then
            ISInventoryPaneContextMenu.onInsertMagazine(p, g, it)
        else say(p, "\229\189\136\229\140\163\230\152\175\230\187\191\231\154\132") end
        return
    end
    local n = ISInventoryPaneContextMenu.transferBullets(p, it:getAmmoType():getItemKey(), it:getCurrentAmmoCount(), it:getMaxAmmo())
    if n <= 0 then warn(p, "\232\186\171\228\184\138\230\178\146\230\156\137\233\128\153\231\168\174\229\173\144\229\189\136"); return end
    ISInventoryPaneContextMenu.transferIfNeeded(p, it)
    ISTimedActionQueue.add(ISLoadBulletsInMagazine:new(p, it, n))
end

local function equip(p, it)
    local hb = getPlayerHotbar(p:getPlayerNum())
    if hb then hb:equipItem(it); return end                -- \229\142\159\231\137\136\231\154\132\230\139\191\232\181\183 / \230\148\182\232\181\183\239\188\154\230\156\131\230\148\190\229\155\158\230\167\141\229\165\151\227\128\129\232\131\140\229\184\182
    if p:isHandItem(it) then ISTimedActionQueue.add(ISUnequipAction:new(p, it, 20))
    else ISInventoryPaneContextMenu.equipWeapon(it, it:isTwoHandWeapon() or it:IsWeapon(), it:isTwoHandWeapon(), p:getPlayerNum()) end
end

-- \232\131\140\229\156\168\232\186\171\228\184\138\231\154\132\229\140\133 isWorn() \230\152\175 false\239\188\140\232\166\129\229\149\143\232\167\146\232\137\178
local function wearing(p, it) return it:isWorn() or p:isEquippedClothing(it) end
local function wearOrTakeOff(p, it)
    if wearing(p, it) then ISTimedActionQueue.add(ISUnequipAction:new(p, it, 50))
    else ISInventoryPaneContextMenu.onWearItems({ it }, p:getPlayerNum()) end
end

local USE = {
    gun = equip, melee = equip, throw = equip, other = equip,
    food = eat, smoke = function(p, it) ISInventoryPaneContextMenu.eatItem(it, 1, p:getPlayerNum()) end,
    fluid = drink, pill = takePill, bandage = bandage, light = toggleLight, mag = loadMag, clothes = wearOrTakeOff,
    map = function(p, it) ISInventoryPaneContextMenu.onCheckMap(it, p:getPlayerNum()) end,
    book = function(p, it) ISInventoryPaneContextMenu.readItem(it, p:getPlayerNum()) end,
    bag = function(p, it) if it:canBeEquipped() then wearOrTakeOff(p, it) else equip(p, it) end end,
    radio = function(p, it) if p:isHandItem(it) then ISRadioWindow.activate(p, it) else equip(p, it) end end,
    moveable = function(p, it)
        local mo = ISMoveableCursor:new(p)
        getCell():setDrag(mo, mo.player)
        mo:setMoveableMode("place")
        mo:tryInitialItem(it)
    end,
}
-- \233\128\153\228\186\155\232\166\129\233\166\172\228\184\138\230\139\191\229\136\176\230\137\139\239\188\140\230\173\163\229\156\168\229\129\154\229\136\165\231\154\132\228\185\159\230\137\147\230\150\183
local URGENT = { gun = true, melee = true, throw = true }

function Q.useItem(p, it, how)
    if it:isBroken() and instanceof(it, "HandWeapon") then warn(p, it:getDisplayName() .. "\229\163\158\228\186\134"); return end
    USE[classify(it)](p, it, how)
end

-- =====================================================================
-- \230\153\186\232\131\189\230\160\188
--   find(p, ix) -> \231\143\190\229\156\168\230\156\131\231\148\168\229\147\170\228\187\182\239\188\155use(p, it) -> \230\128\142\233\186\188\231\148\168\239\188\136\228\184\141\229\175\171\229\176\177\230\140\137\231\137\169\229\147\129\232\135\170\229\183\177\231\154\132\231\148\168\230\179\149\239\188\137
--   spawn = \232\186\171\228\184\138\230\178\146\230\156\137\227\128\129\229\143\136\233\150\139\228\186\134\227\128\140\230\178\146\230\156\137\229\176\177\232\174\138\228\184\128\229\128\139\227\128\141\230\153\130\231\181\166\228\187\128\233\186\188\239\188\155none = \230\178\146\230\156\137\230\153\130\230\128\142\233\186\188\232\170\170
-- =====================================================================
local function gunReady(g) return g:isRoundChambered() or g:getCurrentAmmoCount() > 0 end
local function ammoOnMe(p, g)
    local t = g:getAmmoType()
    if not t then return 0 end
    local n = p:getInventory():getItemCountRecurse(t:getItemKey())
    local mt = g:getMagazineType()
    if mt then
        local mags = p:getInventory():getAllTypeRecurse(mt)
        for i = 0, mags:size() - 1 do n = n + mags:get(i):getCurrentAmmoCount() end
    end
    return n
end
local function heldGun(p)
    local w = p:getPrimaryHandItem()
    return w and instanceof(w, "HandWeapon") and w:isRanged() and w or nil
end

local function foodScore(p, it)
    if it:isRotten() or it:isPoison() or it:isAlcoholic() or it:isFrozen() or it:isTainted() then return nil end
    if it:isbDangerousUncooked() and not it:isCooked() then return nil end
    local h = hungerOf(it)
    local can = it:getScriptItem():isCantEat()
    if can then if not it:getOpeningRecipe() then return nil end; h = max(h, 0.2)
    elseif h <= 0.005 then return nil end
    local want = max(0.1, p:getStats():get(CharacterStat.HUNGER))
    local s = -abs(h - want) - max(0, it:getUnhappyChange()) * 0.02
    if not it:isFresh() then s = s + 0.15 end                          -- \229\191\171\229\163\158\231\154\132\229\133\136\229\144\131
    if can then s = s - 0.5 end                                        -- \231\189\144\233\160\173\231\149\153\229\136\176\230\156\128\229\190\140
    return s
end

Q.Smart = {
    { "melee", "\230\156\128\229\165\189\231\154\132\232\191\145\230\136\176\230\173\166\229\153\168", "\232\191\145\230\136\176", "Base.BaseballBat", "\229\190\158\232\186\171\228\184\138\230\140\145\229\130\183\229\174\179\230\156\128\233\171\152\227\128\129\230\178\146\229\163\158\231\154\132\232\191\145\230\136\176\230\173\166\229\153\168\230\139\191\229\156\168\230\137\139\228\184\138\239\188\155\229\134\141\230\140\137\230\148\182\232\181\183",
      find = function(p, ix) return best(ix.cls.melee, function(it)
          if it:isBroken() or it:getMaxDamage() <= 0 then return nil end
          return (it:getMinDamage() + it:getMaxDamage()) * (0.6 + 0.4 * condOf(it)) + it:getMaxRange() * 0.3
      end) end, spawn = "Base.Katana", none = "\232\186\171\228\184\138\230\178\146\230\156\137\232\191\145\230\136\176\230\173\166\229\153\168" },
    { "gun", "\230\156\128\229\165\189\231\154\132\230\167\141", "\230\167\141", "Base.Pistol", "\229\132\170\229\133\136\230\140\145\232\163\157\229\165\189\229\173\144\229\189\136\231\154\132\227\128\129\230\156\137\229\130\153\229\189\136\231\154\132\239\188\140\229\134\141\231\156\139\229\130\183\229\174\179\229\146\140\229\176\132\231\168\139\239\188\155\229\134\141\230\140\137\230\148\182\232\181\183",
      find = function(p, ix) return best(ix.cls.gun, function(it)
          if it:isBroken() then return nil end
          return (gunReady(it) and 1000 or 0) + (ammoOnMe(p, it) > 0 and 500 or 0) + it:getMaxDamage() * it:getMaxRange()
      end) end, none = "\232\186\171\228\184\138\230\178\146\230\156\137\230\167\141" },
    { "reload", "\230\143\155\229\189\136", "\230\143\155\229\189\136", "Base.9mmClip", "\231\181\166\230\137\139\228\184\138\231\154\132\230\167\141\230\143\155\229\189\136\229\140\163 / \232\163\157\229\173\144\229\189\136\239\188\155\230\178\146\228\184\138\232\134\155\229\176\177\228\184\138\232\134\155\239\188\140\229\141\161\230\174\188\229\176\177\230\142\146\233\153\164",
      find = function(p) return heldGun(p) end, none = "\230\137\139\228\184\138\230\178\146\230\156\137\230\167\141", command = true,
      use = function(p, g)
          if g:isJammed() or (g:haveChamber() and not g:isRoundChambered() and g:getCurrentAmmoCount() > 0) then
              ISTimedActionQueue.add(ISRackFirearm:new(p, g)); return
          end
          if g:getCurrentAmmoCount() >= g:getMaxAmmo() then say(p, "\230\152\175\230\187\191\231\154\132"); return end
          if ammoOnMe(p, g) <= 0 and not (g:getMagazineType() and g:isContainsClip()) then warn(p, "\230\178\146\230\156\137\229\130\153\231\148\168\229\189\136\232\151\165"); return end
          ISReloadWeaponAction.BeginAutomaticReload(p, g)
      end },
    { "last", "\230\143\155\229\155\158\228\184\138\228\184\128\230\138\138\230\173\166\229\153\168", "\230\143\155\229\155\158", "Base.HuntingKnife", "\229\156\168\230\156\128\232\191\145\231\148\168\233\129\142\231\154\132\229\133\169\228\187\182\230\173\166\229\153\168 / \229\183\165\229\133\183\228\185\139\233\150\147\228\190\134\229\155\158\229\136\135\230\143\155",
      find = function(p, ix)
          local it = Q.lastHeld
          return it and it:getContainer() and it:isInPlayerInventory() and it ~= ix.h1 and it or nil
      end, use = function(p, it) equip(p, it) end, none = "\233\130\132\230\178\146\230\156\137\230\143\155\233\129\142\230\173\166\229\153\168" },
    { "hands", "\231\169\186\230\137\139", "\231\169\186\230\137\139", "Base.Gloves_LeatherGloves", "\230\138\138\229\133\169\233\154\187\230\137\139\228\184\138\231\154\132\230\157\177\232\165\191\233\131\189\230\148\182\232\181\183\228\190\134",
      find = function(p, ix) return ix.h1 or ix.h2 end, none = "\230\137\139\228\184\138\230\178\146\230\156\137\230\157\177\232\165\191", command = true,
      use = function(p)
          local a, b = p:getPrimaryHandItem(), p:getSecondaryHandItem()
          if a then ISTimedActionQueue.add(ISUnequipAction:new(p, a, 20)) end
          if b and b ~= a then ISTimedActionQueue.add(ISUnequipAction:new(p, b, 20)) end
      end },
    { "throw", "\230\138\149\230\147\178 / \231\130\184\229\189\136", "\230\138\149\230\147\178", "Base.Molotov", "\230\139\191\229\135\186\231\135\131\231\135\146\231\147\182\227\128\129\229\156\159\232\163\189\231\130\184\229\189\136\233\128\153\233\161\158\232\131\189\230\137\148\231\154\132\230\157\177\232\165\191\239\188\155\229\134\141\230\140\137\230\148\182\232\181\183",
      find = function(p, ix) return best(ix.cls.throw, function(it)
          return it:getExplosionPower() + it:getFireRange() * 5 + it:getSmokeRange()
      end) end,
      spawn = "Base.Molotov", none = "\232\186\171\228\184\138\230\178\146\230\156\137\232\131\189\230\137\148\231\154\132\230\157\177\232\165\191" },
    { "eat", "\229\144\131\230\157\177\232\165\191", "\229\144\131", "Base.Sandwich", "\230\140\137\231\143\190\229\156\168\230\156\137\229\164\154\233\164\147\239\188\140\230\140\145\230\156\128\229\144\136\233\129\169\231\154\132\233\163\159\231\137\169\239\188\140\229\143\170\229\144\131\233\156\128\232\166\129\231\154\132\233\135\143\239\188\155\229\191\171\229\163\158\231\154\132\229\133\136\229\144\131\239\188\140\231\136\155\231\154\132\227\128\129\231\148\159\231\154\132\227\128\129\230\156\137\230\175\146\231\154\132\228\184\141\231\162\176",
      find = function(p, ix) return best(ix.cls.food, function(it) return foodScore(p, it) end) end,
      spawn = "Base.Sandwich", none = "\232\186\171\228\184\138\230\178\146\230\156\137\232\131\189\229\144\131\231\154\132\230\157\177\232\165\191" },
    { "drink", "\229\150\157\230\176\180", "\229\150\157", "Base.WaterBottle", "\229\132\170\229\133\136\229\150\157\228\185\190\230\183\168\231\154\132\230\176\180\239\188\140\229\133\182\230\172\161\230\152\175\233\163\178\230\150\153\239\188\155\228\184\141\230\184\180\228\184\141\229\150\157\239\188\140\232\135\159\230\176\180\227\128\129\230\175\146\230\176\180\227\128\129\233\133\146\228\184\141\231\162\176",
      find = function(p, ix) return best(ix.cls.fluid, function(it)
          if not drinkable(p, it) then return nil end
          local fc = it:getFluidContainer()
          if fc:getProperties():getAlcohol() > 0 then return nil end
          return (fc:isWaterSource() and 10 or 0) - fc:getAmount()          -- \229\133\136\229\150\157\229\191\171\231\169\186\231\154\132\239\188\140\233\168\176\229\135\186\231\147\182\229\173\144
      end) end, spawn = "Base.WaterBottle", none = "\232\186\171\228\184\138\230\178\146\230\156\137\228\185\190\230\183\168\231\154\132\230\176\180" },
    { "bandage", "\229\140\133\231\180\174\229\130\183\229\143\163", "\229\140\133\231\180\174", "Base.Bandage", "\232\135\170\229\139\149\230\137\190\230\156\128\229\154\180\233\135\141\231\154\132\229\130\183\229\143\163\239\188\140\231\148\168\230\156\128\229\165\189\231\154\132\231\185\131\229\184\182\229\140\133\228\184\138\239\188\155\230\178\146\230\156\137\230\150\176\229\130\183\229\143\163\229\176\177\230\143\155\230\142\137\232\135\159\231\185\131\229\184\182",
      find = function(p) return ET.npc.findBandage(p) end, use = bandage, spawn = "Base.Bandage", none = "\232\186\171\228\184\138\230\178\146\230\156\137\231\185\131\229\184\182" },
    { "pills", "\229\144\131\232\151\165", "\229\144\131\232\151\165", "Base.Pills", "\231\156\139\228\189\160\229\147\170\232\163\161\228\184\141\232\136\146\230\156\141\239\188\154\229\130\183\229\143\163\230\132\159\230\159\147\229\144\131\230\138\151\231\148\159\231\180\160\239\188\140\231\150\188\229\144\131\230\173\162\231\151\155\232\151\165\239\188\140\230\133\140\229\144\131\233\142\174\229\174\154\229\138\145\239\188\140\233\155\163\233\129\142\229\144\131\230\138\151\230\138\145\233\172\177\232\151\165",
      find = function(p, ix) return Q.pillFor(p, ix) end, use = function(p, it)
          if Q.pillFor(p, Q.scan(p), true) then takePill(p, it) else say(p, "\231\143\190\229\156\168\228\184\141\231\148\168\229\144\131\232\151\165") end
      end, none = "\232\186\171\228\184\138\230\178\146\230\156\137\229\176\141\230\135\137\231\154\132\232\151\165" },
    { "light", "\230\137\139\233\155\187 / \231\135\136", "\231\133\167\230\152\142", "Base.HandTorch", "\233\150\139\233\151\156\230\137\139\233\155\187\227\128\130\230\142\155\229\156\168\232\133\176\229\184\182\227\128\129\232\131\140\229\184\182\228\184\138\231\154\132\231\155\180\230\142\165\233\150\139\233\151\156\239\188\140\229\156\168\229\140\133\232\163\161\231\154\132\230\139\191\229\136\176\229\137\175\230\137\139\229\134\141\230\137\147\233\150\139",
      find = function(p, ix) return best(ix.cls.light, function(it)
          if it:IsDrainable() and it:getCurrentUsesFloat() <= 0 then return nil end
          return (it:isActivated() and 1000 or 0) + (p:isAttachedItem(it) and 100 or 0) + it:getLightDistance() + it:getLightStrength()
      end) end, spawn = "Base.HandTorch", none = "\232\186\171\228\184\138\230\178\146\230\156\137\232\131\189\228\186\174\231\154\132\231\135\136" },
    { "smoke", "\230\138\189\231\133\153", "\230\138\189\231\133\153", "Base.CigaretteSingle", "\230\138\189\228\184\128\230\148\175\231\133\153\239\188\136\232\166\129\230\156\137\231\129\171\239\188\137",
      find = function(p, ix) return (ix.cls.smoke or {})[1] end, none = "\232\186\171\228\184\138\230\178\146\230\156\137\231\133\153" },
    { "read", "\231\156\139\230\155\184", "\231\156\139\230\155\184", "Base.BookCarpentry1", "\230\140\145\228\184\128\230\156\172\231\143\190\229\156\168\231\148\168\229\190\151\228\184\138\227\128\129\233\130\132\230\178\146\232\174\128\229\174\140\231\154\132\230\138\128\232\131\189\230\155\184\228\190\134\232\174\128\239\188\140\230\178\146\230\156\137\229\176\177\231\156\139\233\130\132\230\178\146\229\173\184\230\156\131\231\154\132\230\138\128\232\131\189\233\155\156\232\170\140\227\128\129\229\156\150\231\180\153",
      find = function(p, ix) return best(ix.cls.book, function(it) return Q.bookScore(p, it) end) end,
      none = "\230\178\146\230\156\137\233\129\169\229\144\136\231\143\190\229\156\168\232\174\128\231\154\132\230\155\184" },
    { "chop", "\231\160\141\230\168\185\231\154\132\230\150\167\233\160\173", "\231\160\141\230\168\185", "Base.WoodAxe", "\230\139\191\229\135\186\231\160\141\230\168\185\230\156\128\229\191\171\231\154\132\229\183\165\229\133\183\239\188\155\229\176\141\232\145\151\230\168\185\230\148\187\230\147\138\239\188\140\230\136\150\229\143\179\233\141\181\230\168\185\233\129\184\227\128\140\231\160\141\229\128\146\227\128\141",
      find = function(p, ix) return best(ix.cls.melee, function(it)
          return not it:isBroken() and it:getTreeDamage() > 5 and it:getTreeDamage() or nil
      end) end, spawn = "Base.WoodAxe", none = "\232\186\171\228\184\138\230\178\146\230\156\137\232\131\189\231\160\141\230\168\185\231\154\132\229\183\165\229\133\183" },
}
Q.smartById = {}
for _, s in ipairs(Q.Smart) do
    s.id, s.text, s.short, s.icon, s.tip = s[1], s[2], s[3], s[4], s[5]
    Q.smartById[s.id] = s
end

-- \232\169\178\229\144\131\229\147\170\231\168\174\232\151\165\227\128\130needed = true\239\188\154\229\143\170\229\149\143\227\128\140\231\143\190\229\156\168\233\156\128\228\184\141\233\156\128\232\166\129\227\128\141
function Q.pillFor(p, ix, needed)
    local bd = p:getBodyDamage()
    local infected = false
    local parts = bd:getBodyParts()
    for i = 0, parts:size() - 1 do if parts:get(i):isInfectedWound() then infected = true end end
    local want = {}
    if infected then want[#want + 1] = "Base.Antibiotics" end
    if moodle(p, MoodleType.PAIN) >= 1 then want[#want + 1] = "Base.Pills" end
    if moodle(p, MoodleType.PANIC) >= 2 then want[#want + 1] = "Base.PillsBeta" end
    if moodle(p, MoodleType.UNHAPPY) >= 1 then want[#want + 1] = "Base.PillsAntiDep" end
    if moodle(p, MoodleType.TIRED) >= 1 then want[#want + 1] = "Base.PillsVitamins" end
    for _, ft in ipairs(want) do if ix.by[ft] then return ix.by[ft] end end
    if needed then return nil end
    -- \231\143\190\229\156\168\228\184\141\233\156\128\232\166\129\239\188\154\230\160\188\229\173\144\228\184\138\229\133\136\233\161\175\231\164\186\230\137\139\233\160\173\230\156\137\231\154\132\232\151\165
    for _, ft in ipairs({ "Base.Pills", "Base.PillsBeta", "Base.PillsAntiDep", "Base.Antibiotics", "Base.PillsVitamins" }) do
        if ix.by[ft] then return ix.by[ft] end
    end
end

function Q.bookScore(p, it)
    local full = it:getFullType()
    local sk = it:getSkillTrained()
    local sb = sk and SkillBook[sk]
    if sb then
        local lv = p:getPerkLevel(sb.perk) + 1
        local pages, read = it:getNumberOfPages(), p:getAlreadyReadPages(full)
        if it:getLvlSkillTrained() <= lv and lv <= it:getMaxLevelTrained() and read < pages then
            return 100 + (read > 0 and 50 or 0)
        end
        return nil
    end
    local rec = it:getLearnedRecipes()
    if rec and rec:size() > 0 and not p:getKnownRecipes():containsAll(rec) then return 10 end
    return nil
end

-- \232\168\152\228\189\143\228\184\138\228\184\128\230\138\138\230\173\166\229\153\168\239\188\136\227\128\140\230\143\155\229\155\158\227\128\141\231\148\168\239\188\137
Events.OnEquipPrimary.Add(function(chr, it)
    if chr ~= getSpecificPlayer(0) or it == Q.curHeld then return end
    if Q.curHeld then Q.lastHeld = Q.curHeld end
    Q.curHeld = it
end)

-- =====================================================================
-- \228\189\191\231\148\168\228\184\128\230\160\188
-- =====================================================================
local function spawnFor(p, full)
    if not full or not ET.qb(p).autoSpawn or not ET.canMake(full) or not ET.has("trainer") then return nil end
    if isClient() then ET.netRun(function() p:getInventory():AddItem(instanceItem(full)) end); say(p, "\232\163\156\228\186\134\228\184\128\229\128\139\239\188\140\229\134\141\230\140\137\228\184\128\230\172\161\229\176\177\231\148\168"); return false end          -- \232\129\175\230\169\159\239\188\154\230\157\177\232\165\191\231\148\177\230\156\141\229\139\153\229\153\168\231\181\166\239\188\140\232\166\129\231\173\137\228\184\128\228\184\139\230\137\141\229\136\176
    local it = instanceItem(full)
    if it then p:getInventory():AddItem(it) end
    return it
end

function Q.use(p, e, how)
    if type(e) == "table" and e.a then
        local a = Q.actionById[e.a]
        if a then Q.runAction(p, a) end
        return
    end
    local ix = Q.scan(p)
    local it, sm
    if type(e) == "table" then
        sm = Q.smartById[e.s]
        if not sm then return end
        it = sm.find(p, ix) or spawnFor(p, sm.spawn)
        if it == false then return end
        if not it then warn(p, sm.none or "\232\186\171\228\184\138\230\178\146\230\156\137"); return end
    else
        it = ix.by[e] or spawnFor(p, e)
        if it == false then return end
        if not it then warn(p, "\232\186\171\228\184\138\230\178\146\230\156\137 " .. ET.qbName(e)); return end
    end
    -- \230\173\163\229\156\168\229\129\154\229\136\165\231\154\132\228\186\139\239\188\154\230\173\166\229\153\168\233\166\172\228\184\138\230\143\155\239\188\136\230\137\147\230\150\183\239\188\137\239\188\155\229\134\141\230\140\137\229\144\140\228\184\128\230\160\188\229\176\177\230\152\175\229\143\150\230\182\136\239\188\155\230\140\137\229\136\165\231\154\132\230\160\188\229\173\144\229\176\177\230\142\146\229\156\168\229\190\140\233\157\162\230\142\165\232\145\151\229\129\154
    if busy(p) then
        if Q.equipping(p) then return end
        local cls = sm and sm.use and "other" or classify(it)
        if URGENT[cls] then ISTimedActionQueue.clear(p)
        elseif Q.lastUsed == e then ISTimedActionQueue.clear(p); say(p, "\229\129\156\228\184\139\228\186\134"); return
        elseif #ISTimedActionQueue.queues[p].queue >= 6 then return end
    end
    if p:isAttacking() then return end
    Q.lastUsed = e
    if sm and sm.use then sm.use(p, it) else Q.useItem(p, it, how) end
end

-- \230\173\163\229\156\168\230\139\191 / \230\148\182\230\173\166\229\153\168\239\188\154\229\136\165\230\137\147\230\150\183\239\188\140\229\133\141\229\190\151\229\139\149\228\189\156\229\141\161\228\189\143
function Q.equipping(p)
    local q = ISTimedActionQueue.queues[p]
    local a = q and q.queue[1]
    return a ~= nil and (a.Type == "ISEquipWeaponAction" or a.Type == "ISUnequipAction")
end

function ET.qbUse(player, i, row, how)
    local e = Q.slots(ET.qb(player), row)[i]
    if not e then return false end
    if ET.qbHud then ET.qbHud:flash(row or 1, i) end
    local ok, err = pcall(Q.use, player, e, how)
    if not ok then
        print("[EndTrainer] \229\191\171\230\141\183\230\172\132: " .. tostring(err))
        warn(player, "\233\128\153\228\187\182\231\137\169\229\147\129\228\184\141\232\131\189\233\128\153\230\168\163\228\189\191\231\148\168")
    end
    return true
end

-- =====================================================================
-- \230\149\184\229\173\151\233\141\181
-- =====================================================================
function Q.keyIndex(key)
    for i = 1, 9 do if key == Keyboard["KEY_" .. i] then return i end end
    if key == Keyboard.KEY_0 then return 10 end
    return nil
end

-- \230\140\137\228\184\139\231\154\132\230\149\184\229\173\151\233\141\181\230\173\184\229\147\170\228\184\128\232\161\140\239\188\154\233\150\139\228\186\134\229\133\169\232\161\140\230\153\130 Alt = \228\184\138\233\157\162\228\184\128\232\161\140
local function keyRow(q) return (q.rows == 2 and isAltKeyDown()) and 2 or 1 end

function ET.qbHandleKey(key)
    local p = getSpecificPlayer(0)
    if not p or p:isDead() then return false end
    local i = Q.keyIndex(key)
    if not i then return false end
    local q = ET.qb(p)
    if not q.takeover then return false end
    local row = keyRow(q)
    if not Q.slots(q, row)[i] then return false end
    if isGamePaused() or getGameSpeed() == 0 then return false end
    -- \229\184\182 Ctrl / Shift \231\154\132\230\149\184\229\173\151\233\141\181\229\143\175\232\131\189\231\182\129\228\186\134\229\136\165\231\154\132\229\138\159\232\131\189
    if not ET.window and mods() ~= 0 then
        local hk, code = ET.hotkeys(p), key + mods()
        for _, v in pairs(hk) do if v == code then return true end end
    end
    ET.qbUse(p, i, row)
    return true
end

-- \230\142\165\231\174\161\229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\231\154\132\230\149\184\229\173\151\233\141\181\239\188\154\228\191\174\230\148\185\229\153\168\229\191\171\230\141\183\230\172\132\233\128\153\228\184\128\230\160\188\230\156\137\230\157\177\232\165\191\229\176\177\231\148\168\228\191\174\230\148\185\229\153\168\231\154\132\239\188\140\231\169\186\230\160\188\229\173\144\231\133\167\232\136\138\232\181\176\229\142\159\231\137\136
function ET.hookVanillaHotbar()
    if ET._hotbarHooked or not ISHotbar then return end
    ET._hotbarHooked = true
    local origPressed = ISHotbar.onKeyPressed
    local origKeep = ISHotbar.onKeyKeepPressed
    Events.OnKeyPressed.Remove(origPressed)
    Events.OnKeyPressed.Add(function(key)
        local ok, handled = pcall(ET.qbHandleKey, key)
        if ok and handled then return end
        origPressed(key)
    end)
    Events.OnKeyKeepPressed.Remove(origKeep)
    Events.OnKeyKeepPressed.Add(function(key)
        local p = getSpecificPlayer(0)
        local i = p and Q.keyIndex(key)
        if i then
            local q = ET.qb(p)
            if q.takeover and Q.slots(q, keyRow(q))[i] then return end      -- \233\149\183\230\140\137\228\184\141\229\189\136\229\142\159\231\137\136\232\188\170\231\155\164
        end
        origKeep(key)
    end)
end

-- \229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\231\154\132\228\189\141\231\189\174\239\188\154left = \230\148\190\229\136\176\229\177\143\229\185\149\229\183\166\228\184\139\232\167\146\239\188\136\233\187\152\232\170\141\239\188\137\239\188\140center = \229\142\159\228\189\141\239\188\136\228\184\139\230\150\185\230\173\163\228\184\173\239\188\137\239\188\140hidden = \233\154\177\232\151\143\227\128\130
-- \229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\230\175\143\229\185\128\233\131\189\230\156\131 setVisible(true) \228\184\166\232\170\191\231\148\168 setSizeAndPosition() \230\138\138\232\135\170\229\183\177\230\148\190\229\155\158\229\177\143\229\185\149\228\184\139\230\150\185\230\173\163\228\184\173\233\150\147\239\188\140
-- \230\137\128\228\187\165\230\148\185\229\174\131\231\154\132\229\174\154\228\189\141\229\135\189\230\149\184\239\188\154\229\156\168\229\142\159\231\137\136\231\174\151\229\165\189\228\189\141\231\189\174\228\185\139\229\190\140\239\188\140\229\134\141\230\140\137\233\128\153\232\163\161\231\154\132\232\168\173\231\189\174\230\140\170\229\136\176\229\183\166\233\130\138 / \229\177\143\229\185\149\229\164\150\227\128\130
-- \230\140\137\233\141\181\231\133\167\230\168\163\231\148\177\229\142\159\231\137\136\232\153\149\231\144\134\239\188\136\229\142\159\231\137\136\230\140\137\233\141\181\228\184\141\230\170\162\230\159\165\230\152\175\229\144\166\229\143\175\232\166\139\239\188\137\227\128\130
ET.vanillaHotbarMode = "center"
ET.vanillaHotbarHidden = false
local function patchVanillaHotbar()
    if ET._hotbarPatched or not ISHotbar then return end
    ET._hotbarPatched = true
    local origPos = ISHotbar.setSizeAndPosition
    ISHotbar.setSizeAndPosition = function(self, ...)
        origPos(self, ...)
        if self.playerNum ~= 0 then return end
        if ET.vanillaHotbarMode == "hidden" then
            self:setX(-10000)
        elseif ET.vanillaHotbarMode == "left" then
            self:setX(getPlayerScreenLeft(self.playerNum) + 12)
        end
    end
    local origRender = ISHotbar.render
    ISHotbar.render = function(self, ...)
        if ET.vanillaHotbarHidden and self.playerNum == 0 then return end
        return origRender(self, ...)
    end
    -- \229\186\149\232\137\178\229\146\140\233\130\138\230\161\134\230\152\175 prerender \231\149\171\231\154\132\239\188\154\233\154\177\232\151\143\230\153\130\228\185\159\228\184\141\231\149\171\239\188\140\229\133\141\229\190\151\231\149\153\228\184\139\228\184\128\229\128\139\231\169\186\230\161\134
    local origPre = ISHotbar.prerender
    ISHotbar.prerender = function(self, ...)
        if ET.vanillaHotbarHidden and self.playerNum == 0 then return end
        if origPre then return origPre(self, ...) end
    end
end

-- mode: "left" / "center" / "hidden"
function ET.qbApplyVanillaPos(mode)
    if mode ~= "left" and mode ~= "hidden" then mode = "center" end
    patchVanillaHotbar()
    if ET.vanillaHotbarMode == mode then return end
    ET.vanillaHotbarMode = mode
    ET.vanillaHotbarHidden = (mode == "hidden")
    local hb = getPlayerHotbar(0)
    if hb then hb:setSizeAndPosition() end      -- \233\166\172\228\184\138\231\148\159\230\149\136
end

-- =====================================================================
-- \228\184\128\230\160\188\232\166\129\233\161\175\231\164\186\228\187\128\233\186\188\239\188\136\229\177\143\229\185\149\228\184\138\231\154\132\229\191\171\230\141\183\230\172\132\229\146\140\232\168\173\231\189\174\233\160\129\229\133\177\231\148\168\239\188\137
-- =====================================================================
function Q.describe(p, ix, e)
    local s = { e = e }
    if not e then return s end
    if type(e) == "table" and e.a then
        local a = Q.actionById[e.a]
        if not a then return s end
        s.kind, s.name, s.short, s.tex = "act", a[2], a.short, ET.qbTexture(a.icon)
        if a.on then s.toggle = true; s.on = a.on(p) and true or false end
        if a.live then local n, tx = a.live(p); s.name, s.tex = n or s.name, tx or s.tex end      -- \230\156\131\232\174\138\231\154\132\230\160\188\229\173\144\239\188\136\232\182\133\232\131\189\229\138\155\230\138\128\232\131\189\239\188\137
        if a.cool then s.cool, s.coolMax = a.cool(p) end
        s.ready = Q.allowed(a)
        return s
    end
    local it
    if type(e) == "table" then
        local sm = Q.smartById[e.s]
        if not sm then return s end
        it = sm.find(p, ix)
        s.kind, s.name, s.short, s.tip, s.command = "smart", sm.text, sm.short, sm.tip, sm.command
        s.tex = it and not sm.command and it:getTex() or ET.qbTexture(sm.icon)
        if e.s == "bandage" then
            local n = countWounds(p)
            if n > 0 then s.alert = n end
        end
    else
        it = ix.by[e]
        s.kind, s.name, s.tex = "item", ET.qbName(e), it and it:getTex() or ET.qbTexture(e)
    end
    s.item = it
    s.ready = it ~= nil
    if not it or s.command then return s end
    s.count = ix.n[it:getFullType()]
    s.held = it == ix.h1 or it == ix.h2 or wearing(p, it)
    local cls = classify(it)
    if cls == "gun" then
        -- \230\167\141\239\188\154\229\183\178\232\163\157\229\189\136 / \232\186\171\228\184\138\231\154\132\229\173\144\229\189\136\239\188\155\230\178\146\228\184\138\232\134\155\230\136\150\230\178\146\229\173\144\229\189\136\230\152\175\231\180\133\233\187\158
        s.loaded = it:getCurrentAmmoCount()
        s.spare = ammoOnMe(p, it)
        local ok = s.loaded > 0 and not it:isJammed()
        if it:haveChamber() then ok = it:isRoundChambered() and not it:isJammed() end
        s.dot = ok and "good" or "bad"
    elseif cls == "melee" then
        s.bar = clamp(condOf(it), 0, 1)
        s.dot = (s.bar > 0.5 and "good") or (s.bar > 0.2 and "mid") or "bad"
    elseif cls == "food" then
        if it:isRotten() then s.dot = "bad" elseif not it:isFresh() then s.dot = "mid" end
    elseif cls == "light" then
        s.toggle, s.on = true, it:isActivated()
        if it:IsDrainable() then s.bar, s.barKind = clamp(it:getCurrentUsesFloat(), 0, 1), "power" end
    elseif cls == "mag" then
        s.loaded, s.spare = it:getCurrentAmmoCount(), it:getMaxAmmo()
    elseif it:getFluidContainer() then
        local fc = it:getFluidContainer()
        s.bar, s.barKind = clamp(fc:getAmount() / max(0.01, fc:getCapacity()), 0, 1), "water"
    elseif it:IsDrainable() then
        s.bar, s.barKind = clamp(it:getCurrentUsesFloat(), 0, 1), "power"
    end
    return s
end

local DOT = { good = { 0.35, 0.85, 0.35 }, mid = { 0.95, 0.75, 0.2 }, bad = { 0.9, 0.25, 0.2 } }
local BAR = { water = { 0.35, 0.65, 0.95 }, power = { 0.95, 0.85, 0.35 } }

-- \231\149\171\228\184\128\230\160\188\227\128\130ui = \231\149\171\229\156\168\229\147\170\229\128\139\231\149\140\233\157\162\228\184\138\239\188\140o = { size, alpha, hover, key, sel, autoSpawn, flash, progress }
function Q.drawSlot(ui, s, x, y, o)
    local SZ, FS, al = o.size, Q.FS, o.alpha or 1
    local small = SZ < 46
    -- \229\186\149\232\137\178\239\188\154\232\131\189\231\148\168\230\152\175\229\141\138\233\128\143\230\152\142\231\182\160\239\188\155\231\182\129\228\186\134\228\189\134\232\186\171\228\184\138\230\178\146\230\156\137\230\152\175\231\129\176\239\188\155\229\139\149\228\189\156\230\160\188\229\129\143\232\151\141\239\188\155\233\150\139\232\145\151\231\154\132\233\150\139\233\151\156\230\155\180\228\186\174
    if not s.kind then
        ui:drawRect(x, y, SZ, SZ, (o.hover and 0.5 or 0.3) * al, 0.16, 0.16, 0.18)
    elseif s.kind == "act" then
        if s.on then ui:drawRect(x, y, SZ, SZ, 0.8 * al, 0.2, 0.5, 0.28)
        elseif s.toggle then ui:drawRect(x, y, SZ, SZ, (o.hover and 0.75 or 0.6) * al, 0.2, 0.22, 0.26)
        else ui:drawRect(x, y, SZ, SZ, (o.hover and 0.8 or 0.65) * al, 0.17, 0.32, 0.46) end
        ui:drawRect(x, y, SZ, SZ * 0.45, 0.12 * al, 1, 1, 1)
    elseif s.ready then
        ui:drawRect(x, y, SZ, SZ, (o.hover and 0.85 or 0.7) * al, 0.22, 0.46, 0.26)
        ui:drawRect(x, y, SZ, SZ * 0.45, 0.18 * al, 1, 1, 1)            -- \228\184\138\229\141\138\233\131\168\229\136\134\228\186\174\228\184\128\233\187\158\239\188\140\230\156\137\231\171\139\233\171\148\230\132\159
    else
        ui:drawRect(x, y, SZ, SZ, 0.6 * al, 0.2, 0.2, 0.22)
    end
    -- \230\173\163\229\156\168\229\129\154\233\128\153\228\184\128\230\160\188\231\154\132\229\139\149\228\189\156\239\188\154\229\190\158\228\184\139\229\190\128\228\184\138\229\161\171\230\187\191
    if o.progress and o.progress > 0 then
        local h = SZ * clamp(o.progress, 0, 1)
        ui:drawRect(x, y + SZ - h, SZ, h, 0.45 * al, ET.theme.r, ET.theme.g, ET.theme.b)
    end
    -- \233\130\138\230\161\134\239\188\154\230\139\191\229\156\168\230\137\139\228\184\138 / \231\169\191\232\145\151\231\154\132\230\152\175\228\186\174\231\153\189\231\178\151\233\130\138\239\188\140\233\150\139\232\145\151\231\154\132\233\150\139\233\151\156\230\152\175\228\184\187\233\161\140\232\137\178
    if s.held then
        ui:drawRectBorder(x, y, SZ, SZ, al, 0.95, 0.95, 0.9)
        ui:drawRectBorder(x + 1, y + 1, SZ - 2, SZ - 2, al, 0.95, 0.95, 0.9)
    elseif s.on then
        ui:drawRectBorder(x, y, SZ, SZ, al, ET.theme.r, ET.theme.g, ET.theme.b)
        ui:drawRectBorder(x + 1, y + 1, SZ - 2, SZ - 2, al, ET.theme.r, ET.theme.g, ET.theme.b)
    elseif s.kind and s.ready then
        ui:drawRectBorder(x, y, SZ, SZ, 0.8 * al, s.kind == "act" and 0.45 or 0.5, s.kind == "act" and 0.65 or 0.85, s.kind == "act" and 0.85 or 0.55)
    else
        ui:drawRectBorder(x, y, SZ, SZ, 0.35 * al, 1, 1, 1)
    end
    if o.sel then
        ui:drawRectBorder(x - 2, y - 2, SZ + 4, SZ + 4, 1, ET.theme.r, ET.theme.g, ET.theme.b)
        ui:drawRectBorder(x - 1, y - 1, SZ + 2, SZ + 2, 1, ET.theme.r, ET.theme.g, ET.theme.b)
    end
    if s.tex then
        local a = s.ready and ((s.toggle and s.kind == "act" and not s.on) and 0.6 or 1) or (o.autoSpawn and 0.8 or 0.35)
        ui:drawTextureScaledAspect2(s.tex, x + 7, y + 5, SZ - 14, SZ - 16, a * al, 1, 1, 1)
    end
    -- \229\183\166\228\184\138\232\167\146\231\139\128\230\133\139\233\187\158\239\188\154\230\167\141 = \232\131\189\228\184\141\232\131\189\233\166\172\228\184\138\230\137\147\239\188\155\232\191\145\230\136\176 = \232\128\144\228\185\133\229\165\189\229\163\158\239\188\155\233\163\159\231\137\169 = \229\191\171\229\163\158\228\186\134 / \231\136\155\228\186\134
    if s.dot then
        local c = DOT[s.dot]
        ui:drawRect(x + 3, y + 3, 7, 7, al, 0.05, 0.05, 0.05)
        ui:drawRect(x + 4, y + 4, 5, 5, al, c[1], c[2], c[3])
    end
    -- \229\134\183\229\141\187\239\188\154\229\190\158\228\184\138\229\190\128\228\184\139\232\147\139\228\184\128\229\177\164\239\188\140\228\184\173\233\150\147\229\175\171\229\137\169\229\185\190\231\167\146
    if s.cool and s.cool > 0 then
        local h = SZ * clamp(s.cool / math.max(0.01, s.coolMax or 1), 0, 1)
        ui:drawRect(x, y + SZ - h, SZ, h, 0.72 * al, 0, 0, 0)
        ui:drawTextCentre(s.cool >= 9.95 and tostring(math.ceil(s.cool)) or string.format("%.1f", s.cool), x + SZ / 2, y + (SZ - FS) / 2, 1, 1, 1, al, UIFont.Small)
    end
    if s.alert then
        -- \230\156\137\229\130\183\229\143\163\230\178\146\229\140\133\239\188\154\229\143\179\228\184\138\232\167\146\231\180\133\229\186\149\230\149\184\229\173\151\239\188\140\228\184\128\233\150\131\228\184\128\233\150\131
        local a = 0.65 + 0.35 * math.sin(now() / 180)
        ui:drawRect(x + SZ - 16, y + 2, 14, FS - 2, a * al, 0.85, 0.12, 0.1)
        ui:drawTextCentre(tostring(s.alert), x + SZ - 9, y, 1, 1, 1, al, UIFont.Small)
    elseif (s.count or 0) > 1 and not s.loaded then
        ui:drawTextRight(tostring(s.count), x + SZ - 3, y + 1, 1, 1, 1, al, UIFont.Small)
    end
    -- \230\160\188\229\173\144\228\184\138\230\150\185\239\188\154\230\167\141\229\146\140\229\189\136\229\140\163\233\161\175\231\164\186\229\173\144\229\189\136\239\188\140\232\191\145\230\136\176\233\161\175\231\164\186\232\128\144\228\185\133\230\162\157\239\188\140\230\176\180 / \233\155\187\233\135\143\233\161\175\231\164\186\229\137\169\233\164\152\239\188\140\229\133\182\228\187\150\230\153\186\232\131\189\230\160\188\227\128\129\229\139\149\228\189\156\230\160\188\233\161\175\231\164\186\231\159\173\229\144\141
    if s.loaded then
        local txt = s.loaded .. "/" .. s.spare
        local tw = getTextManager():MeasureStringX(UIFont.Small, txt) + 8
        ui:drawRect(x + (SZ - tw) / 2, y - FS - 5, tw, FS + 1, 0.85 * al, 0.05, 0.05, 0.06)
        ui:drawTextCentre(txt, x + SZ / 2, y - FS - 5, 1, 1, 1, al, UIFont.Small)
    elseif s.bar then
        local bw = SZ - 8
        ui:drawRect(x + 4, y - 8, bw, 5, 0.85 * al, 0.08, 0.08, 0.09)
        local c = BAR[s.barKind] or (s.bar > 0.2 and { 0.95, 0.95, 0.95 }) or { 0.9, 0.3, 0.25 }
        ui:drawRect(x + 4, y - 8, bw * s.bar, 5, al, c[1], c[2], c[3])
    elseif s.short and not small then
        ui:drawTextCentre(s.short, x + SZ / 2 + 1, y - FS - 2, 0, 0, 0, 0.8 * al, UIFont.Small)
        ui:drawTextCentre(s.short, x + SZ / 2, y - FS - 3, 0.95, 0.95, 0.95, al, UIFont.Small)
    end
    -- \228\184\139\230\150\185\228\184\173\233\150\147\231\154\132\230\149\184\229\173\151\230\168\153\231\177\164
    if o.key then
        local kw = getTextManager():MeasureStringX(UIFont.Small, o.key) + 10
        local ky = y + SZ - FS + 1
        ui:drawRect(x + (SZ - kw) / 2, ky, kw, FS - 1, 0.85 * al, 0.06, 0.06, 0.07)
        ui:drawTextCentre(o.key, x + SZ / 2, ky - 1, 0.9, 0.9, 0.9, al, UIFont.Small)
    end
    if o.flash and o.flash > 0 then ui:drawRect(x, y, SZ, SZ, 0.5 * o.flash, 1, 1, 1) end
end

-- =====================================================================
-- \229\177\143\229\185\149\228\184\138\231\154\132\229\191\171\230\141\183\230\172\132
--   \230\139\150\231\137\169\229\147\129\233\128\178\230\160\188\229\173\144\231\182\129\229\174\154\239\188\155\229\183\166\233\141\181\228\189\191\231\148\168\239\188\140\231\169\186\230\160\188\229\173\144\233\187\158\228\184\128\228\184\139\233\129\184\230\157\177\232\165\191\239\188\155\229\143\179\233\141\181\232\143\156\229\150\174\239\188\155\230\140\137\228\189\143\230\160\188\229\173\144\230\139\150\229\136\176\229\143\166\228\184\128\230\160\188\228\186\164\230\143\155\239\188\155
--   \230\187\190\232\188\170\231\191\187\233\160\129\239\188\155\229\183\166\233\130\138\231\154\132\229\176\143\230\150\185\229\161\138\230\152\175\233\160\129\231\162\188\239\188\136\233\187\158\228\184\128\228\184\139\230\143\155\233\160\129\239\188\140\230\140\137\228\189\143\230\139\150\229\139\149\230\149\180\230\162\157\229\191\171\230\141\183\230\172\132\239\188\137
-- =====================================================================
local function defineHud()
    if ETQuickbarHUD then return end
    Q.FS = getTextManager():getFontHeight(UIFont.Small)
    local FS = Q.FS
    local N, TAB, GAP = ET.QB_SLOTS, 16, 6

    ETQuickbarHUD = ISPanel:derive("ETQuickbarHUD")
    function ETQuickbarHUD:new(player)
        local o = ISPanel:new(0, 0, 100, 60)
        setmetatable(o, self); self.__index = self
        o.player = player
        o.background = false
        o.info, o.lastInfo, o.flashes = { {}, {} }, 0, {}
        return o
    end
    function ETQuickbarHUD:layout()
        local q = ET.qb(self.player)
        self.SZ = clamp(q.size or 52, 36, 80)
        self.rowH = FS + 8 + self.SZ
        self.nrows = q.rows == 2 and 2 or 1
        local w = TAB + N * (self.SZ + GAP)
        local h = self.rowH * self.nrows + 4
        self:setWidth(w); self:setHeight(h)
        local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
        local x, y = q.x, q.y
        if not x or not y then
            -- \233\187\152\232\170\141\239\188\154\229\177\143\229\185\149\228\184\139\230\150\185\230\173\163\228\184\173\233\150\147\227\128\129\232\178\188\232\145\151\229\186\149\233\130\138\239\188\136\229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\229\142\159\228\190\134\231\154\132\228\189\141\231\189\174\239\188\137
            x, y = floor((sw - w) / 2), sh - h - 2
            if q.vanillaPos == "center" then
                local hb = getPlayerHotbar(0)
                if hb then y = y - hb:getHeight() - 14 end            -- \229\142\159\231\137\136\228\185\159\231\149\153\229\156\168\230\173\163\228\184\173\230\153\130\239\188\140\230\148\190\229\136\176\229\174\131\228\184\138\233\157\162
            end
            local dash = getPlayerVehicleDashboard(0)
            if dash and dash:isReallyVisible() then y = min(y, dash:getY() - h - 4) end    -- \233\150\139\232\187\138\230\153\130\232\174\147\233\150\139\229\132\128\232\161\168\231\155\164
        end
        self:setX(clamp(x, 0, max(0, sw - w)))
        self:setY(clamp(y, 0, max(0, sh - h)))
    end
    -- \231\172\172 1 \232\161\140\229\156\168\230\156\128\228\184\139\233\157\162
    function ETQuickbarHUD:rowY(row) return self.rowH * (self.nrows - row) + FS + 8 end
    function ETQuickbarHUD:slotX(i) return TAB + (i - 1) * (self.SZ + GAP) end
    function ETQuickbarHUD:slotAt(x, y)
        if x < TAB then return nil end
        local i = floor((x - TAB) / (self.SZ + GAP)) + 1
        if i < 1 or i > N or x - self:slotX(i) > self.SZ then return nil end
        for row = 1, self.nrows do
            local ry = self:rowY(row)
            if y >= ry and y <= ry + self.SZ then return i, row end
        end
    end
    function ETQuickbarHUD:flash(row, i) self.flashes[row * 100 + i] = now(); self.lastInfo = 0 end

    -- \230\175\143 250 \230\175\171\231\167\146\230\142\131\228\184\128\230\172\161\232\186\171\228\184\138\231\154\132\230\157\177\232\165\191\239\188\136\230\149\184\229\173\144\229\189\136\227\128\129\230\140\145\233\163\159\231\137\169\230\175\148\232\188\131\232\178\187\239\188\140\228\184\141\230\175\143\229\185\128\229\129\154\239\188\137\239\188\155\232\131\140\229\140\133\231\137\185\229\136\165\230\187\191\227\128\129\230\142\131\229\190\151\230\133\162\230\153\130\232\135\170\229\139\149\233\154\148\228\185\133\228\184\128\233\187\158
    function ETQuickbarHUD:collect()
        local t0 = now()
        self:collectNow()
        self.every = clamp((now() - t0) * 30, 250, 2000)
    end
    function ETQuickbarHUD:collectNow()
        local p, q = self.player, ET.qb(self.player)
        local ix = Q.scan(p)
        local hb = q.vanillaPos == "hidden" and getPlayerHotbar(0) or nil
        for row = 1, self.nrows do
            local slots = Q.slots(q, row)
            for i = 1, N do
                local ok, s = pcall(Q.describe, p, ix, slots[i])
                if not ok then s = { e = slots[i] } end
                -- \229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\233\154\177\232\151\143\230\153\130\239\188\140\231\169\186\230\160\188\229\173\144\233\161\175\231\164\186\229\142\159\231\137\136\229\144\140\228\184\128\230\160\188\230\142\155\229\156\168\232\186\171\228\184\138\231\154\132\231\137\169\229\147\129
                if row == 1 and not slots[i] and hb and hb.attachedItems and hb.attachedItems[i] then
                    local it = hb.attachedItems[i]
                    s = { kind = "vanilla", item = it, ready = true, tex = it:getTex(), name = it:getDisplayName(), held = p:isHandItem(it) }
                end
                self.info[row][i] = s
            end
        end
    end

    -- \230\173\163\229\156\168\229\129\154\231\154\132\229\139\149\228\189\156\229\129\154\228\186\134\229\164\154\229\176\145\239\188\136\231\149\171\229\156\168\229\137\155\230\140\137\231\154\132\233\130\163\228\184\128\230\160\188\228\184\138\239\188\137
    local function progressOf(p)
        local q = ISTimedActionQueue.queues[p]
        local a = q and q.queue[1]
        return a and a.action and a.action:getJobDelta() or nil
    end

    function ETQuickbarHUD:prerender()
        local p, q = self.player, ET.qb(self.player)
        local t = now()
        if t - self.lastInfo > (self.every or 250) then
            self.lastInfo = t
            if not self.dragBar then self:layout() end
            self:collect()
            ET.qbApplyVanillaPos(q.vanillaPos)
        end
        local al = clamp((q.alpha or 100) / 100, 0.2, 1)
        local over = self:isMouseOver()
        local hi, hrow = nil, nil
        if over then hi, hrow = self:slotAt(self:getMouseX(), self:getMouseY()) end
        -- \229\183\166\233\130\138\231\154\132\233\160\129\231\162\188\229\176\143\230\150\185\229\161\138
        local ty, th = self:rowY(1), self.SZ
        local dh = floor((th - 6) / Q.PAGES)
        for n = 1, Q.PAGES do
            local on = n == q.page
            local second = self.nrows == 2 and n == Q.pageOf(q, 2)
            local a = (on and 0.95 or (second and 0.7) or (over and 0.45 or 0.25)) * al
            local c = (on or second) and ET.theme or { r = 0.8, g = 0.8, b = 0.8 }
            self:drawRect(3, ty + 3 + (n - 1) * dh, 7, dh - 3, a, c.r, c.g, c.b)
        end
        local prog = progressOf(p)
        for row = 1, self.nrows do
            local ry = self:rowY(row)
            for i = 1, N do
                local s = self.info[row][i] or {}
                local f = self.flashes[row * 100 + i]
                local dragging = self.dragSlot and self.dragSlot.i == i and self.dragSlot.row == row and self.dragSlot.moved
                Q.drawSlot(self, dragging and {} or s, self:slotX(i), ry, {
                    size = self.SZ, alpha = al, hover = hi == i and hrow == row,
                    key = (row == 2 and "Alt" or "") .. ET.qbKeyLabel(i), autoSpawn = q.autoSpawn,
                    flash = f and max(0, 1 - (t - f) / 220) or 0,
                    progress = (prog and s.e ~= nil and s.e == Q.lastUsed) and prog or nil,
                })
            end
        end
        -- \230\173\163\229\156\168\230\139\150\231\154\132\230\160\188\229\173\144\232\183\159\232\145\151\233\188\160\230\168\153
        if self.dragSlot and self.dragSlot.moved then
            local s = self.info[self.dragSlot.row][self.dragSlot.i]
            if s and s.tex then self:drawTextureScaledAspect2(s.tex, self:getMouseX() - 18, self:getMouseY() - 18, 36, 36, 0.9, 1, 1, 1) end
        end
        self:drawTip(hi, hrow, over, t)
    end

    local function box(self, lines, x)
        local w = 0
        for _, l in ipairs(lines) do w = max(w, getTextManager():MeasureStringX(UIFont.Small, l)) end
        w = w + 14
        local h = #lines * (FS + 1) + 8
        local bx = clamp(x, -self:getX() + 4, getCore():getScreenWidth() - self:getX() - w - 4)
        self:drawRect(bx, -h - 4, w, h, 0.92, 0.05, 0.055, 0.07)
        self:drawRectBorder(bx, -h - 4, w, h, 0.4, ET.theme.r, ET.theme.g, ET.theme.b)
        for i, l in ipairs(lines) do
            local c = i == 1 and 1 or 0.7
            self:drawText(l, bx + 7, -h + (i - 1) * (FS + 1), c, c, c, 1, UIFont.Small)
        end
    end
    -- \233\188\160\230\168\153\230\140\135\232\145\151\230\153\130\231\154\132\232\170\170\230\152\142\239\188\155\231\191\187\233\160\129\230\153\130\233\150\131\228\184\128\228\184\139\233\160\129\229\144\141
    function ETQuickbarHUD:drawTip(hi, hrow, over, t)
        local q = ET.qb(self.player)
        local s = hi and self.info[hrow][hi]
        local showItem = s and s.item and (s.kind == "item" or s.kind == "vanilla") and not self.dragSlot and not ISMouseDrag.dragging
        self:itemTip(showItem and s.item or nil)
        if showItem then return end
        if over and not hi and self:getMouseX() < TAB then
            box(self, { "\231\172\172 " .. q.page .. " \233\160\129\239\188\154" .. q.pages[q.page].name, "\230\187\190\232\188\170\230\136\150\233\187\158\229\176\143\230\150\185\229\161\138\231\191\187\233\160\129" .. (q.lock and "" or "\239\188\140\230\140\137\228\189\143\230\139\150\229\139\149\228\189\141\231\189\174") }, 0)
        elseif hi and ISMouseDrag.dragging then
            box(self, { "\230\148\190\229\136\176\229\191\171\230\141\183\233\141\181 " .. ET.qbKeyLabel(hi) }, self:slotX(hi))
        elseif s and s.kind then
            local lines = { s.name .. (s.toggle and (s.on and "\239\188\136\233\150\139\239\188\137" or "\239\188\136\233\151\156\239\188\137") or "") }
            if s.tip then table.insert(lines, s.tip) end
            if s.kind == "smart" then table.insert(lines, s.item and ("\231\143\190\229\156\168\230\156\131\231\148\168\239\188\154" .. s.item:getDisplayName()) or "\232\186\171\228\184\138\230\178\146\230\156\137\229\144\136\233\129\169\231\154\132") end
            if s.kind == "item" then table.insert(lines, "\232\186\171\228\184\138\230\178\146\230\156\137\233\128\153\228\187\182\231\137\169\229\147\129" .. (q.autoSpawn and "\239\188\140\230\140\137\228\184\139\229\142\187\230\156\131\232\174\138\228\184\128\229\128\139\229\135\186\228\190\134" or "")) end
            table.insert(lines, "\229\183\166\233\141\181\231\148\168\239\188\140\229\143\179\233\141\181\230\155\180\229\164\154")
            box(self, lines, self:slotX(hi))
        elseif hi then
            box(self, { "\231\169\186\230\160\188\229\173\144", "\230\138\138\232\131\140\229\140\133\232\163\161\231\154\132\231\137\169\229\147\129\230\139\150\233\128\178\228\190\134\239\188\140\230\136\150\233\187\158\228\184\128\228\184\139\233\129\184" }, self:slotX(hi))
        elseif self.toastAt and t - self.toastAt < 1300 then
            box(self, { "\231\172\172 " .. q.page .. " \233\160\129\239\188\154" .. q.pages[q.page].name }, self.width / 2 - 50)
        end
    end
    -- \229\142\159\231\137\136\231\154\132\231\137\169\229\147\129\232\170\170\230\152\142\230\161\134
    function ETQuickbarHUD:itemTip(it)
        local menu = getPlayerContextMenu(0)
        if it and not (menu and menu:isAnyVisible()) then
            if not self.toolRender then
                self.toolRender = ISToolTipInv:new(it)
                self.toolRender:initialise()
                self.toolRender:setOwner(self)
                self.toolRender:setCharacter(self.player)
            end
            if not self.tipShown then self.toolRender:addToUIManager(); self.tipShown = true end
            self.toolRender:setItem(it)
            self.toolRender:setVisible(true)
            self.toolRender:bringToTop()
        elseif self.tipShown then
            self.toolRender:setVisible(false)
            self.toolRender:removeFromUIManager()
            self.tipShown = false
        end
    end

    function ETQuickbarHUD:onMouseWheel(del)
        Q.setPage(self.player, ET.qb(self.player).page + (del > 0 and 1 or -1))
        return true
    end
    function ETQuickbarHUD:onMouseDown(x, y)
        if x < TAB then
            self.tabDown = { mx = getMouseX(), my = getMouseY(), ox = self:getX(), oy = self:getY() }
            return true
        end
        local i, row = self:slotAt(x, y)
        self.dragSlot = i and { i = i, row = row, mx = getMouseX(), my = getMouseY() } or nil
        return true
    end
    function ETQuickbarHUD:onMouseMove()
        local d = self.tabDown
        if d and not ET.qb(self.player).lock then
            if self.dragBar or abs(getMouseX() - d.mx) + abs(getMouseY() - d.my) > 5 then
                self.dragBar = true
                self:setX(d.ox + getMouseX() - d.mx); self:setY(d.oy + getMouseY() - d.my)
            end
        end
        local s = self.dragSlot
        if s and not s.moved and abs(getMouseX() - s.mx) + abs(getMouseY() - s.my) > 10 then
            local info = self.info[s.row][s.i]
            if info and info.e then s.moved = true else self.dragSlot = nil end
        end
    end
    function ETQuickbarHUD:onMouseMoveOutside() self:onMouseMove() end
    function ETQuickbarHUD:onMouseUp(x, y)
        local p, q = self.player, ET.qb(self.player)
        local tab, drag, moved = self.tabDown, self.dragSlot, self.dragBar
        self.tabDown, self.dragSlot, self.dragBar = nil, nil, false
        if moved then
            q.x, q.y = self:getX(), self:getY()
            return true
        end
        if tab and x < TAB then
            local n = floor((y - self:rowY(1) - 3) / floor((self.SZ - 6) / Q.PAGES)) + 1
            if n >= 1 and n <= Q.PAGES then Q.setPage(p, n) end
            return true
        end
        local i, row = self:slotAt(x, y)
        if not i then return true end
        if ISMouseDrag.dragging then                       -- \229\190\158\232\131\140\229\140\133\230\139\150\231\137\169\229\147\129\233\128\178\228\190\134
            local items = ISInventoryPane.getActualItems(ISMouseDrag.dragging)
            if items[1] then ET.qbSet(p, i, items[1]:getFullType(), Q.pageOf(q, row)) end
            return true
        end
        if drag and drag.moved then                        -- \229\133\169\230\160\188\228\186\164\230\143\155
            local a, b = Q.slots(q, drag.row), Q.slots(q, row)
            a[drag.i], b[i] = b[i], a[drag.i]
            self.lastInfo = 0
            return true
        end
        if not drag then return true end
        local s = self.info[row][i]
        if Q.slots(q, row)[i] then ET.qbUse(p, i, row)
        elseif s and s.kind == "vanilla" then getPlayerHotbar(0):activateSlot(i)
        else Q.slotMenu(p, i, Q.pageOf(q, row), row) end
        self.lastInfo = 0
        return true
    end
    function ETQuickbarHUD:onMouseUpOutside() self.tabDown, self.dragSlot, self.dragBar = nil, nil, false end
    function ETQuickbarHUD:onRightMouseDown() return true end
    function ETQuickbarHUD:onRightMouseUp(x, y)
        local i, row = self:slotAt(x, y)
        if i then Q.slotMenu(self.player, i, Q.pageOf(ET.qb(self.player), row), row) end
        return true
    end
    if ET._guardClass then ET._guardClass(ETQuickbarHUD) end
end
Q.defineHud = defineHud

-- \228\184\128\230\160\188\231\154\132\229\143\179\233\141\181\232\143\156\229\150\174
function Q.slotMenu(p, i, page, row)
    local q = ET.qb(p)
    local e = q.pages[page].slots[i]
    local m = ISContextMenu.get(0, getMouseX(), getMouseY())
    local function sub(name)
        local opt = m:addOption(name, nil, nil)
        local s = ISContextMenu:getNew(m)
        m:addSubMenu(opt, s)
        return s
    end
    if e then
        m:addOption("\228\189\191\231\148\168\239\188\154" .. Q.entryName(e), nil, function() ET.qbUse(p, i, row) end)
        local ix = Q.scan(p)
        local it
        if type(e) == "string" then it = ix.by[e] elseif e.s then it = Q.smartById[e.s] and Q.smartById[e.s].find(p, ix) end
        if it then
            local cls = classify(it)
            if cls == "food" then
                local s = sub("\229\144\131\229\164\154\229\176\145")
                for _, a in ipairs({ { "\229\133\168\233\131\168", 1 }, { "\228\184\128\229\141\138", 0.5 }, { "\229\155\155\229\136\134\228\185\139\228\184\128", 0.25 } }) do
                    s:addOption(a[1], nil, function() Q.useItem(p, it, a[2]) end)
                end
            elseif cls == "fluid" then
                m:addOption("\229\133\168\233\131\168\229\150\157\229\174\140", nil, function() drink(p, it, 1, true) end)
                if badWater(it:getFluidContainer()) then m:addOption("\228\184\141\231\174\161\228\186\134\239\188\140\231\155\180\230\142\165\229\150\157", nil, function() drink(p, it, 0.25, true) end) end
            elseif cls == "light" or cls == "bandage" or cls == "mag" or cls == "bag" or cls == "clothes" then
                m:addOption("\230\139\191\229\156\168\230\137\139\228\184\138", nil, function() equip(p, it) end)
            end
        end
    end
    local held = p:getPrimaryHandItem() or p:getSecondaryHandItem()
    if held then m:addOption("\230\148\190\230\137\139\228\184\138\231\154\132 " .. held:getDisplayName(), nil, function() ET.qbSet(p, i, held:getFullType(), page) end) end
    local s = sub(e and "\230\143\155\230\136\144\230\153\186\232\131\189\230\160\188" or "\230\148\190\230\153\186\232\131\189\230\160\188")
    for _, sm in ipairs(Q.Smart) do
        local o = s:addOption(sm.text, nil, function() ET.qbSet(p, i, { s = sm.id }, page) end)
        o.iconTexture = ET.qbTexture(sm.icon)
    end
    s = sub(e and "\230\143\155\230\136\144\229\139\149\228\189\156" or "\230\148\190\229\139\149\228\189\156")
    for _, c in ipairs(Q.ActionCats) do
        local o = s:addOption(c[2], nil, nil)
        local s2 = ISContextMenu:getNew(s)
        s:addSubMenu(o, s2)
        for _, a in ipairs(ET.HotkeyActions) do
            if a.cat == c[1] then
                local o2 = s2:addOption(a[2], nil, function() ET.qbSet(p, i, { a = a[1] }, page) end)
                o2.iconTexture = ET.qbTexture(a.icon)
            end
        end
    end
    m:addOption("\229\190\158\229\136\151\232\161\168\232\163\161\233\129\184\239\188\136\231\137\169\229\147\129\227\128\129\229\133\168\233\131\168\231\137\169\229\147\129...\239\188\137", nil, function() Q.openSettings(p, i, page) end)
    if e then m:addOption("\230\184\133\231\169\186\233\128\153\228\184\128\230\160\188", nil, function() ET.qbSet(p, i, nil, page) end) end
    m:addOption("\229\191\171\230\141\183\230\172\132\232\168\173\231\189\174", nil, function() Q.openSettings(p) end)
end

function Q.openSettings(p, i, page)
    local q = ET.qb(p)
    if page then q.page = page end
    Q.sel = i or Q.sel or 1
    ET.openPage(p, "quick")
end

function ET.qbShowHud(player, show)
    if ET.qbHud then
        ET.qbHud:itemTip(nil)
        ET.qbHud:removeFromUIManager()
        ET.qbHud = nil
    end
    if not ET.has("bar") then show = false end
    -- \228\191\174\230\148\185\229\153\168\229\191\171\230\141\183\230\172\132\228\184\141\233\161\175\231\164\186\230\153\130\239\188\140\229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\228\184\128\229\174\154\232\166\129\230\148\190\229\155\158\228\190\134
    if not show then ET.qbApplyVanillaPos("center") end
    if not show or not player then return end
    defineHud()
    ET.qbApplyVanillaPos(ET.qb(player).vanillaPos)
    local hud = ETQuickbarHUD:new(player)
    hud:initialise()
    hud:addToUIManager()
    hud:layout()
    hud:setAlwaysOnTop(false)
    ET.qbHud = hud
end

-- \230\143\155\229\136\134\232\190\168\231\142\135\239\188\154\233\135\141\230\150\176\230\147\186\228\189\141\231\189\174
Events.OnResolutionChange.Add(function()
    if ET.qbHud then ET.qbHud.lastInfo = 0 end
end)

-- =====================================================================
-- \232\131\140\229\140\133\229\143\179\233\141\181\232\143\156\229\150\174\239\188\154\232\168\173\231\130\186\229\191\171\230\141\183\233\141\181 1-9\227\128\1290
-- =====================================================================
Events.OnFillInventoryObjectContextMenu.Add(ET._guarded("\229\143\179\233\141\181\232\143\156\229\150\174", function(playerNum, context, items)
    if playerNum ~= 0 then return end
    local p = getSpecificPlayer(0)
    local item = p and ISInventoryPane.getActualItems(items)[1]
    if not item then return end
    local ft = item:getFullType()
    local opt = context:addOption("\232\168\173\231\130\186\229\191\171\230\141\183\233\141\181\239\188\136\228\191\174\230\148\185\229\153\168\239\188\137", nil, nil)
    local sub = ISContextMenu:getNew(context)
    context:addSubMenu(opt, sub)
    local q = ET.qb(p)
    for i = 1, ET.QB_SLOTS do
        local e = q.pages[q.page].slots[i]
        sub:addOption("\230\140\137\233\141\181 " .. ET.qbKeyLabel(i) .. "  " .. (e and ("\239\188\136\231\143\190\229\156\168\239\188\154" .. Q.entryName(e) .. "\239\188\137") or "\239\188\136\231\169\186\239\188\137"), nil,
            function() ET.qbSet(p, i, ft) end)
    end
end))

-- =====================================================================
-- \228\191\174\230\148\185\229\153\168\233\160\129\233\157\162\239\188\154\229\191\171\230\141\183\230\172\132\227\128\129\231\134\177\233\141\181
-- =====================================================================
ET._uiExtra = ET._uiExtra or {}
table.insert(ET._uiExtra, function(ETWindow, ui)
    local C, FS, BTN_H, CX, CW, CY, CB = ui.C, ui.FS, ui.BTN_H, ui.CX, ui.CW, ui.CY, ui.CB
    local textW = ui.textW
    defineHud()

    -- \228\184\128\233\160\129\231\154\132 10 \229\128\139\230\160\188\229\173\144\239\188\154\229\183\166\233\141\181\233\129\184\228\184\173\239\188\140\229\143\179\233\141\181\230\184\133\231\169\186\239\188\140\230\139\150\229\139\149\228\186\164\230\143\155
    local ETQuickRow = ISPanel:derive("ETQuickRow")
    function ETQuickRow:new(x, y, w, player, onSelect)
        local gap = 6
        local sz = min(64, floor((w - gap * 9) / 10))
        local o = ISPanel:new(x, y, w, sz + FS + 10)
        setmetatable(o, self); self.__index = self
        o.player, o.SZ, o.gap, o.onSelect, o.info, o.last = player, sz, floor((w - sz * 10) / 9), onSelect, {}, 0
        o.background = false
        return o
    end
    function ETQuickRow:slotAt(x)
        local i = floor(x / (self.SZ + self.gap)) + 1
        return (i >= 1 and i <= 10 and x - (i - 1) * (self.SZ + self.gap) <= self.SZ) and i or nil
    end
    function ETQuickRow:prerender()
        local q = ET.qb(self.player)
        local t = now()
        if t - self.last > 250 or self.dirty then
            self.last, self.dirty = t, false
            local ix = Q.scan(self.player)
            for i = 1, 10 do
                local ok, s = pcall(Q.describe, self.player, ix, q.pages[q.page].slots[i])
                self.info[i] = ok and s or {}
            end
        end
        local hov = self:isMouseOver() and self:slotAt(self:getMouseX()) or nil
        for i = 1, 10 do
            local moving = self.drag and self.drag.i == i and self.drag.moved
            Q.drawSlot(self, moving and {} or self.info[i] or {}, (i - 1) * (self.SZ + self.gap), FS + 8,
                { size = self.SZ, hover = hov == i, key = ET.qbKeyLabel(i), sel = Q.sel == i, autoSpawn = q.autoSpawn })
        end
        if self.drag and self.drag.moved then
            local s = self.info[self.drag.i]
            if s and s.tex then self:drawTextureScaledAspect2(s.tex, self:getMouseX() - 18, self:getMouseY() - 18, 36, 36, 0.9, 1, 1, 1) end
        end
    end
    function ETQuickRow:onMouseDown(x)
        local i = self:slotAt(x)
        self.drag = i and { i = i, mx = getMouseX() } or nil
        return true
    end
    function ETQuickRow:onMouseMove()
        if self.drag and abs(getMouseX() - self.drag.mx) > 10 then self.drag.moved = true end
    end
    function ETQuickRow:onMouseMoveOutside() self:onMouseMove() end
    function ETQuickRow:onMouseUp(x)
        local i, d = self:slotAt(x), self.drag
        self.drag = nil
        if not i then return true end
        local slots = ET.qb(self.player).pages[ET.qb(self.player).page].slots
        if d and d.moved then slots[d.i], slots[i] = slots[i], slots[d.i]; self.dirty = true
        elseif d then Q.sel = i; self.onSelect(i) end
        return true
    end
    function ETQuickRow:onMouseUpOutside() self.drag = nil end
    function ETQuickRow:onRightMouseDown() return true end
    function ETQuickRow:onRightMouseUp(x)
        local i = self:slotAt(x)
        if i then ET.qbSet(self.player, i, nil); self.dirty = true end
        return true
    end
    ET._guardClass(ETQuickRow)

    local VMODES = { { "left", "\229\183\166\228\184\139\232\167\146" }, { "center", "\229\142\159\228\189\141" }, { "hidden", "\233\154\177\232\151\143" } }
    local LISTS = { { "bag", "\232\186\171\228\184\138\231\154\132\231\137\169\229\147\129" }, { "smart", "\230\153\186\232\131\189\230\160\188" }, { "act", "\229\139\149\228\189\156 / \230\140\135\228\187\164" }, { "all", "\233\129\138\230\136\178\232\163\161\229\133\168\233\131\168\231\137\169\229\147\129" } }

    function ETWindow:page_quick()
        local p = self.player
        local q = ET.qb(p)
        local gap, y = 8, CY
        Q.sel = Q.sel or 1
        local w4 = floor((CW - gap * 3) / 4)
        local function X(i) return CX + (i - 1) * (w4 + gap) end
        self:toggle(X(1), y, w4, "\233\161\175\231\164\186\229\191\171\230\141\183\230\172\132", function() return q.show end,
            function(v) q.show = v; ET.qbShowHud(p, v) end, "\229\177\143\229\185\149\228\184\139\230\150\185\230\173\163\228\184\173\233\150\147\231\154\132\229\191\171\230\141\183\230\172\132")
        self:toggle(X(2), y, w4, "\230\149\184\229\173\151\233\141\181\228\189\191\231\148\168", function() return q.takeover end,
            function(v) q.takeover = v end, "\230\140\137 1-9\227\128\1290 \228\189\191\231\148\168\239\188\155\231\169\186\232\145\151\231\154\132\230\160\188\229\173\144\228\187\141\231\132\182\232\181\176\233\129\138\230\136\178\229\142\159\231\137\136\229\191\171\230\141\183\230\172\132")
        self:toggle(X(3), y, w4, "\230\178\146\230\156\137\229\176\177\232\174\138\228\184\128\229\128\139", function() return q.autoSpawn end,
            function(v) q.autoSpawn = v end, "\228\189\156\229\188\138\239\188\154\232\186\171\228\184\138\230\178\146\230\156\137\233\128\153\228\187\182\231\137\169\229\147\129\230\153\130\231\155\180\230\142\165\232\174\138\228\184\128\229\128\139\229\135\186\228\190\134\229\134\141\231\148\168")
        self:toggle(X(4), y, w4, "\233\161\175\231\164\186\229\133\169\232\161\140", function() return q.rows == 2 end,
            function(v) q.rows = v and 2 or 1 end, "\228\184\138\233\157\162\229\134\141\229\138\160\228\184\128\232\161\140\239\188\140\233\161\175\231\164\186\228\184\139\228\184\128\233\160\129\239\188\140\231\148\168 Alt + \230\149\184\229\173\151\233\141\181")
        y = y + BTN_H + gap
        self:stepper(X(1), y, w4, "\229\164\167\229\176\143", function() return q.size end, function(v) q.size = clamp(v, 36, 80) end, 4, 36, 80, nil, "\230\160\188\229\173\144\229\164\167\229\176\143\239\188\14036 \229\136\176 80")
        self:stepper(X(2), y, w4, "\230\184\133\230\153\176", function() return q.alpha end, function(v) q.alpha = clamp(v, 20, 100) end, 10, 20, 100, nil, "20 = \229\190\136\233\128\143\230\152\142\239\188\140100 = \230\156\128\230\184\133\230\165\154")
        self:toggle(X(3), y, w4, "\233\142\150\229\174\154\228\189\141\231\189\174", function() return q.lock end,
            function(v) q.lock = v end, "\233\142\150\228\184\138\228\187\165\229\190\140\230\139\150\228\184\141\229\139\149\239\188\155\230\178\146\233\142\150\230\153\130\230\140\137\228\189\143\229\191\171\230\141\183\230\172\132\229\183\166\233\130\138\231\154\132\229\176\143\230\150\185\229\161\138\230\139\150\229\139\149")
        local vb = self:button(X(4), y, w4, "", function() end)
        local function vText()
            for _, m in ipairs(VMODES) do if m[1] == q.vanillaPos then return "\229\142\159\231\137\136\229\191\171\230\141\183\230\172\132\239\188\154" .. m[2] end end
        end
        vb:setTitle(vText())
        vb.etHint = "\233\187\158\228\184\128\228\184\139\230\143\155\239\188\154\230\148\190\229\183\166\228\184\139\232\167\146 / \231\149\153\229\156\168\229\142\159\228\189\141 / \233\154\177\232\151\143\239\188\136\233\154\177\232\151\143\230\153\130\232\133\176\229\184\182\227\128\129\230\167\141\229\165\151\232\163\161\231\154\132\230\157\177\232\165\191\233\161\175\231\164\186\229\156\168\231\169\186\230\160\188\229\173\144\232\163\161\239\188\137"
        vb.onclick = function()
            for i, m in ipairs(VMODES) do
                if m[1] == q.vanillaPos then q.vanillaPos = VMODES[i % 3 + 1][1]; break end
            end
            ET.qbApplyVanillaPos(q.show and q.vanillaPos or "center")
            vb:setTitle(vText())
        end
        y = y + BTN_H + gap + 4

        -- \233\160\129\239\188\1544 \229\128\139\233\160\129\231\176\189 + \230\148\185\229\144\141 + \230\168\161\230\157\191 + \230\184\133\231\169\186
        local pw = floor((CW - gap * 6) / 8)
        for n = 1, Q.PAGES do
            self:button(CX + (n - 1) * (pw + gap), y, pw, n .. " " .. q.pages[n].name, function()
                q.page = n; self:showPage(ET.page)
            end, "\231\183\168\232\188\175\231\172\172 " .. n .. " \233\160\129\239\188\136\229\177\143\229\185\149\228\184\138\231\154\132\229\191\171\230\141\183\230\172\132\228\185\159\231\191\187\229\136\176\233\128\153\228\184\128\233\160\129\239\188\137", q.page == n and "accent" or nil)
        end
        local nx = CX + 4 * (pw + gap)
        local ne = self:entry(nx, y, floor(pw * 1.4), q.pages[q.page].name)
        ne.etHint = "\231\181\166\233\128\153\228\184\128\233\160\129\230\148\185\229\144\141"
        table.insert(self.searches, { box = ne, last = ne:getText(), fn = function()
            local s = trim(ne:getText())
            if s ~= "" then q.pages[q.page].name = s end
        end })
        nx = nx + floor(pw * 1.4) + gap
        self:button(nx, y, floor(pw * 1.3), "\229\165\151\231\148\168\230\168\161\230\157\191", function()
            local m = ISContextMenu.get(0, getMouseX(), getMouseY())
            for _, tp in ipairs(Q.Templates) do
                local o = m:addOption(tp[1] .. "\239\188\154" .. tp[2], nil, function()
                    q.pages[q.page].slots = copySlots(tp[3]); q.pages[q.page].name = tp[1]
                    self:showPage(ET.page)
                end)
            end
            m:addOption("\230\140\137\232\186\171\228\184\138\231\154\132\230\157\177\232\165\191\232\135\170\229\139\149\229\161\171\239\188\154\230\173\166\229\153\168\227\128\129\232\151\165\227\128\129\229\144\131\231\154\132\227\128\129\229\183\165\229\133\183", nil, function()
                q.pages[q.page].slots = Q.autoFill(p)
                self:showPage(ET.page)
            end)
        end, "\228\184\128\230\172\161\230\148\190\229\165\189 10 \230\160\188\239\188\136\230\156\131\230\143\155\230\142\137\233\128\153\228\184\128\233\160\129\231\143\190\229\156\168\231\154\132\229\133\167\229\174\185\239\188\137")
        nx = nx + floor(pw * 1.3) + gap
        self:button(nx, y, CX + CW - nx, "\230\184\133\231\169\186\230\156\172\233\160\129", function()
            q.pages[q.page].slots = {}
            self:showPage(ET.page)
        end, "\233\128\153\228\184\128\233\160\129\231\154\132 10 \230\160\188\229\133\168\233\131\168\230\184\133\231\169\186", "confirm")
        y = y + BTN_H + 4

        local row = ETQuickRow:new(CX, y, CW, p, function() end)
        row.etHint = "\229\183\166\233\141\181\233\129\184\228\184\128\230\160\188\239\188\140\229\134\141\229\156\168\228\184\139\233\157\162\233\187\158\232\166\129\230\148\190\231\154\132\230\157\177\232\165\191\239\188\155\229\143\179\233\141\181\230\184\133\231\169\186\239\188\155\230\139\150\229\139\149\228\186\164\230\143\155\228\189\141\231\189\174"
        self:add(row)
        y = y + row.height + 10

        -- \228\184\139\233\157\162\233\129\184\230\157\177\232\165\191
        self.qbList = self.qbList or "bag"
        local sw = floor(CW * 0.26)
        local bw = floor((CW - sw - gap * 4) / 4)
        for i, l in ipairs(LISTS) do
            self:button(CX + (i - 1) * (bw + gap), y, bw, l[2], function()
                self.qbList = l[1]; self:showPage(ET.page)
            end, nil, self.qbList == l[1] and "accent" or nil)
        end
        local all = Q.pickRows(p, self.qbList)
        local list
        local function fill(s)
            s = ET.skey(trim(s or ""))
            local out = {}
            for _, r in ipairs(all) do
                if s == "" or r.search:find(s, 1, true) then
                    table.insert(out, r)
                    if #out >= 2000 then break end
                end
            end
            list:setRows(out)
        end
        self:searchBox(CX + CW - sw, y, sw, fill)
        y = y + BTN_H + gap
        list = self:list(CX, y, CW, CB - y, FS + 18)
        list.cellW = floor((CW - 14) / 3)
        list.emptyText = self.qbList == "bag" and "\232\186\171\228\184\138\230\178\146\230\156\137\231\137\169\229\147\129" or "\230\178\146\230\156\137\230\137\190\229\136\176"
        list.drawCell = function(l, r, x, cy, w, h)
            local tex = ET.qbTexture(r.icon)
            if tex then l:drawTextureScaledAspect2(tex, x + 6, cy + 4, h - 8, h - 8, 1, 1, 1, 1) end
            l:drawText(r.name, x + h + 6, cy + (h - FS) / 2, C.text.r, C.text.g, C.text.b, 1, UIFont.Small)
            if r.right then l:drawTextRight(r.right, x + w - 8, cy + (h - FS) / 2, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small) end
        end
        list.onHover = function(r) self.hint = r.tip or r.name end
        list.onClick = function(r)
            ET.qbSet(p, Q.sel, r.entry)
            row.dirty = true
            -- \232\135\170\229\139\149\232\183\179\229\136\176\228\184\139\228\184\128\229\128\139\231\169\186\230\160\188\229\173\144
            for k = 1, 10 do
                local i = (Q.sel + k - 1) % 10 + 1
                if not q.pages[q.page].slots[i] then Q.sel = i; break end
            end
        end
        fill("")
        self.hint = "\229\133\136\233\187\158\228\184\138\233\157\162\228\184\128\230\160\188\239\188\140\229\134\141\233\187\158\228\184\139\233\157\162\232\166\129\230\148\190\231\154\132\230\157\177\232\165\191\227\128\130\233\188\160\230\168\153\230\187\190\232\188\170\229\156\168\229\177\143\229\185\149\229\191\171\230\141\183\230\172\132\228\184\138\230\187\190\229\139\149 = \231\191\187\233\160\129\239\188\136\228\185\159\229\143\175\228\187\165\229\156\168\231\134\177\233\141\181\233\160\129\232\168\173\231\191\187\233\160\129\233\141\181\239\188\137"
    end

    -- ---------- \231\134\177\233\141\181 ----------
    function ETWindow:page_hotkey()
        local p = self.player
        local hk = ET.hotkeys(p)
        local y = self:section("\233\187\158\228\184\128\232\161\140\239\188\140\229\134\141\230\140\137\233\141\181\231\155\164\228\184\138\231\154\132\233\141\181\239\188\136\229\143\175\228\187\165\229\184\182 Ctrl / Alt / Shift\239\188\137\227\128\130\233\151\156\230\142\137\233\128\153\229\128\139\231\170\151\229\143\163\229\190\140\231\148\159\230\149\136\227\128\130", CY)
        self.hkCat = self.hkCat or "all"
        local cats = { { "all", "\229\133\168\233\131\168" }, { "set", "\229\183\178\232\168\173\231\189\174" } }
        for _, c in ipairs(Q.ActionCats) do table.insert(cats, c) end
        local gap = 6
        local sw = floor(CW * 0.24)
        local bw = floor((CW - sw - gap * #cats) / #cats)
        for i, c in ipairs(cats) do
            self:button(CX + (i - 1) * (bw + gap), y, bw, c[2], function()
                self.hkCat = c[1]; self.hkScroll = 0; self:showPage(ET.page)
            end, nil, self.hkCat == c[1] and "accent" or nil)
        end
        local rows = {}
        for _, a in ipairs(ET.HotkeyActions) do
            if self.hkCat == "all" or a.cat == self.hkCat or (self.hkCat == "set" and hk[a[1]]) then table.insert(rows, a) end
        end
        local list
        local function fill(s)
            s = ET.skey(trim(s or ""))
            local out = {}
            for _, a in ipairs(rows) do if s == "" or ET.skey(a[2]):find(s, 1, true) then table.insert(out, a) end end
            list:setRows(out, true)
        end
        self:searchBox(CX + CW - sw, y, sw, fill)
        y = y + BTN_H + 8
        list = self:list(CX, y, CW, CB - y - BTN_H - 8, FS + 18)
        list.cellW = floor((CW - 14) / 2)
        list.emptyText = "\233\128\153\232\163\161\233\130\132\230\178\146\230\156\137\231\134\177\233\141\181"
        list.drawCell = function(l, a, x, cy, w, h)
            local tex = ET.qbTexture(a.icon)
            if tex then l:drawTextureScaledAspect2(tex, x + 6, cy + 4, h - 8, h - 8, 1, 1, 1, 1) end
            l:drawText(a[2], x + h + 6, cy + (h - FS) / 2, C.text.r, C.text.g, C.text.b, 1, UIFont.Small)
            local wait = ET.bindWait == a[1]
            local k = hk[a[1]]
            local c = (wait or k) and C.accent or C.dim
            local right = x + w - (k and 30 or 10)
            l:drawTextRight(wait and "\232\171\139\230\140\137\233\141\181...\239\188\136Esc \229\143\150\230\182\136\239\188\137" or ET.keyName(k), right, cy + (h - FS) / 2, c.r, c.g, c.b, 1, UIFont.Small)
            if k then l:drawTextCentre("\195\151", x + w - 14, cy + (h - FS) / 2, C.bad.r, C.bad.g, C.bad.b, 1, UIFont.Small) end
        end
        list.onClick = function(a, lx)
            if hk[a[1]] and lx > list.cellW - 34 then hk[a[1]] = nil; ET.bindWait = nil
            else ET.bindWait = (ET.bindWait ~= a[1]) and a[1] or nil end
        end
        fill("")
        list.scroll = clamp(self.hkScroll or 0, 0, list:maxScroll())
        self.pageRender = function() self.hkScroll = list.scroll end
        self:button(CX + CW - floor(CW * 0.2), CB - BTN_H, floor(CW * 0.2), "\229\133\168\233\131\168\230\184\133\233\153\164", function()
            for k in pairs(hk) do hk[k] = nil end
            self:showPage(ET.page)
        end, "\230\137\128\230\156\137\229\191\171\230\141\183\233\141\181\233\131\189\232\167\163\233\153\164", "confirm")
        self:label("\233\128\153\228\186\155\229\139\149\228\189\156\228\185\159\232\131\189\230\148\190\233\128\178\229\191\171\230\141\183\230\172\132\231\154\132\230\160\188\229\173\144\232\163\161", CX, CB - BTN_H + (BTN_H - FS) / 2, C.dim)
        self.hint = "\229\136\165\231\182\129\233\129\138\230\136\178\232\135\170\229\183\177\229\156\168\231\148\168\231\154\132\233\141\181\239\188\136W A S D\227\128\129E\227\128\129R\227\128\129\231\169\186\230\160\188\231\173\137\239\188\137\239\188\140\229\144\166\229\137\135\229\133\169\229\128\139\229\138\159\232\131\189\230\156\131\229\144\140\230\153\130\232\167\184\231\153\188\227\128\130\230\142\168\232\150\166\229\176\143\233\141\181\231\155\164\227\128\129F7-F12\227\128\129Insert\227\128\129PageUp\239\188\140\230\136\150 Ctrl + \229\173\151\230\175\141\227\128\130"
    end
end)

-- \232\168\173\231\189\174\233\160\129\228\184\139\233\157\162\231\154\132\229\136\151\232\161\168\239\188\154{ entry = \230\148\190\233\128\178\230\160\188\229\173\144\231\154\132\229\133\167\229\174\185, name, icon, right, tip, search }
function Q.pickRows(p, kind)
    local out = {}
    if kind == "smart" then
        for _, s in ipairs(Q.Smart) do
            table.insert(out, { entry = { s = s.id }, name = s.text, icon = s.icon, tip = s.tip, search = ET.skey(s.text) })
        end
    elseif kind == "act" then
        local cat = {}
        for _, c in ipairs(Q.ActionCats) do cat[c[1]] = c[2] end
        for _, a in ipairs(ET.HotkeyActions) do
            table.insert(out, { entry = { a = a[1] }, name = a[2], icon = a.icon, right = cat[a.cat], search = ET.skey(a[2] .. cat[a.cat]) })
        end
    elseif kind == "all" then
        for _, e in ipairs(ET.getItemCache()) do
            table.insert(out, { entry = e.full, name = e.name, icon = e.full, search = ET.skey(e.name .. " " .. e.full) })
        end
    else
        local ix = Q.scan(p)
        for ft, n in pairs(ix.n) do
            local name = ET.qbName(ft)
            table.insert(out, { entry = ft, name = name, icon = ft, right = n > 1 and ("\195\151" .. n) or nil, search = ET.skey(name .. " " .. ft) })
        end
        table.sort(out, function(a, b) return a.name < b.name end)
    end
    return out
end

-- \230\140\137\232\186\171\228\184\138\231\154\132\230\157\177\232\165\191\232\135\170\229\139\149\229\161\171\239\188\154\230\156\128\229\165\189\231\154\132\230\173\166\229\153\168\227\128\129\231\135\136\227\128\129\232\151\165\227\128\129\231\185\131\229\184\182\227\128\129\230\176\180\227\128\129\229\144\131\231\154\132
function Q.autoFill(p)
    local ix = Q.scan(p)
    local slots, used = {}, {}
    local function put(e, it)
        if #slots >= ET.QB_SLOTS or not e then return end
        local key = type(e) == "string" and e or e.s
        if used[key] then return end
        used[key] = true
        slots[#slots + 1] = e
    end
    local function each(cls, n, score)
        local l = {}
        for _, it in ipairs(ix.cls[cls] or {}) do if not it:isBroken() then table.insert(l, it) end end
        table.sort(l, function(a, b) return score(a) > score(b) end)
        for k = 1, min(n, #l) do put(l[k]:getFullType()) end
    end
    each("gun", 2, function(it) return it:getMaxDamage() * it:getMaxRange() end)
    each("melee", 2, function(it) return it:getMinDamage() + it:getMaxDamage() end)
    each("throw", 1, function(it) return it:getExplosionPower() end)
    if ix.cls.gun then put({ s = "reload" }) end
    put({ s = "eat" }); put({ s = "drink" }); put({ s = "bandage" })
    if ix.cls.pill then put({ s = "pills" }) end
    if ix.cls.light then put({ s = "light" }) end
    each("bag", 1, function(it) return it:getCapacity() end)
    return slots
end
