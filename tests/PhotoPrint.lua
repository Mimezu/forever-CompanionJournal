-- The glued print in a chapter (JournalStyles.Photo laid by DeathShots.LayPhoto): every style places
-- one solid block for a moment with a picture, both textures centred in it; tilted, the box grows a
-- little and the coordinates turn; with the slant off, the picture lies at 184x92 in a 200x112 block
-- (an 8 px paper border, 4 px of shadow). The text flows below it.
local A = {JournalTale = {Roman = function() return "I" end}, defaults = {}, db = {}}
local checks = 0
local function check(ok, message) checks = checks + 1; assert(ok, message) end
local function object()
    local o = {size = 14, spacing = 0, width = 500, text = ""}
    function o:SetFont(_, size) self.size = size end
    function o:SetSpacing(n) self.spacing = n end
    function o:SetPoint(p, x, y) self.point, self.x, self.y = p, x, y end
    function o:SetWidth(n) self.width = n end
    function o:SetSize(w, h) self.w, self.h = w, h end
    function o:SetText(text) self.text = text end
    function o:SetTexture(...) self.texture = {...} end
    function o:SetTexCoord(...) self.coords = {...} end
    function o:GetStringWidth() return #self.text * self.size * .45 end
    function o:GetStringHeight()
        local n = math.max(1, math.ceil(self:GetStringWidth() / self.width))
        return n * self.size + (n - 1) * self.spacing
    end
    return setmetatable(o, {__index = function() return function() end end})
end
CreateFont = object
QuestFont = object()
function GetLocale() return "enUS" end
date = os.date
A.JournalColored = function(text) return text end
A.JournalPlain = function(text) return text end
A.JournalNameTarget = function() end
A.JournalTextLink = function(text) return text end
A.GlyphPath = function(glyph) return glyph end
A.JournalDayTotals = function() return {minutes = 60, quests = 3, foes = 0, zone = "Elwynn Forest"} end
local T = 1795168851
local prose = "A |Hcjdeath:" .. T .. "|h|cff7d1c0avampiric duskbat|r|h was the end of me.\n\nSecond purpose started here. Its result stayed with it."
A.JournalDayHighlights = function() return prose, {} end
A.JournalSceneText = function() return prose end
assert(loadfile("Interface/AddOns/CompanionJournal/JournalStyles.lua"))("CompanionJournal", A)
assert(loadfile("Interface/AddOns/CompanionJournal/DeathShots.lua"))("CompanionJournal", A)
WowHelperShots = {[T] = "shot-path"}
A.SelfPerson = function() return {journal = {{k = "death", d = "Vampiric Duskbat", t = T, shot = T}}} end
local day = {title = "A day", weekday = "Monday", dayNumber = 3, month = "September", year = 2026, scenes = {}}
for _, tilt in ipairs({true, false}) do
    A.db.photoTilt = tilt
    for _, style in ipairs({"a", "b", "c", "d", "e"}) do
        local placed = {}
        local ctx = {width = 480}
        ctx.Block = function() return {texts = {}} end
        ctx.Text = function(block, key, font) local fs = object(); fs.size = font.size; block.texts[key] = fs; return fs end
        ctx.Texture = function(block, key) local t = object(); block[key] = t; return t end
        ctx.Place = function(block, x, y, width, height) block.x, block.y, block.width, block.height = x, y, width, height; placed[#placed + 1] = block end
        ctx.Width = function(font, text) return #text * font.size * .45 end
        ctx.Lines = function(font, spacing, width, text) return math.max(1, math.ceil(ctx.Width(font, text) / width)) end
        ctx.Story = function() return {chapter = 1, text = prose, quotes = {}} end
        A.JournalStyles[style](ctx, {day}, {self = true}, "story")
        local photo
        for i, block in ipairs(placed) do if block.cjMoment then photo = block; photo.index = i end end
        check(photo and photo.solid and photo.cjMoment == T, style .. ": a solid photo block for the moment")
        check(photo.print.texture[1]:find("Photos\\print", 1, true) and photo.photo.texture[1] == "shot-path", style .. ": the print and the picture")
        check(photo.print.point == "CENTER" and photo.photo.point == "CENTER", style .. ": both centred in the block")
        if tilt then
            check(photo.photo.w > 184 and photo.height > 112 and photo.width > 200, style .. ": tilted, a slightly larger box " .. photo.width .. "x" .. photo.height)
            check(photo.photo.coords[1] < 0 or photo.photo.coords[2] < 0 or (photo.photo.coords[1] > 0 and photo.photo.coords[2] > 0), style .. ": turned coordinates")
        else
            check(photo.photo.w == 184 and photo.photo.h == 92 and photo.width == 200 and photo.height == 112, style .. ": straight, the picture at 184x92 in a 200x112 block")
            check(photo.photo.coords[1] == 0 and photo.photo.coords[8] == 1, style .. ": plain corners")
        end
        -- (the block sits inside the page's width and the next block starts below it)
        check(photo.x >= 0 and photo.x + photo.width <= 480, style .. ": inside the page")
        local nextBlock = placed[photo.index + 1]
        if nextBlock then check(nextBlock.y <= photo.y - photo.height, style .. ": the text flows below the photo") end
    end
end
print("PhotoPrint: " .. checks .. " checks passed")
