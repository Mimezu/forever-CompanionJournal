local _, A = ...
-- The Road's map (docs/HERO-PATH.md): a folded map sheet laid over the book, showing a
-- day (from the map mark on a chapter) or the whole adventure (the Atlas bookmark).
--   Story view: the road smoothed, ink washes where you stayed, the chapter's moments.
--   Hero path: the true line, every step.
-- Tabs: the day's zones in the order you saw them, their continents, the world.
-- Replay: your class crest walks the road again, the ink follows it, the moments appear as
-- they are passed, with quiet sounds (a nib on paper while it draws, a sound for each kind of
-- moment: see Sounds below); three speeds and a time slider.
-- All drawing is our own frames over the game's map art: Blizzard's map is never touched.

local Model = A.RoadModel
local Map = {}
A.RoadMap = Map
A.defaults.roadSounds = true

local INK = {0.24, 0.13, 0.05}
local SOFT = {0.36, 0.22, 0.08}
local RED = {0.55, 0.08, 0.04}
local PAPER_INK = {0.91, 0.84, 0.69} -- (the paper, for the hollow of a ring)
-- Travel the road cannot walk, each in its own ink: flights and voyages a blue-black sea ink,
-- a hearthstone a soft arcane violet. Walking stays brown.
local TRAVEL_INK = {flight = {0.18, 0.30, 0.46}, voyage = {0.18, 0.30, 0.46}, hearth = {0.45, 0.25, 0.58}}
local WORLD = 947
local PAPER = "paper3" -- (the folded cream: a map is a sheet folded in four)
local B = "Interface\\Icons\\"
local ICONS = {campfire = B .. "Spell_Fire_Fire", inn = B .. "Spell_Nature_Sleep", dungeon = B .. "INV_Misc_Key_03",
    hearth = B .. "INV_Misc_Rune_01", voyage = B .. "INV_Misc_Spyglass_02", rez = B .. "Spell_Holy_Resurrection"}
local HERO_LIMIT, STORY_LIMIT = 900, 500 -- segments a view draws at most (thinned to fit)

local function Public(value) return not issecretvalue or not issecretvalue(value) end
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok or not Public(a) then return nil end
    return a, b, c
end
local function Clock(t) return date and date("%H:%M", t) or "" end

local sheet
local state = {mode = "story", speed = 1}

-- Sounds -------------------------------------------------------------------------------
-- Quiet and real, on the SFX channel. Our own takes in Media\Sounds (made for the book, see
-- StorageInvestigation\cj-overnight-20261129\atlas\make_sounds.py): a nib on paper while the
-- road draws, the nib set down for a dot, a heavy book laid down for a death, a small far
-- bell for a level, a fire, air through a new place, stone for a dungeon, wood for an inn, a
-- draught for a hearthstone, water on a hull for a voyage, a breath for a raise, a sheet
-- smoothed flat when the replay starts and the pen laid down when it ends; the game's own
-- page turn for a new zone. Off with "Sounds when a road replays" (Settings > Recording).
-- A take that is missing plays nothing; a SOUNDKIT name this client lacks is skipped.
local MEDIA = "Interface\\AddOns\\CompanionJournal\\Media\\Sounds\\"
local SOUNDS = { -- kit: the game's own, tried first; takes: our files, one of them at random
    page = {kit = "IG_ABILITY_PAGE_TURN", takes = {"sheet"}},
    play = {takes = {"sheet"}}, laid = {takes = {"laid"}},
    death = {takes = {"death"}}, level = {takes = {"level"}}, dungeon = {takes = {"dungeon"}},
    campfire = {takes = {"campfire"}}, first = {takes = {"first"}}, inn = {takes = {"inn"}},
    hearth = {takes = {"hearth"}}, voyage = {takes = {"voyage"}}, rez = {takes = {"rez"}},
    mark = {takes = {"dot1", "dot2", "dot3"}},
}
local function SoundsOn() return not (A.db and A.db.roadSounds == false) end
-- Plays one of our takes; its handle (for StopSound) or nil when it did not play.
local function PlayTake(name)
    if not PlaySoundFile then return nil end
    local ok, will, handle = pcall(PlaySoundFile, MEDIA .. name .. ".ogg", "SFX")
    if ok and will then return handle or true end
    return nil
end
local function Sound(kind)
    local sound = SOUNDS[kind]
    if not sound or not SoundsOn() then return end
    if sound.kit and PlaySound and SOUNDKIT and SOUNDKIT[sound.kit] then
        local ok, will = pcall(PlaySound, SOUNDKIT[sound.kit], "SFX")
        if ok and will ~= false then return end
    end
    if sound.takes then PlayTake(sound.takes[math.random(#sound.takes)]) end
end
-- The pen. While the replay lays ink, strokes of a nib on paper follow it: one take after
-- another with a small lift between, lifted the moment the ink stops (a pause, a flight, the
-- end). Long takes at x1, short ones at x16, so the strokes keep the drawing's pace. A dotted
-- line (a flight, a bridge) is the nib set down, dot by dot. A death stills the hand a moment.
local STROKES = { -- file, pool, seconds the nib is on the paper
    {"stroke1", "short", 0.17}, {"stroke2", "short", 0.21}, {"stroke3", "short", 0.26}, {"stroke4", "short", 0.30},
    {"stroke5", "mid", 0.42}, {"stroke6", "mid", 0.50}, {"stroke7", "mid", 0.58},
    {"stroke8", "long", 0.78}, {"stroke9", "long", 0.92}, {"stroke10", "long", 1.06},
}
local pen = {}
local function Now() return GetTime and GetTime() or 0 end
local function PenLift()
    -- (a take still sounding is faded out in a breath; one that has ended is left alone)
    if pen.handle and pen.till and Now() < pen.till - 0.04 and StopSound and type(pen.handle) == "number" then
        pcall(StopSound, pen.handle, 60)
    end
    pen.handle, pen.till, pen.inkAt = nil, nil, nil
end
local function PenStill(seconds) PenLift(); pen.restTill = Now() + seconds end
-- ink: "line", "dot" or nil, what the replay laid this frame.
local function Pen(ink)
    local now = Now()
    if not SoundsOn() then PenLift(); return end
    if ink == "dot" and (not pen.dotAt or now - pen.dotAt > 0.11) then pen.dotAt = now; Sound("mark") end
    if ink == "line" then pen.inkAt = now end
    if not pen.inkAt or now - pen.inkAt > 0.2 then PenLift(); return end
    if (pen.till and now < pen.till) or (pen.restTill and now < pen.restTill) then return end
    local pool = (state.speed or 1) >= 16 and "short" or (state.speed or 1) >= 4 and "mid" or "long"
    local takes = {}
    for _, take in ipairs(STROKES) do if take[2] == pool then takes[#takes + 1] = take end end
    local take = takes[math.random(#takes)]
    pen.handle = PlayTake(take[1])
    pen.till = now + take[3]
    pen.restTill = pen.till + 0.03 + math.random() * 0.10
end

-- Small helpers ----------------------------------------------------------------------
local function InkButton(parent, text, width, onClick)
    local button = CreateFrame("Button", nil, parent)
    button.label = button:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    button.label:SetPoint("CENTER"); button.label:SetText(text)
    button.ink = true
    button:SetSize(width, 20)
    button:SetScript("OnClick", onClick)
    if A.StyleBookControl then A.StyleBookControl(button, false) end
    return button
end
local function Chosen(button, chosen) if A.StyleBookControl then A.StyleBookControl(button, chosen) end end

-- Douglas-Peucker: the fewest points within tol of the line (points {x, y, t}).
local function Simplify(pts, tol)
    if #pts < 3 then return pts end
    local keep = {[1] = true, [#pts] = true}
    local stack = {{1, #pts}}
    while #stack > 0 do
        local span = table.remove(stack)
        local a, b = pts[span[1]], pts[span[2]]
        local dx, dy = b.x - a.x, b.y - a.y
        local len2 = dx * dx + dy * dy
        local far, at = 0, nil
        for i = span[1] + 1, span[2] - 1 do
            local p = pts[i]
            -- (to the segment, not the line through it: an out-and-back trip's turn lies on
            -- that line, and would be dropped as if it were on the way)
            local u = len2 > 0 and math.max(0, math.min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / len2)) or 0
            local d = math.sqrt((p.x - a.x - u * dx) ^ 2 + (p.y - a.y - u * dy) ^ 2)
            if d > far then far, at = d, i end
        end
        if at and far > tol then
            keep[at] = true
            stack[#stack + 1] = {span[1], at}; stack[#stack + 1] = {at, span[2]}
        end
    end
    local out = {}
    for i = 1, #pts do if keep[i] then out[#out + 1] = pts[i] end end
    return out
end
-- Long stretches cut into short ones (at most step apart), so smoothing rounds a turn by a
-- few pixels and never shortens the road (a hairpin between two long stretches once lost a
-- quarter of them to Chaikin's corner cuts).
local function Densify(pts, step)
    if #pts < 2 or not step or step <= 0 then return pts end
    local out = {pts[1]}
    for i = 2, #pts do
        local a, b = pts[i - 1], pts[i]
        local len = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        local n = math.floor(len / step)
        for k = 1, n do
            local u = k / (n + 1)
            out[#out + 1] = {x = a.x + (b.x - a.x) * u, y = a.y + (b.y - a.y) * u, t = a.t + (b.t - a.t) * u}
        end
        out[#out + 1] = b
    end
    return out
end
-- Chaikin: corners cut twice, a hand-drawn road.
local function Smooth(pts)
    for _ = 1, 2 do
        if #pts < 3 then return pts end
        local out = {pts[1]}
        for i = 1, #pts - 1 do
            local a, b = pts[i], pts[i + 1]
            out[#out + 1] = {x = a.x * 0.75 + b.x * 0.25, y = a.y * 0.75 + b.y * 0.25, t = a.t + (b.t - a.t) * 0.25}
            out[#out + 1] = {x = a.x * 0.25 + b.x * 0.75, y = a.y * 0.25 + b.y * 0.75, t = a.t + (b.t - a.t) * 0.75}
        end
        out[#out + 1] = pts[#pts]
        pts = out
    end
    return pts
end
-- Fewer points: one every step (in map units), the first and last kept.
local function Thin(pts, step)
    if #pts < 3 then return pts end
    local out, last = {pts[1]}, pts[1]
    for i = 2, #pts - 1 do
        local p = pts[i]
        if (p.x - last.x) ^ 2 + (p.y - last.y) ^ 2 >= step * step then out[#out + 1] = p; last = p end
    end
    out[#out + 1] = pts[#pts]
    return out
end
Map.Simplify, Map.Smooth, Map.Thin, Map.Densify = Simplify, Smooth, Thin, Densify

-- The map art ------------------------------------------------------------------------
-- The zone's tiles and the parts you have explored, tinted to the paper's inks.
local function ArtSize(map)
    local layers = Ask(C_Map.GetMapArtLayers, map)
    local layer = type(layers) == "table" and layers[1]
    if not layer then return nil end
    return layer.layerWidth, layer.layerHeight, layer.tileWidth or 256, layer.tileHeight or 256
end
-- One explored area cut into its pieces, as Blizzard's MapExplorationPinMixin:RefreshOverlays
-- cuts it: a grid of the layer's tile size (tw by th) from the area's offset, its files row
-- by row; the last row and column only as big as the area needs, cut from the smallest
-- power-of-two file from 16 up that holds them. A piece: file, x, y (layer pixels from the
-- top left), w, h, and the share of its file used (u, v). Nil for an area the world map
-- draws only under the mouse, or one without size or files.
local function FileSize(pixels) local size = 16; while size < pixels do size = size * 2 end; return size end
local function AreaPieces(o, tw, th)
    local aw, ah = o.textureWidth, o.textureHeight
    if o.isShownByMouseOver or type(o.fileDataIDs) ~= "table" or not aw or aw <= 0 or not ah or ah <= 0 then return nil end
    local pieces = {}
    local wide, tall = math.ceil(aw / tw), math.ceil(ah / th)
    for r = 1, tall do
        local ch = r < tall and th or ah - (tall - 1) * th
        local fh = r < tall and th or FileSize(ch)
        for c = 1, wide do
            local file = o.fileDataIDs[(r - 1) * wide + c]
            if file then
                local cw = c < wide and tw or aw - (wide - 1) * tw
                local fw = c < wide and tw or FileSize(cw)
                pieces[#pieces + 1] = {file = file, x = (o.offsetX or 0) + tw * (c - 1), y = (o.offsetY or 0) + th * (r - 1),
                    w = cw, h = ch, u = cw / fw, v = ch / fh}
            end
        end
    end
    return pieces
end
Map.AreaPieces = AreaPieces
local function DrawArt(art, map)
    art.tiles = art.tiles or {}
    local used = 0
    -- (the base on BACKGROUND, the explored areas on ARTWORK over it, as on the world map:
    -- on one shared layer the order is undefined, and the base's plain parchment tiles were
    -- drawn over most areas, 2026-11-19 Hillsbrad bug. The pool is shared, so every tile is
    -- given its layer each time it is taken.)
    local function Tile(layer)
        used = used + 1
        local tile = art.tiles[used]
        if not tile then tile = art:CreateTexture(nil, layer); art.tiles[used] = tile end
        tile:SetDrawLayer(layer, 0)
        tile:ClearAllPoints(); tile:SetTexCoord(0, 1, 0, 1); tile:Show()
        tile:SetVertexColor(1, 0.93, 0.80); tile:SetAlpha(0.88)
        if tile.SetDesaturation then tile:SetDesaturation(0.35) end
        return tile
    end
    local w, h, tw, th = ArtSize(map)
    if not w then for _, tile in ipairs(art.tiles) do tile:Hide() end; return nil end
    local files = Ask(C_Map.GetMapArtLayerTextures, map, 1)
    local cols = math.max(1, math.ceil(w / tw))
    for i, file in ipairs(type(files) == "table" and files or {}) do
        local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
        local tile = Tile("BACKGROUND")
        tile:SetTexture(file); tile:SetSize(tw, th); tile:SetPoint("TOPLEFT", art, "TOPLEFT", col * tw, -row * th)
    end
    -- The explored areas, the same ones the player's world map shows: a classic zone's base is
    -- only its frame, the inside plain parchment, and every coloured part is an explored area.
    local overlays = C_MapExplorationInfo and Ask(C_MapExplorationInfo.GetExploredMapTextures, map)
    for _, o in ipairs(type(overlays) == "table" and overlays or {}) do
        for _, p in ipairs(AreaPieces(o, tw, th) or {}) do
            local tile = Tile("ARTWORK")
            tile:SetTexture(p.file); tile:SetSize(p.w, p.h); tile:SetTexCoord(0, p.u, 0, p.v)
            tile:SetPoint("TOPLEFT", art, "TOPLEFT", p.x, -p.y)
        end
    end
    for i = used + 1, #art.tiles do art.tiles[i]:Hide() end
    return w, h
end

-- Ink --------------------------------------------------------------------------------
-- (pools of lines, washes and crests, kept in their own table on the ink frame)
local function Pools(ink) ink.cjPools = rawget(ink, "cjPools") or {}; return ink.cjPools end
local function Pool(ink, key, make)
    local pools = Pools(ink)
    pools[key] = pools[key] or {}
    pools[key].used = 0
    pools[key].make = make or pools[key].make
end
local function Take(ink, key)
    local pool = Pools(ink)[key]
    pool.used = pool.used + 1
    local item = pool[pool.used]
    if not item then item = pool.make(); pool[pool.used] = item end
    item:Show()
    return item
end
local function Finish(ink, key)
    local pool = Pools(ink)[key]
    for i = pool.used + 1, #pool do pool[i]:Hide() end
end
local function Line(ink, x1, y1, x2, y2, thick, color, alpha)
    local line = Take(ink, "lines")
    line:SetColorTexture(color[1], color[2], color[3], alpha or 0.9)
    line:SetThickness(thick)
    line:SetStartPoint("TOPLEFT", ink, x1, -y1); line:SetEndPoint("TOPLEFT", ink, x2, -y2)
    return line
end
local function Blob(ink, x, y, size, alpha, color)
    local blob = Take(ink, "blobs")
    color = color or INK
    blob:SetVertexColor(color[1], color[2], color[3], alpha)
    blob:ClearAllPoints(); blob:SetPoint("CENTER", ink, "TOPLEFT", x, -y); blob:SetSize(size, size)
    return blob
end

-- Drawing a view -----------------------------------------------------------------------
-- view: a map id; the model's pieces, stays and marks put on it.
local function Place(map, view, x, y)
    local fn = Model.Transform(map, view)
    if not fn then return nil end
    local vx, vy = fn(x, y)
    if not vx or vx < -0.02 or vx > 1.02 or vy < -0.02 or vy > 1.02 then return nil end
    return vx, vy
end

local function DrawView()
    local s = sheet
    local view = state.view
    local art, ink = s.art, s.ink
    local w, h = DrawArt(art, view)
    s.empty:SetShown(w == nil)
    if not w then w, h = 1002, 668 end
    -- (the area's size as laid out, not as the frame reports it before it is drawn)
    local areaW, areaH = state.areaW or s.area:GetWidth(), state.areaH or s.area:GetHeight()
    local base = math.max(0.05, math.min(areaW / w, areaH / h))
    local scale = base * (state.zoom or 1)
    art:SetSize(w, h); art:SetScale(math.max(0.05, scale))
    ink:SetAllPoints(art)
    state.w, state.h, state.scale, state.base = w, h, scale, base
    Map.Pan(state.panX or 0, state.panY or 0)
    local px = 1 / scale -- (one screen pixel in map units)
    for _, key in ipairs({"lines", "blobs", "marks"}) do Pool(ink, key) end
    state.drawn, state.drawnMarks, state.hover, state.curves = {}, {}, {}, {}
    local story = state.mode == "story"
    local models = state.atlas and state.atlasModels or {state.model}
    -- The road, piece by piece.
    --   Story: the day as you would draw it from memory. Smoothed, and a pass over ground
    --   already inked is not drawn again, so six trips along one track are one road.
    --   Hero path: every step of every pass, the day's early hours fainter than its last.
    local CELL = 7 * px
    local roadInk = {}
    local function Key(x, y) return math.floor(x / CELL) .. ":" .. math.floor(y / CELL) end
    local function Near(hash, x, y)
        local cx, cy = math.floor(x / CELL), math.floor(y / CELL)
        for i = -1, 1 do
            for j = -1, 1 do
                for _, q in ipairs(hash[(cx + i) .. ":" .. (cy + j)] or {}) do
                    if (q[1] - x) ^ 2 + (q[2] - y) ^ 2 <= CELL * CELL then return true end
                end
            end
        end
        return false
    end
    local function Covered(hash, a, b)
        return Near(hash, a.x, a.y) and Near(hash, (a.x + b.x) / 2, (a.y + b.y) / 2) and Near(hash, b.x, b.y)
    end
    local function Commit(hash, a, b)
        for _, q in ipairs({{a.x, a.y}, {(a.x + b.x) / 2, (a.y + b.y) / 2}, {b.x, b.y}}) do
            local key = Key(q[1], q[2])
            hash[key] = hash[key] or {}
            table.insert(hash[key], q)
        end
    end
    -- (ink counts as already drawn only once the pen is a few cells past it: the road's own
    -- last strokes must not hide its next ones)
    local pending = {}
    local function Mark(hash, a, b)
        pending[hash] = pending[hash] or {}
        local list = pending[hash]
        list[#list + 1] = {a, b}
        while #list > 0 do
            local first = list[1]
            if (first[2].x - b.x) ^ 2 + (first[2].y - b.y) ^ 2 < (3 * CELL) ^ 2 then break end
            Commit(hash, first[1], first[2]); table.remove(list, 1)
        end
    end
    local function Settle()
        for hash, list in pairs(pending) do for _, seg in ipairs(list) do Commit(hash, seg[1], seg[2]) end end
        pending = {}
    end
    local merge = story and not state.atlas
    for mi, model in ipairs(models) do
        local age = state.atlas and (0.30 + 0.62 * mi / #models) or 1
        local t0, t1 = model.t0 or 0, model.t1 or 1
        for _, piece in ipairs(model.pieces) do
            if piece.points then
                local pts = {}
                for _, p in ipairs(piece.points) do
                    local vx, vy = Place(piece.map, view, p.x, p.y)
                    if vx then pts[#pts + 1] = {x = vx * w, y = vy * h, t = p.t} end
                end
                if state.atlas then pts = Smooth(Densify(Simplify(pts, 3 * px), 40 * px))
                elseif story then pts = Smooth(Densify(Simplify(pts, 2.2 * px), 30 * px))
                else pts = Thin(pts, 1.6 * px) end
                -- (a very long day stays light to draw: fewer points until it fits)
                local limit, step = story and STORY_LIMIT or HERO_LIMIT, 3 * px
                while #pts > limit do pts = Thin(pts, step); step = step * 2 end
                local ghost = piece.kind == "ghost"
                local thick = (story and 2.4 or 1.4) * px
                for k = 2, #pts do
                    local a, b = pts[k - 1], pts[k]
                    local with = not state.atlas and Model.WithAt(model, b.t)
                    local item = {t = b.t, x = b.x, y = b.y, map = piece.map, day = model.day, with = with and with.name}
                    if not ghost or k % 2 == 0 then
                        if not (merge and not ghost and Covered(roadInk, a, b)) then
                            local alpha = ghost and 0.45 or 0.88
                            if not story and not state.atlas then
                                -- (Hero path: the hour shows in the ink, the evening's start palest)
                                alpha = alpha * (0.40 + 0.60 * math.max(0, math.min(1, (b.t - t0) / math.max(1, t1 - t0))))
                            end
                            item.line = Line(ink, a.x, a.y, b.x, b.y, thick, INK, alpha * age)
                            if merge and not ghost then Mark(roadInk, a, b) end
                        end
                    end
                    if item.line then state.drawn[#state.drawn + 1] = item end
                end
                Settle()
            elseif piece.from then
                -- A flight or a voyage: a dotted line (an arc for a wyvern, a gentler one at
                -- sea), with a small ring where it began and where it ended.
                local ax, ay = Place(piece.from.map, view, piece.from.x, piece.from.y)
                local bx, by = Place(piece.to.map, view, piece.to.x, piece.to.y)
                if ax and bx then
                    ax, ay, bx, by = ax * w, ay * h, bx * w, by * h
                    local bow = piece.kind == "flight" and 0.15 or piece.kind == "hearth" and 0.22 or 0.08
                    local color = TRAVEL_INK[piece.kind] or INK
                    local mx, my = (ax + bx) / 2 - (by - ay) * bow, (ay + by) / 2 + (bx - ax) * bow
                    state.curves[#state.curves + 1] = {t0 = piece.from.t, t1 = piece.to.t, ax = ax, ay = ay, mx = mx, my = my, bx = bx, by = by}
                    local length = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
                    local dots = math.max(3, math.min(80, math.floor(length / (7 * px))))
                    for k = 1, dots - 1 do
                        local u = k / dots
                        local x = (1 - u) ^ 2 * ax + 2 * (1 - u) * u * mx + u ^ 2 * bx
                        local y = (1 - u) ^ 2 * ay + 2 * (1 - u) * u * my + u ^ 2 * by
                        local dot = Blob(ink, x, y, 2.6 * px, 0.8 * age, color)
                        state.drawn[#state.drawn + 1] = {t = piece.from.t + (piece.to.t - piece.from.t) * u, x = x, y = y, blobs = {dot}, day = model.day, travel = piece}
                    end
                    for i, end_ in ipairs({{ax, ay, piece.from.t}, {bx, by, piece.to.t}}) do
                        local ring = {Blob(ink, end_[1], end_[2], 8 * px, 0.9 * age, color), Blob(ink, end_[1], end_[2], 4.4 * px, 1, PAPER_INK)}
                        state.drawn[#state.drawn + 1] = {t = end_[3], x = end_[1], y = end_[2], blobs = ring, day = model.day, travel = piece, landing = i == 2}
                    end
                end
            end
        end
        -- Bridges: where the road broke for a moment (a city's gate, a lift, a loading screen),
        -- a soft dotted curve joins one stretch to the next: within ten minutes, not across a
        -- hearthstone (its own mark) and not where a flight or voyage already draws the way.
        if not state.atlas then
            local roads = {}
            for _, piece in ipairs(model.pieces) do if piece.points and #piece.points > 0 then roads[#roads + 1] = piece end end
            table.sort(roads, function(x, y) return x.points[1].t < y.points[1].t end)
            local jumps = {}
            for _, mark in ipairs(model.marks) do if mark.kind == "hearth" then jumps[#jumps + 1] = mark.t end end
            for _, piece in ipairs(model.pieces) do if piece.from then jumps[#jumps + 1] = piece.from.t end end
            for i = 2, #roads do
                local a, b = roads[i - 1].points[#roads[i - 1].points], roads[i].points[1]
                local jumped = false
                for _, t in ipairs(jumps) do if t >= a.t - 30 and t <= b.t + 30 then jumped = true end end
                if not jumped and b.t - a.t <= 600 then
                    local ax, ay = Place(roads[i - 1].map, view, a.x, a.y)
                    local bx, by = Place(roads[i].map, view, b.x, b.y)
                    if ax and bx then
                        ax, ay, bx, by = ax * w, ay * h, bx * w, by * h
                        local length = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
                        if b.t - a.t <= 15 and length < 0.1 * math.max(w, h) then
                            -- (a step across a zone's border, or the game flipping between two
                            -- maps along it: one road, joined in the road's own ink. 2026-11-18,
                            -- Hillsbrad and Alterac: dozens of flips, each one a hole)
                            local alpha = 0.88
                            if not story then
                                alpha = alpha * (0.40 + 0.60 * math.max(0, math.min(1, (b.t - (model.t0 or 0)) / math.max(1, (model.t1 or 1) - (model.t0 or 0)))))
                            end
                            local line = Line(ink, ax, ay, bx, by, (story and 2.4 or 1.4) * px, INK, alpha)
                            state.drawn[#state.drawn + 1] = {t = b.t, x = bx, y = by, line = line, day = model.day, map = roads[i].map}
                            state.curves[#state.curves + 1] = {t0 = a.t, t1 = b.t, ax = ax, ay = ay, mx = (ax + bx) / 2, my = (ay + by) / 2, bx = bx, by = by}
                        elseif length > 3 * px and length < 0.35 * math.max(w, h) then
                            local mx, my = (ax + bx) / 2 - (by - ay) * 0.12, (ay + by) / 2 + (bx - ax) * 0.12
                            state.curves[#state.curves + 1] = {t0 = a.t, t1 = b.t, ax = ax, ay = ay, mx = mx, my = my, bx = bx, by = by}
                            local dots = math.max(2, math.floor(length / (6 * px)))
                            for k = 1, dots - 1 do
                                local u = k / dots
                                local x = (1 - u) ^ 2 * ax + 2 * (1 - u) * u * mx + u ^ 2 * bx
                                local y = (1 - u) ^ 2 * ay + 2 * (1 - u) * u * my + u ^ 2 * by
                                local dot = Blob(ink, x, y, 2.4 * px, 0.6)
                                state.drawn[#state.drawn + 1] = {t = a.t + (b.t - a.t) * u, x = x, y = y, blobs = {dot}, day = model.day, map = roads[i].map}
                            end
                        end
                    end
                end
            end
        end
        -- Stays: ink washes, darker the longer you stayed (Story view and the Atlas).
        if story or state.atlas or not model.recorded then
            for _, stay in ipairs(model.stays) do
                local vx, vy = Place(stay.map, view, stay.x, stay.y)
                if vx then
                    local minutes = stay.secs / 60
                    local yw = Model.Yards(stay.map)
                    local reach = (stay.yards / yw) * w -- (its spread on this view)
                    local size = math.max((8 + 3 * math.sqrt(minutes)) * px, math.min(reach * 2, 90 * px))
                    if state.atlas or view == WORLD then size = math.max(5 * px, math.min(size, 14 * px)) end
                    local strength = math.min(0.32, 0.10 + minutes / 400)
                    local wash = {Blob(ink, vx * w, vy * h, size, strength * age), Blob(ink, vx * w, vy * h, size * 0.62, strength * 0.8 * age)}
                    state.drawn[#state.drawn + 1] = {t = stay.t, x = vx * w, y = vy * h, blobs = wash, day = model.day, stay = stay}
                end
            end
            -- (a day before the recorder: its zones joined in order by a faint dashed line)
            if not model.recorded then
                local last
                for _, stay in ipairs(model.stays) do
                    local vx, vy = Place(stay.map, view, stay.x, stay.y)
                    if vx then
                        local here = {x = vx * w, y = vy * h}
                        if last then
                            local len = math.sqrt((here.x - last.x) ^ 2 + (here.y - last.y) ^ 2)
                            local dashes = math.max(1, math.floor(len / (10 * px)))
                            for k = 0, dashes - 1, 2 do
                                local u1, u2 = k / dashes, math.min(1, (k + 1) / dashes)
                                local line = Line(ink, last.x + (here.x - last.x) * u1, last.y + (here.y - last.y) * u1,
                                    last.x + (here.x - last.x) * u2, last.y + (here.y - last.y) * u2, 1.2 * px, INK, 0.38 * age)
                                state.drawn[#state.drawn + 1] = {t = stay.t, x = here.x, y = here.y, line = line, day = model.day}
                            end
                        end
                        last = here
                    end
                end
            end
        end
    end
    -- Marks: the moments, as small ink signs and crests.
    if not state.atlas then
        for _, mark in ipairs(state.model.marks) do
            local vx, vy = Place(mark.map, view, mark.x, mark.y)
            if vx then
                local x, y = vx * w, vy * h
                local parts = {}
                if mark.kind == "death" then
                    local r = 5 * px
                    parts[1] = Line(ink, x - r, y - r, x + r, y + r, 2.2 * px, RED, 0.95)
                    parts[2] = Line(ink, x - r, y + r, x + r, y - r, 2.2 * px, RED, 0.95)
                elseif mark.kind == "level" then
                    local r = 4.5 * px
                    parts[1] = Line(ink, x - r, y, x + r, y, 1.8 * px, {0.55, 0.38, 0.10}, 0.95)
                    parts[2] = Line(ink, x, y - r, x, y + r, 1.8 * px, {0.55, 0.38, 0.10}, 0.95)
                elseif mark.kind == "first" then
                    parts[1] = Blob(ink, x, y, 7 * px, 0.9, RED)
                else
                    local crest = Take(ink, "marks")
                    crest:SetScale(1); crest:SetSize(15 * px, 15 * px)
                    crest.icon:SetSize(13 * px, 13 * px)
                    crest.icon:SetTexture(ICONS[mark.kind] or ICONS.hearth)
                    crest:ClearAllPoints(); crest:SetPoint("CENTER", ink, "TOPLEFT", x, -y)
                    parts[1] = crest
                end
                if mark.guess then for _, part in ipairs(parts) do part:SetAlpha(0.5) end end
                state.drawnMarks[#state.drawnMarks + 1] = {t = mark.t, x = x, y = y, parts = parts, mark = mark}
            end
        end
    end
    for _, key in ipairs({"lines", "blobs", "marks"}) do Finish(ink, key) end
    table.sort(state.drawn, function(a, b) return a.t < b.t end)
    state.shownTo = nil
    Map.SetTime(state.time or math.huge, true)
end

-- Where the walker is at a moment, on this view (map units of the art), gliding: on foot,
-- between the two recorded steps around that moment; in the air, at sea, by hearthstone or
-- over a short break, along the same curve the map draws. Nil when the road was not there.
local function Bend(c, u)
    local v = 1 - u
    return v * v * c.ax + 2 * v * u * c.mx + u * u * c.bx, v * v * c.ay + 2 * v * u * c.my + u * u * c.by
end
function Map.WalkerAt(t)
    for _, c in ipairs(state.curves or {}) do
        if t >= c.t0 and t <= c.t1 then return Bend(c, c.t1 > c.t0 and (t - c.t0) / (c.t1 - c.t0) or 1) end
    end
    for _, piece in ipairs(state.model and state.model.pieces or {}) do
        local pts = piece.points
        if pts and #pts > 0 and t >= pts[1].t and t <= pts[#pts].t then
            -- (the two steps around t, found by halves: a long day stays cheap every frame)
            local lo, hi = 1, #pts
            while hi - lo > 1 do
                local mid = math.floor((lo + hi) / 2)
                if pts[mid].t <= t then lo = mid else hi = mid end
            end
            local a, b = pts[lo], pts[hi]
            local u = b.t > a.t and math.max(0, math.min(1, (t - a.t) / (b.t - a.t))) or 0
            local vx, vy = Place(piece.map, state.view, a.x + (b.x - a.x) * u, a.y + (b.y - a.y) * u)
            if vx then return vx * state.w, vy * state.h end
            return nil
        end
    end
    return nil
end

-- Time: what is shown up to a moment (the replay and the slider) ---------------------------
local function Show(item, shown)
    if item.line then item.line:SetShown(shown) end
    for _, part in ipairs(item.blobs or item.parts or {}) do part:SetShown(shown) end
end
-- follow: the map turns to the zone you were in (the replay, the slider, a death's cross);
-- without it a zone tab you chose stays, so you can look around while paused.
function Map.SetTime(t, quiet, follow)
    if not sheet or not state.drawn then return end
    state.time = t
    -- (the drawn list is in time order: only the items between the old and the new moment
    -- change; a replay frame touches a handful, not the whole map)
    local drawn = state.drawn
    local shownTo = state.shownTo
    local ink -- (what this frame laid, for the pen: a road or a wash is a line, the rest dots)
    if not shownTo then
        shownTo = 0
        for i, item in ipairs(drawn) do
            local shown = item.t <= t
            Show(item, shown)
            if shown then shownTo = i end
        end
    else
        while shownTo < #drawn and drawn[shownTo + 1].t <= t do
            shownTo = shownTo + 1
            local item = drawn[shownTo]
            Show(item, true)
            if item.line or item.stay then ink = "line" elseif not ink then ink = "dot" end
        end
        while shownTo > 0 and drawn[shownTo].t > t do Show(drawn[shownTo], false); shownTo = shownTo - 1 end
    end
    state.shownTo = shownTo
    local replaying = not quiet and state.playing
    local heard = 0
    for _, item in ipairs(state.drawnMarks) do
        local shown = item.t <= t
        -- (each moment its own sound, a plain mark the nib set down; three a frame at most)
        if shown and not item.shown and replaying and heard < 3 then
            heard = heard + 1
            local kind = item.mark.kind
            Sound(SOUNDS[kind] and kind or "mark")
            if kind == "death" then PenStill(0.7) end
        end
        -- (only a mark that changes; a new drawing's marks start unset, so the first moment sets all)
        if item.shown ~= shown then item.shown = shown; Show(item, shown) end
    end
    if replaying then Pen(ink) end
    -- The walker: your class crest where you were then, gliding (see Map.WalkerAt).
    local walker = sheet.walker
    local wx, wy, place
    if state.model and not state.atlas and t ~= math.huge then
        wx, wy = Map.WalkerAt(t)
        if not wx then place = Model.PlaceAt(state.model, t) end
    end
    local vx = wx
    walker:SetShown(wx ~= nil)
    if wx then walker:ClearAllPoints(); walker:SetPoint("CENTER", sheet.ink, "TOPLEFT", wx, -wy) end
    -- The slider and the clock.
    local u
    if state.atlas then
        local count = #(state.atlasDays or {})
        u = (t == math.huge or count < 2) and 1 or math.max(0, math.min(1, ((t or 1) - 1) / (count - 1)))
    else
        u = t == math.huge and 1 or Map.ShareAt(t)
    end
    -- (both are touched only when what they show changes: a pixel, a minute)
    local knobX = math.floor(u * sheet.track:GetWidth() + 0.5)
    if knobX ~= sheet.knobX then
        sheet.knobX = knobX
        sheet.knob:ClearAllPoints(); sheet.knob:SetPoint("CENTER", sheet.track, "LEFT", knobX, 0)
    end
    local text
    if state.atlas then
        local day = state.atlasDays and state.atlasDays[math.max(1, math.min(#state.atlasDays, math.floor(u * (#state.atlasDays - 1) + 1.5)))]
        text = t == math.huge and "" or (day or "")
    else
        text = t == math.huge and "" or Clock(t)
    end
    if text ~= sheet.clockText then sheet.clockText = text; sheet.clock:SetText(text) end
    -- On a zone's tab, the map follows the walker into the next zone.
    if place and not vx and (state.playing or follow) and state.zoneView and place.map ~= state.view then
        for _, zone in ipairs(state.model.zones) do
            if zone.map == place.map then if not quiet then Sound("page") end; Map.SetView(place.map); return end
        end
    end
end

-- Replay ------------------------------------------------------------------------------
-- One playhead, state.share (0 at the day's start, 1 at its end), moved by Play, shown by
-- the slider, set by dragging it: the three always agree. The share is of the day's
-- "effort": every step counts, but a pause counts at most WAIT seconds, so a day replays
-- its walking, not its idling. About DAY_SECONDS for a day at x1.
local WAIT, DAY_SECONDS = 20, 60
-- The effort table: {t, w} rising with time, from the day's first moment to its last.
local function Effort()
    local times = {}
    if not state.atlas and state.model then
        for _, piece in ipairs(state.model.pieces) do
            for _, p in ipairs(piece.points or {}) do times[#times + 1] = p.t end
            if piece.from then times[#times + 1] = piece.from.t; times[#times + 1] = piece.to.t end
        end
        for _, mark in ipairs(state.model.marks) do times[#times + 1] = mark.t end
    end
    if state.t0 then times[#times + 1] = state.t0 end
    if state.t1 then times[#times + 1] = state.t1 end
    table.sort(times)
    local list, w = {}, 0
    for i, t in ipairs(times) do
        if i > 1 then w = w + math.min(t - times[i - 1], WAIT) end
        list[#list + 1] = {t = t, w = w}
    end
    -- (nothing to walk: the day's hours, evenly)
    if w <= 0 then list = {{t = state.t0 or 0, w = 0}, {t = state.t1 or state.t0 or 0, w = 1}} end
    state.efforts = list
end
-- The playhead's time, and a time's playhead.
local function TimeAt(share)
    local list = state.efforts
    if not list then return state.t1 or 0 end
    local w = share * list[#list].w
    for i = 2, #list do
        if list[i].w >= w then
            local a, b = list[i - 1], list[i]
            local u = b.w > a.w and (w - a.w) / (b.w - a.w) or 1
            return a.t + (b.t - a.t) * u
        end
    end
    return list[#list].t
end
local function ShareAt(t)
    local list = state.efforts
    if not list or t == math.huge then return 1 end
    if t <= list[1].t then return 0 end
    for i = 2, #list do
        if list[i].t >= t then
            local a, b = list[i - 1], list[i]
            local u = b.t > a.t and (t - a.t) / (b.t - a.t) or 1
            return (a.w + (b.w - a.w) * u) / list[#list].w
        end
    end
    return 1
end
Map.TimeAt, Map.ShareAt = TimeAt, ShareAt

-- Running and stopping: the only two places the replay's clock is started or stopped.
local OnUpdate
local function Stop()
    state.playing = false
    PenLift()
    if sheet then sheet:SetScript("OnUpdate", nil) end
    Map.Controls()
end
local function Run()
    state.playing = true
    sheet:SetScript("OnUpdate", OnUpdate)
    Map.Controls()
end
function OnUpdate(_, elapsed)
    if not state.playing then sheet:SetScript("OnUpdate", nil); return end
    state.share = math.min(1, (state.share or 0) + elapsed * (state.speed or 1) / DAY_SECONDS)
    if state.share >= 1 then
        Stop()
        Map.SetTime(math.huge)
        Sound("laid")
        if state.tour then Map.TourNext() end
        return
    end
    Map.SetTime(TimeAt(state.share))
end
function Map.Play()
    if state.playing then Stop(); return end
    if state.atlas then
        -- (the Atlas plays the whole adventure: every day's replay, one after another)
        if #(state.atlasDays or {}) == 0 then return end
        state.tour = {days = state.atlasDays, index = 1, person = state.atlasPerson}
        Map.TourDay()
        return
    end
    if not state.efforts then Effort() end
    -- (from the start when the whole day is shown or the end was reached; else from here)
    if state.time == math.huge or not state.share or state.share >= 1 then state.share = 0 end
    Sound("play")
    Map.SetTime(TimeAt(state.share), true)
    Run()
end
Map.Stop = Stop

-- The slider: press and drag to move the playhead; it lets go when the button is up,
-- wherever the cursor is (no drag registration: a dragged frame never hears its mouse-up).
-- Playing before, playing after. Silent while you scrub.
local function ScrubTo()
    local track = sheet.track
    local x = GetCursorPosition() / track:GetEffectiveScale()
    local u = math.max(0, math.min(1, (x - (track:GetLeft() or 0)) / math.max(1, track:GetWidth())))
    if state.atlas then
        local count = #(state.atlasDays or {})
        if count == 0 then return end
        local day = state.atlasDays[math.max(1, math.min(count, math.floor(u * (count - 1) + 1.5)))]
        Map.SetTime(u >= 1 and math.huge or state.atlasTimes[day], true)
        return
    end
    if not state.efforts then Effort() end
    state.share = u
    Map.SetTime(u >= 1 and math.huge or TimeAt(u), true, true)
end
local function EndScrub()
    if not state.scrubbing then return end
    state.scrubbing = false
    if sheet then sheet.track:SetScript("OnUpdate", nil) end
    if state.resume and (state.share or 1) < 1 then Run() end
    state.resume = nil
end
local function BeginScrub(button)
    if button and button ~= "LeftButton" then return end
    state.resume = state.playing
    if state.playing then Stop() end
    state.scrubbing = true
    ScrubTo()
    sheet.track:SetScript("OnUpdate", function()
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then EndScrub(); return end
        ScrubTo()
    end)
end
Map.EndScrub = EndScrub

-- The sheet ---------------------------------------------------------------------------
local function Make()
    if sheet then return end
    local book = A.BookFrame and A.BookFrame()
    sheet = CreateFrame("Frame", "CompanionJournalRoad", book or UIParent)
    -- (the book is on the DIALOG layer and its pages climb high within it: the sheet lies
    -- one layer up, so no page, text or ribbon can draw over the map; everything made
    -- inside the sheet takes its layer)
    sheet:SetFrameStrata("FULLSCREEN"); sheet:EnableMouse(true); sheet:SetToplevel(true)
    if UISpecialFrames then table.insert(UISpecialFrames, "CompanionJournalRoad") end
    sheet:Hide()
    sheet:SetScript("OnHide", function()
        state.tour = nil
        EndScrub(); Stop()
        if A.RefreshBookmarks then A.RefreshBookmarks() end
    end)
    sheet.title = sheet:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    if A.BookTitleFont and A.BookTitleFont(20) then sheet.title:SetFontObject(A.BookTitleFont(20)) end
    sheet.title:SetTextColor(RED[1], RED[2], RED[3]); if sheet.title.SetShadowOffset then sheet.title:SetShadowOffset(0, 0) end
    sheet.facts = sheet:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sheet.facts:SetTextColor(SOFT[1], SOFT[2], SOFT[3]); if sheet.facts.SetShadowOffset then sheet.facts:SetShadowOffset(0, 0) end
    sheet.close = InkButton(sheet, "\195\151", 22, function() sheet:Hide() end)
    sheet.tabs = {}
    -- The map: a clipped area with the art, and the ink over it.
    sheet.area = CreateFrame("Frame", nil, sheet)
    if sheet.area.SetClipsChildren then sheet.area:SetClipsChildren(true) end
    sheet.art = CreateFrame("Frame", nil, sheet.area)
    sheet.ink = CreateFrame("Frame", nil, sheet.art)
    sheet.ink:SetFrameLevel(sheet.art:GetFrameLevel() + 2)
    local ink = sheet.ink
    Pool(ink, "lines", function() return ink:CreateLine(nil, "ARTWORK") end)
    Pool(ink, "blobs", function()
        local blob = ink:CreateTexture(nil, "BORDER")
        blob:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
        return blob
    end)
    Pool(ink, "marks", function()
        local crest = A.BookCrest and A.BookCrest(ink, 15)
        if not crest then crest = CreateFrame("Frame", nil, ink); crest.icon = crest:CreateTexture(nil, "ARTWORK"); crest.icon:SetAllPoints() end
        crest:SetFrameLevel(ink:GetFrameLevel() + 3)
        return crest
    end)
    sheet.empty = sheet.area:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    sheet.empty:SetPoint("CENTER"); sheet.empty:SetTextColor(SOFT[1], SOFT[2], SOFT[3]); sheet.empty:SetText("No map here")
    -- The walker: your class crest.
    sheet.walker = A.BookCrest and A.BookCrest(sheet.ink, 20) or CreateFrame("Frame", nil, sheet.ink)
    sheet.walker:SetFrameLevel(sheet.ink:GetFrameLevel() + 6)
    sheet.walker:Hide()
    -- Controls: Story | Hero path, Play, speeds, the slider and the clock.
    sheet.story = InkButton(sheet, "Story", 60, function() state.mode = "story"; DrawView(); Map.Controls() end)
    sheet.hero = InkButton(sheet, "Hero path", 76, function() state.mode = "hero"; DrawView(); Map.Controls() end)
    sheet.play = InkButton(sheet, "Play", 54, function() Map.Play() end)
    sheet.speeds = {}
    for i, speed in ipairs({1, 4, 16}) do
        sheet.speeds[i] = InkButton(sheet, "\195\151" .. speed, 32, function() state.speed = speed; Map.Controls() end)
        sheet.speeds[i].speed = speed
    end
    sheet.track = CreateFrame("Button", nil, sheet)
    sheet.track:SetHeight(16)
    local rule = sheet.track:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("LEFT"); rule:SetPoint("RIGHT"); rule:SetHeight(1); rule:SetColorTexture(SOFT[1], SOFT[2], SOFT[3], 0.6)
    sheet.knob = sheet.track:CreateTexture(nil, "OVERLAY")
    sheet.knob:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask"); sheet.knob:SetSize(9, 9)
    sheet.knob:SetVertexColor(RED[1], RED[2], RED[3], 1)
    sheet.track:SetScript("OnMouseDown", function(_, button) BeginScrub(button) end)
    sheet.track:SetScript("OnMouseUp", function() EndScrub() end)
    sheet.clock = sheet:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sheet.clock:SetTextColor(SOFT[1], SOFT[2], SOFT[3]); if sheet.clock.SetShadowOffset then sheet.clock:SetShadowOffset(0, 0) end
    -- Hover: the time and what was happening at the nearest bit of road or moment.
    sheet.area:EnableMouse(true)
    sheet.area:SetScript("OnEnter", function(self) self:SetScript("OnUpdate", Map.Hover) end)
    sheet.area:SetScript("OnLeave", function(self) self:SetScript("OnUpdate", nil); if GameTooltip then GameTooltip:Hide() end end)
    -- The wheel belongs to the map while the sheet is open (the book's pages wait): over
    -- the map it zooms around the cursor; drag to move a zoomed map.
    sheet:EnableMouseWheel(true)
    sheet:SetScript("OnMouseWheel", function() end)
    sheet.area:EnableMouseWheel(true)
    sheet.area:SetScript("OnMouseWheel", function(_, delta) Map.Zoom(delta > 0 and 1.25 or 0.8) end)
    sheet.area:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local cx, cy = GetCursorPosition()
        local scale = self:GetEffectiveScale()
        state.drag = {x = cx / scale, y = cy / scale, panX = state.panX or 0, panY = state.panY or 0, moved = false}
        self:SetScript("OnUpdate", function()
            local nx, ny = GetCursorPosition()
            local d = state.drag
            if not d then return end
            local dx, dy = nx / scale - d.x, ny / scale - d.y
            if math.abs(dx) + math.abs(dy) > 3 then d.moved = true end
            if d.moved then Map.Pan(d.panX + dx, d.panY + dy) end
            Map.Hover()
        end)
    end)
    sheet.area:SetScript("OnMouseUp", function(self)
        local dragged = state.drag and state.drag.moved
        state.drag = nil
        self:SetScript("OnUpdate", Map.Hover)
        if dragged then return end
        -- (a click, like a video player's: on a death, its card; in the Atlas, that day;
        -- anywhere else, play or pause)
        Map.Hover()
        local item = state.hoverItem
        -- (a death or a level, and any mark with its picture: a campfire, a first, a place found)
        if item and item.mark and (item.mark.kind == "death" or item.mark.kind == "level" or item.mark.shot) and A.OpenDeathCard
            and A.HasShots and A.HasShots() then
            if state.playing then Stop() end
            A.OpenDeathCard(item.mark, sheet)
        elseif state.atlas then
            if state.hoverDay then Map.OpenDay(state.atlasPerson, state.hoverDay) end
        else
            Map.Play()
        end
    end)
    -- The day before and the day after, beside the date: no need to go back to the book.
    local function Arrow(text, delta)
        local button = InkButton(sheet, text, 22, function() Map.Step(delta) end)
        button:SetScript("OnEnter", function(self)
            local day = Map.Neighbour(delta)
            if not day or not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(Map.DayTitle(day), 1, 0.9, 0.7); GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        return button
    end
    sheet.prevDay, sheet.nextDay = Arrow("<", -1), Arrow(">", 1)
end

-- Zoom and pan: the map's place in its area (pan, in screen units from the middle), kept
-- inside so the map always covers what it can of the area.
function Map.Pan(x, y)
    if not sheet then return end
    local w, h, scale = state.w or 1, state.h or 1, state.scale or 1
    local areaW, areaH = state.areaW or sheet.area:GetWidth(), state.areaH or sheet.area:GetHeight()
    local maxX, maxY = math.max(0, (w * scale - areaW) / 2), math.max(0, (h * scale - areaH) / 2)
    state.panX, state.panY = math.max(-maxX, math.min(maxX, x)), math.max(-maxY, math.min(maxY, y))
    sheet.art:ClearAllPoints()
    sheet.art:SetPoint("CENTER", sheet.area, "CENTER", state.panX / scale, state.panY / scale)
end
function Map.Zoom(factor)
    if not sheet or not state.w then return end
    local old = state.zoom or 1
    -- (the spot under the cursor stays under it)
    local areaScale = sheet.area:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    cx, cy = cx / areaScale, cy / areaScale
    local midX = (sheet.area:GetLeft() or 0) + (state.areaW or 0) / 2
    local midY = (sheet.area:GetTop() or 0) - (state.areaH or 0) / 2
    local scale = state.scale
    local ax = (cx - midX - (state.panX or 0)) / scale + state.w / 2
    local ay = -(cy - midY - (state.panY or 0)) / scale + state.h / 2
    -- Across levels: deep into a continent (or the world) opens the zone (or continent)
    -- under the cursor; out of a zone at its widest goes up to its continent, then the world.
    local kind = Model.MapType(state.view)
    if factor > 1 and old >= 3 and kind and kind <= 2 then
        local below = C_Map and C_Map.GetMapInfoAtPosition and select(2, pcall(C_Map.GetMapInfoAtPosition, state.view, ax / state.w, ay / state.h))
        if type(below) == "table" and below.mapID and below.mapID ~= state.view and (below.mapType == 3 or below.mapType == 2) then
            Sound("page"); Map.SetView(below.mapID); return
        end
    elseif factor < 1 and old <= 1 and kind and kind >= 2 and state.view ~= WORLD then
        local up = kind == 2 and WORLD or Model.Continent(state.view)
        if up and up ~= state.view then Sound("page"); Map.SetView(up); return end
    end
    local new = math.max(1, math.min(8, old * factor))
    if new == old then return end
    state.zoom = new
    local newScale = state.base * new
    state.panX = cx - midX - (ax - state.w / 2) * newScale
    state.panY = cy - midY + (ay - state.h / 2) * newScale
    -- (at once: the drawing as it is, scaled; then, when the wheel rests, drawn again so
    -- lines keep their width on screen: zooming never waits for a redraw)
    state.scale = newScale
    sheet.art:SetScale(math.max(0.05, newScale))
    Map.Pan(state.panX, state.panY)
    local token = {}
    state.zoomToken = token
    local function Redraw()
        if state.zoomToken ~= token or not sheet:IsShown() then return end
        local t = state.time
        DrawView()
        if t then Map.SetTime(t, true) end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.15, Redraw) else Redraw() end
end

local hoverWait = 0
function Map.Hover(_, elapsed)
    if not sheet or not state.drawn or not GameTooltip then return end
    -- (twenty looks a second are plenty for a tooltip)
    if elapsed then
        hoverWait = hoverWait - elapsed
        if hoverWait > 0 then return end
        hoverWait = 0.05
    end
    local scale = sheet.art:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    local x, y = cx / scale - sheet.art:GetLeft(), sheet.art:GetTop() - cy / scale
    local reach = 10 / (state.scale or 1)
    local best, bestD
    local function Near(item)
        local shown = item.t <= (state.time or math.huge)
        if not shown then return end
        local d = (item.x - x) ^ 2 + (item.y - y) ^ 2
        if d <= reach * reach and (not bestD or d < bestD) then best, bestD = item, d end
    end
    -- (a death's cross first: it is what a click opens; then the other marks; then the road)
    for _, item in ipairs(state.drawnMarks or {}) do if item.mark.kind == "death" then Near(item) end end
    if not best then for _, item in ipairs(state.drawnMarks or {}) do Near(item) end end
    if not best then for _, item in ipairs(state.drawn) do Near(item) end end
    -- (the same item, its tooltip still up: it follows the cursor by itself)
    if best and best == state.hoverItem and GameTooltip:IsOwned(sheet.area) and GameTooltip:IsShown() then return end
    state.hoverDay = best and best.day or nil
    state.hoverItem = best
    if not best then GameTooltip:Hide(); return end
    GameTooltip:SetOwner(sheet.area, "ANCHOR_CURSOR")
    if state.atlas then
        GameTooltip:SetText(best.day or "", INK[1] + 0.7, INK[2] + 0.7, INK[3] + 0.6)
        GameTooltip:AddLine("Click to open", 0.8, 0.8, 0.8)
    elseif best.mark then
        GameTooltip:SetText(Clock(best.t) .. "  " .. best.mark.text, 1, 0.9, 0.7)
    else
        local line = Clock(best.t)
        if best.stay then line = line .. "  " .. math.floor(best.stay.secs / 60 + 0.5) .. " min" end
        GameTooltip:SetText(line, 1, 0.9, 0.7)
        if best.travel then
            local how = best.travel.kind == "flight" and "Flight" or best.travel.kind == "hearth" and "Hearthstone"
                or ("By " .. (best.travel.how or "ship"))
            GameTooltip:SetText(how .. "  " .. Clock(best.travel.from.t) .. " \226\128\147 " .. Clock(best.travel.to.t), 1, 0.9, 0.7)
        end
        if best.with then GameTooltip:AddLine("With " .. best.with:gsub("%-.*$", ""), 0.85, 0.85, 0.85) end
        if best.map then local name = Model.MapName(best.map); if name then GameTooltip:AddLine(name, 0.75, 0.75, 0.75) end end
    end
    GameTooltip:Show()
end

-- The map sheet's size over the book (shared: a moment's photo opens as large).
function A.MapSheetSize()
    local book = A.BookFrame and A.BookFrame()
    local width = math.min(980, (book and book:GetWidth() or 1000) - 70)
    return width, math.min((book and book:GetHeight() or 680) - 60, width * 0.62)
end
-- Layout: the paper, the title and tabs above, the map, the controls below.
local function Layout()
    local book = A.BookFrame and A.BookFrame()
    local width, height = A.MapSheetSize()
    local paper = A.LorePapers and A.LorePapers[PAPER]
    sheet:ClearAllPoints(); sheet:SetPoint("CENTER", book or UIParent, "CENTER", 0, -8)
    sheet:SetSize(width, height)
    if paper and A.LayPaperOn then A.LayPaperOn(sheet, paper, width, height) end
    local side, top, bottom = 40, 30, 22
    if paper and A.PaperRoom then local _; _, side, top, bottom = A.PaperRoom(paper, width) end
    -- (a map sheet wants a little more air than a note: never closer than this to its edges)
    side, top, bottom = math.max(side, 36), math.max(top, 28), math.max(bottom, 18)
    -- ("< 10 November >": the arrows hold the date between them; the Atlas has none)
    local arrows = not state.atlas
    sheet.prevDay:ClearAllPoints(); sheet.prevDay:SetPoint("TOPLEFT", side, -top + 4)
    sheet.title:ClearAllPoints()
    if arrows then sheet.title:SetPoint("LEFT", sheet.prevDay, "RIGHT", 8, -1) else sheet.title:SetPoint("TOPLEFT", side, -top + 4) end
    sheet.nextDay:ClearAllPoints(); sheet.nextDay:SetPoint("LEFT", sheet.title, "RIGHT", 8, 1)
    sheet.prevDay:SetShown(arrows); sheet.nextDay:SetShown(arrows)
    sheet.facts:ClearAllPoints(); sheet.facts:SetPoint("LEFT", arrows and sheet.nextDay or sheet.title, "RIGHT", 12, -1)
    sheet.close:ClearAllPoints(); sheet.close:SetPoint("TOPRIGHT", -side + 6, -top + 6)
    sheet.area:ClearAllPoints()
    sheet.area:SetPoint("TOPLEFT", side, -(top + 54)); sheet.area:SetPoint("BOTTOMRIGHT", -side, bottom + 34)
    state.areaW, state.areaH = width - side * 2, height - (top + 54) - (bottom + 34)
    -- (controls, along the bottom)
    sheet.story:ClearAllPoints(); sheet.story:SetPoint("BOTTOMLEFT", side, bottom + 6)
    sheet.hero:ClearAllPoints(); sheet.hero:SetPoint("LEFT", sheet.story, "RIGHT", 4, 0)
    sheet.play:ClearAllPoints(); sheet.play:SetPoint("LEFT", sheet.hero, "RIGHT", 18, 0)
    for i, button in ipairs(sheet.speeds) do
        button:ClearAllPoints(); button:SetPoint("LEFT", i == 1 and sheet.play or sheet.speeds[i - 1], "RIGHT", i == 1 and 8 or 3, 0)
    end
    sheet.clock:ClearAllPoints(); sheet.clock:SetPoint("BOTTOMRIGHT", -side, bottom + 10); sheet.clock:SetWidth(70); sheet.clock:SetJustifyH("RIGHT")
    sheet.track:ClearAllPoints()
    sheet.track:SetPoint("LEFT", sheet.speeds[3], "RIGHT", 14, 0); sheet.track:SetPoint("RIGHT", sheet.clock, "LEFT", -10, 0)
    sheet.tabTop, sheet.tabLeft, sheet.tabRight = top + 28, side, side
end
-- The tabs: the zones in the order you saw them, then their continents and the world.
local function Tabs()
    local list = {}
    if state.atlas then
        list[#list + 1] = {map = WORLD, label = "World"}
        for _, cont in ipairs(state.atlasContinents or {}) do list[#list + 1] = {map = cont, label = Model.MapName(cont) or "?"} end
    else
        local continents, seen = {}, {}
        for _, zone in ipairs(state.model.zones) do
            list[#list + 1] = {map = zone.map, label = zone.name or Model.MapName(zone.map) or "?", zone = true}
            local cont = Model.Continent(zone.map)
            if cont and not seen[cont] then seen[cont] = true; continents[#continents + 1] = cont end
        end
        for _, cont in ipairs(continents) do list[#list + 1] = {map = cont, label = Model.MapName(cont) or "?"} end
        list[#list + 1] = {map = WORLD, label = "World"}
    end
    local x = sheet.tabLeft
    for i, item in ipairs(list) do
        local tab = sheet.tabs[i]
        if not tab then
            tab = InkButton(sheet, "", 60, function(self) Map.SetView(self.map) end)
            sheet.tabs[i] = tab
        end
        tab.map, tab.zone = item.map, item.zone
        tab.label:SetText(item.label)
        local width = math.floor((tab.label:GetStringWidth() or 40) + 18)
        tab:SetWidth(width)
        tab:ClearAllPoints(); tab:SetPoint("TOPLEFT", sheet, "TOPLEFT", x, -sheet.tabTop)
        tab:SetShown(x + width < sheet:GetWidth() - sheet.tabRight)
        x = x + width + 4
    end
    for i = #list + 1, #sheet.tabs do sheet.tabs[i]:Hide() end
end
function Map.Controls()
    if not sheet then return end
    for _, tab in ipairs(sheet.tabs) do if tab:IsShown() then Chosen(tab, tab.map == state.view) end end
    Chosen(sheet.story, state.mode == "story"); Chosen(sheet.hero, state.mode == "hero")
    sheet.story:SetShown(not state.atlas); sheet.hero:SetShown(not state.atlas)
    sheet.play.label:SetText(state.playing and "Pause" or "Play")
    for _, button in ipairs(sheet.speeds) do Chosen(button, button.speed == state.speed) end
end
function Map.SetView(map)
    if map ~= state.view then state.zoom, state.panX, state.panY = 1, 0, 0 end
    state.view = map
    state.zoneView = false
    for _, zone in ipairs(state.model and state.model.zones or {}) do if zone.map == map then state.zoneView = true end end
    DrawView()
    Map.Controls()
end

-- Opening ------------------------------------------------------------------------------
-- The person whose book it is, the character whose road, the journal with the moments,
-- and for a companion's book their key (only the road you shared).
local function Whose(person)
    if not person or person.self then
        local me = person and person.charKey or (A.Me and A.Me())
        local self = person or (A.SelfPerson and A.SelfPerson(me))
        return me, self and self.journal or {}, nil
    end
    local me = A.Me and A.Me()
    local self = A.SelfPerson and A.SelfPerson(me)
    local key
    for k, p in pairs(A.People or {}) do if p == person then key = k end end
    return me, self and self.journal or {}, key or person.__key
end
function Map.OpenDay(person, day, touring)
    Make()
    if not touring then state.tour = nil end
    local character, journal, companion = Whose(person)
    state.atlas, state.person, state.day = false, person, day
    state.model = Model.Build(journal, day, character, companion)
    state.t0, state.t1 = state.model.t0, state.model.t1
    if state.playing then Stop() end
    EndScrub()
    state.time, state.share, state.efforts = math.huge, 1, nil
    Layout()
    Effort()
    sheet.title:SetText(Map.DayTitle(day))
    sheet.prevDay:Show(); sheet.nextDay:Show()
    sheet.prevDay:SetEnabled(Map.Neighbour(-1) ~= nil); sheet.nextDay:SetEnabled(Map.Neighbour(1) ~= nil)
    sheet.facts:SetText(state.tour and string.format("Day %d of %d", state.tour.index, #state.tour.days)
        or (state.model.recorded and "" or "No road recorded; zones only"))
    local first = state.model.zones[1]
    sheet:Show()
    Tabs()
    Map.SetView(first and first.map or WORLD)
    -- (the slider's width is known once the sheet is laid out: the marks follow a frame later)
    if C_Timer and C_Timer.After then C_Timer.After(0, Map.Ticks) else Map.Ticks() end
    if A.RefreshBookmarks then A.RefreshBookmarks() end
    if A.SetPersonClassIcon and sheet.walker.icon then A.SetPersonClassIcon(sheet.walker.icon, (A.SelfPerson and A.SelfPerson(character) or {}).class) end
    Sound("page")
end
-- The tour: each day of the adventure replayed in turn, on its own zones; back to the
-- Atlas at the end.
function Map.TourDay()
    local tour = state.tour
    if not tour then return end
    Map.OpenDay(tour.person, tour.days[tour.index], true)
    state.share = 0
    Map.SetTime(TimeAt(0), true)
    Run()
end
function Map.TourNext()
    local tour = state.tour
    if not tour then return end
    tour.index = tour.index + 1
    if tour.index > #tour.days then
        state.tour = nil
        Map.OpenAtlas(tour.person)
        return
    end
    -- (a breath between two days)
    if C_Timer and C_Timer.After then C_Timer.After(0.8, function() if state.tour == tour then Map.TourDay() end end)
    else Map.TourDay() end
end
-- The day's name for the title and the arrows' hover ("10 November").
function Map.DayTitle(day)
    local y, m, d = (day or ""):match("^(%d+)%-(%d+)%-(%d+)$")
    local title = y and date and time and date("%d %B", time({year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12}))
    return (string.gsub(title or day or "", "^0", ""))
end
-- The day before or after this one that has a map (a road or zones), or nil.
function Map.Neighbour(delta)
    if state.atlas or not state.day then return nil end
    local character, journal = Whose(state.person)
    local days = Model.Days(journal, character)
    for i, day in ipairs(days) do
        if day == state.day then return days[i + delta] end
    end
    return nil
end
-- To the next or previous day, keeping the view (Story or Hero path) and, when the new
-- day was there too, the same zone or continent.
function Map.Step(delta)
    local day = Map.Neighbour(delta)
    if not day then return end
    local keep = state.view
    Map.OpenDay(state.person, day)
    for _, tab in ipairs(sheet.tabs) do
        if tab:IsShown() and tab.map == keep and keep ~= state.view then Map.SetView(keep); break end
    end
end
-- Deaths on the slider, like chapters on a video player's timeline: a small red cross at
-- each, its hour and cause on hover; a click takes the replay there.
function Map.Ticks()
    if not sheet then return end
    sheet.ticks = sheet.ticks or {}
    local used = 0
    local width = sheet.track:GetWidth() or 0
    if not state.atlas and state.model and width > 0 then
        if not state.efforts then Effort() end
        for _, mark in ipairs(state.model.marks) do
            if mark.kind == "death" then
                used = used + 1
                local tick = sheet.ticks[used]
                if not tick then
                    tick = CreateFrame("Button", nil, sheet.track)
                    tick:SetSize(12, 14)
                    tick.label = tick:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                    tick.label:SetPoint("CENTER"); tick.label:SetText("\195\151")
                    tick.label:SetTextColor(RED[1], RED[2], RED[3])
                    if tick.label.SetShadowOffset then tick.label:SetShadowOffset(0, 0) end
                    tick:SetScript("OnEnter", function(self)
                        if not GameTooltip then return end
                        GameTooltip:SetOwner(self, "ANCHOR_TOP")
                        GameTooltip:SetText(Clock(self.mark.t) .. "  " .. (self.mark.text or ""), 1, 0.9, 0.7)
                        GameTooltip:Show()
                    end)
                    tick:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
                    tick:SetScript("OnClick", function(self)
                        if state.playing then Stop() end
                        state.share = ShareAt(self.mark.t)
                        Map.SetTime(self.mark.t, true, true)
                    end)
                    sheet.ticks[used] = tick
                end
                tick.mark = mark
                tick:ClearAllPoints(); tick:SetPoint("CENTER", sheet.track, "LEFT", ShareAt(mark.t) * width, 0)
                tick:SetFrameLevel(sheet.track:GetFrameLevel() + 2)
                tick:Show()
            end
        end
    end
    for i = used + 1, #sheet.ticks do sheet.ticks[i]:Hide() end
end
-- The Atlas: the whole adventure on the world, every road, the older the fainter.
function Map.OpenAtlas(person)
    Make()
    local character, journal = Whose(person)
    state.atlas, state.person, state.atlasPerson = true, person, person
    state.atlasDays = Model.Days(journal, character)
    state.atlasModels, state.atlasTimes = {}, {}
    local continents, seen, zones, deaths, yards = {}, {}, {}, 0, 0
    -- (the journal split by day once, so each day's model reads only its own lines)
    local byDay = {}
    local DayOf = A.Road and A.Road.DayOf
    for _, e in ipairs(journal or {}) do
        if e.t and DayOf then local key = DayOf(e.t); byDay[key] = byDay[key] or {}; table.insert(byDay[key], e) end
    end
    for i, day in ipairs(state.atlasDays) do
        local model = Model.Build(byDay[day] or {}, day, character)
        state.atlasModels[i] = model
        state.atlasTimes[day] = i
        for _, zone in ipairs(model.zones) do
            zones[zone.map] = true
            local cont = Model.Continent(zone.map)
            if cont and not seen[cont] then seen[cont] = true; continents[#continents + 1] = cont end
        end
        for _, mark in ipairs(model.marks) do if mark.kind == "death" then deaths = deaths + 1 end end
        for _, piece in ipairs(model.pieces) do
            if piece.points then
                local w, h = Model.Yards(piece.map)
                for k = 2, #piece.points do
                    local a, b = piece.points[k - 1], piece.points[k]
                    yards = yards + math.sqrt(((a.x - b.x) * w) ^ 2 + ((a.y - b.y) * h) ^ 2)
                end
            end
        end
    end
    -- (the replay's clock is the day's number: one day a second at x1)
    for _, model in ipairs(state.atlasModels) do
        local index = state.atlasTimes[model.day]
        for _, piece in ipairs(model.pieces) do
            for _, p in ipairs(piece.points or {}) do p.t = index end
            if piece.from then piece.from.t, piece.to.t = index, index end
        end
        for _, stay in ipairs(model.stays) do stay.t = index end
    end
    state.atlasContinents = continents
    state.model = {zones = {}, marks = {}, pieces = {}, stays = {}}
    state.t0, state.t1 = 1, math.max(1, #state.atlasDays)
    if state.playing then Stop() end
    EndScrub()
    state.time, state.share, state.efforts = math.huge, 1, nil
    Layout()
    sheet.title:SetText("The Road")
    local zoneCount = 0
    for _ in pairs(zones) do zoneCount = zoneCount + 1 end
    sheet.facts:SetText(string.format("%d days  \194\183  %d zones  \194\183  %d leagues  \194\183  %d deaths",
        #state.atlasDays, zoneCount, math.floor(yards / 5280 + 0.5), deaths))
    sheet:Show()
    Tabs()
    Map.SetView(continents[#continents] or WORLD)
    if A.RefreshBookmarks then A.RefreshBookmarks() end
    Sound("page")
end
function Map.IsOpen() return sheet and sheet:IsShown() or false end
-- The gamepad (2026-11-28), while a map is open over the book (JournalBookUI's A.BookPad asks
-- first). In the Atlas: D-pad left/right choose a day (its date shown), A opens it. On a day:
-- LB/RB the day before or after, D-pad left/right from mark to mark (the replay goes there),
-- A opens the mark's card (a death, a level, a picture) or plays, B closes. -> handled.
local function PadTip(text)
    if not GameTooltip or not sheet then return end
    GameTooltip:SetOwner(sheet, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints(); GameTooltip:SetPoint("BOTTOM", sheet, "TOP", 0, 6)
    GameTooltip:SetText(text, 1, 0.9, 0.7)
    GameTooltip:Show()
end
function Map.Pad(button)
    if not Map.IsOpen() then return false end
    if button == "PAD2" then
        if GameTooltip then GameTooltip:Hide() end
        if not state.atlas and state.atlasPerson then Map.OpenAtlas(state.atlasPerson) else Map.Close() end
        return true
    end
    if state.atlas then
        local days = state.atlasDays or {}
        if #days == 0 then return false end
        if button == "PADDLEFT" or button == "PADDRIGHT" or button == "PADLSHOULDER" or button == "PADRSHOULDER" then
            local step = (button == "PADDLEFT" or button == "PADLSHOULDER") and -1 or 1
            state.padDay = math.max(1, math.min(#days, (state.padDay or #days + (step > 0 and 0 or 1)) + step))
            PadTip(Map.DayTitle(days[state.padDay]) .. "   (A: open)")
            return true
        elseif button == "PAD1" then
            local day = days[state.padDay or #days]
            if GameTooltip then GameTooltip:Hide() end
            if day then Map.OpenDay(state.atlasPerson or state.person, day) end
            return true
        end
        return false
    end
    if button == "PADLSHOULDER" or button == "PADRSHOULDER" then
        state.padMark = nil
        Map.Step(button == "PADLSHOULDER" and -1 or 1)
        return true
    elseif button == "PADDLEFT" or button == "PADDRIGHT" then
        local marks = state.model and state.model.marks or {}
        if #marks == 0 then return true end
        local step = button == "PADDLEFT" and -1 or 1
        state.padMark = math.max(1, math.min(#marks, (state.padMark or (step > 0 and 0 or #marks + 1)) + step))
        local mark = marks[state.padMark]
        if state.playing then Stop() end
        Map.SetTime(mark.t, true, true)
        local open = (mark.kind == "death" or mark.kind == "level" or mark.shot) and A.HasShots and A.HasShots()
        PadTip(date("%H:%M", mark.t) .. "  " .. (mark.text or "") .. (open and "   (A: picture)" or ""))
        return true
    elseif button == "PAD1" then
        local marks = state.model and state.model.marks or {}
        local mark = state.padMark and marks[state.padMark]
        if mark and (mark.kind == "death" or mark.kind == "level" or mark.shot) and A.OpenDeathCard and A.HasShots and A.HasShots() then
            A.OpenDeathCard(mark, sheet)
        elseif state.playing then Stop() else Map.Play() end
        return true
    end
    return false
end
function Map.IsAtlas() return Map.IsOpen() and state.atlas == true end
function Map.Close() if sheet then sheet:Hide() end end

-- The map mark on a chapter's opening page: a small crest with a map, top right.
function Map.Mark(page, person, chapter)
    local day = chapter and (chapter.day and chapter.day.key)
    local shown = day and (not chapter.part or chapter.part == 1) and person and not person.npc
    if not shown then if page.roadMark then page.roadMark:Hide() end; return end
    if not page.roadMark then
        local mark = A.BookCrest and A.BookCrest(page, 22) or CreateFrame("Button", nil, page)
        mark.icon = mark.icon or mark:CreateTexture(nil, "ARTWORK")
        mark.icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        local hit = CreateFrame("Button", nil, mark)
        hit:SetAllPoints()
        hit:SetScript("OnClick", function() Map.OpenDay(mark.person, mark.day) end)
        hit:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetText("The road", 1, 0.82, 0); GameTooltip:Show()
        end)
        hit:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        mark:SetFrameLevel(page:GetFrameLevel() + 20)
        page.roadMark = mark
    end
    local mark = page.roadMark
    mark.person, mark.day = person, day
    local box = page.box or {30, 34, 40, 36}
    mark:ClearAllPoints(); mark:SetPoint("TOPRIGHT", page, "TOPRIGHT", -box[3] + 4, -math.max(8, box[2] - 26))
    mark:Show()
end
