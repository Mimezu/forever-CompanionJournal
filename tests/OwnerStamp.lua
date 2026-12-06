-- Run from the client root: lua5.1 Interface/AddOns/CompanionJournal/tests/OwnerStamp.lua
-- Owner stamp: each character record keeps its character's GUID. A record copied
-- onto another character by another tool (even with its unique name rewritten)
-- is never taken as that character's journal, and nothing writes into it.
local root = "Interface/AddOns/CompanionJournal/"
local assertions = 0
local function check(value, message) assertions = assertions + 1; assert(value, message) end

local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
function CreateFrame() return Stub() end
UIParent = Stub()
function time() return 2000 end
local name, last, class, race, guid = "Alberich", "Noir", "PALADIN", "Scourge", "Player-1-AAAA"
function GetNormalizedRealmName() return "My Realm" end
function GetRealmName() return "My Realm" end
function UnitName() return name end
function UnitFullName() return name, last end
function UnitClass() return class, class end
function UnitRace() return race, race end
function UnitGUID(unit) return unit == "player" and guid or nil end
function UnitFactionGroup() return "Horde" end

local A
local function Load(db)
    A = {defaults = {colors = {}}, db = db}
    for _, file in ipairs({"People.lua", "Characters.lua"}) do
        assert(loadfile(root .. file))("CompanionJournal", A)
    end
end
local function Story()
    local journal = {}
    for i = 1, 50 do journal[i] = {t = i, k = "play"} end
    return journal
end

-- 1. His own record, found by the unique name and agreeing: stamped with his GUID, nothing else moves.
local db = {characters = {["alberich-myrealm"] = {name = "Alberich", uniqueName = "alberich-noir",
    class = "PALADIN", race = "Scourge", people = {}, journal = Story()}}}
Load(db)
check(A.Me() == "alberich-myrealm", "his record is found")
local his = db.characters["alberich-myrealm"]
check(his.guid == "Player-1-AAAA", "and stamped with his GUID")
check(#his.journal == 50, "his story untouched")

-- 2. A record without a stamp that does not agree (another class) is not stamped.
local db2 = {characters = {["alberich-myrealm"] = {name = "Alberich", uniqueName = "alberich-noir",
    class = "WARRIOR", race = "Scourge", people = {}}}}
Load(db2)
check(A.Me() == "alberich-myrealm", "an unstamped record is still found (as before)")
check(db2.characters["alberich-myrealm"].guid == nil, "but not stamped when it does not agree")

-- 3. The copy: his record copied onto the alt Mime, unique name and name rewritten.
-- Mime never takes it; she gets a fresh record of her own; his story is untouched.
local copy = {name = "Mime", uniqueName = "mime-silverstring", class = "WARRIOR", race = "NightElf",
    guid = "Player-1-AAAA", people = {dahlia = {circle = "companion"}}, journal = Story()}
db.characters["mime-myrealm"] = copy
name, last, class, race, guid = "Mime", "Silverstring", "WARRIOR", "NightElf", "Player-1-BBBB"
Load(db)
local key = A.Me()
check(key ~= "mime-myrealm", "the copied record is not Mime's, got " .. tostring(key))
check(key == "mime-silverstring", "Mime gets a key of her own, got " .. tostring(key))
A.InitCharacters()
local hers = db.characters[key]
check(hers and hers ~= copy and hers.guid == "Player-1-BBBB" and hers.uniqueName == "mime-silverstring", "a fresh record, stamped")
check(next(hers.people) == nil and hers.journal == nil, "with no copied story or people")
check(copy.guid == "Player-1-AAAA" and copy.class == "WARRIOR" and #copy.journal == 50, "nothing written into the copy")
check(#his.journal == 50 and his.guid == "Player-1-AAAA", "his record untouched")

-- Her next login finds her own record (stamped), never the copy.
Load(db)
check(A.Me() == key, "next login: her own record again")

-- 4. Copies under both her realm key and her unique-name key: she gets a free key beside them.
local db3 = {characters = {["mime-silverstring"] = {name = "Mime", uniqueName = "mime-silverstring",
    guid = "Player-1-AAAA", people = {}, journal = Story()},
    ["mime-myrealm"] = {name = "Mime", guid = "Player-1-AAAA", people = {}}}}
Load(db3)
local key3 = A.Me()
check(key3 == "mime-silverstring#2", "a free key beside the copy, got " .. tostring(key3))
check(A.MyCharacter(true).guid == "Player-1-BBBB" and #db3.characters["mime-silverstring"].journal == 50, "fresh, copy untouched")
Load(db3)
check(A.Me() == "mime-silverstring#2", "found again next login")

-- 5. Mime's own unstamped record agrees: hers, stamped.
local db4 = {characters = {["mime-myrealm"] = {name = "Mime", class = "WARRIOR", race = "NightElf", people = {}}}}
Load(db4)
check(A.Me() == "mime-myrealm", "her old record (no unique name yet) is hers")
check(db4.characters["mime-myrealm"].guid == "Player-1-BBBB" and db4.characters["mime-myrealm"].uniqueName == "mime-silverstring",
    "stamped and named")

-- 6. A stamped record of another character under her realm key is not claimed.
local db5 = {characters = {["mime-myrealm"] = {name = "Mime", class = "WARRIOR", race = "NightElf",
    guid = "Player-1-AAAA", people = {}}}}
Load(db5)
check(A.Me() == "mime-silverstring", "another GUID under the realm key: her own key, got " .. tostring(A.Me()))
check(db5.characters["mime-myrealm"].uniqueName == nil, "and its unique name is not written")

-- 7. No GUID from the game (early): the old behaviour, nothing stamped.
guid = nil
local db6 = {characters = {["mime-myrealm"] = {name = "Mime", uniqueName = "mime-silverstring", people = {}}}}
Load(db6)
check(A.Me() == "mime-myrealm" and db6.characters["mime-myrealm"].guid == nil, "no GUID: found, not stamped")

io.write("PASS: " .. assertions .. " owner-stamp assertions\n")
