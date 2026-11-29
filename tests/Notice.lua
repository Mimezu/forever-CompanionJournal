-- Run from the client root: lua5.1 Interface/AddOns/CompanionJournal/tests/Notice.lua
-- The new-chapter slip (JournalBookUI.lua, ShowNotice): shows once a day when you rest and
-- today's chapter is unread; the weekday and the place when nothing is told, the chapter's title
-- and its first words when the telling cache has it (or when it lands later); fades in, holds,
-- fades out after a quarter minute or when the book opens; Read opens your journal; the paper
-- sound follows the Road's "Sounds" switch.
local root = "Interface/AddOns/CompanionJournal/"
local count = 0
local function check(ok, message) count = count + 1; assert(ok, message) end
local frames = {}
local function Object()
    local obj = {shown = false, width = 0, height = 0, points = {}, scripts = {}, events = {}, alpha = 1}
    function obj:Show() self.shown = true; if self.scripts.OnShow then self.scripts.OnShow(self) end end
    function obj:Hide() self.shown = false; if self.scripts.OnHide then self.scripts.OnHide(self) end end
    function obj:IsShown() return self.shown end
    function obj:SetShown(value) if value then self:Show() else self:Hide() end end
    function obj:SetSize(w, h) self.width, self.height = w, h end
    function obj:SetWidth(value) self.width = value end
    function obj:GetWidth() return self.width end
    function obj:GetHeight() return self.height end
    function obj:SetAlpha(value) self.alpha = value end
    function obj:GetAlpha() return self.alpha end
    function obj:SetPoint(...) self.points[#self.points + 1] = {...} end
    function obj:ClearAllPoints() self.points = {} end
    function obj:SetText(text) self.text = text end
    function obj:GetText() return self.text end
    function obj:SetTexture(path) self.texture = path end
    function obj:SetScript(key, value) self.scripts[key] = value end
    function obj:GetScript(key) return self.scripts[key] end
    function obj:HookScript(key, value) self.scripts[key] = value end
    function obj:RegisterEvent(event) self.events[event] = true end
    function obj:CreateTexture() return Object() end
    function obj:CreateFontString() return Object() end
    function obj:IsEnabled() return true end
    return setmetatable(obj, {__index = function(_, key)
        if key:match("^[A-Z]") then return function() end end
    end})
end
function CreateFrame(_, name) local f = Object(); frames[#frames + 1] = f; if name then _G[name] = f end; return f end
UIParent = Object()
local clock = os.time({year = 2026, month = 11, day = 27, hour = 21, min = 0, sec = 0})
function time(arg) return arg and os.time(arg) or clock end
function date(fmt, stamp) return os.date(fmt, stamp or clock) end
function GetRealZoneText() return "Tanaris" end
local resting = true
function IsResting() return resting end
local played = {}
SOUNDKIT = {IG_QUEST_LOG_OPEN = 844, IG_ABILITY_PAGE_TURN = 836}
function PlaySound(id) played[#played + 1] = id end
local A = {defaults = {}, People = {}, db = {bookVariants = {}, bookToday = false, bookLinks = false, bookSpread = "two"}}
assert(loadfile(root .. "JournalPagination.lua"))("CompanionJournal", A)
assert(loadfile(root .. "JournalBookUI.lua"))("CompanionJournal", A)
for k, v in pairs(A.defaults) do if A.db[k] == nil then A.db[k] = v end end
check(A.db.bookNotice == true, "the notice is on by default")
-- (the watcher: the frame that listens for resting)
local watcher
for _, f in ipairs(frames) do if f.events.PLAYER_UPDATE_RESTING then watcher = f end end
check(watcher and watcher.scripts.OnEvent, "the resting watcher exists")
local function Rest() watcher.scripts.OnEvent(watcher, "PLAYER_UPDATE_RESTING") end
local function Notice() return _G.CompanionJournalBookNotice end
local function Tick(seconds)
    local n = Notice()
    for _ = 1, math.floor(seconds / 0.05 + 0.5) do n.scripts.OnUpdate(n, 0.05) end
end
-- Your journal: one line today.
local me = "alberich"
local journal = {{k = "play", t = clock - 3600, z = "Tanaris"}}
local person = {self = true, charKey = me, name = "Alberich", journal = journal}
A.Me = function() return me end
A.SelfPerson = function(key) return key == me and person or nil end
A.JournalVoice = function() return "simple" end
A.JournalMode = function() return "all" end
A.JournalPlain = function(text) return (text:gsub("{%a:([^}]*)}", "%1")) end
A.JournalBook = function() return {} end
local opened = {}
A.OpenBook = function(key) opened[#opened + 1] = key end
A.RefreshBook = function() end
A.db.bookRead = {["self:" .. me] = {from = "0", days = {}}}
local today = date("%Y-%m-%d", clock)

-- 1. Not resting, or the notice off: nothing shows.
resting = false; Rest()
check(Notice() == nil, "no notice on the road")
resting = true; A.db.bookNotice = false; Rest()
check(Notice() == nil, "no notice when it is off")
A.db.bookNotice = true

-- 2. Resting with today's chapter unread, nothing told yet: the weekday and the place.
Rest()
local n = Notice()
check(n and n:IsShown(), "the slip shows when you rest")
check(n.width == 300 and n.height == 99, "the slip is 300 x 99: " .. tostring(n.width) .. " x " .. tostring(n.height))
check(n.title:GetText() == "Friday", "no telling: the weekday is the title: " .. tostring(n.title:GetText()))
check(n.text:GetText() == "Tanaris", "no telling: the place under it: " .. tostring(n.text:GetText()))
check(n.label:GetText() == "New chapter", "the small label")
check(A.db.bookNoticed == today, "noticed today")
check(played[1] == 844, "the quest log's paper sound as it lands")
check(n.alpha == 0 and n.phase == "in", "it starts unseen and fades in")
Tick(0.5)
check(n.alpha == 1 and n.phase == "hold", "settled after half a second: alpha " .. tostring(n.alpha) .. ", " .. tostring(n.phase))
check(n.points[#n.points][3] == -140, "at rest 140 px down from the top: " .. tostring(n.points[#n.points][3]))
Tick(14.5)
check(n.phase == "hold" and n:IsShown(), "still up before the quarter minute")
Tick(0.6)
check(n.phase == "out", "after a quarter minute it goes")
Tick(0.7)
check(not n:IsShown() and n.phase == nil, "and is hidden")

-- 3. The same day again: no second slip.
Rest()
check(not n:IsShown(), "noticed once a day")

-- 4. Another day, Story mode, the telling cache has today's chapter: its title and first words.
clock = clock + 86400; today = date("%Y-%m-%d", clock)
journal[#journal + 1] = {k = "play", t = clock - 1800, z = "Tanaris"}
A.JournalVoice = function() return "story" end
local long = "I spent the following evening in Tanaris as well, and a scorpid dunestalker killed me. There, Dahlia joined me."
local story = {title = "Across the {p:Sea}", text = long, chapter = 22, quotes = {}}
local readyCallbacks, asked = {}, {}
A.TellCache = {ON = true, Book = function(kind, who, args, gather, ready)
    asked[#asked + 1] = {kind = kind, who = who, brief = args.brief, retell = args.retell}
    if ready then readyCallbacks[#readyCallbacks + 1] = ready end
    if story then return {[today] = story}, {} end
    return nil, nil
end}
played = {}
Rest()
check(n:IsShown() and n.phase == "in", "a new day's slip")
check(asked[1].kind == "self" and asked[1].who == person and asked[1].brief == false and asked[1].retell == false, "asked for your own book, Everything, no retell")
check(n.title:GetText() == "Across the Sea", "the chapter's title, plain: " .. tostring(n.title:GetText()))
local words = n.text:GetText()
check(words:sub(-3) == "\226\128\166" and #words <= 76, "the first words, cut at a word with an ellipsis: " .. words)
check(words:find("^I spent the following evening in Tanaris as well, and a scorpid"), "the first words are the chapter's: " .. words)
check(not words:find("dunestalker killed me"), "one line only")
check(played[1] == 844, "the paper sound again")

-- 5. Read: your journal opens and the slip leaves.
Tick(0.5)
n.read.scripts.OnClick(n.read)
check(opened[1] == "self:" .. me and n.phase == "out", "Read opens your journal and the slip goes")
Tick(0.7)
check(not n:IsShown(), "gone after Read")

-- 6. Nothing told yet, then the telling lands: the slip fills in.
clock = clock + 86400; today = date("%Y-%m-%d", clock)
journal[#journal + 1] = {k = "play", t = clock - 1800, z = "Tanaris"}
local kept = story
story = nil
readyCallbacks = {}
Rest()
check(n.title:GetText() == "Sunday" and n.text:GetText() == "Tanaris", "nothing told: the weekday and the place: " .. tostring(n.title:GetText()))
check(#readyCallbacks == 1, "it waits for the telling")
story = kept
readyCallbacks[1]()
check(n.title:GetText() == "Across the Sea", "the title takes over when the telling lands")
-- (a right click puts it away)
n.scripts.OnClick(n, "RightButton")
check(n.phase == "out" and #opened == 1, "right click: away, no book")
Tick(0.7)

-- 7. A short chapter is not cut; the Road's Sounds switch silences the paper.
clock = clock + 86400; today = date("%Y-%m-%d", clock)
journal[#journal + 1] = {k = "play", t = clock - 1800, z = "Tanaris"}
story = {title = "Home", text = "We went {p:home}.", chapter = 23, quotes = {}}
A.db.roadSounds = false
played = {}
Rest()
check(n.text:GetText() == "We went home.", "short first words whole: " .. tostring(n.text:GetText()))
check(#played == 0, "no sound with Sounds off")
-- (the book opens by other means while the slip is up: it goes)
Tick(0.5)
local Upvalue = function(fn, name)
    for i = 1, 200 do
        local key, value = debug.getupvalue(fn, i)
        if not key then break end
        if key == name then return value, i end
    end
end
local _, slot = Upvalue(n.scripts.OnUpdate, "book")
check(slot, "the slip watches the book")
local book = Object(); book.shown = true
debug.setupvalue(n.scripts.OnUpdate, slot, book)
Tick(0.1)
check(n.phase == "out", "the slip leaves when the book opens")
Tick(0.7)
book.shown = false
print(count .. " checks passed")
