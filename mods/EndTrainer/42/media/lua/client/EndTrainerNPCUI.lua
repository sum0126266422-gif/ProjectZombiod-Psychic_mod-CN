-- =====================================================================
--  \231\156\159\228\186\186 NPC\239\188\154\231\149\140\233\157\162   Project Zomboid B42 -- \229\131\133\229\150\174\230\169\159
--  \233\160\173\233\160\130\229\144\141\229\173\151\229\146\140\232\161\128\230\162\157\227\128\129\229\143\179\233\141\181\232\143\156\229\150\174\227\128\129\229\142\159\231\137\136\232\131\140\229\140\133\231\170\151\232\163\161\231\154\132\227\128\140\228\187\150\231\154\132\232\131\140\229\140\133\227\128\141\227\128\129\229\142\159\231\137\136\233\134\171\231\153\130\231\170\151\239\188\140
--  \228\187\165\229\143\138\228\191\174\230\148\185\229\153\168\232\163\161\231\154\132\233\160\129\233\157\162\239\188\154\230\136\145\231\154\132\233\154\138\228\188\141 / \229\143\172\229\150\154\229\163\171\229\133\181 / \229\133\182\228\187\150\230\180\187\228\186\186 / \231\148\159\230\136\144\230\174\173\229\177\141\227\128\130
-- =====================================================================
local ET = EndTrainer
local NPC = ET and ET.npc
if not NPC or not NPC.before then return end
local U = ET.util
local say, warn, data, now, clamp, trim, toCount = U.say, U.warn, U.data, U.now, U.clamp, U.trim, U.toCount
local floor, max, min = math.floor, math.max, math.min

local function statOf(n, id) return n:getStats():get(CharacterStat[id]) end

-- \228\184\128\229\128\139\228\186\186\231\143\190\229\156\168\231\154\132\231\139\128\230\133\139\239\188\140\231\148\168\228\184\128\229\143\165\232\169\177\232\170\170
function NPC.stateText(f)
    local o = ET.fobj[f.uid]
    if f.downed then
        if f.autoRevive and o and o.respawnAt then return "\229\128\146\228\184\139\228\186\134\239\188\140" .. max(0, math.ceil((o.respawnAt - now()) / 1000)) .. " \231\167\146\229\190\140\229\155\158\228\190\134" end
        return "\233\153\163\228\186\161"
    end
    if not o or not o.z then return (o and o.away) and "\233\155\162\228\189\160\229\164\170\233\129\160\239\188\136\229\183\178\230\148\182\232\181\183\239\188\137" or "\230\173\163\229\156\168\232\182\149\228\190\134" end
    if o.z:getVehicle() then return "\229\156\168\232\187\138\228\184\138" end
    if o.reloading then return "\230\143\155\229\189\136\228\184\173" end
    if o.busy then return "\229\156\168\229\191\153" end
    if o.tgt then return "\230\136\176\233\172\165\228\184\173" end
    if o.recalling then return "\230\173\163\229\156\168\232\183\145\229\155\158\228\190\134" end
    if o.sitting then return "\229\157\144\232\145\151\228\188\145\230\129\175" end
    return NPC.MODE_CN[f.mode] or "\232\183\159\233\154\168"
end

-- =====================================================================
-- \233\160\173\233\160\130\229\144\141\229\173\151\229\146\140\232\161\128\230\162\157
-- =====================================================================
local ROLE_RGB = { mate = { 0.55, 0.9, 1 }, soldier = { 0.6, 0.95, 0.6 }, guard = { 0.95, 0.85, 0.5 },
    civil = { 0.85, 0.85, 0.88 }, bandit = { 1, 0.4, 0.35 } }

local function screenPos(n, up)
    return isoToScreenX(0, n:getX(), n:getY(), n:getZ() + (up or 0)), isoToScreenY(0, n:getX(), n:getY(), n:getZ() + (up or 0))
end
NPC.screenPos = screenPos
-- \233\160\173\233\160\130\229\164\167\231\180\132\229\156\168\232\133\179\228\184\139\229\190\128\228\184\138\229\164\154\229\176\145\229\177\164\233\171\152\239\188\136\229\157\144\232\145\151\227\128\129\232\186\186\232\145\151\232\166\129\228\189\142\228\184\128\228\186\155\239\188\137
function NPC.head(n)
    if n:getVehicle() then return 0.62 end
    if n:isSitOnGround() then return 0.4 end
    if n:isOnFloor() or n:isProne() then return 0.24 end
    return 0.66
end

local function drawTags()
    if #NPC.live == 0 or not NPC.me or ET.hideTags then return end
    local tm = getTextManager()
    local fh = tm:getFontHeight(UIFont.Small)
    for _, o in ipairs(NPC.live) do
        local n, f = o.z, o.f
        if f.showName ~= false and (o.alpha or 0) > 0.5 and not n:isDead() and n:isOnScreen() then
            local x, y = screenPos(n, NPC.head(n))
            local c = ROLE_RGB[f.role] or ROLE_RGB.mate
            local hurt = f.invul ~= true and (o.hp or 100) < 99
            local ty = y - fh - (hurt and 8 or 2)
            tm:DrawStringCentre(UIFont.Small, x + 1, ty + 1, f.name, 0, 0, 0, 0.8 * o.alpha)
            tm:DrawStringCentre(UIFont.Small, x, ty, f.name, c[1], c[2], c[3], o.alpha)
            if hurt then
                local w, p = 50, clamp((o.hp or 100) / 100, 0, 1)
                local sr, bx, by = getRenderer(), floor(x - w / 2), floor(y - 6)
                sr:renderRect(bx - 1, by, w + 2, 5, 0, 0, 0, 0.7 * o.alpha)
                sr:renderRect(bx, by + 1, floor(w * p), 3, 1 - p * 0.6, 0.3 + p * 0.55, 0.3, o.alpha)
            end
        end
    end
end

-- =====================================================================
-- \229\143\179\233\141\181\232\143\156\229\150\174
-- =====================================================================
-- \233\188\160\230\168\153\230\140\135\232\145\151\231\154\132 NPC\239\188\136\230\140\137\229\177\143\229\185\149\228\184\138\231\154\132\232\186\171\233\171\148\231\175\132\229\156\141\239\188\137
function NPC.under(mx, my)
    local best, bd = nil, 1e9
    for _, o in ipairs(NPC.live) do
        local n = o.z
        if (o.alpha or 0) > 0.3 and not n:isDead() and n:isOnScreen() then
            local fx, fy = screenPos(n, 0)
            local _, hy = screenPos(n, NPC.head(n))
            local h = max(24, fy - hy)
            local dx = math.abs(mx - fx)
            if dx < h * 0.3 and my < fy + h * 0.12 and my > hy - h * 0.08 and dx < bd then best, bd = o, dx end
        end
    end
    return best
end

function ET.openPage(player, id)
    if ET.needKey() then ET.askKey(function() ET.openPage(player, id) end); return end
    if not ET.window then ET.toggle() end
    if not ET.window then return end
    for i, pg in ipairs(ETWindow.Pages) do if pg[1] == id then ET.window:showPage(i); return end end
end

function NPC.openTeam(player, f, tab)
    if ET.window then ET.window.fSel, ET.window.fTab, ET.window.fPicker = f.uid, tab or "main", nil end
    NPC.openWith = { uid = f.uid, tab = tab or "main" }
    ET.openPage(player, "follow")
end

-- \230\137\147\233\150\139\229\142\159\231\137\136\231\154\132\233\134\171\231\153\130\230\170\162\230\159\165\231\170\151\239\188\136\229\143\175\228\187\165\231\181\166\228\187\150\229\140\133\231\180\174\227\128\129\230\182\136\230\175\146\227\128\129\231\184\171\233\135\157\227\128\129\228\184\138\229\164\190\230\157\191\227\128\129\229\143\150\229\173\144\229\189\136\239\188\137
function NPC.medical(player, o)
    local n = o.z
    if not n then return end
    local d = NPC.dist2d(player:getX(), player:getY(), n:getX(), n:getY())
    if d > 25 or floor(player:getZ()) ~= floor(n:getZ()) then warn(player, o.f.name .. " \233\155\162\228\189\160\229\164\170\233\129\160\228\186\134\239\188\140\229\133\136\229\143\172\229\155\158\228\187\150"); return end
    NPC.stop(o)
    o.holdUntil = now() + 8000 + d * 700
    ISTimedActionQueue.clear(player)
    if d > 1.7 and not luautils.walkAdj(player, n:getCurrentSquare(), true) then return end
    NPC.med = { o = o, till = o.holdUntil }           -- \232\181\176\229\136\176\228\187\150\232\186\171\233\130\138\229\134\141\233\150\139\229\167\139\230\170\162\230\159\165\239\188\136\232\166\139 medTick\239\188\137
end

-- \229\142\159\231\137\136\230\170\162\230\159\165\230\153\130\231\151\133\228\186\186\231\154\132\229\157\144\230\168\153\228\184\128\233\187\158\233\131\189\228\184\141\232\131\189\232\174\138\239\188\140\230\137\128\228\187\165\232\166\129\231\173\137\229\133\169\229\128\139\228\186\186\233\131\189\231\171\153\231\169\169\228\186\134\230\137\141\233\150\139\229\167\139
local function medTick(t)
    local m = NPC.med
    if not m then return end
    local me, n = NPC.me, m.o.z
    if not n or n:isDead() or t > m.till then NPC.med = nil; return end
    if ISTimedActionQueue.isPlayerDoingAction(me) then return end
    if NPC.dist2d(me:getX(), me:getY(), n:getX(), n:getY()) > 1.9 then return end
    if m.x ~= n:getX() or m.y ~= n:getY() then m.x, m.y = n:getX(), n:getY(); return end
    NPC.med = nil
    m.o.holdUntil = t + 9000
    ISTimedActionQueue.add(ISMedicalCheckAction:new(me, n))
end

local function giveHeld(player, o)
    local it = player:getPrimaryHandItem()
    if not it then warn(player, "\230\137\139\228\184\138\230\178\146\230\156\137\230\157\177\232\165\191"); return end
    if NPC.give(player, o, it) then
        player:setPrimaryHandItem(nil)
        if player:getSecondaryHandItem() == it then player:setSecondaryHandItem(nil) end
        say(player, "\231\181\166\228\186\134 " .. o.f.name .. "\239\188\154" .. it:getDisplayName())
    end
end

NPC.EMOTES = { { "wavehi", "\230\139\155\230\137\139" }, { "salute", "\230\149\172\231\166\174" }, { "thumbsup", "\232\177\142\229\164\167\230\139\135\230\140\135" }, { "clap", "\233\188\147\230\142\140" }, { "shrug", "\232\129\179\232\130\169" },
    { "yes", "\233\187\158\233\160\173" }, { "no", "\230\144\150\233\160\173" }, { "comehere", "\233\129\142\228\190\134" }, { "thankyou", "\233\129\147\232\172\157" }, { "surrender", "\232\136\137\230\137\139\230\138\149\233\153\141" }, { "insult", "\230\140\145\233\135\129" } }

local function npcMenu(player, context, o)
    local f = o.f
    local opt = context:addOptionOnTop(f.name .. "\239\188\136" .. NPC.ROLE_CN[f.role] .. "\239\188\137", nil, nil)
    local m = ISContextMenu:getNew(context)
    context:addSubMenu(opt, m)
    local function add(text, fn) return m:addOption(text, nil, function() U.try(fn) end) end
    if NPC.isMine(f) then
        local function mode(id)
            return function() NPC.setMode(player, f, id); say(player, f.name .. "\239\188\154" .. NPC.MODE_CN[id]) end
        end
        if f.mode ~= "follow" then add("\232\183\159\230\136\145\232\181\176", mode("follow")) end
        if f.mode ~= "stay" then add("\229\156\168\233\128\153\232\163\161\229\190\133\229\145\189", mode("stay")) end
        if f.mode ~= "guard" then add("\229\174\136\228\189\143\233\128\153\232\163\161", mode("guard")) end
        if f.mode ~= "roam" then add("\229\156\168\233\153\132\232\191\145\233\154\168\228\190\191\232\181\176\232\181\176", mode("roam")) end
        add("\232\131\140\229\140\133\229\146\140\232\163\157\229\130\153", function() NPC.openTeam(player, f, "bag") end)
        add("\230\170\162\230\159\165\229\130\183\229\139\162\239\188\136\229\142\159\231\137\136\233\134\171\231\153\130\231\170\151\239\188\137", function() NPC.medical(player, o) end)
        add("\230\129\162\229\190\169\230\187\191\231\139\128\230\133\139", function() if NPC.healOne(o) then say(player, f.name .. " \230\187\191\231\139\128\230\133\139") end end)
        if player:getPrimaryHandItem() then add("\230\138\138\230\137\139\228\184\138\231\154\132\230\157\177\232\165\191\231\181\166\228\187\150", function() giveHeld(player, o) end) end
        local eo = m:addOption("\232\174\147\228\187\150\229\129\154\229\128\139\229\139\149\228\189\156", nil, nil)
        local em = ISContextMenu:getNew(m)
        m:addSubMenu(eo, em)
        for _, e in ipairs(NPC.EMOTES) do
            em:addOption(e[2], nil, function() if o.z then NPC.stop(o); o.z:playEmote(e[1]); o.nextLook = now() + 5000 end end)
        end
        add("\232\169\179\231\180\176\232\168\173\231\189\174", function() NPC.openTeam(player, f, "main") end)
        local bye = ISContextMenu:getNew(m)
        m:addSubMenu(m:addOption("\233\129\163\230\149\163", nil, nil), bye)
        bye:addOption("\231\162\186\229\174\154\232\174\147\228\187\150\233\155\162\233\150\139\239\188\136\228\189\160\231\181\166\233\129\142\231\154\132\230\157\177\232\165\191\230\156\131\233\130\132\231\181\166\228\189\160\239\188\137", nil, function() ET.deleteFollower(player, f.uid) end)
    else
        if f.role == "civil" then
            add("\232\129\138\229\133\169\229\143\165", function() o.z:faceThisObject(player); NPC.talk(o, "civil", 100, true) end)
            add("\232\171\139\228\187\150\229\138\160\229\133\165", function() NPC.recruit(player, f) end)
        elseif f.role == "bandit" then
            add("\230\148\182\230\156\141\239\188\136\229\138\160\229\133\165\228\189\160\231\154\132\233\154\138\228\188\141\239\188\137", function() NPC.recruit(player, f) end)
        end
        add("\230\170\162\230\159\165\229\130\183\229\139\162\239\188\136\229\142\159\231\137\136\233\134\171\231\153\130\231\170\151\239\188\137", function() NPC.medical(player, o) end)
        if f.role ~= "bandit" and player:getPrimaryHandItem() then add("\230\138\138\230\137\139\228\184\138\231\154\132\230\157\177\232\165\191\231\181\166\228\187\150", function() giveHeld(player, o) end) end
        add("\232\174\147\228\187\150\233\155\162\233\150\139", function() ET.deleteFollower(player, f.uid) end)
    end
end

local function onWorldMenu(pn, context, worldobjects, test)
    if test or pn ~= 0 or isClient() then return end
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end
    local mx, my = getMouseX(), getMouseY()
    local o = NPC.under(mx, my)
    if o then npcMenu(player, context, o); return end
    local alive = NPC.teamCount(player)
    if alive == 0 then return end
    local z = floor(player:getZ())
    local x, y = screenToIsoX(0, mx, my, z), screenToIsoY(0, mx, my, z)
    local opt = context:addOption("\233\154\138\228\188\141\239\188\136" .. alive .. " \228\186\186\239\188\137", nil, nil)
    local m = ISContextMenu:getNew(context)
    context:addSubMenu(opt, m)
    m:addOption("\229\142\187\233\128\153\232\163\161", nil, function() NPC.teamGo(player, x, y, z, false) end)
    m:addOption("\229\174\136\228\189\143\233\128\153\232\163\161", nil, function() NPC.teamGo(player, x, y, z, true) end)
    m:addOption("\233\131\189\232\183\159\230\136\145\232\181\176", nil, function() NPC.commandAll(player, "follow") end)
    m:addOption("\229\142\159\229\156\176\229\190\133\229\145\189", nil, function() NPC.commandAll(player, "stay") end)
    m:addOption("\229\133\168\233\131\168\229\143\172\229\155\158", nil, function() ET.recallAll(player) end)
end

-- \232\174\147\230\149\180\233\154\138\229\142\187\230\159\144\232\153\149\239\188\136guard = true\239\188\154\229\136\176\228\186\134\228\187\165\229\190\140\229\174\136\229\156\168\233\130\163\232\163\161\239\188\137\227\128\130\231\155\174\230\168\153\233\187\158\233\153\132\232\191\145\230\175\143\228\186\186\228\184\128\230\160\188\239\188\140\228\184\141\230\156\131\231\150\138\229\156\168\228\184\128\232\181\183
function NPC.teamGo(player, x, y, z, guard)
    local i = 0
    for _, o in ipairs(NPC.live) do
        if NPC.isMine(o.f) and not o.z:isDead() then
            local a, r = i * 2.4, 0.9 * math.sqrt(i)
            local gx, gy = NPC.freeSpot(x + math.cos(a) * r, y + math.sin(a) * r, z, 0, 2)
            if not gx then gx, gy = x, y end
            if guard then NPC.setMode(player, o.f, "guard", gx, gy, z) end
            NPC.orderGo(o, gx, gy, z)
            i = i + 1
        end
    end
    if i > 0 then say(player, i .. (guard and " \229\128\139\228\186\186\229\142\187\229\174\136\228\189\143\233\130\163\232\163\161" or " \229\128\139\228\186\186\233\129\142\229\142\187\228\186\134")) else warn(player, "\232\186\171\233\130\138\230\178\146\230\156\137\233\154\138\229\147\161") end
end

-- =====================================================================
-- \229\142\159\231\137\136\232\131\140\229\140\133\231\170\151\239\188\154\231\171\153\229\156\168\228\187\150\230\151\129\233\130\138\230\153\130\239\188\140\229\143\179\233\130\138\231\154\132\230\136\176\229\136\169\229\147\129\231\170\151\232\163\161\229\164\154\228\184\128\229\128\139\227\128\140\228\187\150\231\154\132\232\131\140\229\140\133\227\128\141
-- =====================================================================
local function onContainers(page, stage)
    if stage ~= "beforeFloor" or page.onCharacter or page.player ~= 0 or not NPC.me then return end
    for _, o in ipairs(NPC.near(NPC.me, 2.2)) do
        local inv = o.z:getInventory()
        inv:setExplored(true)
        local b = page:addContainerButton(inv, page.invbasic or getTexture("media/ui/Icon_InventoryBasic.png"), o.f.name, o.f.name .. " \231\154\132\232\131\140\229\140\133")
        b.capacity = o.z:getMaxWeight()
        -- \228\187\150\232\131\140\232\145\151\231\154\132\229\140\133
        local worn = o.z:getWornItems()
        for i = 0, worn:size() - 1 do
            local it = worn:getItemByIndex(i)
            if it and instanceof(it, "InventoryContainer") then
                page:addContainerButton(it:getInventory(), it:getTex(), it:getName(), o.f.name .. "\239\188\154" .. it:getName())
            end
        end
    end
end

-- \232\181\176\232\191\145 / \233\155\162\233\150\139\230\159\144\228\186\186\230\153\130\229\136\183\230\150\176\228\184\128\230\172\161\230\136\176\229\136\169\229\147\129\231\170\151\239\188\155\233\134\171\231\153\130\231\170\151\233\150\139\232\145\151\230\153\130\232\174\147\228\187\150\231\171\153\232\145\151\229\136\165\229\139\149
local lastNear, nextNear = "", 0
local function nearTick()
    local t = now()
    if t < nextNear or not NPC.me then return end
    nextNear = t + 300
    if #NPC.live == 0 and lastNear == "" then return end
    medTick(t)
    local ids = {}
    for _, o in ipairs(NPC.near(NPC.me, 2.2)) do table.insert(ids, o.uid) end
    table.sort(ids)
    local key = table.concat(ids, ",")
    if key ~= lastNear then
        lastNear = key
        ISInventoryPage.dirtyUI()
    end
    for _, o in ipairs(NPC.live) do
        local w = ISMedicalCheckAction and ISMedicalCheckAction.HealthWindows[o.z]
        if w and w:isVisible() and w:getIsVisible() then o.holdUntil = t + 700 end
    end
end

Events.OnPreUIDraw.Add(ET._guarded("NPC \229\144\141\229\173\151", drawTags, "trainer"))
Events.OnFillWorldObjectContextMenu.Add(ET._guarded("NPC \229\143\179\233\141\181\232\143\156\229\150\174", onWorldMenu, "trainer"))
Events.OnRefreshInventoryWindowContainers.Add(ET._guarded("NPC \232\131\140\229\140\133\231\170\151", onContainers, "trainer"))
Events.OnTick.Add(ET._guarded("NPC \233\153\132\232\191\145", nearTick, "trainer"))

-- =====================================================================
-- \228\191\174\230\148\185\229\153\168\233\160\129\233\157\162
-- =====================================================================
NPC.PARTS_CN = { Hand_L = "\229\183\166\230\137\139", Hand_R = "\229\143\179\230\137\139", ForeArm_L = "\229\183\166\229\137\141\232\135\130", ForeArm_R = "\229\143\179\229\137\141\232\135\130", UpperArm_L = "\229\183\166\228\184\138\232\135\130", UpperArm_R = "\229\143\179\228\184\138\232\135\130",
    Torso_Upper = "\232\131\184\233\131\168", Torso_Lower = "\232\133\185\233\131\168", Head = "\233\160\173\233\131\168", Neck = "\232\132\150\229\173\144", Groin = "\232\133\185\232\130\161\230\186\157", UpperLeg_L = "\229\183\166\229\164\167\232\133\191", UpperLeg_R = "\229\143\179\229\164\167\232\133\191",
    LowerLeg_L = "\229\183\166\229\176\143\232\133\191", LowerLeg_R = "\229\143\179\229\176\143\232\133\191", Foot_L = "\229\183\166\232\133\179", Foot_R = "\229\143\179\232\133\179" }

-- \228\184\128\229\128\139\233\131\168\228\189\141\231\154\132\229\130\183\239\188\154\230\150\135\229\173\151 + \229\154\180\233\135\141\231\168\139\229\186\166\239\188\1360 \230\178\146\228\186\139 / 1 \232\188\149 / 2 \233\135\141\239\188\137
function NPC.partText(p)
    local t, lv = {}, 0
    local function add(s, l) table.insert(t, s); lv = max(lv, l) end
    if p:bitten() then add("\232\162\171\229\146\172", 2) end
    if p:deepWounded() then add("\230\183\177\229\130\183\229\143\163", 2) end
    if p:isCut() then add("\229\137\178\229\130\183", 1) end
    if p:scratched() then add("\230\138\147\229\130\183", 1) end
    if p:isBurnt() then add("\231\135\146\229\130\183", 1) end
    if p:haveBullet() then add("\230\156\137\229\173\144\229\189\136", 2) end
    if p:haveGlass() then add("\230\156\137\231\142\187\231\146\131", 2) end
    if p:getFractureTime() > 0 then add("\233\170\168\230\138\152", 2) end
    if p:isInfectedWound() then add("\229\130\183\229\143\163\230\132\159\230\159\147", 1) end
    if p:bleeding() then add("\230\181\129\232\161\128", 2) end
    if p:bandaged() then
        if p:getBandageLife() > 0 then add("\229\183\178\229\140\133\231\180\174", 0) else add("\231\185\131\229\184\182\232\135\159\228\186\134", 1) end
        if lv == 2 then lv = 1 end
    end
    if p:stitched() then add("\229\183\178\231\184\171\229\144\136", 0) end
    return table.concat(t, "\227\128\129"), lv
end

local function pages(W, K)
    local C, FS, FM, BTN_H, CX, CW, CY, CB = K.C, K.FS, K.FM, K.BTN_H, K.CX, K.CW, K.CY, K.CB
    local textW = K.textW
    local GAP = 10

    -- \233\160\144\232\166\189\231\156\159\228\186\186\232\186\171\233\171\148\239\188\136\228\187\150\231\143\190\229\156\168\231\156\159\230\173\163\231\169\191\232\145\151\227\128\129\230\139\191\232\145\151\231\154\132\230\168\163\229\173\144\239\188\137
    local function showBody(pv, n)
        if not pv then return end
        local ok = pcall(function() pv:setCharacter(n) end)
        pv.etLoaded = ok
        pv:setVisible(ok)
    end

    local function tabs(self, x, y, w, list, cur, fn)
        local bw = floor((w - (#list - 1) * 6) / #list)
        for i, tb in ipairs(list) do
            self:button(x + (i - 1) * (bw + 6), y, bw, tb[2], function() fn(tb[1]) end, tb[3], cur == tb[1] and "accent" or nil)
        end
        return y + BTN_H + 12
    end

    local function radios(self, x, y, w, list, cur, fn, cols)
        cols = cols or #list
        local bw = floor((w - (cols - 1) * 8) / cols)
        for i, r in ipairs(list) do
            local c, row = (i - 1) % cols, floor((i - 1) / cols)
            self:button(x + c * (bw + 8), y + row * (BTN_H + 6), bw, r[2], function() fn(r[1]) end, r[3], cur == r[1] and "accent" or nil)
        end
        return y + math.ceil(#list / cols) * (BTN_H + 6) + 4
    end

    -- ================= \230\136\145\231\154\132\233\154\138\228\188\141 =================
    function W:page_follow()
        local p = self.player
        if NPC.openWith then self.fSel, self.fTab, self.fPicker = NPC.openWith.uid, NPC.openWith.tab, nil; NPC.openWith = nil end
        local all = {}
        for _, f in ipairs(ET.followers(p)) do if NPC.isMine(f) then table.insert(all, f) end end
        local f = nil
        for _, r in ipairs(all) do if r.uid == self.fSel then f = r end end
        if not f then f = all[1]; self.fSel = f and f.uid or nil end

        local leftW = floor(CW * 0.33)
        local y = CY
        local prevH = floor((CB - CY) * 0.40)
        local pv = self:charPreview(CX, y, leftW, prevH)
        self.previewModel = pv
        local function femaleOf(cfg)
            local o = ET.fobj[cfg.uid]
            if o and o.z then return o.z:isFemale() end
            return cfg.gender == 2
        end
        self.showReal = function()
            if not pv or not f then return end
            local o = ET.fobj[f.uid]
            if o and o.z and not o.z:isDead() then showBody(pv, o.z) else pv.etShow(f.outfit, femaleOf(f)) end
        end
        self.showReal()
        self.onOutfitHover = function(id) if pv and f then pv.etShow(id, femaleOf(f)) end end
        y = y + prevH + 8

        -- \229\144\141\229\150\174
        local listH = CB - y - (BTN_H + 8) * 2
        local lst = self:list(CX, y, leftW, listH, FS * 2 + 16)
        lst:setRows(all)
        for i, r in ipairs(all) do if r.uid == self.fSel then lst.selected = i; lst:ensureVisible(i) end end
        lst.emptyText = "\233\154\138\228\188\141\232\163\161\233\130\132\230\178\146\230\156\137\228\186\186"
        lst.drawRow = function(l, r, ry, w)
            local o = ET.fobj[r.uid]
            local n = o and o.z
            local held = n and n:getPrimaryHandItem()
            local tex = held and held:getTex() or (not n and ET.getWeaponInfo(r.weapon).tex) or nil
            if tex then l:drawTextureScaledAspect2(tex, 6, ry + (l.rowH - 28) / 2, 28, 28, 1, 1, 1, 1) end
            local rc = ROLE_RGB[r.role] or ROLE_RGB.mate
            l:drawText(r.name, 40, ry + 6, rc[1], rc[2], rc[3], 1, UIFont.Small)
            l:drawText(NPC.stateText(r), 40, ry + FS + 10, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small)
            l:drawTextRight("\230\147\138\230\174\186 " .. (r.kills or 0), w - 10, ry + 6, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small)
            if r.invul == true then
                l:drawTextRight("\231\132\161\230\149\181", w - 10, ry + FS + 10, C.accent.r, C.accent.g, C.accent.b, 1, UIFont.Small)
            else
                local bw, hp = 60, n and (o.hp or 100) / 100 or 0
                l:drawRect(w - 10 - bw, ry + FS + 14, bw, 6, 1, 0.25, 0.1, 0.1)
                l:drawRect(w - 10 - bw, ry + FS + 14, bw * clamp(hp, 0, 1), 6, 1, C.good.r, C.good.g, C.good.b)
            end
        end
        lst.onClick = function(r) self.fSel = r.uid; self.fPicker = nil; self:showPage(ET.page) end
        local by = y + listH + 8
        self:button(CX, by, leftW, "+ \230\139\155\228\184\128\229\128\139\232\183\159\231\143\173", function()
            local nf = ET.addFollower(p, { weapon = "Base.BaseballBat" })
            self.fSel, self.fPicker, self.fTab = nf.uid, nil, "main"
            self:showPage(ET.page)
        end, "\231\156\159\228\186\186\239\188\140\228\184\141\230\152\175\230\174\173\229\177\141\239\188\154\230\156\137\232\135\170\229\183\177\231\154\132\232\131\140\229\140\133\227\128\129\230\138\128\232\131\189\227\128\129\233\163\162\233\164\147\229\146\140\229\130\183\229\139\162\239\188\140\232\131\189\233\150\139\230\167\141\227\128\129\233\150\139\233\150\128\227\128\129\231\191\187\231\170\151\227\128\129\228\184\138\232\187\138", "accent")
        by = by + BTN_H + 8
        local hw = floor((leftW - 8) / 2)
        self:button(CX, by, hw, "\229\133\168\233\131\168\229\143\172\229\155\158", ET.recallAll, "\230\137\128\230\156\137\228\186\186\232\183\145\229\155\158\228\189\160\232\186\171\233\130\138\228\184\166\230\148\185\231\130\186\232\183\159\233\154\168\239\188\136\229\164\170\233\129\160\230\136\150\228\184\141\229\156\168\229\144\140\228\184\128\229\177\164\230\137\141\231\158\172\231\167\187\239\188\137")
        self:button(CX + hw + 8, by, hw, "\229\133\168\233\131\168\233\129\163\230\149\163", function()
            local back = 0
            for i = #all, 1, -1 do back = back + ET.deleteFollower(p, all[i].uid, true) end
            say(p, "\233\154\138\228\188\141\232\167\163\230\149\163\228\186\134" .. NPC.backText(back))
            self.fSel = nil
            self:showPage(ET.page)
        end, "\232\183\159\231\143\173\227\128\129\229\163\171\229\133\181\227\128\129\229\174\136\232\161\155\229\133\168\233\131\168\233\155\162\233\150\139\227\128\130\228\189\160\231\181\166\233\129\142\228\187\150\229\128\145\231\154\132\230\157\177\232\165\191\230\148\190\229\155\158\228\189\160\232\131\140\229\140\133", "confirm")

        local rx = CX + leftW + 14
        local rw = CW - leftW - 14
        -- \228\187\150\229\128\146\228\184\139\228\186\134\227\128\129\232\181\176\233\129\160\232\162\171\230\148\182\232\181\183\228\186\134\227\128\129\229\143\136\229\155\158\228\190\134\228\186\134\239\188\140\230\136\150\232\128\133\233\154\138\228\188\141\228\186\186\230\149\184\232\174\138\228\186\134\239\188\154\230\149\180\233\160\129\233\135\141\230\150\176\230\142\146\228\184\128\230\172\161
        local function watch()
            local function key()
                local n, o = 0, f and ET.fobj[f.uid]
                for _, r in ipairs(ET.followers(p)) do if NPC.isMine(r) then n = n + 1 end end
                return n, o and o.z or nil
            end
            local n0, body0 = key()
            local draw = self.pageRender
            self.pageRender = function(win)
                local n, body = key()
                if n ~= n0 or body ~= body0 then win.needRefresh = true; return end
                if draw then draw(win) end
            end
        end
        if not f then
            self:label("\233\187\158\229\183\166\228\184\139\227\128\140+ \230\139\155\228\184\128\229\128\139\232\183\159\231\143\173\227\128\141\227\128\130\228\190\134\231\154\132\230\152\175\231\156\159\228\186\186\239\188\154", rx, CY + 6)
            for i, s in ipairs({ "\229\146\140\228\189\160\228\184\128\230\168\163\230\156\131\232\181\176\227\128\129\230\156\131\232\183\145\227\128\129\230\156\131\232\185\178\227\128\129\230\156\131\233\150\139\233\150\128\231\191\187\231\170\151\227\128\129\230\156\131\229\157\144\228\189\160\231\154\132\232\187\138", "\233\150\128\233\142\150\232\145\151\229\176\177\231\148\168\228\189\160\231\154\132\233\145\176\229\140\153\233\150\139\239\188\140\230\178\146\230\156\137\233\145\176\229\140\153\229\176\177\232\135\170\229\183\177\230\146\172\239\188\155\233\129\142\228\186\134\233\150\128\230\156\131\233\154\168\230\137\139\233\151\156\228\184\138", "\231\148\168\231\156\159\231\154\132\230\167\141\229\146\140\229\173\144\229\189\136\239\188\140\230\156\131\231\158\132\230\186\150\227\128\129\230\143\155\229\189\136\227\128\129\229\140\133\231\180\174\227\128\129\229\144\131\233\163\175\229\150\157\230\176\180",
                "\228\184\141\230\156\131\232\170\164\229\130\183\228\189\160\239\188\140\233\154\148\232\145\151\232\187\138\233\150\139\230\167\141\228\185\159\228\184\141\230\156\131\230\137\147\229\163\158\228\189\160\231\154\132\232\187\138\229\146\140\231\137\178\231\149\156", "\232\186\171\228\184\138\231\154\132\232\161\163\230\156\141\227\128\129\232\131\140\229\140\133\227\128\129\230\173\166\229\153\168\233\131\189\230\152\175\231\156\159\231\137\169\229\147\129\239\188\140\229\143\175\228\187\165\231\181\166\228\187\150\228\185\159\229\143\175\228\187\165\230\139\191\229\155\158\228\190\134", "\233\151\156\230\142\137\227\128\140\231\132\161\230\149\181\227\128\141\229\190\140\230\156\131\231\156\159\231\154\132\229\143\151\229\130\183\227\128\129\230\181\129\232\161\128\227\128\129\230\132\159\230\159\147\227\128\129\229\128\146\228\184\139",
                "\229\173\152\230\170\148\230\156\131\233\128\163\229\144\140\228\187\150\231\154\132\232\131\140\229\140\133\227\128\129\229\130\183\229\139\162\227\128\129\230\138\128\232\131\189\228\184\128\232\181\183\228\191\157\229\173\152" }) do
                self:label("\194\183 " .. s, rx, CY + 6 + i * (FS + 10), C.dim)
            end
            self.hint = "\230\136\144\233\154\138\231\154\132\229\163\171\229\133\181\229\156\168\227\128\140\229\143\172\229\150\154\229\163\171\229\133\181\227\128\141\233\160\129\239\188\155\229\185\184\229\173\152\232\128\133\227\128\129\229\185\179\230\176\145\227\128\129\230\149\181\228\186\186\229\156\168\227\128\140\229\133\182\228\187\150\230\180\187\228\186\186\227\128\141\233\160\129\227\128\130"
            watch()
            return
        end
        if self.fPicker then return self:teamPicker(f, rx, rw) end

        -- \229\144\141\229\173\151 + \229\136\134\233\160\129
        local ry = CY
        local lw = textW("\229\144\141\229\173\151") + 10
        self:label("\229\144\141\229\173\151", rx, ry + (BTN_H - FS) / 2)
        local nameBox = self:entry(rx + lw, ry, rw - lw, f.name)
        table.insert(self.searches, { box = nameBox, last = f.name, fn = function()
            local t = trim(nameBox:getText())
            if t ~= "" then
                f.name = t
                local o = ET.fobj[f.uid]
                if o and o.z then NPC.setName(o.z, t) end
            end
        end })
        ry = ry + BTN_H + 8
        local tab = self.fTab or "main"
        ry = tabs(self, rx, ry, rw, { { "main", "\229\145\189\228\187\164" }, { "power", "\232\131\189\229\138\155" }, { "status", "\231\139\128\230\133\139\229\130\183\229\139\162" }, { "bag", "\232\131\140\229\140\133\232\163\157\229\130\153" } }, tab,
            function(id) self.fTab = id; self:showPage(ET.page) end)
        self["team_" .. tab](self, f, rx, ry, rw)
        watch()
    end

    -- \228\187\150\231\143\190\229\156\168\228\184\141\229\156\168\232\186\171\233\130\138\239\188\136\229\128\146\228\184\139 / \230\148\182\232\181\183 / \230\173\163\229\156\168\232\182\149\228\190\134\239\188\137\239\188\154\229\143\170\233\161\175\231\164\186\231\139\128\230\133\139\239\188\140\228\186\186\229\155\158\228\190\134\230\153\130\233\160\129\233\157\162\230\156\131\232\135\170\229\183\177\230\143\155\229\155\158\228\190\134
    local function noBody(self, f, rx, ry)
        self.pageRender = function(win)
            win:drawText(f.name .. "\239\188\154" .. NPC.stateText(f), rx, ry + 6, C.text.r, C.text.g, C.text.b, 1, UIFont.Small)
        end
    end

    -- \229\145\189\228\187\164
    function W:team_main(f, rx, ry, rw)
        local p = self.player
        local half = floor((rw - GAP) / 2)
        local function reload() self:showPage(ET.page) end
        self:button(rx, ry, half, "\229\164\150\232\167\128\239\188\154" .. (f.outfit and ET.outfitName(f.outfit) or "\233\154\168\230\169\159\230\156\141\232\163\157"), function()
            self.fPicker = "outfit"; reload()
        end, "\229\190\158\229\133\168\233\131\168\230\156\141\232\163\157\232\163\161\233\129\184\228\184\128\230\149\180\229\165\151\239\188\136\228\189\160\231\181\166\228\187\150\231\154\132\230\157\177\232\165\191\230\156\131\228\191\157\231\149\153\239\188\137")
        self:button(rx + half + GAP, ry, half, "\230\173\166\229\153\168\239\188\154" .. ET.getWeaponInfo(f.weapon).name, function()
            self.fPicker = "weapon"; reload()
        end, "\231\153\188\228\184\128\230\138\138\230\173\166\229\153\168\231\181\166\228\187\150\239\188\140\228\184\141\228\189\148\231\148\168\228\189\160\231\154\132\231\137\169\229\147\129\239\188\155\230\131\179\232\174\147\228\187\150\231\148\168\228\189\160\231\154\132\230\167\141\239\188\140\229\142\187\227\128\140\232\131\140\229\140\133\232\163\157\229\130\153\227\128\141\231\181\166\228\187\150")
        ry = ry + BTN_H + 8
        ry = radios(self, rx, ry, rw, { { 0, "\230\128\167\229\136\165\233\154\168\230\169\159" }, { 1, "\231\148\183" }, { 2, "\229\165\179" } }, f.gender, function(v)
            f.gender = v; ET.applyFollowerSettings(p, f, true); reload()
        end)
        ry = radios(self, rx, ry, rw, {
            { "follow", "\232\183\159\233\154\168", "\232\183\159\232\145\151\228\189\160\232\181\176\239\188\140\228\189\160\232\183\145\228\187\150\228\185\159\232\183\145\239\188\140\228\189\160\232\185\178\228\187\150\228\185\159\232\185\178" },
            { "stay", "\229\190\133\229\145\189", "\231\171\153\229\156\168\229\142\159\229\156\176\228\184\141\229\139\149\239\188\140\229\143\170\230\137\147\229\164\160\229\190\151\232\145\151\231\154\132" },
            { "guard", "\229\174\136\232\161\155", "\229\174\136\228\189\143\231\143\190\229\156\168\231\154\132\228\189\141\231\189\174\239\188\140\230\137\147\232\173\166\230\136\146\231\175\132\229\156\141\229\133\167\231\154\132\239\188\140\230\137\147\229\174\140\229\155\158\229\142\159\228\189\141" },
            { "roam", "\233\150\146\233\128\155", "\229\156\168\233\153\132\232\191\145\233\154\168\228\190\191\232\181\176\232\181\176\239\188\140\231\156\139\232\166\139\230\174\173\229\177\141\229\176\177\230\137\147" } }, f.mode, function(v) NPC.setMode(p, f, v); reload() end)
        ry = ry + 4
        local toggles = {
            { "fight",    "\230\156\131\230\136\176\233\172\165",         "\233\151\156\230\142\137\229\190\140\229\143\170\232\183\159\232\145\151\239\188\140\228\184\141\230\137\147" },
            { "zTarget",  "\230\156\131\232\162\171\230\174\173\229\177\141\230\148\187\230\147\138",   "\230\174\173\229\177\141\231\156\139\232\166\139\228\187\150\230\156\131\229\131\143\232\191\189\228\189\160\228\184\128\230\168\163\230\146\178\233\129\142\229\142\187\227\128\130\233\151\156\230\142\137\229\190\140\230\174\173\229\177\141\231\156\139\228\184\141\232\166\139\228\187\150" },
            { "run",      "\230\156\131\229\165\148\232\183\145",         "\232\191\189\230\149\181\228\186\186\227\128\129\232\191\189\228\189\160\230\153\130\231\148\168\232\183\145\231\154\132" },
            { "sneak",    "\232\183\159\230\136\145\228\184\128\232\181\183\230\189\155\232\161\140",   "\228\189\160\232\185\178\228\184\139\230\153\130\228\187\150\228\185\159\232\185\178\228\184\139\239\188\140\232\128\140\228\184\148\228\184\141\230\156\131\228\184\187\229\139\149\229\142\187\230\131\185\230\178\146\231\153\188\231\143\190\228\189\160\229\128\145\231\154\132\230\174\173\229\177\141" },
            { "ride",     "\232\183\159\230\136\145\228\184\138\232\187\138",       "\228\189\160\228\184\138\232\187\138\230\153\130\228\187\150\229\157\144\229\136\176\231\169\186\229\186\167\228\189\141\228\184\138\239\188\140\228\189\160\228\184\139\232\187\138\228\187\150\228\185\159\228\184\139\232\187\138" },
            { "gunNoise", "\230\167\141\232\129\178\230\156\131\229\188\149\228\190\134\230\174\173\229\177\141", "\233\151\156\230\142\137\229\190\140\228\187\150\233\150\139\230\167\141\229\185\190\228\185\142\230\178\146\230\156\137\229\139\149\233\157\156" },
            { "showName", "\233\160\173\233\160\130\229\144\141\229\173\151",       "\229\143\151\229\130\183\230\153\130\229\144\141\229\173\151\228\184\139\233\157\162\233\130\132\230\156\131\233\161\175\231\164\186\232\161\128\230\162\157" },
            { "talk",     "\230\156\131\232\170\170\232\169\177",         "\231\153\188\231\143\190\230\149\181\228\186\186\227\128\129\230\143\155\229\189\136\227\128\129\229\143\151\229\130\183\227\128\129\233\164\147\228\186\134\227\128\129\233\150\146\232\145\151\230\153\130\229\129\182\231\136\190\232\170\170\228\184\128\229\143\165" },
        }
        for i, tg in ipairs(toggles) do
            local col, row = (i - 1) % 2, floor((i - 1) / 2)
            self:toggle(rx + col * (half + GAP), ry + row * (BTN_H + 6), half, tg[2], function() return f[tg[1]] ~= false end,
                function(v) f[tg[1]] = v; ET.applyFollowerSettings(p, f, false) end, tg[3])
        end
        ry = ry + math.ceil(#toggles / 2) * (BTN_H + 6) + 8
        ry = self:grid(ry, {
            { "\229\143\172\229\155\158", function() ET.recallFollower(p, f) end, "\232\183\145\229\155\158\228\189\160\232\186\171\233\130\138\228\184\166\230\148\185\231\130\186\232\183\159\233\154\168\239\188\136\229\164\170\233\129\160\230\136\150\228\184\141\229\156\168\229\144\140\228\184\128\229\177\164\230\137\141\231\158\172\231\167\187\239\188\137" },
            { "\230\187\191\231\139\128\230\133\139", function()
                local o = ET.fobj[f.uid]
                if NPC.healOne(o) then say(p, f.name .. " \230\187\191\231\139\128\230\133\139")
                elseif f.downed then NPC.revive(p, f)
                else f.healOnLoad = true; say(p, f.name .. " \233\155\162\228\189\160\229\164\170\233\129\160\239\188\140\231\173\137\228\187\150\229\155\158\229\136\176\228\189\160\232\186\171\233\130\138\230\153\130\229\176\177\230\152\175\230\187\191\231\139\128\230\133\139") end
            end, "\229\130\183\229\133\168\229\165\189\227\128\129\229\144\131\233\163\189\229\150\157\232\182\179\227\128\129\233\171\148\229\138\155\229\155\158\230\187\191" },
            { "\232\164\135\232\163\189\228\184\128\229\128\139", function() local nf = ET.cloneFollower(p, f); self.fSel = nf.uid; reload() end, "\231\133\167\232\145\151\228\187\150\229\134\141\230\139\155\228\184\128\229\128\139\239\188\154\229\164\150\232\167\128\227\128\129\230\173\166\229\153\168\227\128\129\232\131\189\229\138\155\233\131\189\228\184\128\230\168\163" },
            { "\233\135\141\230\150\176\231\148\159\230\136\144", function() ET.respawnFollower(p, f); reload() end, "\230\143\155\228\184\128\229\128\139\229\133\168\230\150\176\231\154\132\232\186\171\233\171\148\227\128\130\228\189\160\231\181\166\233\129\142\228\187\150\231\154\132\230\157\177\232\165\191\230\148\190\229\155\158\228\189\160\232\131\140\229\140\133", "confirm" },
            { "\232\131\189\229\138\155\229\165\151\231\148\168\229\136\176\229\133\168\233\154\138", function() ET.copyFollowerSettings(p, f, false) end, "\230\138\138\228\187\150\231\154\132\230\173\166\229\153\168\229\146\140\229\133\168\233\131\168\232\131\189\229\138\155\232\164\135\232\163\189\231\181\166\230\137\128\230\156\137\228\186\186\239\188\136\229\144\141\229\173\151\229\146\140\229\164\150\232\167\128\228\184\141\232\174\138\239\188\137" },
            { "\233\129\163\230\149\163", function() ET.deleteFollower(p, f.uid); self.fSel = nil; reload() end, "\233\155\162\233\150\139\233\154\138\228\188\141\227\128\130\228\189\160\231\181\166\233\129\142\228\187\150\231\154\132\230\157\177\232\165\191\230\148\190\229\155\158\228\189\160\232\131\140\229\140\133", "confirm" },
        }, 3, rx, rw)
        local infoY = ry
        self.pageRender = function(win)
            local o = ET.fobj[f.uid]
            local n = o and o.z
            local w = n and n:getPrimaryHandItem()
            local lines = { { "\231\143\190\229\156\168", NPC.stateText(f) } }
            if n then
                table.insert(lines, { "\230\137\139\232\163\161", w and (w:getDisplayName() .. (NPC.isGun(w) and string.format("\239\188\136%d / %d \231\153\188\239\188\137", w:getCurrentAmmoCount(), w:getMaxAmmo()) or "")) or "\231\169\186\230\137\139" })
                table.insert(lines, { "\232\183\157\233\155\162", string.format("%.1f \230\160\188", n:DistTo(p)) })
            end
            table.insert(lines, { "\230\136\176\231\184\190", "\230\147\138\230\174\186 " .. (f.kills or 0) .. (f.deadCount and (" \194\183 \229\128\146\228\184\139\233\129\142 " .. f.deadCount .. " \230\172\161") or "") })
            local h = #lines * (FS + 6) + 10
            if infoY + h > CB then return end
            win:drawRect(rx, infoY - 4, rw, h, 1, C.card.r, C.card.g, C.card.b)
            for i, l in ipairs(lines) do
                local ly = infoY + (i - 1) * (FS + 6)
                win:drawText(l[1], rx + 12, ly, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small)
                win:drawText(l[2], rx + 80, ly, C.text.r, C.text.g, C.text.b, 1, UIFont.Small)
            end
        end
        self.hint = "\229\176\141\232\145\151\228\187\150\233\187\158\229\143\179\233\141\181\228\185\159\232\131\189\228\184\139\229\145\189\228\187\164\227\128\129\233\150\139\232\131\140\229\140\133\227\128\129\231\156\139\229\130\183\229\139\162\239\188\155\229\176\141\232\145\151\229\156\176\233\157\162\233\187\158\229\143\179\233\141\181\229\143\175\228\187\165\232\174\147\229\133\168\233\154\138\233\129\142\229\142\187\227\128\130"
    end

    -- \232\131\189\229\138\155
    function W:team_power(f, rx, ry, rw)
        local p = self.player
        local half = floor((rw - GAP) / 2)
        local toggles = {
            { "invul",      "\231\132\161\230\149\181",             "\233\151\156\230\142\137\229\190\140\229\146\140\228\189\160\228\184\128\230\168\163\239\188\154\230\156\131\229\143\151\229\130\183\227\128\129\230\181\129\232\161\128\227\128\129\233\170\168\230\138\152\227\128\129\229\128\146\228\184\139" },
            { "oneHit",     "\228\184\128\230\147\138\229\191\133\230\174\186",         "\230\137\147\228\184\173\231\154\132\230\174\173\229\177\141\231\155\180\230\142\165\230\173\187" },
            { "infAmmo",    "\229\173\144\229\189\136\231\148\168\228\184\141\229\174\140",       "\230\143\155\229\189\136\229\139\149\228\189\156\231\133\167\229\129\154\239\188\140\229\189\136\232\151\165\232\135\170\229\139\149\232\163\156\230\187\191\227\128\130\233\151\156\230\142\137\229\190\140\232\166\129\233\157\160\228\189\160\231\181\166\229\173\144\229\189\136" },
            { "infMed",     "\231\185\131\229\184\182\231\148\168\228\184\141\229\174\140",       "\229\143\151\229\130\183\230\153\130\232\135\170\229\139\149\230\156\137\231\185\131\229\184\182\227\128\130\233\151\156\230\142\137\229\190\140\232\166\129\233\157\160\228\189\160\231\181\166" },
            { "needs",      "\230\156\131\233\164\147\230\156\131\230\184\180\230\156\131\231\180\175",     "\233\164\147\228\186\134\230\184\180\228\186\134\230\156\131\232\135\170\229\183\177\229\190\158\232\131\140\229\140\133\230\139\191\230\157\177\232\165\191\229\144\131\229\150\157\239\188\140\228\189\160\231\157\161\232\166\186\230\153\130\228\187\150\228\185\159\228\188\145\230\129\175" },
            { "infect",     "\232\162\171\229\146\172\230\156\131\230\132\159\230\159\147",       "\229\146\140\228\189\160\228\184\128\230\168\163\239\188\140\232\162\171\229\146\172\229\190\140\230\156\131\230\133\162\230\133\162\232\174\138\230\136\144\230\174\173\229\177\141" },
            { "zombify",    "\230\173\187\229\190\140\230\156\131\232\174\138\230\174\173\229\177\141",     "\230\132\159\230\159\147\232\128\140\230\173\187\227\128\129\229\143\136\230\178\146\233\150\139\227\128\140\229\128\146\228\184\139\229\190\140\230\156\131\229\155\158\228\190\134\227\128\141\231\154\132\228\186\186\230\137\141\230\156\131\232\174\138\227\128\130\233\151\156\230\142\137\229\190\140\229\143\170\230\152\175\229\128\146\228\184\139\239\188\140\228\184\141\230\156\131\231\171\153\232\181\183\228\190\134" },
            { "autoRevive", "\229\128\146\228\184\139\229\190\140\230\156\131\229\155\158\228\190\134",   "\233\129\142\229\185\190\231\167\146\229\184\182\232\145\151\229\142\159\228\190\134\231\154\132\230\157\177\232\165\191\229\155\158\229\136\176\228\189\160\232\186\171\233\130\138" },
        }
        local third = floor((rw - 2 * GAP) / 3)
        for i, tg in ipairs(toggles) do
            local col, row = (i - 1) % 3, floor((i - 1) / 3)
            self:toggle(rx + col * (third + GAP), ry + row * (BTN_H + 6), third, tg[2], function() return f[tg[1]] == true end,
                function(v) f[tg[1]] = v; ET.applyFollowerSettings(p, f, false) end, tg[3])
        end
        ry = ry + math.ceil(#toggles / 3) * (BTN_H + 6) + 6
        local steppers = {
            { "\230\138\128\232\131\189\231\173\137\231\180\154", "skill",       1,   0,    "0~10\227\128\130\230\167\141\230\179\149\227\128\129\232\191\145\230\136\176\227\128\129\229\138\155\233\135\143\227\128\129\233\171\148\232\131\189\233\131\189\230\140\137\233\128\153\229\128\139\231\173\137\231\180\154\239\188\140\229\189\177\233\159\191\229\145\189\228\184\173\227\128\129\230\148\187\233\128\159\227\128\129\232\178\160\233\135\141" },
            { "\232\173\166\230\136\146\231\175\132\229\156\141", "engage",      1,   1,    "\229\164\154\233\129\160\231\154\132\230\149\181\228\186\186\230\156\131\229\142\187\230\137\147\239\188\136\230\160\188\239\188\137" },
            { "\229\130\183\229\174\179\229\128\141\231\142\135", "dmg",         0.5, 0.1,  "1 = \229\146\140\228\189\160\231\148\168\229\144\140\228\184\128\230\138\138\230\173\166\229\153\168\228\184\128\230\168\163" },
            { "\229\145\189\228\184\173\229\128\141\231\142\135", "acc",         0.5, 0.1,  "1 = \230\140\137\230\138\128\232\131\189\229\146\140\232\183\157\233\155\162\231\174\151\239\188\1553 \228\187\165\228\184\138\231\153\190\231\153\188\231\153\190\228\184\173" },
            { "\230\148\187\233\128\159\229\128\141\231\142\135", "atkSpeed",    0.5, 0.1,  "\230\143\174\231\160\141\227\128\129\233\150\139\230\167\141\231\154\132\233\128\159\229\186\166" },
            { "\230\148\187\230\147\138\232\183\157\233\155\162", "range",       1,   0,    "\229\143\170\229\176\141\230\167\141\230\156\137\231\148\168\227\128\1300 = \230\140\137\230\173\166\229\153\168\230\156\172\232\186\171\229\146\140\230\167\141\230\179\149" },
            { "\230\175\143\230\172\161\231\155\174\230\168\153", "multi",       1,   1,    "\228\184\128\230\172\161\230\148\187\230\147\138\230\156\128\229\164\154\230\137\147\229\185\190\229\128\139" },
            { "\230\184\155\229\130\183 %",   "armor",       10,  0,    "\229\143\151\229\136\176\231\154\132\229\130\183\229\174\179\230\184\155\229\176\145\229\164\154\229\176\145\239\188\140100 = \229\174\140\229\133\168\228\184\141\230\142\137\232\161\128" },
            { "\229\155\158\232\161\128/\231\167\146",  "regen",       0.5, 0,    "\230\175\143\231\167\146\230\129\162\229\190\169\229\164\154\229\176\145\231\148\159\229\145\189\239\188\1400 = \230\140\137\233\129\138\230\136\178\230\173\163\229\184\184\230\129\162\229\190\169" },
            { "\229\155\158\228\190\134\231\167\146\230\149\184", "reviveDelay", 1,   0,    "\229\128\146\228\184\139\229\190\140\229\164\154\229\176\145\231\167\146\229\155\158\228\190\134" },
        }
        local lcol = self:labelCol(steppers, 1)
        for i, s in ipairs(steppers) do
            local col, row = (i - 1) % 2, floor((i - 1) / 2)
            self:stepper(rx + col * (half + GAP), ry + row * (BTN_H + 6), half, s[1], function() return f[s[2]] or 0 end,
                function(v)
                    if s[2] == "skill" then v = min(10, floor(v)) end
                    f[s[2]] = v
                    ET.applyFollowerSettings(p, f, false)
                end, s[3], s[4], nil, nil, s[5], lcol)
        end
        ry = ry + math.ceil(#steppers / 2) * (BTN_H + 6) + 8
        local function preset(t)
            for k, v in pairs(t) do f[k] = v end
            ET.applyFollowerSettings(p, f, false)
            self:showPage(ET.page)
        end
        ry = self:grid(ry, {
            { "\229\146\140\230\136\145\228\184\128\230\168\163\231\154\132\230\153\174\233\128\154\228\186\186", function() preset({ invul = false, oneHit = false, infAmmo = false, infMed = false, needs = true, infect = true, zombify = true,
                skill = 3, dmg = 1, acc = 1, atkSpeed = 1, range = 0, multi = 1, armor = 0, regen = 0, engage = 10 }) end, "\230\156\131\233\164\147\230\156\131\230\173\187\239\188\140\229\173\144\229\189\136\231\185\131\229\184\182\233\131\189\232\166\129\233\157\160\228\189\160\231\181\166" },
            { "\229\143\175\233\157\160\231\154\132\229\185\171\230\137\139", function() preset({ invul = true, oneHit = false, infAmmo = true, infMed = true, needs = true, infect = true, zombify = true,
                skill = 6, dmg = 1, acc = 1, atkSpeed = 1, range = 0, multi = 1, armor = 0, regen = 0, engage = 12 }) end, "\230\173\187\228\184\141\228\186\134\227\128\129\229\173\144\229\189\136\231\148\168\228\184\141\229\174\140\239\188\140\230\137\147\230\179\149\229\146\140\231\156\159\228\186\186\228\184\128\230\168\163\239\188\136\233\187\152\232\170\141\239\188\137" },
            { "\228\184\128\228\186\186\230\136\144\232\187\141", function() preset({ invul = true, oneHit = true, infAmmo = true, infMed = true, needs = false,
                skill = 10, dmg = 3, acc = 3, atkSpeed = 2, range = 0, multi = 3, armor = 100, regen = 5, engage = 25 }) end, "\230\167\141\230\167\141\229\145\189\228\184\173\227\128\129\228\184\128\230\147\138\229\191\133\230\174\186\227\128\129\228\184\128\230\172\161\230\137\147\228\184\137\229\128\139" },
        }, 3, rx, rw)
        self:button(rx, ry, half, "\232\131\189\229\138\155\229\165\151\231\148\168\229\136\176\229\133\168\233\154\138", function() ET.copyFollowerSettings(p, f, false) end, "\232\183\159\231\143\173\227\128\129\229\163\171\229\133\181\227\128\129\229\174\136\232\161\155\233\131\189\231\148\168\233\128\153\229\165\151\232\131\189\229\138\155")
        self:button(rx + half + GAP, ry, half, "\229\143\170\229\165\151\231\148\168\229\136\176\229\163\171\229\133\181", function() ET.copyFollowerSettings(p, f, true) end)
    end

    -- \228\187\150\229\143\175\232\131\189\229\176\177\229\156\168\228\189\160\233\187\158\228\184\139\229\142\187\231\154\132\233\130\163\228\184\128\229\136\187\229\128\146\228\184\139 / \232\162\171\230\148\182\232\181\183\228\190\134\239\188\154\230\178\146\230\156\137\232\186\171\233\171\148\229\176\177\228\187\128\233\186\188\228\185\159\228\184\141\229\129\154\239\188\140\233\160\129\233\157\162\233\166\172\228\184\138\230\156\131\232\135\170\229\183\177\230\143\155\230\142\137
    local function live(o, fn) return function(...) if o.z then return fn(...) end end end

    -- \231\139\128\230\133\139\229\130\183\229\139\162
    function W:team_status(f, rx, ry, rw)
        local p = self.player
        local o = ET.fobj[f.uid]
        if not o or not o.z then return noBody(self, f, rx, ry) end
        local half = floor((rw - GAP) / 2)
        local bars = { { "\231\148\159\229\145\189", function(n) return o.hp or 100 end, 100, false }, { "\233\171\148\229\138\155", function(n) return statOf(n, "ENDURANCE") * 100 end, 100, false },
            { "\233\163\162\233\164\147", function(n) return statOf(n, "HUNGER") * 100 end, 100, true }, { "\229\143\163\230\184\180", function(n) return statOf(n, "THIRST") * 100 end, 100, true },
            { "\231\150\178\229\139\158", function(n) return statOf(n, "FATIGUE") * 100 end, 100, true }, { "\231\150\188\231\151\155", function(n) return statOf(n, "PAIN") end, 100, true },
            { "\230\129\144\230\133\140", function(n) return statOf(n, "PANIC") end, 100, true }, { "\229\163\147\229\138\155", function(n) return statOf(n, "STRESS") * 100 end, 100, true } }
        local barsY = ry
        ry = ry + math.ceil(#bars / 2) * (FS + 10) + FS + 12
        ry = self:grid(ry, {
            { "\229\142\159\231\137\136\233\134\171\231\153\130\231\170\151", function() NPC.medical(p, o) end, "\232\181\176\229\136\176\228\187\150\230\151\129\233\130\138\229\134\141\233\187\158\239\188\154\229\143\175\228\187\165\232\166\170\230\137\139\231\181\166\228\187\150\229\140\133\231\180\174\227\128\129\230\182\136\230\175\146\227\128\129\231\184\171\233\135\157\227\128\129\228\184\138\229\164\190\230\157\191\227\128\129\229\143\150\229\173\144\229\189\136", "accent" },
            { "\232\174\147\228\187\150\232\135\170\229\183\177\229\140\133\231\180\174", live(o, function()
                local part = NPC.woundPart(o.z)
                if not part then say(p, f.name .. " \230\178\146\230\156\137\232\166\129\229\140\133\231\180\174\231\154\132\229\130\183\229\143\163"); return end
                local b = NPC.findBandage(o.z) or NPC.addItem(o.z, "Base.Bandage", true)
                NPC.stop(o)
                NPC.act(o.z, ISApplyBandage:new(o.z, o.z, b, part, true))
            end), "\233\166\172\228\184\138\232\153\149\231\144\134\230\156\128\229\154\180\233\135\141\231\154\132\229\130\183\229\143\163" },
            { "\229\130\183\229\133\168\230\178\187\229\165\189", live(o, function() NPC.healOne(o); say(p, f.name .. " \229\130\183\229\133\168\229\165\189\228\186\134") end), "\228\189\156\229\188\138\239\188\154\230\137\128\230\156\137\229\130\183\229\143\163\227\128\129\233\170\168\230\138\152\227\128\129\230\132\159\230\159\147\230\184\133\233\155\182\239\188\140\231\139\128\230\133\139\229\155\158\230\187\191" },
            { "\230\184\133\233\153\164\231\151\133\230\175\146", live(o, function() NPC.cure(o.z); say(p, f.name .. " \228\184\141\230\156\131\232\174\138\230\174\173\229\177\141\228\186\134") end), "\228\189\156\229\188\138\239\188\154\229\143\170\230\184\133\233\153\164\230\174\173\229\177\141\230\132\159\230\159\147\239\188\140\229\130\183\229\143\163\231\149\153\232\145\151" },
            { "\229\144\131\233\163\189\229\150\157\232\182\179", live(o, function()
                local st = o.z:getStats()
                for _, id in ipairs({ "HUNGER", "THIRST", "FATIGUE", "PANIC", "STRESS" }) do st:set(CharacterStat[id], 0) end
                st:set(CharacterStat.ENDURANCE, 1)
                say(p, f.name .. " \231\178\190\231\165\158\233\163\189\230\187\191")
            end), "\228\189\156\229\188\138\239\188\154\233\163\162\233\164\147\227\128\129\229\143\163\230\184\180\227\128\129\231\150\178\229\139\158\230\184\133\233\155\182" },
            { "\230\184\133\230\189\148\232\161\163\230\156\141\232\186\171\233\171\148", live(o, function()
                local v = o.z:getHumanVisual()
                v:removeBlood(); v:removeDirt()
                local worn = o.z:getWornItems()
                for i = 0, worn:size() - 1 do
                    local it = worn:getItemByIndex(i)
                    if instanceof(it, "Clothing") then it:setBloodLevel(0); it:setDirtiness(0) end
                    if it:getVisual() then it:getVisual():removeBlood(); it:getVisual():removeDirt() end
                end
                o.z:resetModelNextFrame()
            end), "\230\180\151\230\142\137\232\161\128\232\183\161\229\146\140\230\179\165" },
        }, 3, rx, rw)
        self:label("\229\130\183\229\139\162", rx, ry); ry = ry + FS + 6
        local lst = self:list(rx, ry, rw, CB - ry, FS + 10)
        lst.emptyText = "\230\178\146\230\156\137\229\143\151\229\130\183"
        local nextFill = 0
        local function fill()
            local rows = {}
            local parts = o.z:getBodyDamage():getBodyParts()
            for i = 0, parts:size() - 1 do
                local part = parts:get(i)
                local txt, lv = NPC.partText(part)
                if txt ~= "" then
                    local id = tostring(part:getType())
                    table.insert(rows, { name = NPC.PARTS_CN[id] or BodyPartType.getDisplayName(part:getType()), txt = txt, lv = lv })
                end
            end
            lst:setRows(rows, true)
        end
        lst.drawRow = function(l, r, y0, w)
            local col = r.lv == 2 and C.bad or r.lv == 1 and { r = 1, g = 0.8, b = 0.35 } or C.good
            l:drawText(r.name, 10, y0 + (l.rowH - FS) / 2, C.text.r, C.text.g, C.text.b, 1, UIFont.Small)
            l:drawText(r.txt, 90, y0 + (l.rowH - FS) / 2, col.r, col.g, col.b, 1, UIFont.Small)
        end
        self.pageRender = function(win)
            if not o.z then return end
            local t = now()
            if t >= nextFill then nextFill = t + 500; fill() end
            local lw = textW("\231\148\159\229\145\189") + 12
            for i, b in ipairs(bars) do
                local col, row = (i - 1) % 2, floor((i - 1) / 2)
                local x, y = rx + col * (half + GAP), barsY + row * (FS + 10)
                local v = b[2](o.z)
                local frac = clamp(v / b[3], 0, 1)
                local bad = b[4] and frac or (1 - frac)
                win:drawText(b[1], x, y, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small)
                win:drawRect(x + lw, y + 2, half - lw - 40, FS - 2, 1, C.card.r, C.card.g, C.card.b)
                win:drawRect(x + lw, y + 2, (half - lw - 40) * frac, FS - 2, 0.9, 0.35 + bad * 0.6, 0.8 - bad * 0.45, 0.4 - bad * 0.15)
                win:drawTextRight(tostring(floor(v)), x + half, y, C.text.r, C.text.g, C.text.b, 1, UIFont.Small)
            end
            local bd = o.z:getBodyDamage()
            local notes, red = {}, false
            if f.invul == true then table.insert(notes, "\231\132\161\230\149\181\228\184\173") end
            if bd:isInfected() then table.insert(notes, "\230\132\159\230\159\147\228\186\134\230\174\173\229\177\141\231\151\133\230\175\146"); red = true end
            if bd:getNumPartsBleeding() > 0 then table.insert(notes, "\230\173\163\229\156\168\230\181\129\232\161\128"); red = true end
            if o.slow then table.insert(notes, "\229\130\183\229\190\151\229\190\136\233\135\141\239\188\140\232\183\145\228\184\141\229\139\149"); red = true end
            local c = red and C.bad or C.accent
            win:drawText(#notes > 0 and table.concat(notes, "   ") or "\231\139\128\230\133\139\230\173\163\229\184\184", rx, barsY + math.ceil(#bars / 2) * (FS + 10), c.r, c.g, c.b, 1, UIFont.Small)
        end
    end

    -- \232\131\140\229\140\133\232\163\157\229\130\153\239\188\154\229\183\166\233\130\138\228\189\160\231\154\132\239\188\140\229\143\179\233\130\138\228\187\150\231\154\132\239\188\140\233\131\189\230\152\175\231\156\159\231\137\169\229\147\129
    function W:team_bag(f, rx, ry, rw)
        local p = self.player
        local o = ET.fobj[f.uid]
        if not o or not o.z then return noBody(self, f, rx, ry) end
        local half = floor((rw - GAP) / 2)
        local left, right
        local headY = ry
        ry = ry + FS + 8
        local listH = CB - ry - (BTN_H + 8) * 2
        left = self:list(rx, ry, half, listH, 34)
        right = self:list(rx + half + GAP, ry, half, listH, 34)
        left.emptyText, right.emptyText = "\232\131\140\229\140\133\230\152\175\231\169\186\231\154\132", "\228\187\128\233\186\188\233\131\189\230\178\146\230\156\137"
        local function fill()
            if not o.z then return end
            local mine, his = {}, {}
            local items = p:getInventory():getItems()
            for i = 0, items:size() - 1 do
                local it = items:get(i)
                if not it:isEquipped() and not it:isHidden() then table.insert(mine, it) end
            end
            items = o.z:getInventory():getItems()
            for i = 0, items:size() - 1 do
                local it = items:get(i)
                if not it:isHidden() then table.insert(his, it) end
            end
            -- \230\137\139\232\163\161\231\154\132\230\142\146\230\156\128\229\137\141\239\188\140\231\169\191\232\145\151\231\154\132\230\142\146\230\156\128\229\190\140
            local function rank(it)
                local s = NPC.itemState(o.z, it)
                return s == "\230\137\139\230\140\129" and 1 or s == "\231\169\191\230\136\180" and 3 or 2
            end
            table.sort(his, function(a, b)
                local ra, rb = rank(a), rank(b)
                if ra ~= rb then return ra < rb end
                return tostring(a:getDisplayName()) < tostring(b:getDisplayName())
            end)
            left:setRows(mine, true)
            right:setRows(his, true)
        end
        local function row(l, it, y0, w, tag, tc)
            local tex = it:getTex()
            if tex then l:drawTextureScaledAspect2(tex, 6, y0 + 3, 28, 28, 1, 1, 1, 1) end
            l:drawText(it:getDisplayName(), 42, y0 + (l.rowH - FS) / 2, C.text.r, C.text.g, C.text.b, 1, UIFont.Small)
            if tag then l:drawTextRight(tag, w - 8, y0 + (l.rowH - FS) / 2, tc.r, tc.g, tc.b, 1, UIFont.Small) end
        end
        local function detail(it)
            if instanceof(it, "HandWeapon") then return NPC.isGun(it) and (it:getCurrentAmmoCount() .. " / " .. it:getMaxAmmo() .. " \231\153\188") or "\232\191\145\230\136\176" end
            if instanceof(it, "Food") and it:getHungChange() < 0 then return "\233\163\189\232\133\185 " .. floor(-it:getHungChange() * 100 + 0.5) end
        end
        left.drawRow = function(l, it, y0, w) row(l, it, y0, w, detail(it), C.dim) end
        right.drawRow = function(l, it, y0, w)
            local s = o.z and NPC.itemState(o.z, it)
            row(l, it, y0, w, s or detail(it), s and C.accent or C.dim)
        end
        local function refresh() fill(); self.showReal() end
        local function sel(l, side)
            if not o.z then return nil end
            local it = l:selectedRow()
            if not it then warn(p, "\229\133\136\229\156\168" .. side .. "\233\129\184\228\184\128\228\187\182") end
            return it
        end
        local function give() local it = sel(left, "\229\183\166\233\130\138"); if it and NPC.give(p, o, it) then refresh() end end
        local function take() local it = sel(right, "\229\143\179\233\130\138"); if it and NPC.take(p, o, it) then refresh() end end
        left.onDouble, right.onDouble = give, take
        local by = ry + listH + 8
        self:button(rx, by, half, "\231\181\166\228\187\150 >", give, "\233\155\153\230\147\138\229\183\166\233\130\138\231\154\132\230\157\177\232\165\191\228\185\159\229\143\175\228\187\165", "accent")
        self:button(rx + half + GAP, by, half, "< \230\139\191\229\155\158\228\190\134", take, "\233\155\153\230\147\138\229\143\179\233\130\138\231\154\132\230\157\177\232\165\191\228\185\159\229\143\175\228\187\165")
        by = by + BTN_H + 8
        local q = floor((rw - GAP * 3) / 4)
        self:button(rx, by, q, "\230\139\191\229\156\168\230\137\139\228\184\138", function()
            local it = sel(right, "\229\143\179\233\130\138")
            if it then
                if NPC.itemState(o.z, it) == "\230\137\139\230\140\129" then NPC.hold(o.z, nil) else NPC.hold(o.z, it) end
                NPC.applyNoise(f, it); refresh()
            end
        end, "\232\174\147\228\187\150\230\139\191\232\145\151\229\143\179\233\130\138\233\129\184\228\184\173\231\154\132\230\157\177\232\165\191\239\188\155\229\183\178\231\182\147\230\139\191\232\145\151\229\176\177\230\148\190\228\184\139")
        self:button(rx + (q + GAP), by, q, "\231\169\191\228\184\138 / \232\132\171\228\184\139", function()
            local it = sel(right, "\229\143\179\233\130\138")
            if it then
                if NPC.wear(o, it) == false then warn(p, "\233\128\153\228\187\182\230\157\177\232\165\191\228\184\141\232\131\189\231\169\191") end
                refresh()
            end
        end, "\232\161\163\230\156\141\227\128\129\232\173\183\231\148\178\227\128\129\232\131\140\229\140\133\233\131\189\229\143\175\228\187\165")
        self:button(rx + (q + GAP) * 2, by, q, "\230\139\191\229\155\158\229\133\168\233\131\168", live(o, function()
            local n = 0
            for _, it in ipairs(NPC.ownThings(o.z:getInventory():getItems())) do
                if not NPC.itemState(o.z, it) and NPC.take(p, o, it) then n = n + 1 end
            end
            say(p, "\230\139\191\229\155\158\228\186\134 " .. n .. " \228\187\182"); refresh()
        end), "\228\189\160\231\181\166\233\129\142\228\187\150\231\154\132\230\157\177\232\165\191\229\133\168\233\131\168\230\139\191\229\155\158\228\190\134\239\188\136\228\191\174\230\148\185\229\153\168\231\153\188\231\154\132\227\128\129\230\137\139\230\140\129\231\154\132\227\128\129\231\169\191\232\145\151\231\154\132\228\184\141\229\139\149\239\188\137")
        self:button(rx + (q + GAP) * 3, by, q, "\232\163\156\231\181\166\228\184\128\228\187\189", live(o, function()
            NPC.issueKit(o)
            local w = o.z:getPrimaryHandItem()
            if NPC.isGun(w) then NPC.fillGun(w); NPC.stockAmmo(o.z, w) end
            refresh()
        end), "\229\133\141\232\178\187\231\153\188\228\184\128\228\187\189\239\188\154\231\185\131\229\184\182\227\128\129\229\144\131\231\154\132\227\128\129\230\176\180\239\188\140\230\167\141\229\146\140\229\189\136\229\140\163\232\163\157\230\187\191")
        fill()
        local nextFill = now() + 700
        self.pageRender = function(win)
            if not o.z then return end
            if now() >= nextFill then nextFill = now() + 700; fill() end
            win:drawText("\228\189\160\231\154\132\232\131\140\229\140\133", rx, headY, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small)
            win:drawText(f.name .. " \231\154\132\232\131\140\229\140\133", rx + half + GAP, headY, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small)
            win:drawTextRight(string.format("%.1f / %d", o.z:getInventory():getCapacityWeight(), o.z:getMaxWeight()), rx + rw, headY, C.dim.r, C.dim.g, C.dim.b, 1, UIFont.Small)
        end
        self.hint = "\231\181\166\228\187\150\233\163\159\231\137\169\227\128\129\230\176\180\227\128\129\231\185\131\229\184\182\227\128\129\229\173\144\229\189\136\239\188\140\228\187\150\233\156\128\232\166\129\230\153\130\230\156\131\232\135\170\229\183\177\231\148\168\227\128\130\231\171\153\229\156\168\228\187\150\230\151\129\233\130\138\230\153\130\239\188\140\229\142\159\231\137\136\232\131\140\229\140\133\231\170\151\229\143\179\229\129\180\228\185\159\232\131\189\231\155\180\230\142\165\230\137\147\233\150\139\228\187\150\231\154\132\232\131\140\229\140\133\227\128\130"
    end

    -- \229\164\150\232\167\128 / \230\173\166\229\153\168\233\129\184\230\147\135
    function W:teamPicker(f, rx, rw)
        local p = self.player
        local y = CY
        local function back() self.fPicker = nil; self:showPage(ET.page) end
        self:button(rx + rw - 90, y, 90, "\232\191\148\229\155\158", back)
        local lw = textW("\230\144\156\231\180\162") + 12
        self:label("\230\144\156\231\180\162", rx, y + (BTN_H - FS) / 2)
        self.outfitSearch = self:entry(rx + lw, y, rw - lw - 100, "")
        y = y + BTN_H + 10
        if self.fPicker == "outfit" then
            self:outfitList(rx, y, rw, CB - y, f.outfit, function(of)
                local o = ET.fobj[f.uid]
                local body = o and o.z and not o.z:isDead() and o.z
                if of.id and body and not ET.outfitFits(of.id, body:isFemale()) then
                    warn(p, body:isFemale() and "\233\128\153\229\165\151\229\143\170\230\156\137\231\148\183\230\172\190\239\188\140\229\165\185\231\169\191\228\184\141\228\186\134" or "\233\128\153\229\165\151\229\143\170\230\156\137\229\165\179\230\172\190\239\188\140\228\187\150\231\169\191\228\184\141\228\186\134")
                    return
                end
                f.outfit = of.id
                if body then NPC.dress(body, f.outfit) else NPC.later(p, f, "outfit") end
                back()
            end)
            self.hint = "\233\129\184\228\184\128\229\165\151\230\156\141\232\163\157\239\188\140\228\187\150\230\156\131\231\149\182\229\160\180\230\143\155\228\184\138\239\188\136\229\142\159\228\190\134\231\154\132\232\161\163\230\156\141\230\148\182\232\181\176\239\188\155\230\143\155\230\128\167\229\136\165\229\156\168\227\128\140\229\145\189\228\187\164\227\128\141\232\163\161\239\188\137"
            return
        end
        self:weaponList(rx, y, rw, CB - y, f.weapon, function(full)
            f.weapon = full
            local o = ET.fobj[f.uid]
            if o and o.z and not o.z:isDead() then
                NPC.issueWeapon(o, full)
                say(p, f.name .. " \230\143\155\228\184\138\228\186\134 " .. ET.getWeaponInfo(full).name)
            else NPC.later(p, f, "weapon") end
            back()
        end)
        self.hint = "\233\187\158\228\184\128\228\187\182\230\173\166\229\153\168\231\153\188\231\181\166\228\187\150\239\188\136\228\184\141\230\156\131\228\189\148\231\148\168\228\189\160\231\154\132\231\137\169\229\147\129\239\188\137"
    end

    -- \230\173\166\229\153\168\229\136\151\232\161\168\239\188\136\229\184\182\232\178\188\229\156\150\227\128\129\229\143\175\230\144\156\231\180\162\239\188\137\239\188\140\231\148\168 self.outfitSearch \231\149\182\230\144\156\231\180\162\230\161\134
    function W:weaponList(x, y, w, h, current, onPick)
        local rows = { { full = nil, name = "\231\169\186\230\137\139", search = "\231\169\186\230\137\139" } }
        for _, e in ipairs(ET.getItemCache()) do
            if e.cat:find("Weapon") and e.cat ~= "WeaponPart" and not e.hidden then table.insert(rows, e) end
        end
        local list = self:list(x, y, w, h, 34)
        local function apply()
            local q = ET.skey(trim(self.outfitSearch:getText()))
            local out = {}
            for _, e in ipairs(rows) do if q == "" or e.search:find(q, 1, true) then table.insert(out, e) end end
            list:setRows(out)
            self.statusRight = "\229\133\177 " .. #out .. " \228\187\182"
        end
        list.drawRow = function(l, e, ry, ww)
            if e.full then
                local tex = ET.itemTexture(e)
                if tex then l:drawTextureScaledAspect2(tex, 8, ry + 3, 28, 28, 1, 1, 1, 1) end
                local info = ET.getWeaponInfo(e.full)
                local c = info.ranged and C.accent or C.dim
                l:drawTextRight(info.ranged and "\230\167\141" or "\232\191\145\230\136\176", ww - 10, ry + (l.rowH - FS) / 2, c.r, c.g, c.b, 1, UIFont.Small)
            end
            local cur = e.full == current
            local col = cur and C.accent or C.text
            l:drawText(e.name .. (cur and "\239\188\136\231\149\182\229\137\141\239\188\137" or ""), 44, ry + (l.rowH - FS) / 2, col.r, col.g, col.b, 1, UIFont.Small)
        end
        list.onClick = function(e) onPick(e.full) end
        table.insert(self.searches, { box = self.outfitSearch, fn = apply, last = "" })
        apply()
        return list
    end

    -- ================= \229\143\172\229\150\154\229\163\171\229\133\181 =================
    function W:page_soldier()
        local p = self.player
        local d = data(p)
        d.soldierOpts = d.soldierOpts or { count = 4, outfit = 1, weapon = 1 }
        local o = d.soldierOpts
        for k, v in pairs({ count = 4, outfit = 1, weapon = 1, mode = "follow", engage = 15, skill = 7, atkSpeed = 1, multi = 1 }) do if o[k] == nil then o[k] = v end end
        if o.invul == nil then o.invul = true end
        if o.run == nil then o.run = true end
        local y = CY
        local prevW = floor(CW * 0.27)
        local rowW = CW - prevW - GAP
        local weaponLabelY
        local function choice(label, list, key)
            if key == "weapon" then weaponLabelY = y end
            y = self:section(label, y)
            local rows = {}
            for i, it in ipairs(list) do table.insert(rows, { i, it[1] }) end
            y = radios(self, CX, y, rowW, rows, o[key], function(i) o[key] = i; self:showPage(ET.page) end, 3) + 2
        end
        choice("\230\156\141\232\163\157", ET.SoldierOutfits, "outfit")
        choice("\230\173\166\229\153\168\239\188\136\230\175\143\228\186\186\229\190\158\228\184\173\233\154\168\230\169\159\228\184\128\230\138\138\239\188\137", ET.SoldierWeapons, "weapon")

        local pv = self:charPreview(CX + rowW + GAP, CY, prevW, y - CY - 6)
        self.previewModel = pv
        local outfits = ET.SoldierOutfits[o.outfit][2]
        local idx, lastSwap = 1, now()
        if pv then pv.etShow(outfits[1], false) end
        local icons = {}
        for _, full in ipairs(ET.SoldierWeapons[o.weapon][2]) do
            local wi = ET.getWeaponInfo(full)
            if wi.tex then table.insert(icons, wi.tex) end
        end
        local iconX = CX + textW("\230\173\166\229\153\168\239\188\136\230\175\143\228\186\186\229\190\158\228\184\173\233\154\168\230\169\159\228\184\128\230\138\138\239\188\137") + 16

        y = self:section("\229\145\189\228\187\164\232\136\135\229\177\172\230\128\167", y)
        local third = floor((CW - GAP * 2) / 3)
        y = radios(self, CX, y, CW, { { "follow", "\232\183\159\233\154\168\230\136\145" }, { "guard", "\229\142\159\229\156\176\229\174\136\232\161\155" }, { "stay", "\229\142\159\229\156\176\229\190\133\229\145\189" } }, o.mode, function(v) o.mode = v; self:showPage(ET.page) end)
        self:toggle(CX, y, third, "\231\132\161\230\149\181", function() return o.invul end, function(v) o.invul = v end, "\233\151\156\230\142\137\229\190\140\229\163\171\229\133\181\230\156\131\231\156\159\231\154\132\229\143\151\229\130\183\227\128\129\229\128\146\228\184\139\239\188\140\233\129\142\229\185\190\231\167\146\229\155\158\228\190\134")
        self:toggle(CX + third + GAP, y, third, "\228\184\128\230\147\138\229\191\133\230\174\186", function() return o.oneHit == true end, function(v) o.oneHit = v end)
        self:toggle(CX + (third + GAP) * 2, y, third, "\230\167\141\232\129\178\230\156\131\229\188\149\228\190\134\230\174\173\229\177\141", function() return o.gunNoise == true end, function(v) o.gunNoise = v end)
        y = y + BTN_H + 8
        self:stepper(CX, y, third, "\230\138\128\232\131\189", function() return o.skill end, function(v) o.skill = min(10, floor(v)) end, 1, 0, nil, nil, "0~10\239\188\154\230\167\141\230\179\149\227\128\129\232\191\145\230\136\176\227\128\129\233\171\148\232\131\189", self:labelCol({ "\230\138\128\232\131\189", "\230\175\143\230\172\161\231\155\174\230\168\153" }))
        self:stepper(CX + third + GAP, y, third, "\232\173\166\230\136\146", function() return o.engage end, function(v) o.engage = v end, 1, 1, nil, nil, "\229\164\154\233\129\160\231\154\132\230\149\181\228\186\186\230\156\131\229\142\187\230\137\147\239\188\136\230\160\188\239\188\137")
        self:stepper(CX + (third + GAP) * 2, y, third, "\230\148\187\233\128\159", function() return o.atkSpeed end, function(v) o.atkSpeed = v end, 0.5, 0.1)
        y = y + BTN_H + 8
        self:stepper(CX, y, third, "\230\175\143\230\172\161\231\155\174\230\168\153", function() return o.multi end, function(v) o.multi = floor(v) end, 1, 1, nil, nil, "\228\184\128\230\172\161\230\148\187\230\147\138\230\156\128\229\164\154\230\137\147\229\185\190\229\128\139")
        self:toggle(CX + third + GAP, y, third, "\230\156\131\233\164\147\230\156\131\230\184\180\230\156\131\231\180\175", function() return o.needs == true end, function(v) o.needs = v end)
        local sx = CX + (third + GAP) * 2
        local lw = textW("\228\186\186\230\149\184") + 8
        self:label("\228\186\186\230\149\184", sx, y + (BTN_H - FS) / 2)
        local cnt = self:entry(sx + lw, y, 56, tostring(o.count), true)
        self:button(sx + lw + 62, y, third - lw - 62, "\229\143\172\229\150\154", function()
            o.count = toCount(cnt:getText())
            ET.summonSoldiers(p, o)
        end, "\231\156\159\228\186\186\229\163\171\229\133\181\239\188\140\229\190\158\229\155\155\229\145\168\232\183\145\233\129\142\228\190\134\233\155\134\229\144\136\227\128\130\230\175\143\229\128\139\233\131\189\229\146\140\228\189\160\228\184\128\230\168\163\230\152\175\229\174\140\230\149\180\231\154\132\232\167\146\232\137\178\239\188\140\229\141\129\229\185\190\229\128\139\228\187\165\228\184\138\233\155\187\232\133\166\230\156\131\232\174\138\229\141\161", "accent")
        y = y + BTN_H + 7
        y = self:section("\230\140\135\230\143\174\229\133\168\233\171\148\229\163\171\229\133\181", y)
        y = self:grid(y, {
            { "\232\183\159\233\154\168", function() ET.soldierCommand(p, "follow") end },
            { "\229\174\136\232\161\155", function() ET.soldierCommand(p, "guard") end, "\229\144\132\232\135\170\229\174\136\228\189\143\231\143\190\229\156\168\231\154\132\228\189\141\231\189\174" },
            { "\229\190\133\229\145\189", function() ET.soldierCommand(p, "stay") end },
            { "\229\133\168\233\131\168\229\143\172\229\155\158", ET.recallAll, "\230\137\128\230\156\137\228\186\186\232\183\145\229\155\158\228\189\160\232\186\171\233\130\138\228\184\166\230\148\185\231\130\186\232\183\159\233\154\168" },
            { "\230\187\191\231\139\128\230\133\139", function()
                local n = 0
                for _, f in ipairs(ET.soldiers(p)) do if NPC.healOne(ET.fobj[f.uid]) then n = n + 1 end end
                say(p, n .. " \229\144\141\229\163\171\229\133\181\230\187\191\231\139\128\230\133\139")
            end },
            { "\229\133\168\233\131\168\230\146\164\233\155\162", function() ET.dismissSoldiers(p) end, "\232\183\159\231\143\173\228\184\141\229\143\151\229\189\177\233\159\191\227\128\130\228\189\160\231\181\166\233\129\142\229\163\171\229\133\181\231\154\132\230\157\177\232\165\191\230\148\190\229\155\158\228\189\160\232\131\140\229\140\133", "confirm" },
        }, 3)
        self.pageRender = function(win)
            local sol = ET.soldiers(p)
            local kills = 0
            for _, f in ipairs(sol) do kills = kills + (f.kills or 0) end
            self.statusRight = string.format("\229\163\171\229\133\181 %d \229\144\141 \194\183 \231\156\159\228\186\186\229\133\177 %d \229\128\139 \194\183 \230\147\138\230\174\186 %d", #sol, #NPC.live, kills)
            local t = now()
            if pv and #outfits > 1 and t - lastSwap > 2500 then
                lastSwap = t
                idx = idx % #outfits + 1
                pv.etShow(outfits[idx], false)
            end
            for i, tex in ipairs(icons) do win:drawTextureScaledAspect2(tex, iconX + (i - 1) * (FS + 10), weaponLabelY - 4, FS + 6, FS + 6, 1, 1, 1, 1) end
        end
        self.hint = "\229\150\174\229\128\139\229\163\171\229\133\181\231\154\132\232\163\157\229\130\153\227\128\129\232\131\189\229\138\155\229\156\168\227\128\140\230\136\145\231\154\132\233\154\138\228\188\141\227\128\141\232\163\161\232\170\191\227\128\130\229\176\141\232\145\151\229\156\176\233\157\162\233\187\158\229\143\179\233\141\181 > \233\154\138\228\188\141\239\188\140\229\143\175\228\187\165\232\174\147\228\187\150\229\128\145\233\129\142\229\142\187\230\136\150\229\174\136\228\189\143\233\130\163\232\163\161\227\128\130"
    end

    -- ================= \229\133\182\228\187\150\230\180\187\228\186\186 =================
    function W:page_npc()
        local p = self.player
        self.pplOpts = self.pplOpts or { role = "guard", gender = 0, count = 1, npcWeapon = 6 }
        local o = self.pplOpts
        local y = CY
        y = radios(self, CX, y, CW, {
            { "guard", "\230\173\166\232\163\157\229\185\184\229\173\152\232\128\133", "\230\139\191\232\145\151\230\173\166\229\153\168\229\174\136\229\156\168\229\142\159\229\156\176\239\188\140\231\156\139\232\166\139\230\174\173\229\177\141\229\176\177\230\137\147\239\188\140\228\184\141\230\156\131\230\148\187\230\147\138\228\189\160\227\128\130\231\174\151\228\189\160\231\154\132\228\186\186\239\188\140\229\143\175\228\187\165\229\156\168\227\128\140\230\136\145\231\154\132\233\154\138\228\188\141\227\128\141\232\163\161\230\148\185\230\136\144\232\183\159\233\154\168" },
            { "civil", "\229\185\179\230\176\145", "\230\137\139\231\132\161\229\175\184\233\144\181\239\188\140\229\156\168\233\153\132\232\191\145\232\181\176\229\139\149\239\188\140\231\156\139\232\166\139\230\174\173\229\177\141\229\176\177\232\183\145\227\128\130\229\143\179\233\141\181\229\143\175\228\187\165\232\171\139\228\187\150\229\138\160\229\133\165" },
            { "bandit", "\230\149\181\228\186\186", "\230\156\131\230\139\191\230\173\166\229\153\168\230\148\187\230\147\138\228\189\160\229\146\140\228\189\160\231\154\132\233\154\138\228\188\141\239\188\129\229\143\179\233\141\181\229\143\175\228\187\165\230\148\182\230\156\141" } }, o.role, function(v) o.role = v; self:showPage(ET.page) end)
        y = y + 4
        local leftW = floor(CW * 0.33)
        local pvW = floor(CW * 0.29)
        local top = y
        local lw = textW("\230\144\156\231\180\162") + 12
        self:label("\230\144\156\231\180\162", CX, y + (BTN_H - FS) / 2)
        self.outfitSearch = self:entry(CX + lw, y, leftW - lw, "")
        y = y + BTN_H + 10
        local pv = self:charPreview(CX + leftW + 12, top, pvW, CB - top)
        self.previewModel = pv
        local pool = o.role == "civil" and NPC.CIVIL_OUTFITS or o.role == "bandit" and NPC.BANDIT_OUTFITS or NPC.SURVIVOR_OUTFITS
        local function show(id) if pv then pv.etShow(id or pool[1], o.gender == 2) end end
        show(o.outfit)
        self.onOutfitHover = show
        self:outfitList(CX, y, leftW, CB - y, o.outfit, function(of) o.outfit = of.id; show(of.id) end)

        local rx = CX + leftW + pvW + 24
        local rw = CW - leftW - pvW - 24
        local ry = top
        ry = radios(self, rx, ry, rw, { { 0, "\233\154\168\230\169\159" }, { 1, "\231\148\183" }, { 2, "\229\165\179" } }, o.gender, function(v) o.gender = v; self:showPage(ET.page) end)
        if o.role ~= "civil" then
            self:label("\230\173\166\229\153\168", rx, ry); ry = ry + FS + 6
            local rows = {}
            for i, ws in ipairs(ET.SoldierWeapons) do table.insert(rows, { i, ws[1] }) end
            ry = radios(self, rx, ry, rw, rows, o.npcWeapon, function(i) o.npcWeapon = i; self:showPage(ET.page) end, 2)
        end
        self:toggle(rx, ry, rw, "\231\132\161\230\149\181", function() return o.invul == true end, function(v) o.invul = v end, "\230\137\147\228\184\141\230\173\187")
        ry = ry + BTN_H + 8
        local lwN = textW("\228\186\186\230\149\184") + 10
        self:label("\228\186\186\230\149\184", rx, ry + (BTN_H - FS) / 2)
        local cnt = self:entry(rx + lwN, ry, 50, tostring(o.count), true)
        self:button(rx + lwN + 56, ry, rw - lwN - 56, "\231\148\159\230\136\144", function()
            o.count = toCount(cnt:getText())
            ET.spawnPeople(p, o.count, o)
        end, o.role == "bandit" and "\229\190\158\228\186\140\229\141\129\230\160\188\229\164\150\233\129\142\228\190\134\230\148\187\230\147\138\228\189\160" or "\229\135\186\231\143\190\229\156\168\228\189\160\229\145\168\229\156\141\227\128\130\230\178\146\233\129\184\230\156\141\232\163\157\230\153\130\233\154\168\230\169\159", "accent")
        ry = ry + BTN_H + 14

        -- \233\154\168\230\169\159\233\129\173\233\129\135
        local c = NPC.encounterConf(p)
        self:toggle(rx, ry, rw, "\232\183\175\228\184\138\233\129\135\229\136\176\230\180\187\228\186\186", function() return c.on end, function(v) c.on = v end, "\230\153\130\228\184\141\230\153\130\230\156\137\230\180\187\228\186\186\229\135\186\231\143\190\229\156\168\233\153\132\232\191\145\239\188\140\232\181\176\233\129\160\228\186\134\229\176\177\228\184\141\231\174\161")
        ry = ry + BTN_H + 6
        local third = floor((rw - 12) / 3)
        for i, k in ipairs({ { "guard", "\229\185\184\229\173\152\232\128\133" }, { "civil", "\229\185\179\230\176\145" }, { "bandit", "\230\149\181\228\186\186" } }) do
            self:button(rx + (i - 1) * (third + 6), ry, third, k[2], function() c[k[1]] = not c[k[1]]; self:showPage(ET.page) end,
                "\230\156\131\228\184\141\230\156\131\233\129\135\229\136\176" .. k[2], c[k[1]] and "accent" or nil)
        end
        ry = ry + BTN_H + 6
        local lcol = self:labelCol({ "\229\185\179\229\157\135\229\185\190\229\176\143\230\153\130", "\230\175\143\230\172\161\230\156\128\229\164\154" })
        self:stepper(rx, ry, rw, "\229\185\179\229\157\135\229\185\190\229\176\143\230\153\130", function() return c.hours or 6 end, function(v) c.hours = v end, 1, 1, nil, nil, "\233\129\138\230\136\178\232\163\161\229\185\179\229\157\135\229\164\154\229\176\145\229\176\143\230\153\130\233\129\135\229\136\176\228\184\128\230\172\161", lcol)
        ry = ry + BTN_H + 6
        self:stepper(rx, ry, rw, "\230\175\143\230\172\161\230\156\128\229\164\154", function() return c.max or 3 end, function(v) c.max = floor(v) end, 1, 1, nil, nil, "\228\184\128\230\172\161\230\156\128\229\164\154\229\185\190\229\128\139\228\186\186", lcol)
        ry = ry + BTN_H + 12
        self:button(rx, ry, third, "\228\190\134\228\184\128\230\146\165", function() NPC.encounter(p, o.role) end, "\231\143\190\229\156\168\229\176\177\233\129\135\229\136\176\228\184\128\230\146\165\239\188\140\229\156\168\228\184\137\229\155\155\229\141\129\230\160\188\229\164\150\229\135\186\231\143\190")
        self:button(rx + third + 6, ry, third, "\230\149\181\228\186\186\230\184\133\229\160\180", function() NPC.dismissRole(p, "bandit", " \229\128\139\230\149\181\228\186\186\230\182\136\229\164\177\228\186\134") end, "\230\137\128\230\156\137\230\149\181\228\186\186\231\171\139\229\136\187\230\182\136\229\164\177", "danger")
        self:button(rx + (third + 6) * 2, ry, third, "\229\185\179\230\176\145\233\155\162\233\150\139", function() NPC.dismissRole(p, "civil", " \229\128\139\229\185\179\230\176\145\233\155\162\233\150\139\228\186\134") end, "\230\137\128\230\156\137\229\185\179\230\176\145\231\171\139\229\136\187\233\155\162\233\150\139", "danger")
        self.pageRender = function()
            local n = {}
            for _, ob in ipairs(NPC.live) do n[ob.f.role] = (n[ob.f.role] or 0) + 1 end
            self.statusRight = string.format("\233\153\132\232\191\145\239\188\154\229\185\184\229\173\152\232\128\133 %d \194\183 \229\185\179\230\176\145 %d \194\183 \230\149\181\228\186\186 %d", n.guard or 0, n.civil or 0, n.bandit or 0)
        end
        self.hint = "\233\128\153\228\186\155\233\131\189\230\152\175\231\156\159\228\186\186\239\188\136\229\146\140\228\184\187\232\167\146\229\144\140\228\184\128\231\168\174\232\167\146\232\137\178\239\188\137\239\188\140\228\184\141\230\152\175\230\143\155\231\154\174\231\154\132\230\174\173\229\177\141\227\128\130"
    end

    -- ================= \231\148\159\230\136\144\230\174\173\229\177\141 =================
    function W:page_zombie()
        local p = self.player
        self.npcOpts = self.npcOpts or { outfit = nil, gender = 0, count = 10 }
        local o = self.npcOpts
        local y = CY
        local leftW = floor(CW * 0.33)
        local pvW = floor(CW * 0.29)
        local lw = textW("\230\144\156\231\180\162") + 12
        self:label("\230\144\156\231\180\162", CX, y + (BTN_H - FS) / 2)
        self.outfitSearch = self:entry(CX + lw, y, leftW - lw, "")
        y = y + BTN_H + 10
        local pv = self:charPreview(CX + leftW + 12, CY, pvW, CB - CY)
        self.previewModel = pv
        local function show(id) if pv then pv.etShow(id, o.gender == 2) end end
        show(o.outfit)
        self.onOutfitHover = show
        self:outfitList(CX, y, leftW, CB - y, o.outfit, function(of) o.outfit = of.id; show(of.id) end)
        local rx = CX + leftW + pvW + 24
        local rw = CW - leftW - pvW - 24
        local ry = CY
        ry = radios(self, rx, ry, rw, { { 0, "\233\154\168\230\169\159" }, { 1, "\231\148\183" }, { 2, "\229\165\179" } }, o.gender, function(v) o.gender = v; self:showPage(ET.page) end) + 4
        for _, op in ipairs({
            { "crawler",  "\231\136\172\232\161\140",   "\229\143\170\232\131\189\229\156\168\229\156\176\228\184\138\231\136\172" },
            { "knocked",  "\229\128\146\229\156\176",   "\231\148\159\230\136\144\230\153\130\232\186\186\229\156\168\229\156\176\228\184\138" },
            { "fakeDead", "\232\163\157\230\173\187",   "\232\186\186\232\145\151\232\163\157\230\173\187\239\188\140\233\157\160\232\191\145\230\153\130\231\170\129\231\132\182\232\181\183\232\186\171" },
            { "fire",     "\232\145\151\231\129\171",   "\231\148\159\230\136\144\230\153\130\232\186\171\228\184\138\232\145\151\231\129\171" },
            { "invul",    "\230\137\147\228\184\141\230\173\187", "\230\128\142\233\186\188\230\137\147\233\131\189\228\184\141\230\173\187" },
            { "passive",  "\228\184\141\229\146\172\228\186\186", "\228\184\141\230\156\131\228\184\187\229\139\149\230\148\187\230\147\138\239\188\140\228\185\159\230\178\146\230\156\137\231\137\153" },
        }) do
            self:toggle(rx, ry, rw, op[2], function() return o[op[1]] end, function(v) o[op[1]] = v end, op[3])
            ry = ry + BTN_H + 6
        end
        ry = ry + 6
        local lwN = textW("\230\149\184\233\135\143") + 10
        self:label("\230\149\184\233\135\143", rx, ry + (BTN_H - FS) / 2)
        local cnt = self:entry(rx + lwN, ry, 60, tostring(o.count or 10), true)
        self:button(rx + lwN + 66, ry, rw - lwN - 66, "\229\156\168\232\186\171\233\130\138\231\148\159\230\136\144", function()
            o.count = toCount(cnt:getText())
            ET.spawnNPC(p, o.count, o)
        end, "\230\149\184\233\135\143\228\184\141\233\153\144\239\188\136\232\182\138\229\164\154\233\139\170\229\190\151\232\182\138\233\150\139\239\188\140\229\164\167\233\135\143\230\153\130\230\156\131\229\136\134\229\185\190\231\167\146\229\136\183\229\174\140\239\188\137", "accent")
        ry = ry + BTN_H + 14
        self:label("\229\177\141\230\189\174\239\188\136\229\190\158\233\129\160\232\153\149\230\185\167\233\129\142\228\190\134\239\188\137", rx, ry); ry = ry + FS + 6
        ry = self:grid(ry, {
            { "\229\176\143\232\130\161 20", function() ET.zombieWave(p, 20) end }, { "\228\184\128\231\190\164 60", function() ET.zombieWave(p, 60) end },
            { "\229\164\167\230\189\174 150", function() ET.zombieWave(p, 150) end, nil, "danger" }, { "\230\156\171\230\151\165 400", function() ET.zombieWave(p, 400) end, "\233\155\187\232\133\166\228\184\128\232\136\172\231\154\132\232\169\177\230\156\131\229\190\136\229\141\161", "danger" },
        }, 2, rx, rw)
        self:button(rx, ry, rw, "\230\184\133\233\153\164 50 \230\160\188\229\133\167\230\174\173\229\177\141", function(pl) ET.clearZombies(pl, 50) end, "\231\156\159\228\186\186 NPC \228\184\141\229\143\151\229\189\177\233\159\191", "danger")
        self.pageRender = function() self.statusRight = "\233\153\132\232\191\145\230\174\173\229\177\141 " .. getCell():getZombieList():size() .. " \233\154\187" end
        self.hint = "\233\128\153\232\163\161\229\143\170\231\148\159\230\136\144\230\174\173\229\177\141\227\128\130\230\180\187\228\186\186\229\156\168\227\128\140\233\154\138\228\188\141\227\128\141\229\136\134\231\181\132\232\163\161\227\128\130"
    end
end

ET._uiExtra = ET._uiExtra or {}
table.insert(ET._uiExtra, pages)
