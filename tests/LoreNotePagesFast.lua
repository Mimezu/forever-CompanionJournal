-- Run from client root: lua5.1 Interface/AddOns/CompanionJournal/tests/LoreNotePagesFast.lua
-- A note that fits on one leaf is measured once (1.60.2). Its leaves are the same as the
-- word-by-word walk gives, for every note in the catalogue, at many slip sizes, with a measure
-- that wraps words into lines as a font string does.
local root = "Interface/AddOns/CompanionJournal/"
local count = 0
local function Check(value, message) count = count + 1; assert(value, message) end
CreateFrame = function() return setmetatable({}, {__index = function() return function() end end}) end
local A = {}
for _, file in ipairs({"LoreData.lua", "Lore.lua", "LoreHordeStories.lua", "LoreAllianceStories.lua", "LoreWorldStories.lua",
    "LoreClassStories.lua", "LoreForeverStories.lua", "LoreRiverglades.lua", "LoreNotes.lua", "LorePlaces.lua",
    "LorePeopleHistory.lua", "LoreWorldConnections.lua", "LoreNotesUI.lua"}) do
    assert(loadfile(root .. file))("CompanionJournal", A)
end
-- The walk as it was before 1.60.2.
local function OldPages(text, measure, capacity)
    local pages, page = {}, ""
    text = tostring(text or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    for gap, word in text:gmatch("(%s*)(%S+)") do
        local separator = gap:find("\n", 1, true) and gap:gsub("[^\n]", "") or " "
        local candidate = page == "" and word or (page .. separator .. word)
        if page ~= "" and measure(candidate) > capacity then pages[#pages + 1] = page; page = "" end
        if page == "" and measure(word) > capacity then
            local part = ""
            for char in word:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
                if part ~= "" and measure(part .. char) > capacity then pages[#pages + 1] = part; part = "" end
                part = part .. char
            end
            page = part
        else page = page == "" and word or (page .. separator .. word) end
    end
    if page ~= "" or #pages == 0 then pages[#pages + 1] = page end
    return pages
end
-- Lines of `width` characters, words wrapped whole (a longer word broken), 14 a line.
local function Wrapper(width)
    return function(text)
        local lines = 0
        for paragraph in (text .. "\n"):gmatch("([^\n]*)\n") do
            local used = 0
            lines = lines + 1
            for word in paragraph:gmatch("%S+") do
                local n = #word
                if used > 0 and used + 1 + n > width then lines = lines + 1; used = 0 end
                while n > width do lines = lines + 1; n = n - width end
                used = used + (used > 0 and 1 or 0) + n
            end
        end
        return lines * 14
    end
end
local function Same(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do if a[i] ~= b[i] then return false end end
    return true
end
local notes = A.LoreNoteCatalog()
local single = 0
for i, entry in ipairs(notes) do
    if i % 3 == 0 then
        for _, size in ipairs({{30, 140}, {42, 280}, {55, 420}, {70, 700}}) do
            local measure = Wrapper(size[1])
            local new, old = A.LoreNotePages(entry.body, measure, size[2]), OldPages(entry.body, measure, size[2])
            Check(Same(new, old), "same leaves: " .. entry.id)
            if #new == 1 then single = single + 1 end
        end
    end
end
Check(single > 100, "notes that fit one leaf: " .. single)
for _, text in ipairs({"", "   ", "one", "  one  two\n\n three ", "First.\r\n\r\nSecond.", string.rep("x", 90)}) do
    for _, capacity in ipairs({10, 14, 28, 1000}) do
        Check(Same(A.LoreNotePages(text, Wrapper(12), capacity), OldPages(text, Wrapper(12), capacity)), "same leaves: " .. string.format("%q", text))
        Check(Same(A.LoreNotePages(text, function(t) return #t end, capacity), OldPages(text, function(t) return #t end, capacity)), "same leaves by length")
    end
end
print("LoreNotePagesFast: " .. count .. " checks passed")
