local _, A = ...
-- Deaths and levels, remembered with a picture (2026-11-19; levels 2026-11-20). When you die, Frame Gambit's clean
-- screenshot (no interface, for one frame) is taken; WoW Helper turns new screenshots
-- into thumbnails in its data addon (WowHelperData\Shots\, listed in WowHelperShots by
-- the screenshot's time). A death's card, opened from its X on the Road's map or from its
-- link in the chapter, shows the cause, the hour, the place and that thumbnail.
-- WoW finds addon files that existed when it started: a picture taken today shows after
-- the next restart; until then the card says so.

A.defaults.deathShots = true -- (needs Frame Gambit; WoW Helper makes the thumbnails)

local INK, SOFT, RED = {0.20, 0.11, 0.04}, {0.36, 0.22, 0.08}, {0.42, 0.10, 0.04}
local PAPER = "paper3"
local NEAR = 10 -- seconds between the request and a screenshot that is its picture

-- WoW Helper installed (its list of pictures loaded). Without it the pictures leave no
-- trace: no screenshot taken, no links in chapters, no cards (2026-11-24: "nothing", so it
-- never feels unfinished).
local function Helper() return type(WowHelperShots) == "table" end
A.HasShots = Helper

-- Taking the picture: at the moment (a death, a level), when Frame Gambit can hide the
-- interface. Returns the time of the request (kept on the line as `shot`), or nil.
function A.MomentShot()
    if not A.db or A.db.deathShots == false or not Helper() then return nil end
    if type(FrameGambit_CleanScreenshot) ~= "function" then return nil end
    local now = time and time() or nil
    if not pcall(FrameGambit_CleanScreenshot) then return nil end
    return now
end

-- The helper's entry nearest a request time, within NEAR seconds.
local function Nearest(list, at)
    if not at or type(list) ~= "table" then return nil end
    local best, gap
    for t, value in pairs(list) do
        local d = math.abs((tonumber(t) or 0) - at)
        if d <= NEAR and (not gap or d < gap) then best, gap = value, d end
    end
    return best
end
-- The thumbnail for a request time (512x256, the centre 2:1).
function A.ShotPath(at) return Nearest(WowHelperShots, at) end
-- The large copy for the card: the whole picture in the top-left of a 2048x1024 texture.
-- -> path, the width and height it fills (texcoords), or nil.
function A.ShotLarge(at)
    local e = Nearest(WowHelperShotsLarge, at)
    if type(e) ~= "table" or type(e[1]) ~= "string" then return nil end
    local u, v = tonumber(e[2]) or 1, tonumber(e[3]) or 1
    if u <= 0 or v <= 0 then return nil end
    return e[1], u, v
end

A.DeathShot = A.MomentShot

-- Pictures of the road (2026-11-28): a campfire, a first visit to a land, now and then a place
-- discovered. Always Frame Gambit's clean screenshot (no interface), never in combat or dead,
-- and the discoveries at most one every half hour. Shown from the Atlas's marks.
A.defaults.sceneShots = true
local SCENE_GAP = 30 * 60
local lastScene = 0
function A.SceneShot(kind)
    if not A.db or A.db.sceneShots == false or not Helper() then return nil end
    if type(FrameGambit_CleanScreenshot) ~= "function" then return nil end
    if InCombatLockdown and InCombatLockdown() then return nil end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return nil end
    local now = time and time() or nil
    if not now then return nil end
    if kind == "explore" and now - lastScene < SCENE_GAP then return nil end
    if not pcall(FrameGambit_CleanScreenshot) then return nil end
    lastScene = now
    return now
end

-- Your own moments with a card (deaths, levels), and one by its time.
local function MyJournal()
    local me = A.SelfPerson and A.SelfPerson()
    return me and me.journal or {}
end
local CARDS = {death = true, mylevel = true, campfire = true, first = true, explore = true}
function A.DeathEntry(t)
    for _, e in ipairs(MyJournal()) do
        if CARDS[e.k] and e.t and math.abs(e.t - t) <= 2 then return e end
    end
    return nil
end
-- The picture of a moment by its time (the small photo in a chapter), or nil.
function A.MomentPicture(t)
    local e = t and A.DeathEntry(t)
    return e and A.ShotPath(e.shot)
end

-- The print ------------------------------------------------------------------------------
-- A picture in a chapter, or on its card, is a photo print glued into the book (2026-11-29):
-- warm off-white paper round the picture, a soft shadow on the page, and in the chapters a
-- slant of a few degrees, the same for the same moment on every redraw. The art is one
-- texture made by hand (Media\Photos\print.tga, 512x256; StorageInvestigation\
-- cj-overnight-20261129\photos\make_print.py): the paper with its shadow baked in, clear
-- margins all round, and the picture's window in the middle. Texture pixels:
local PRINT_PATH = "Interface\\AddOns\\CompanionJournal\\Media\\Photos\\print"
local PRINT = {w = 512, h = 256, paper = {56, 20, 456, 236}, window = {72, 36, 440, 220}, shadow = 8}

-- How a print is held to the page (round 2): a sheet of pieces (Media\Photos\mounts.tga,
-- 256x256, make_mounts.py), each in the middle of its cell with clear margins: kraft and dark
-- photo corners in the four orientations (rows 0 and 1, cells of 64, the right angle 14 px
-- from the cell's centre, legs of 28), and two strips of old tape (row 2, cells 128x64).
local MOUNTS_PATH = "Interface\\AddOns\\CompanionJournal\\Media\\Photos\\mounts"
local MOUNTS = {w = 256, h = 256, corner = {cell = 64, leg = 28, inset = 14},
    tape = {{x = 0, y = 128, w = 128, h = 64, length = 100, height = 20}, {x = 128, y = 128, w = 128, h = 64, length = 88, height = 18}}}

A.defaults.photoTilt = true -- (the slant and the corners or tape; off, the prints lie straight and bare)

-- How a moment's print is held: the glue alone (plain), photo corners (the top two or all
-- four, kraft or dark) or tape (one strip at the top, or one near each end, each a little
-- askew), seeded by the moment's time like its slant; plain with the setting off.
-- -> {kind = "plain" | "corners" | "tape", four, dark, pair, variant, tilt}
function A.PhotoFixing(t)
    if not A.db or A.db.photoTilt == false then return {kind = "plain"} end
    local n = (math.floor(tonumber(t) or 0) * 104729 + 7919) % 1000
    if n < 400 then return {kind = "plain"} end
    if n < 700 then return {kind = "corners", four = n % 2 == 0, dark = n % 5 < 2} end
    return {kind = "tape", pair = n % 3 == 0, variant = n % 2 + 1, tilt = ((n % 7) - 3) / 3 * 8 * math.pi / 180}
end

-- The slant of a moment's photo, in radians: up to three degrees either way, seeded by the
-- moment's time so it never changes between redraws; none with the setting off.
function A.PhotoAngle(t)
    if not A.db or A.db.photoTilt == false then return 0 end
    local n = (math.floor(tonumber(t) or 0) * 7919 + 104729) % 601
    return (n / 600 * 6 - 3) * math.pi / 180
end

-- WoW draws upright quads only; a picture turns inside one through the eight corner texture
-- coordinates. For a texture that would fill `sw` x `sh` on screen unturned, turned by
-- `angle`: the upright box that holds it (width, height) and the eight coordinates for a quad
-- of that box, the centre kept. Outside the picture the quad shows nothing: the print's
-- margins are clear, and a screenshot is set to clamp to clear black. `u`, `v` are the part
-- of the texture the picture fills (the helper's large copies sit in the top-left of theirs).
-- `qw`, `qh` ask for a quad of that size instead of the whole box (a piece drawn in the middle
-- of a larger cell: the quad holds the piece, never reaches its neighbours).
function A.PhotoCoords(sw, sh, angle, u, v, qw, qh)
    u, v = u or 1, v or 1
    local c, s = math.cos(angle or 0), math.sin(angle or 0)
    local bw, bh = math.abs(sw * c) + math.abs(sh * s), math.abs(sw * s) + math.abs(sh * c)
    if qw and qh then bw, bh = qw, qh end
    local hx, hy = bw / 2, bh / 2
    local function at(dx, dy) -- (an offset from the quad's centre, y down -> texture coordinates)
        local px, py = dx * c + dy * s, -dx * s + dy * c
        return u * (0.5 + px / sw), v * (0.5 + py / sh)
    end
    local ulx, uly = at(-hx, -hy)
    local llx, lly = at(-hx, hy)
    local urx, ury = at(hx, -hy)
    local lrx, lry = at(hx, hy)
    return bw, bh, {ulx, uly, llx, lly, urx, ury, lrx, lry}
end

-- Lay a picture as a glued print: `paper` and `picture` are two textures of one frame; the
-- caller anchors the paper's centre, the picture and the pieces that hold the print hang on
-- the paper. The picture is `pw` x `ph` on screen, turned by `angle`; `u`, `v` as above.
-- `fixing` (A.PhotoFixing) says how the print is held, `more(key)` gives a texture for each
-- piece (above the picture). Returns the width and height the print takes on the page (the
-- turned paper's upright box with its shadow and any tape sticking out) and the offset
-- (x, y up) at which the paper's centre sits from that box's centre.
function A.LayPhoto(paper, picture, path, pw, ph, angle, u, v, fixing, more)
    local win, sheet = PRINT.window, PRINT.paper
    local sx, sy = pw / (win[3] - win[1]), ph / (win[4] - win[2])
    angle = angle or 0
    local c, s = math.cos(angle), math.sin(angle)
    -- (what is drawn, as upright boxes about the paper's centre, y down; their union is the room)
    local minx, miny, maxx, maxy
    local function drawn(cx, cy, w, h)
        minx, maxx = math.min(minx or cx, cx - w / 2), math.max(maxx or cx, cx + w / 2)
        miny, maxy = math.min(miny or cy, cy - h / 2), math.max(maxy or cy, cy + h / 2)
    end
    local bw, bh, coords = A.PhotoCoords(PRINT.w * sx, PRINT.h * sy, angle)
    paper:SetTexture(PRINT_PATH)
    paper:SetTexCoord(unpack(coords))
    paper:SetSize(bw, bh)
    local tw, th = A.PhotoCoords((sheet[3] - sheet[1]) * sx, (sheet[4] - sheet[2]) * sy, angle)
    drawn(0, PRINT.shadow * sy / 2, tw, th + PRINT.shadow * sy)
    local qw, qh, pc = A.PhotoCoords(pw, ph, angle, u, v)
    picture:SetTexture(path, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    picture:SetTexCoord(unpack(pc))
    picture:SetSize(qw, qh)
    picture:ClearAllPoints(); picture:SetPoint("CENTER", paper, "CENTER")
    -- The pieces: each a cell of the sheet, turned with the print (tape a little more, its
    -- own way), its quad just the piece's own turned box so it never shows a neighbour; placed
    -- where its spot on the unturned print lands once turned.
    local hw, hh = (sheet[3] - sheet[1]) * sx / 2, (sheet[4] - sheet[2]) * sy / 2
    local pieces = 0
    local function piece(cell, px, py, own, drawnW, drawnH)
        pieces = pieces + 1
        local tex = more("mount" .. pieces)
        local a = angle + (own or 0)
        local ew, eh = A.PhotoCoords(drawnW * sx, drawnH * sx, a)
        local w, h, cc = A.PhotoCoords(cell.w * sx, cell.h * sx, a, 1, 1, ew + 2 * sx, eh + 2 * sx)
        for i = 1, 8, 2 do cc[i] = (cell.x + cc[i] * cell.w) / MOUNTS.w; cc[i + 1] = (cell.y + cc[i + 1] * cell.h) / MOUNTS.h end
        tex:SetTexture(MOUNTS_PATH)
        tex:SetTexCoord(unpack(cc))
        tex:SetSize(w, h)
        local dx, dy = px * c - py * s, px * s + py * c
        tex:ClearAllPoints(); tex:SetPoint("CENTER", paper, "CENTER", dx, -dy)
        drawn(dx, dy, ew, eh)
    end
    if fixing and more and fixing.kind == "corners" then
        local k, inset = MOUNTS.corner, MOUNTS.corner.inset * sx
        local row = fixing.dark and k.cell or 0
        local spots = {{-hw + inset, -hh + inset}, {hw - inset, -hh + inset}}
        if fixing.four then spots[3], spots[4] = {-hw + inset, hh - inset}, {hw - inset, hh - inset} end
        for i, spot in ipairs(spots) do
            piece({x = (i - 1) * k.cell, y = row, w = k.cell, h = k.cell}, spot[1], spot[2], 0, k.leg, k.leg)
        end
    elseif fixing and more and fixing.kind == "tape" then
        local tilt = fixing.tilt or 0
        local function strip(variant, px, own)
            local cell = MOUNTS.tape[variant] or MOUNTS.tape[1]
            piece(cell, px, -hh, own, cell.length, cell.height)
        end
        if fixing.pair then
            strip(fixing.variant, -hw * 0.55, tilt); strip(fixing.variant == 1 and 2 or 1, hw * 0.55, -tilt * 0.6)
        else
            strip(fixing.variant, 0, tilt)
        end
    end
    local mx, my = (minx + maxx) / 2, (miny + maxy) / 2
    return math.ceil(maxx - minx), math.ceil(maxy - miny), -mx, my
end
-- The print's paper and shadow round a picture of this size, unturned (width, height).
function A.PhotoRoom(pw, ph)
    local win, sheet = PRINT.window, PRINT.paper
    local sx, sy = pw / (win[3] - win[1]), ph / (win[4] - win[2])
    return (sheet[3] - sheet[1]) * sx, (sheet[4] - sheet[2] + PRINT.shadow) * sy
end

-- The card -------------------------------------------------------------------------------
local card
local function Text(parent, font, color, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetTextColor(color[1], color[2], color[3]); fs:SetJustifyH(justify or "CENTER")
    if fs.SetShadowOffset then fs:SetShadowOffset(0, 0) end
    return fs
end
local function Make()
    if card then return end
    card = CreateFrame("Button", "CompanionJournalDeathCard", UIParent)
    card:SetFrameStrata("FULLSCREEN_DIALOG"); card:SetToplevel(true); card:EnableMouse(true)
    if UISpecialFrames then table.insert(UISpecialFrames, "CompanionJournalDeathCard") end
    card:SetScript("OnClick", function(self) self:Hide() end)
    card:Hide()
    card.title = Text(card, "GameFontNormalLarge", RED)
    if A.BookTitleFont and A.BookTitleFont(20) then card.title:SetFontObject(A.BookTitleFont(20)) end
    card.sub = Text(card, "GameFontNormalSmall", SOFT)
    -- (the picture as a print: its paper and shadow below, the picture centred on it)
    card.frame = card:CreateTexture(nil, "ARTWORK", nil, 1)
    card.picture = card:CreateTexture(nil, "ARTWORK", nil, 2)
    card.mounts = {} -- (the corners or tape that hold the print, made as needed)
    card.none = Text(card, "GameFontNormalSmall", SOFT)
    card.close = CreateFrame("Button", nil, card)
    card.close:SetSize(20, 20)
    card.close.label = Text(card.close, "GameFontNormalSmall", INK)
    card.close.label:SetPoint("CENTER"); card.close.label:SetText("\195\151")
    card.close:SetScript("OnClick", function() card:Hide() end)
end
-- Open a death's card: `death` is a journal line (or a map mark with its time), `owner`
-- the frame it opens over (the book or the map). With a picture it is as large as the
-- Atlas map, the whole screenshot as a print laid on the paper (2026-11-22, the print
-- 2026-11-29); without, a small card.
function A.OpenDeathCard(death, owner)
    if not death then return end
    local entry = CARDS[death.k] and death or (death.t and A.DeathEntry(death.t)) or death
    Make()
    card:SetParent(owner or UIParent)
    card:SetFrameStrata("FULLSCREEN_DIALOG")
    card:ClearAllPoints(); card:SetPoint("CENTER", owner or UIParent, "CENTER", 0, -8)
    -- (the cause, in the book's words: "Fell to a vampiric duskbat")
    local killer = entry.d
    local Model = A.RoadModel
    local cause = entry.k == "mylevel" and ("Level " .. tostring(entry.d))
        or entry.k == "campfire" and "A campfire"
        or entry.k == "first" and (Model and Model.FirstWords and Model.FirstWords(entry) or "A first")
        or entry.k == "explore" and (entry.d and ("Found " .. tostring(entry.d)) or "A new place")
        or killer and ("Fell to " .. (entry.a and "a " or "") .. killer)
        or (entry.env == "FALLING" and "Fell from a height") or (entry.env == "DROWNING" and "Drowned")
        or (entry.env == "FIRE" or entry.env == "LAVA") and "Burned" or (death.text) or "Fell"
    card.title:SetText(cause)
    local when = entry.t and date and date("%H:%M", entry.t) or ""
    local where = entry.sz and entry.z and entry.sz ~= entry.z and (entry.sz .. ", " .. entry.z) or entry.z or ""
    card.sub:SetText(when .. (where ~= "" and ("  \194\183  " .. where) or ""))
    -- The picture: the large copy (its own shape), else the 2:1 thumbnail, else a quiet line.
    local large, u, v = A.ShotLarge(entry.shot)
    local path = large or A.ShotPath(entry.shot)
    local width, height = 440, 150
    if path and A.MapSheetSize then width, height = A.MapSheetSize() end
    local paper = A.LorePapers and A.LorePapers[PAPER]
    local side, top, bottom = 40, 30, 22
    if paper and A.PaperRoom then local _; _, side, top, bottom = A.PaperRoom(paper, width) end
    side, top, bottom = math.max(side, 36), math.max(top, 28), math.max(bottom, 18)
    card:SetSize(width, height)
    if paper and A.LayPaperOn then A.LayPaperOn(card, paper, width, height) end
    card.title:ClearAllPoints(); card.title:SetPoint("TOP", 0, -top + 4); card.title:SetWidth(width - 2 * side - 40)
    card.sub:ClearAllPoints(); card.sub:SetPoint("TOP", card.title, "BOTTOM", 0, -4)
    card.picture:SetShown(path ~= nil); card.frame:SetShown(path ~= nil)
    for _, mount in pairs(card.mounts) do mount:Hide() end
    if path then
        local aspect = large and (u * 2048) / (v * 1024) or 2
        local room = height - top - bottom - 54
        -- (the print's paper and shadow take room round the picture: as large as fits)
        local sheetW, sheetH = A.PhotoRoom(aspect, 1)
        local pw = math.min((width - 2 * side) / sheetW * aspect, room / sheetH * aspect)
        local ph = pw / aspect
        -- (the card's print lies straight, held as it is in the chapter: it is looked at, not glued in)
        local function Mount(key)
            local tex = card.mounts[key]
            if not tex then tex = card:CreateTexture(nil, "ARTWORK", nil, 3); card.mounts[key] = tex end
            tex:Show()
            return tex
        end
        local _, bh, dx, dy = A.LayPhoto(card.frame, card.picture, path, pw, ph, 0, large and u or 1, large and v or 1, A.PhotoFixing(entry.t), Mount)
        -- (LayPhoto sized the textures; the paper's centre sits at its offset in the print's box)
        card.frame:ClearAllPoints(); card.frame:SetPoint("CENTER", card.sub, "BOTTOM", dx, -8 - bh / 2 + dy)
    end
    card.none:ClearAllPoints(); card.none:SetPoint("TOP", card.sub, "BOTTOM", 0, -16)
    card.none:SetShown(path == nil)
    card.none:SetText(entry.shot and "The picture shows after a restart" or "No picture")
    card.close:ClearAllPoints(); card.close:SetPoint("TOPRIGHT", -side + 14, -top + 6)
    card:Show(); card:Raise()
end

-- Links in a chapter: each death of the day (yours, with a known killer) makes the first
-- unlinked mention of its killer a link to its card, in order; each level with a picture,
-- the first "level N". Text already in a link or in a name's markup is left alone.
-- (1.54.0: where each mark starts in the text, found once per death instead of searching all
-- the text before every match again; a chapter took up to 150 ms)
local function Starts(text, mark)
    local list, at = {}, text:find(mark, 1, true)
    while at do list[#list + 1] = at; at = text:find(mark, at + 1, true) end
    return list
end
-- (the last start of a mark that ends before `limit`, or 0)
local function LastBefore(list, size, limit)
    local best = 0
    for _, at in ipairs(list) do
        if at + size - 1 < limit then best = at else break end
    end
    return best
end
local linkCache, linkCacheSize = {}, 0
function A.DeathLinks(text, day)
    if type(text) ~= "string" or not day or not Helper() then return text end
    local deaths = {}
    for _, scene in ipairs(day.scenes or {}) do
        for _, e in ipairs(scene.entries or {}) do
            if e.k == "death" and (e.w == nil or e.w == "you") and type(e.d) == "string" and e.d ~= "" and e.t then
                deaths[#deaths + 1] = {t = e.t, name = e.d:lower()}
            elseif e.k == "mylevel" and e.shot and e.d and e.t then
                -- (the book says "level 42" or "level forty-two": either is the level's mention)
                local spelled = A.JournalWords and tonumber(e.d) and A.JournalWords(tonumber(e.d))
                deaths[#deaths + 1] = {t = e.t, name = "level " .. tostring(e.d), whole = true,
                    alt = spelled and spelled ~= tostring(e.d) and ("level " .. spelled) or nil}
            end
        end
    end
    if #deaths == 0 then return text end
    table.sort(deaths, function(a, b) return a.t < b.t end)
    -- (the same text and the same deaths give the same links: kept, for redraws)
    local sig = {}
    for i, e in ipairs(deaths) do sig[i] = e.t .. "=" .. e.name end
    local cacheKey = table.concat(sig, "\1") .. "\2" .. text
    if linkCache[cacheKey] then return linkCache[cacheKey] end
    local from = 1
    for _, e in ipairs(deaths) do
        local lower, name = text:lower(), e.name
        local at = lower:find(name, from, true)
        if not at and e.alt then name = e.alt; at = lower:find(name, from, true) end
        local opens, shuts, hopens, hshuts, rshuts
        while at do
            -- (not inside {n:...} markup or an existing |H...|h link)
            if not opens then
                opens, shuts, hopens = Starts(text, "{"), Starts(text, "}"), Starts(text, "|H")
                hshuts, rshuts = Starts(text, "|h|r|h"), Starts(text, "|r|h")
            end
            local open = LastBefore(opens, 1, at)
            local shut = LastBefore(shuts, 1, at)
            local hopen = LastBefore(hopens, 2, at)
            local hshut = LastBefore(hshuts, 6, at)
            if hshut == 0 then hshut = LastBefore(rshuts, 4, at) end
            -- ("level 2" is not the start of "level 21")
            -- ("level 2" is not "level 21"; "level forty" is not "level forty-two")
            local whole = not e.whole or not lower:sub(at + #name, at + #name):match("[%d%-]")
            if whole and open <= shut and hopen <= hshut then break end
            at = lower:find(name, at + 1, true)
        end
        if at then
            local stop = at + #name - 1
            local link = "|Hcjdeath:" .. e.t .. "|h|cff7d1c0a" .. text:sub(at, stop) .. "|r|h"
            text = text:sub(1, at - 1) .. link .. text:sub(stop + 1)
            from = at + #link
        end
    end
    if linkCacheSize >= 200 then linkCache, linkCacheSize = {}, 0 end
    linkCache[cacheKey], linkCacheSize = text, linkCacheSize + 1
    return text
end
