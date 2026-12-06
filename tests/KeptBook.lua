-- Run from the client root: lua5.1 Interface/AddOns/CompanionJournal/tests/KeptBook.lua
-- A companion kept by another character, read from an alt: the same book as on
-- the keeper. 2026-12-06: Mime opened Dahlia "kept by Alberich" and got 3 pages:
-- two records are named Alberich (the beta one, 37 lines, and the live one, 478),
-- and the book took whichever came first. The live one (newest line) comes first.
local root = "Interface/AddOns/CompanionJournal/"
local assertions = 0
local function check(value, message) assertions = assertions + 1; assert(value, message) end

function time() return 1796600000 end
function date(fmt, t) return os.date(fmt, t) end
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
function CreateFrame() return Stub() end
UIParent = Stub()
C_Timer = {After = function() end}
function GetNormalizedRealmName() return "CAMWOW US2 Realm 11 RP" end
function GetRealmName() return "CAMWOW US2 Realm 11 RP" end
local P = {}
function UnitName(unit) if unit == "player" then return P.name end end
function UnitFullName(unit) if unit == "player" then return P.name, P.last end end
function UnitClass(unit) if unit == "player" then return P.class, P.class end end
function UnitRace(unit) if unit == "player" then return P.race, P.race end end
function UnitFactionGroup(unit) if unit == "player" then return P.faction end end
function UnitGUID(unit) if unit == "player" then return P.guid end end

local DAY = 86400
local function Journal(from, days)
    local journal = {}
    for d = 0, days - 1 do
        local t = from + d * DAY
        journal[#journal + 1] = {k = "group", t = t, e = t + 3600, z = d % 2 == 0 and "Durotar" or "The Barrens"}
        journal[#journal + 1] = {k = "quest", t = t + 600, d = "Quest " .. d, z = "Durotar"}
    end
    return journal
end
local live, beta = 1796000000 - 30 * DAY, 1790000000
local db = {people = {["dahlia-noir"] = {name = "Dahlia-Noir", faction = "Horde", class = "MAGE"}},
    characters = {
        -- (the real keys: the beta record came first and was the one opened)
        ["alberich-classicbetapve"] = {name = "Alberich", class = "PALADIN", race = "Scourge", faction = "Horde",
            people = {["dahlia-noir"] = {circle = "companion", journal = Journal(beta, 2)}}},
        ["alberich-camwowus2realm11rp"] = {name = "Alberich", uniqueName = "alberich-noir", class = "PALADIN", race = "Scourge", faction = "Horde",
            people = {["dahlia-noir"] = {circle = "companion", journal = Journal(live, 30)}}},
        ["mime-camwowus2realm11rp"] = {name = "Mime", uniqueName = "mime-silverstring", class = "WARRIOR", race = "NightElf", faction = "Alliance",
            people = {}},
    }}

-- (more old records of the same name, so the order never comes right by luck)
for i = 1, 6 do
    db.characters["alberich-old" .. i] = {name = "Alberich", class = "PALADIN", race = "Scourge", faction = "Horde",
        people = {["dahlia-noir"] = {circle = "companion", journal = Journal(beta + i * DAY, 1)}}}
end

local A
local function Login(name, last, class, race, faction)
    P = {name = name, last = last, class = class, race = race, faction = faction, guid = "Player-1-" .. name}
    A = {defaults = {colors = {}}}
    for _, file in ipairs({"People.lua", "Characters.lua", "LoreData.lua", "Lore.lua", "Journal.lua", "JournalBook.lua"}) do
        assert(loadfile(root .. file))("CompanionJournal", A)
    end
    A.db = db
    return A
end

-- On Alberich: his book.
Login("Alberich", "Noir", "PALADIN", "Scourge", "Horde")
check(A.Me() == "alberich-camwowus2realm11rp", "Alberich's live record")
local his = A.JournalBook(A.People["dahlia-noir"])
check(#his == 30, "30 days on Alberich, got " .. #his)

-- On Mime: Dahlia is kept by Alberich; the journal the book opens on is the live one.
Login("Mime", "Silverstring", "WARRIOR", "NightElf", "Alliance")
check(A.Me() == "mime-camwowus2realm11rp", "Mime's record")
check(A.People["dahlia-noir"] == nil, "Mime does not know Dahlia herself")
local owners = A.OtherJournals("dahlia-noir")
check(#owners == 8, "eight Alberich records keep her")
check(owners[1].key == "alberich-camwowus2realm11rp", "the live record first, got " .. tostring(owners[1].key))
local kept = A.JournalBook(A.PersonAs("dahlia-noir", owners[1].key))
check(#kept == #his, "the same book as on Alberich: " .. #kept .. " days, expected " .. #his)
check(kept[1].key == his[1].key and kept[#kept].key == his[#his].key, "the same first and last day")
check(rawequal(A.PersonAs("dahlia-noir", owners[1].key).journal, db.characters["alberich-camwowus2realm11rp"].people["dahlia-noir"].journal),
    "read straight from his record")

io.write("PASS: " .. assertions .. " kept-book assertions\n")
