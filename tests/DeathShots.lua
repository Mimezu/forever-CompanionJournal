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
    function t:SetPoint(point, to, _, x, y) self.point, self.pointTo, self.x, self.y = point, to, x, y end
    function t:ClearAllPoints() end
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
-- 12. How a print is held (round 2): the same for the same moment, a mix over many moments
-- (plain, corners, tape), varied inside each kind, plain with the setting off.
local kindsSeen, fours, darks, pairs_, tilts = {}, 0, 0, 0, {}
for t = 1795168851, 1795168851 + 199 do
    local f = A.PhotoFixing(t)
    kindsSeen[f.kind] = (kindsSeen[f.kind] or 0) + 1
    if f.kind == "corners" then fours = fours + (f.four and 1 or 0); darks = darks + (f.dark and 1 or 0) end
    if f.kind == "tape" then pairs_ = pairs_ + (f.pair and 1 or 0); tilts[string.format("%.3f", f.tilt)] = true end
end
check(kindsSeen.plain and kindsSeen.corners and kindsSeen.tape, "plain, corners and tape all appear")
check(kindsSeen.plain > 40 and kindsSeen.corners > 30 and kindsSeen.tape > 30, "a mix, none rare: " .. kindsSeen.plain .. "/" .. kindsSeen.corners .. "/" .. kindsSeen.tape)
check(fours > 0 and fours < kindsSeen.corners and darks > 0 and darks < kindsSeen.corners, "two or four corners, kraft or dark")
local tiltKinds = 0
for _ in pairs(tilts) do tiltKinds = tiltKinds + 1 end
check(pairs_ > 0 and pairs_ < kindsSeen.tape and tiltKinds >= 5, "one strip or two, each askew its own way")
local f1 = A.PhotoFixing(1795168851)
check(f1.kind == A.PhotoFixing(1795168851).kind and f1.four == A.PhotoFixing(1795168851).four, "the same moment, held the same way every time")
A.db.photoTilt = false
check(A.PhotoFixing(1795168851).kind == "plain", "off: plain")
A.db.photoTilt = nil
-- 13. Laying the pieces: corners sit inside the paper (no more room), tape at the top sticks
-- out (more room above, the paper offset down); each piece a cell of the sheet with eight
-- coordinates inside its cell; no pieces without a fixing or when plain.
local given = {}
local function More(key) local t = Tex(); given[#given + 1] = t; t.key = key; return t end
local function Reset() given = {}; paper, picture = Tex(), Tex() end
Reset()
local w0, h0, dx0, dy0 = A.LayPhoto(paper, picture, "shot", 184, 92, 0, nil, nil, {kind = "plain"}, More)
check(#given == 0 and w0 == 200 and h0 == 112 and dx0 == 0 and dy0 == 2, "plain: no pieces, the paper 2 px above the box's centre (the shadow below)")
check(picture.point == "CENTER" and picture.pointTo == paper, "the picture hangs on the paper")
Reset()
local w4, h4 = A.LayPhoto(paper, picture, "shot", 184, 92, 0, nil, nil, {kind = "corners", four = true, dark = true}, More)
check(#given == 4 and w4 == 200 and h4 == 112, "four corners inside the paper: the same room")
check(given[1].texture[1]:find("Photos\\mounts", 1, true) and #given[1].coords == 8, "a corner from the sheet")
local inCell = true
for _, g in ipairs(given) do for i = 1, 8, 2 do if g.coords[i] < 0 or g.coords[i] > 1 or g.coords[i + 1] < 0.25 or g.coords[i + 1] > 0.5 then inCell = false end end end
check(inCell, "dark corners: coordinates in the sheet's second row")
check(given[1].x < 0 and given[1].y > 0 and given[4].x > 0 and given[4].y < 0, "the first corner top-left, the fourth bottom-right")
check(math.abs(given[1].x + (100 - 7)) < 1e-6 and math.abs(given[1].y - (54 - 7)) < 1e-6, "a corner's right angle on the paper's corner (14 px legs at this size)")
Reset()
local w2b, h2b = A.LayPhoto(paper, picture, "shot", 184, 92, 0, nil, nil, {kind = "corners", four = false}, More)
check(#given == 2 and w2b == 200 and h2b == 112 and given[1].y > 0 and given[2].y > 0, "two corners, both at the top")
Reset()
local wt, ht, _, dyt = A.LayPhoto(paper, picture, "shot", 184, 92, 0, nil, nil, {kind = "tape", variant = 1, tilt = 0}, More)
check(#given == 1 and wt == 200 and ht == 117 and dyt < 0, "one strip of tape at the top: 5 px more above, the paper offset down")
check(math.abs(given[1].y - 54) < 1e-6 and given[1].x == 0 and math.abs(given[1].w - 51) < 1e-6 and math.abs(given[1].h - 11) < 1e-6, "the strip across the top edge, its quad just the strip")
local tapeIn = true
for i = 1, 8, 2 do if given[1].coords[i] < 0 or given[1].coords[i] > 0.5 or given[1].coords[i + 1] < 0.5 or given[1].coords[i + 1] > 0.75 then tapeIn = false end end
check(tapeIn, "the strip's coordinates inside its own cell")
Reset()
local _, hp = A.LayPhoto(paper, picture, "shot", 184, 92, 0, nil, nil, {kind = "tape", variant = 2, pair = true, tilt = 6 * deg}, More)
check(#given == 2 and given[1].x < 0 and given[2].x > 0 and hp > ht, "two strips near the ends, askew: a little more room")
Reset()
local wa, ha = A.LayPhoto(paper, picture, "shot", 184, 92, 3 * deg, nil, nil, {kind = "corners", four = true}, More)
check(#given == 4 and wa > 200 and ha > 112 and math.abs(given[1].x) < 93 and given[1].y > 47, "turned: the corners follow the paper")
Reset()
A.LayPhoto(paper, picture, "shot", 184, 92, 0)
check(#given == 0, "no fixing asked: no pieces")
print("DeathShots: " .. checks .. " checks passed")
