-- Run from client root: lua5.1 Interface/AddOns/CompanionJournal/tests/LoreNotesWarm.lua
-- The story packs' notes are built when a note is first asked for, not while the addon loads
-- (1.60.2), in steps that the background telling may pause between (A.WarmLoreNotes). Built at
-- once, built with pauses, or built with pauses while other notes are asked for meanwhile: the
-- catalogue is the same, word for word.
local root = "Interface/AddOns/CompanionJournal/"
local count = 0
local function Check(value, message) count = count + 1; assert(value, message) end
local FILES = {"LoreData.lua", "Lore.lua", "LoreHordeStories.lua", "LoreAllianceStories.lua", "LoreWorldStories.lua",
    "LoreClassStories.lua", "LoreForeverStories.lua", "LoreRiverglades.lua", "LoreNotes.lua", "LorePlaces.lua",
    "LorePeopleHistory.lua", "LoreWorldConnections.lua", "LoreDiscovery.lua", "LoreDiscoveryData.lua"}
local function Fresh()
    local A = {}
    local asked = 0
    for _, file in ipairs(FILES) do
        if file == "LoreDiscovery.lua" then
            local get = A.GetLoreNote
            A.GetLoreNote = function(...) asked = asked + 1; return get(...) end
        end
        assert(loadfile(root .. file))("CompanionJournal", A)
    end
    return A, asked
end
local function Ser(v)
    if type(v) ~= "table" then return type(v) == "string" and string.format("%q", v) or tostring(v) end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = tostring(k) .. "=" .. Ser(v[k]) end
    return "{" .. table.concat(parts, ",") .. "}"
end
local function Catalog(A)
    local out = {}
    for _, entry in ipairs(A.LoreNoteCatalog()) do out[#out + 1] = Ser(entry) end
    return table.concat(out, "\n"), #out
end

-- At once.
local A1, asked = Fresh()
Check(asked == 0, "no note is asked for while the addon loads")
local whole, n = Catalog(A1)
Check(n > 4000, "the packs' notes are in the catalogue: " .. n)

-- With a pause every few steps, to the end.
local A2 = Fresh()
local pauses = 0
A2.TellStep = function() if coroutine.running() then pauses = pauses + 1; coroutine.yield() end end
local co = coroutine.create(A2.WarmLoreNotes)
while coroutine.status(co) ~= "dead" do assert(coroutine.resume(co)) end
Check(pauses > 20, "the warm-up pauses: " .. pauses)
Check(Catalog(A2) == whole, "built with pauses: the same catalogue")

-- Paused part way, then a note asked for: it finishes the rest; the paused warm-up ends at once.
local A3 = Fresh()
A3.TellStep = function() if coroutine.running() then coroutine.yield() end end
co = coroutine.create(A3.WarmLoreNotes)
for _ = 1, 5 do assert(coroutine.resume(co)) end
Check(coroutine.status(co) == "suspended", "the warm-up is paused part way")
local qid
for _, entry in ipairs(A1.LoreNoteCatalog()) do if entry.coverage == "questID" then qid = entry.qid; break end end
Check(Ser(A3.GetLoreNote("quest:" .. qid)) == Ser(A1.GetLoreNote("quest:" .. qid)), "a stage's note asked for meanwhile")
assert(coroutine.resume(co))
Check(coroutine.status(co) == "dead", "the paused warm-up has nothing left")
Check(Catalog(A3) == whole, "finished by another caller: the same catalogue")
print("LoreNotesWarm: " .. count .. " checks passed")
