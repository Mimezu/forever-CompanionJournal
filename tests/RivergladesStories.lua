-- Run from the client root: lua5.1 Interface/AddOns/CompanionJournal/tests/RivergladesStories.lua
-- The Riverglades pack (LoreRiverglades.lua): every stage's title against Lore Forever's own
-- entry, the prose rules of the story packs (as tests/ForeverStories.lua), the character's
-- side (pov) of each stage, threads, shared titles, and the pack winning no ID another owns.
-- Offline: never reads or writes SavedVariables.
local root = "Interface/AddOns/CompanionJournal/"
local A = {defaults = {colors = {}}}
function time(t) return type(t) == "table" and os.time(t) or 1792000000 end
function date(f, t) return os.date(f, t) end
for _, name in ipairs({"LoreData", "Lore", "LoreHordeStories", "LoreAllianceStories", "LoreWorldStories",
    "LoreClassStories", "LoreForeverStories", "LoreRiverglades"}) do
    assert(loadfile(root .. name .. ".lua"))("CompanionJournal", A)
end
local L, checks = A.Lore, 0
local fails = 0
local function check(value, message) checks = checks + 1; if not value then fails = fails + 1; if fails <= 40 then print("FAIL " .. message) end end end
local P = assert(L.storyPacks.forever_riverglades, "Riverglades pack not registered")

-- Lore Forever's titles, by quest ID (the pack's evidence).
local titles = {}
for _, file in ipairs({"Z_riverglades", "Z_tanaris", "Z_arathi", "Z_undercity"}) do
    local f = io.open("Interface/AddOns/LoreForever/Data/" .. file .. ".lua", "rb")
    if f then
        for id, title in f:read("*a"):gmatch('E%["quest:(%d+)"%] = {t="quest",n="([^"]*)"') do titles[tonumber(id)] = title end
        f:close()
    end
end
local haveSource = next(titles) ~= nil

local META = {"journal", "tale", "story", "stories", "song", "songs", "verse", "record", "chronicle", "legend", "bard",
    "page", "book", "chapter", "quest", "objective", "reward", "player"}
local PRONOUNS = {i = true, me = true, my = true, mine = true, we = true, us = true, our = true, ours = true,
    you = true, your = true, yours = true}
local function prose(lines, label)
    check(type(lines) == "table" and #lines >= 2 and lines[1] ~= lines[2], label .. " needs two different lines")
    for _, line in ipairs(lines) do
        local plain = line:gsub("{%a:([^}]*)}", "%1")
        check(plain:match("[%.!]$") ~= nil, label .. " incomplete sentence: " .. line)
        check(not plain:find("[:;?]"), label .. " colon, semicolon or question: " .. line)
        for word in line:gsub("{p:[^}]*}", ""):gsub("{%a:([^}]*)}", "%1"):lower():gmatch("[%a']+") do
            check(not PRONOUNS[word], label .. " narrator pronoun '" .. word .. "': " .. line)
        end
        for _, word in ipairs(META) do
            check(not plain:lower():find("%f[%a]" .. word .. "%f[%A]"), label .. " meta word '" .. word .. "': " .. line)
        end
        check(not plain:find("Not .-, but "), label .. " banned shape: " .. line)
    end
end
local TOKENS = {We = true, we = true, us = true, our = true, Our = true, Us = true}
local count = 0
for id, entry in pairs(P.questIDs) do
    count = count + 1
    if haveSource then check(titles[id] == entry.title, "title differs from Lore Forever " .. id .. " " .. tostring(titles[id])) end
    check(entry.setting == "Forever" and entry.thread:find("^rg_") and L.storyThreads[entry.thread], "thread " .. id)
    check(L.QuestStory(entry.title, id).pack == "forever_riverglades", "unresolved ID " .. id)
    check(type(entry.importance) == "number" and entry.importance >= 1 and entry.importance <= 5, "importance " .. id)
    prose(entry.why, id .. " why"); prose(entry.after, id .. " after")
    if entry.highlight then prose(entry.highlight, id .. " highlight") end
    -- the character's side
    local pov = entry.pov
    check(type(pov) == "table" and type(pov.act) == "string" and pov.act:match("^%l"), "pov act " .. id)
    check(#pov >= 2 and pov[1] ~= pov[2], "pov needs two lines " .. id)
    for i = 1, #pov do
        local line = pov[i]
        check(not line:find(":", 1, true) and not line:find("{[pnq]:"), "pov colon or markup " .. id .. ": " .. line)
        check(line:match("[%.!]$"), "pov incomplete " .. id .. ": " .. line)
        for token in line:gmatch("{(%a+)}") do check(TOKENS[token], "pov token {" .. token .. "} " .. id) end
    end
end
check(count >= 150, "fewer stages than written: " .. count)
for title, entry in pairs(P.quests) do prose(entry.why, title .. " title why"); prose(entry.after, title .. " title after") end
-- (the shared titles have a conservative fallback each)
for _, title in ipairs({"Bloodmaster's Ring", "Lost Shipping Crate", "King of the Wild Plains", "A Feast for Buzzards"}) do
    check(P.quests[title] and P.quests[title].importance == 3, "fallback for " .. title)
end
-- (tonight's chain ends are told with weight)
for _, id in ipairs({95165, 95124, 95267, 95882, 96105}) do check(P.questIDs[id].importance >= 4, "chain end weight " .. id) end
for _, id in ipairs(P.skipped or {}) do
    check(L.questStoryIDs[id] and L.questStoryIDs[id].pack ~= "forever_riverglades", "skipped ID not owned elsewhere " .. id)
end
assert(fails == 0, fails .. " checks failed")
print("RivergladesStories: " .. checks .. " checks passed (" .. count .. " stages)")
