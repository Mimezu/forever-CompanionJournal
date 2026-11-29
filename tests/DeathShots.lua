-- Deaths remembered with a picture (DeathShots.lua): the clean screenshot asked at the
-- moment, the helper's thumbnail found by time, the chapter's link to the death's card.
local root = "Interface/AddOns/CompanionJournal/"
local checks = 0
local function check(ok, label) checks = checks + 1; assert(ok, label) end
local clock = 1794700000
function time() return clock end
date = os.date
local A = {defaults = {}, db = {}}
assert(loadfile(root .. "DeathShots.lua"))("CompanionJournal", A)

-- 1. The picture is asked only with the setting on, Frame Gambit and WoW Helper there.
WowHelperShots = {}
local shots = 0
check(A.DeathShot() == nil, "no Frame Gambit: no picture")
FrameGambit_CleanScreenshot = function() shots = shots + 1 end
A.db.deathShots = true
check(A.DeathShot() == clock and shots == 1, "with Frame Gambit: its clean screenshot, the request's time returned")
A.db.deathShots = false
check(A.DeathShot() == nil and shots == 1, "off: nothing taken")

-- 2. The helper's thumbnails: the nearest to the request within ten seconds.
WowHelperShots = {[clock - 30] = "old", [clock + 3] = "this", [clock + 8] = "later"}
check(A.ShotPath(clock) == "this", "the picture nearest the request")
check(A.ShotPath(clock + 100) == nil, "none near: no picture")
check(A.ShotPath(nil) == nil, "no request: no picture")

-- 3. Links: each death of the day links the first free mention of its killer, in order;
-- text in a name's markup or an existing link is left alone.
local day = {scenes = {{entries = {
    {k = "death", w = "you", d = "Vampiric Duskbat", t = 100},
    {k = "death", w = "you", d = "Vampiric Duskbat", t = 200},
    {k = "death", w = "them", d = "Kobold", t = 150},
}}}}
local text = "{n:Vampiric Duskbat} watched. A vampiric duskbat was the end of me; later a vampiric duskbat again."
local linked = A.DeathLinks(text, day)
local first = linked:find("|Hcjdeath:100|h", 1, true)
local second = linked:find("|Hcjdeath:200|h", 1, true)
check(first and second and first < second, "two deaths, two links, in order")
check(linked:find("{n:Vampiric Duskbat}", 1, true), "the name's markup is left alone")
check(not linked:find("cjdeath:150", 1, true), "a companion's death is not yours to link")
check(A.DeathLinks("Nothing to see.", day) == "Nothing to see.", "no mention: the text unchanged")
-- 4. Levels: a level with a picture links its "level N" (not "level 2" inside "level 21");
-- one without a picture links nothing.
local levels = {scenes = {{entries = {
    {k = "mylevel", d = 2, t = 300, shot = 300},
    {k = "mylevel", d = 3, t = 400},
}}}}
local told = A.DeathLinks("At level 21 once. Then I was level 2 again, and soon level 3.", levels)
check(told:find("|Hcjdeath:300|h|cff7d1c0alevel 2|r|h again", 1, true), "the level's own mention is linked")
check(not told:find("|Hcjdeath:300|h|cff7d1c0alevel 2|r|h1", 1, true), "level 21 is not level 2")
check(not told:find("cjdeath:400", 1, true), "no picture: no link")
-- Without WoW Helper (no list at all) the pictures leave no trace: no links, no screenshot.
local saved = WowHelperShots
WowHelperShots = nil
check(not A.DeathLinks("Then I was level 2 again.", levels):find("cjdeath", 1, true), "no helper: no level link")
check(not A.DeathLinks(text, day):find("cjdeath", 1, true), "no helper: no death link")
A.db.deathShots = true
check(A.MomentShot() == nil and shots == 1, "no helper: no screenshot taken")
WowHelperShots = saved
-- 5. The photo: a moment's picture by its time, from your journal.
A.SelfPerson = function() return {journal = {{k = "mylevel", d = 2, t = clock, shot = clock}}} end
WowHelperShots = {[clock + 1] = "level-two"}
check(A.MomentPicture(clock) == "level-two", "a level's picture by its time")
check(A.MomentPicture(clock + 500) == nil, "no moment then: no picture")
-- 6. The large copy for the card: the nearest within ten seconds, with the part it fills.
WowHelperShotsLarge = {[clock + 2] = {"big", 0.888671875, 1}, [clock + 40] = {"far", 1, 1}}
local big, u, v = A.ShotLarge(clock)
check(big == "big" and u == 0.888671875 and v == 1, "the large copy and its texcoords")
check(A.ShotLarge(clock + 100) == nil, "none near: no large copy")
WowHelperShotsLarge = {[clock] = "not a table"}
check(A.ShotLarge(clock) == nil, "a broken entry is no picture")
WowHelperShotsLarge = nil
check(A.ShotLarge(clock) == nil, "an older helper: no large copies")
-- 7. A level said in words is the level's mention too ("level forty-two"; not "level forty").
A.JournalWords = function(n) return ({[40] = "forty", [42] = "forty-two"})[n] or tostring(n) end
WowHelperShots = {}
local words = {scenes = {{entries = {{k = "mylevel", d = 42, t = 500, shot = 500}, {k = "mylevel", d = 40, t = 450, shot = 450}}}}}
local said = A.DeathLinks("I was level forty by noon, and level forty-two by night.", words)
check(said:find("|Hcjdeath:500|h|cff7d1c0alevel forty-two|r|h", 1, true), "a level in words is linked")
check(said:find("|Hcjdeath:450|h|cff7d1c0alevel forty|r|h by", 1, true), "level forty, not the start of forty-two")
-- 8. Pictures of the road: clean, out of combat, a place found at most every half hour.
local taken = 0
FrameGambit_CleanScreenshot = function() taken = taken + 1 end
A.db.sceneShots = true
check(A.SceneShot("campfire") ~= nil and taken == 1, "a campfire's picture")
check(A.SceneShot("explore") == nil and taken == 1, "a place found right after: none")
InCombatLockdown = function() return true end
check(A.SceneShot("campfire") == nil and taken == 1, "in combat: none")
InCombatLockdown = nil
clock = clock + 1801
check(A.SceneShot("explore") ~= nil and taken == 2, "half an hour on: a place found")
A.db.sceneShots = false
check(A.SceneShot("campfire") == nil, "off: none")
-- 9. The print: a photo's slant is a few degrees, the same for the same moment every time,
-- different between moments, none with the setting off.
local deg = math.pi / 180
A.db.photoTilt = nil
local a1, a2 = A.PhotoAngle(1795168851), A.PhotoAngle(1795169406)
check(a1 == A.PhotoAngle(1795168851), "the same moment, the same slant on every redraw")
check(math.abs(a1) <= 3 * deg + 1e-9 and math.abs(a2) <= 3 * deg + 1e-9, "at most three degrees either way")
local distinct = {}
for t = 1795168851, 1795168851 + 40 do distinct[string.format("%.4f", A.PhotoAngle(t))] = true end
local kinds = 0
for _ in pairs(distinct) do kinds = kinds + 1 end
check(kinds > 20, "moments get their own slants")
A.db.photoTilt = false
check(A.PhotoAngle(1795168851) == 0, "off: the print lies straight")
A.db.photoTilt = nil
-- 10. Turning inside an upright quad: straight, the box is the picture and the eight
-- coordinates are the plain corners; turned, the box grows and stays centred.
local bw, bh, c = A.PhotoCoords(184, 92, 0)
check(bw == 184 and bh == 92, "straight: the box is the picture")
check(c[1] == 0 and c[2] == 0 and c[3] == 0 and c[4] == 1 and c[5] == 1 and c[6] == 0 and c[7] == 1 and c[8] == 1, "straight: plain corners")
local _, _, part = A.PhotoCoords(800, 450, 0, 0.888671875, 1)
check(math.abs(part[5] - 0.888671875) < 1e-9 and part[4] == 1, "the helper's large copy: its part of the texture")
bw, bh, c = A.PhotoCoords(184, 92, 3 * deg)
check(bw > 184 and bw < 190 and bh > 92 and bh < 102, "turned three degrees: a slightly larger box")
check(math.abs(c[1] + c[7] - 1) < 1e-9 and math.abs(c[2] + c[8] - 1) < 1e-9, "the centre stays the centre")
check(c[1] < 0 or c[2] < 0, "a corner of the box reaches outside the picture (clear black there)")
-- 11. Laying the print: the paper and the picture get the print's texture and the screenshot
-- clamped to clear black, eight coordinates each, and the page room is the paper plus shadow.
local function Tex()
    local t = {}
    function t:SetTexture(...) self.texture = {...} end
    function t:SetTexCoord(...) self.coords = {...} end
    function t:SetSize(w, h) self.w, self.h = w, h end
    return t
end
local paper, picture = Tex(), Tex()
local w, h = A.LayPhoto(paper, picture, "shot", 184, 92, 0)
check(paper.texture[1]:find("Media\\Photos\\print", 1, true) and #paper.coords == 8, "the print's paper")
check(picture.texture[1] == "shot" and picture.texture[2] == "CLAMPTOBLACKADDITIVE" and #picture.coords == 8, "the screenshot, clamped to clear black")
check(picture.w == 184 and picture.h == 92, "straight: the picture at its size")
check(w == 200 and h == 112, "the room on the page: an 8 px border round the picture, 4 px of shadow below")
local w2, h2 = A.LayPhoto(paper, picture, "shot", 184, 92, 3 * deg)
check(w2 > w and h2 > h and picture.w > 184, "turned: a little more room, the picture's box grown")
local roomW, roomH = A.PhotoRoom(2, 1)
check(math.abs(roomW - 400 / 184) < 1e-9 and math.abs(roomH - 224 / 184) < 1e-9, "the print's room per picture pixel")
print("DeathShots: " .. checks .. " checks passed")
