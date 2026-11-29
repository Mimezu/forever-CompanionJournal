local _, A = ...
-- The last read of a chapter of your own book (2026-11-24, a reading of Alberich's whole book):
-- general rules for the shapes the teller and the composer leave behind, sentence by
-- sentence. Each rule only joins, drops or re-words what the chapter already says; none
-- adds a fact.
--   1. An opening that only says where you still were, followed by leaving that place, is one
--      sentence: "Monday evening, I left the Undercity for the Arathi Highlands, ...".
--   2. A road travelled before anyone joined is yours alone: "We left X for Y, where Dahlia
--      joined me." says "I left".
--   3. A foe whose name is only what it is (the Relic Guardian, an Arcane Anomaly) takes "the";
--      "X killed me. X fell." is one sentence.
--   4. A place named again in the very next sentence is "there".
--   5. A level is a clause of your own deed, never of someone else's words.
--   6. A place name with a colon ("Excavation Site: Wetlands") reads as prose.
-- The second read (2026-11-29, the whole book again), the rules of flow and composition:
--   7. An opening that only says where you were, then someone joining you there, is one
--      sentence: "A day later, I was still in Thunder Bluff, where Dahlia joined me."
--   8. A crossing told twice (the voyage line, then the quest's own "We took the ship from
--      Steamwheedle Port") keeps the one with the port in it.
--   9. A join straight before the same person's leaving is one sentence; "Dahlia left us."
--      before "I went on ..." opens that sentence: "After Dahlia left, I went on ...".
--  10. A cave inside a dungeon run is the dungeon; a pastime inside one goes with the way out.
--  11. A raise is told after the death it answers.
--  12. Never three short sentences in a row, never three sentences opening on the same word:
--      the two that belong together join on ", and"; a sentence with three ", and" clauses
--      ends after the second.
--  13. A place named again in the appositive, in a "where ... had been waiting" lead, or in the
--      chapter's last sentence after it was named a moment ago, is "there" (or nothing).
--  14. The hearthstone that brought us home is not told again as the next move.
local P = {}
A.SelfPolish = P

local function Plain(text) return (tostring(text or ""):gsub("{%a:([^}]*)}", "%1")) end
local function Esc(text) return (text:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end
local function Words(text) local n = 0; for _ in Plain(text):gmatch("%S+") do n = n + 1 end; return n end
local function Lower1(text)
    if text:find("^{%a:") or text:find("^I%f[%A]") then return text end
    return (text:gsub("^%u", string.lower))
end
local function Cap1(text)
    if text:find("^{%a:") then return text end
    return (text:gsub("^%l", string.upper))
end
local function Any(text, list) for _, p in ipairs(list) do if text:find(p) then return true end end return false end
-- My own death, a companion's, or a raise: a sentence that stands by itself.
local DEATHLY = {"killed me", "finished me", "struck me down", "cut me down", "brought me down", "end of me", "better of me",
    "%f[%a]I died", "%f[%a]I drowned", "%f[%a]I fell", "fell to %u", "brought me back", "raised me", "prayed me back", "went down",
    "fell with me", "fell around me", "fell there too", "was killed", "fell twice", "fell first%.", "beat us", "beat me", "went badly",
    "cost me", "my first death", "was the end", "wiped", "%f[%a]I lost", "a long way down", "went against", "took me%.", "water took me", "did not survive", "out of breath"}
local function Deathly(sentence) return Any(Plain(sentence), DEATHLY) end
local function Quoted(sentence) return sentence:find('"', 1, true) ~= nil or sentence:find("\226\128\156", 1, true) ~= nil end
-- A sentence that may take another on ", and": plain, short, no list or clause of its own.
local function Joinable(sentence)
    return not sentence:find(",", 1, true) and not sentence:find(" and ", 1, true) and not sentence:find(";", 1, true)
        and not Quoted(sentence) and not sentence:find("{q:", 1, true) and not Deathly(sentence) and sentence:match("%.$") ~= nil
end

-- Sentences of a paragraph (a stop, then a space and a capital or a markup brace). Quoted
-- speech keeps its own stops inside.
function P.Sentences(paragraph)
    local list, start, i, n = {}, 1, 1, #paragraph
    while i <= n do
        local c = paragraph:sub(i, i)
        if (c == "." or c == "!" or c == "?") and paragraph:sub(i + 1, i + 1) == " " and paragraph:sub(i + 2, i + 2):match("[%u{]") then
            list[#list + 1] = paragraph:sub(start, i)
            start = i + 2
            i = i + 2
        else
            i = i + 1
        end
    end
    if start <= n then list[#list + 1] = paragraph:sub(start) end
    return list
end

-- 1. The opening that only says where you were ----------------------------------------------
local STILL = {"was still in ", "stayed on in ", "picked up where I had left off, in ", "spent more time in ", "set out again in "}
function P.FoldOpening(s1, s2)
    local when, place
    for _, verb in ipairs(STILL) do
        when, place = s1:match("^(.-),? I " .. Esc(verb) .. "(.+)%.$")
        if when then break end
    end
    if not when then when, place = s1:match("^I spent (.-) in (.+) as well%.$") end
    if not when or when == "" or when:find("%.") or #when > 40 then return nil end
    local plain = Plain(place)
    -- (7. "...I was still in Thunder Bluff. Dahlia joined me there." -> "..., where Dahlia joined me.")
    local who = s2:match("^There, (.- joined me)%.$") or s2:match("^(.- joined me) there%.$")
        or s2:match("^There, (.- caught up with me)%.$") or s2:match("^(.- caught up with me) there%.$")
    if who and not who:find("%.") and Words(who) <= 8 and not s1:find(", where ", 1, true) then
        return s1:gsub("%.$", "") .. ", where " .. who .. "."
    end
    local rest = s2:match("^We left (.+)$") or s2:match("^I left (.+)$")
    if rest and Plain(rest):sub(1, #plain) == plain then
        rest = rest:gsub("%f[%a]our%f[%A]", "my"):gsub("%f[%a]us%f[%A]", "me")
        return when .. ", I left " .. rest
    end
    local to = s2:match("^From .-, we went on to (.+)$") or s2:match("^From .-, I went on to (.+)$")
    local from = s2:match("^From (.-), ")
    if to and from and Plain(from) == plain then
        return when .. ", I left " .. place .. " for " .. to
    end
    -- ("Monday evening I set out again in the Undercity. After the Undercity came the Arathi Highlands,
    -- where Dahlia and Marrow joined me." -> "Monday evening, I left the Undercity for the Arathi Highlands, where ...")
    local came, rest2 = s2:match("^After (.-) came (.+)$")
    if came and rest2 and Plain(came):gsub("^the ", "") == plain:gsub("^the ", "") then
        return when .. ", I left " .. place .. " for " .. rest2
    end
    return nil
end

-- 2. Alone until someone joined ---------------------------------------------------------------
local TRAVEL = {"left", "went", "came", "flew", "rode", "took", "crossed", "made", "headed", "set", "stopped", "spent", "passed", "stayed", "rested", "walked"}
local function JoinedMe(text) return text:find(" joined me") or text:find(" caught up with me") end
function P.Alone(sentence, nextSentence, afterNext)
    local verb = sentence:match("^We (%a+) ")
    if not verb then return nil end
    local travel = false
    for _, v in ipairs(TRAVEL) do if v == verb then travel = true end end
    if not travel then return nil end
    local selfJoin = sentence:find(", where .- joined me") or sentence:find(", where .- caught up with me")
    local function IsJoin(x)
        return x and (x:match("^There, .- joined me%.$") or x:match("^.- joined me there%.$") or x:match("^In t?h?e? ?{p:[^}]+}, .- joined me%.$")
            or x:match("^There, .- caught up with me%.$") or x:match("^.- caught up with me there%.$") or x:match("^{n:[^}]+} joined me%.$"))
    end
    -- (or the join two sentences on, with a sentence of my own between: "We came through Hammerfall. I
    -- spent two hours mining there. In the Arathi Highlands, Dahlia joined me.")
    local nextJoin = IsJoin(nextSentence) or (nextSentence and nextSentence:match("^I ") and IsJoin(afterNext))
    if not (selfJoin or nextJoin) then return nil end
    -- (anyone with me already, said in the sentence itself: it stays "we")
    if sentence:find(" with ") then return nil end
    return (("I" .. sentence:sub(3)):gsub("%f[%a]our%f[%A]", "my"):gsub("%f[%a]us%f[%A]", "me"))
end

-- 3. Foes by what they are ----------------------------------------------------------------------
local TITLE = {}
for w in ("Lord Lady King Queen Prince Princess Baron Baroness Captain Commander General Archmage Arch High Grand Overlord "
    .. "Chief Chieftain Warchief Highlord Count Duke Magister Magistrate Master Mistress Elder Old Young Sir Brother Sister "
    .. "Father Mother Bishop Inquisitor Interrogator Houndmaster Bloodmage Arcanist Herod"):gmatch("%a+") do TITLE[w] = true end
local KINDS = {}
for w in ("guardian anomaly exile elemental ancient devourer construct sentinel automaton golem spirit wraith phantom specter "
    .. "abomination horror colossus behemoth lasher treant watcher keeper warden defender protector sentry ooze slime "
    .. "geist ghoul gargoyle shade banshee elemental revenant servitor sorceress centurion champion myrmidon siren "
    .. "priestess acolyte zealot initiate disciple cultist guardsman soldier footman knight "
    -- (2026-11-29: "Dark Iron Agent finished me" wanted its article too)
    .. "agent raider priest warrior mage hunter rogue warlock shaman brute savage scout archer marksman assassin thug bandit "
    .. "pirate deckhand enforcer invader infiltrator missionary friar monk chaplain crusader loreseeker guard trapper poacher "
    .. "miner digger foreman overseer taskmaster slaver berserker grunt warder sapper engineer alchemist apothecary necromancer "
    .. "summoner conjurer stalker prowler lurker ambusher raptor basilisk spider wolf bear boar crocolisk hyena"):gmatch("%a+") do KINDS[w] = true end
local OF_KINDS = {}
for w in ("shade avatar herald spirit echo servant druid champion keeper guardian voice wrath fury heart eye hand"):gmatch("%a+") do OF_KINDS[w] = true end
function P.Generic(name)
    local plain = Plain(name)
    -- ("Shade of the Archmage", "Druid of the Fang": a kind of someone or something)
    local head = plain:match("^(%u%l+) of the %u")
    if head and OF_KINDS[head:lower()] then return true end
    if plain == "" or plain:find(" the ") or plain:find(" of ") or plain:find("'s ") or plain:find("^The ") then return false end
    local first = plain:match("^(%a+)")
    if not first or TITLE[first] then return false end
    local last = plain:match("(%a+)$")
    if not last or not KINDS[last:lower()] then return false end
    -- (every word a plain word: a capital first, no apostrophe or hyphen of a made-up name)
    for word in plain:gmatch("%S+") do
        if not word:match("^%u%l+$") then return false end
    end
    return true
end
-- "Arcane Anomaly killed me." -> "The Arcane Anomaly killed me."; within a sentence "the".
function P.Articles(text, names)
    for _, name in ipairs(names) do
        for _, form in ipairs({"{p:" .. name .. "}", "{n:" .. name .. "}", name}) do
            local source = text
            local braced = form:sub(1, 1) == "{"
            local pattern = "()" .. (braced and "" or "%f[%w]") .. "(" .. Esc(form) .. ")" .. (braced and "" or "%f[^%w']")
            text = source:gsub(pattern, function(at, found)
                local before = source:sub(math.max(1, at - 5), at - 1):lower()
                if before:find("the $") or before:find("%f[%a]a $") or before:find("%f[%a]an $") or before:find("of $") or before:find("{%a:$") then return nil end
                local startOfSentence = at == 1 or source:sub(math.max(1, at - 2), at - 1):match("[%.!?] $")
                return (startOfSentence and "The " or "the ") .. found
            end)
        end
    end
    -- "The X killed me. The X fell." -> "The X killed me, but it fell in the end."
    text = text:gsub("(The ({?%a?:?[%a ]+}?) killed me)%. The (.-) fell%.", function(head, a, b)
        if a == b then return head .. ", but it fell in the end." end
    end)
    text = text:gsub("(The ({?%a?:?[%a ]+}?) killed me)%. We brought down the (.-)%.", function(head, a, b)
        if a == b then return head .. ", but we brought it down in the end." end
    end)
    text = text:gsub("(The ({?%a?:?[%a ]+}?) killed me)%. We killed the (.-)%.", function(head, a, b)
        if a == b then return head .. ", but we killed it in the end." end
    end)
    return text
end

-- 4. A place again in the next sentence ---------------------------------------------------------
local function LastPlace(sentence)
    local last
    for p in sentence:gmatch("{p:([^}]+)}") do last = p end
    return last
end
-- (the place said in the sentence before: marked, or the same words plain)
function P.There(prev, sentence)
    -- ("From the Wailing Caverns, we went on ..." right after a sentence there)
    local from = sentence:match("^From the {p:([^}]+)}, ") or sentence:match("^From {p:([^}]+)}, ")
    if from and Plain(prev):find(from, 1, true) then
        return "From there, " .. sentence:match("^From .-}, (.+)$")
    end
    local place = LastPlace(prev)
    if not place then return sentence end
    -- ("In the Arathi Highlands, Dahlia joined me." right after a sentence there: "Dahlia joined me.")
    for _, form in ipairs({"{p:" .. place .. "}", place}) do
        for _, art in ipairs({"the ", ""}) do
            local rest = sentence:match("^In " .. art .. Esc(form) .. ", (.+)$")
            if rest then return (rest:gsub("^%l", string.upper)) end
        end
        -- ("the defense of Hammerfall" a sentence after Hammerfall: "the defense there")
        for _, work in ipairs({"defense", "defence", "campaign", "work", "trouble", "business"}) do
            for _, art in ipairs({"the ", ""}) do
                local x, y = sentence:find(" " .. work .. " of " .. art .. form, 1, true)
                if x and not sentence:sub(y + 1, y + 2):match("^ %u") then return sentence:sub(1, x) .. work .. " there" .. sentence:sub(y + 1) end
            end
        end
    end
    -- ("We were home again in Brill, with its tavern." after arriving in Brill: nothing new)
    if (sentence:find("^We were home again in ") or sentence:find("^I was home again in ")) and Plain(sentence):find(place, 1, true) then
        return ""
    end
    -- ("From the Wailing Caverns, we went on ..." after a sentence there)
    for _, form in ipairs({"{p:" .. place .. "}", place}) do
        for _, art in ipairs({"the ", ""}) do
            local head = "From " .. art .. form .. ", "
            if sentence:sub(1, #head) == head then return "From there, " .. sentence:sub(#head + 1) end
        end
    end
    local count = select(2, Plain(sentence):gsub(Esc(place), ""))
    if count ~= 1 then return sentence end
    if sentence:match("^[IW]e? w[ae][sr]e? back in ") then return sentence end
    for _, form in ipairs({"{p:" .. place .. "}", place}) do
        -- ("into" is a way in, not a place: "We went into X" stays)
        for _, prep in ipairs({"from", "in", "at"}) do
            for _, art in ipairs({"the ", ""}) do
                local phrase = " " .. prep .. " " .. art .. form
                local x, y = sentence:find(phrase, 1, true)
                -- (not as the sentence's own opening: "In Brill, ..." keeps the name; a name that
                -- goes on, "the Vile Reef Tower", is another place)
                if x and x > 1 and not sentence:sub(y + 1, y + 2):match("^ %u") then
                    return sentence:sub(1, x - 1) .. " there" .. sentence:sub(y + 1)
                end
            end
        end
    end
    return sentence
end
-- "We went on to X." when X is where the chapter already is (the last place it named).
function P.Already(sentence, lastPlace)
    local place = sentence:match("^We went on to (.-)%.$") or sentence:match("^I went on to (.-)%.$")
    local mark = place and place:match("{p:([^}]+)}")
    if mark and mark == lastPlace then return "" end
    return sentence
end

-- After a pastime told in a place of its own ("I spent two hours fishing at Tarren Mill"), a
-- join "there" would put the companion at the fishing spot: the join keeps no place.
local PASTIME = {"^I spent .- fishing at ", "^I fished at ", "^I spent .- mining in ", "^I mined in ", "^I spent .- picking herbs in ",
    "^I gathered herbs in ", "^I spent .- skinning in ", "^I skinned beasts in "}
function P.AfterPastime(prev, sentence)
    local pastime = false
    for _, p in ipairs(PASTIME) do if prev:find(p) then pastime = true end end
    if not pastime then return sentence end
    if sentence:find(" joined me there%.$") or sentence:find(" caught up with me there%.$") or sentence:find(" joined us there%.$") then
        return (sentence:gsub(" there%.$", "."))
    end
    local who = sentence:match("^There, (.- joined me)%.$") or sentence:match("^There, (.- caught up with me)%.$")
    if who then return who:gsub("^%l", string.upper) .. "." end
    return sentence
end

-- 5. A level on someone else's words --------------------------------------------------------------
local SPEECH = {"pleaded", "said", "asked", "told", "begged", "called", "thought", "hoped", "wanted", "admitted", "warned", "promised", "saying"}
function P.LevelClause(sentence)
    local body, level = sentence:match("^(.-), and level (%w+) came with it%.$")
    if not body then return sentence end
    local lead = body:match("^(%a+)")
    if lead == "We" or lead == "I" or lead == "Then" then return sentence end
    local speech = false
    for _, verb in ipairs(SPEECH) do if body:find("%f[%a]" .. verb .. "%f[%A]") then speech = true end end
    if not speech then return sentence end
    return body .. ". I reached level " .. level .. "."
end

-- 6. Names with a colon -------------------------------------------------------------------------------
-- ("Excavation Site: Wetlands" -> "the Wetlands Excavation Site"; prose has no colons, so a
-- capital phrase, a colon and a capital word is a name)
function P.Colons(text)
    local source = text
    text = source:gsub("(){p:([^}:]+): ([^}]+)}", function(at, head, tail)
        local before = source:sub(math.max(1, at - 4), at - 1):lower()
        local the = before:find("the $") and "" or (source:sub(math.max(1, at - 2), at - 1):match("[%.!?] $") or at == 1) and "The " or "the "
        return the .. "{p:" .. tail .. " " .. head .. "}"
    end)
    text = text:gsub("(%a*)( ?)(%u[%a']* %u[%a']*): (%u[%a']*)", function(word, space, head, tail)
        if word:lower() == "the" then return word .. space .. tail .. " " .. head end
        local the = (word == "" and space == "") and "The " or "the "
        return word .. space .. the .. tail .. " " .. head
    end)
    return text
end

-- "We went to the Alterac Mountains on an errand." with no one named, and the next sentence
-- takes us there: the bare errand says nothing the road does not.
function P.BareErrand(sentence, nextSentence)
    local place = sentence:match("^We %a+ to (.-) on an errand%.$") or sentence:match("^I %a+ to (.-) on an errand%.$")
    if not place or not nextSentence then return sentence end
    local plain = Plain(place):gsub("^the ", "")
    if Plain(nextSentence):find(plain, 1, true) then return "" end
    return sentence
end

-- (the last place said, not counting the foes, who are marked as names too)
-- (a marked name counts as where we are only after a word that puts us there: "in", "to", "into",
-- "from", "the", "left"...; "kept {p:Mutanus} from us" names a foe, not a place)
local LOCATIVE = {"in", "at", "to", "into", "from", "of", "through", "for", "near", "by", "toward", "towards", "the", "left", "reached", "came", "entered", "across", "on", "under", "down", "up", "beyond", "past", "around"}
local function Locative(sentence, at)
    if at == 1 then return true end
    local before = sentence:sub(1, at - 1)
    local word = before:match("(%a+) $")
    if not word then return before:match("[,;] $") ~= nil end
    word = word:lower()
    for _, w in ipairs(LOCATIVE) do if w == word then return true end end
    return false
end
local function LastPlaceOf(sentence, foes)
    local last
    for at, p, after in sentence:gmatch("(){p:([^}]+)}(%p?)") do
        if not foes[p] and after ~= "'" and Locative(sentence, at) then last = p end
    end
    return last
end

-- "We saw The Drowned City through." in a paragraph about the Drowned City: a quest named after
-- the place says nothing the place does not.
function P.BareTitle(sentence, paragraph)
    local title = sentence:match("^We saw {q:(.-)} through%.$") or sentence:match("^I saw {q:(.-)} through%.$")
    if not title then return sentence end
    local bare = title:gsub("^The ", "")
    for p in paragraph:gmatch("{p:([^}]+)}") do if p == title or p == bare then return "" end end
    return sentence
end

-- 7-14. The rules of flow (2026-11-29) ------------------------------------------------------------

-- 8. A crossing told twice. The voyage line ("We took the boat across the sea to the Eastern
-- Kingdoms.") goes when one of the next three sentences tells the crossing in the quest's own
-- words, with the port or the landing in it.
local VOYAGE = {"^[IW]e? took the %a+ across the sea to .-%.$", "^The %a+ carried [mu][es] over the sea to .-%.$",
    "^A ship carried [mu][es] across the sea to .-%.$", "^[IW]e? sailed to .-%.$", "^[IW]e? rode a zeppelin to .-%.$"}
local CROSSED = {"took the ship", "took the boat", "took ship", "sailed", "landed in", "landed at", "across the sea", "over the sea"}
function P.VoyageTwice(flat)
    for i, item in ipairs(flat) do
        if Any(item.s, VOYAGE) then
            for j = i + 1, math.min(#flat, i + 3) do
                if Any(Plain(flat[j].s):lower(), CROSSED) then item.s = ""; break end
            end
        end
    end
end

-- 14. The hearthstone that brought us home (the end of an expedition) is not told again as the
-- next move: "our hearthstones brought us home, ..." then "Our hearthstones carried us back to Brill."
local HEARTH_MOVE = {"^Our hearthstones carried us back to .-%.$", "^Our hearthstones took us back to .-%.$", "^My hearthstone took me back to .-%.$",
    "^We used our hearthstones to go back to .-%.$", "^I used my hearthstone to go back to .-%.$", "^My hearthstone carried me back to .-%.$",
    "^We used our hearthstones, and were back in .-%.$", "^I used my hearthstone, and was back in .-%.$", "^Once more our hearthstones .-%.$"}
function P.HearthTwice(flat)
    for i = 1, #flat - 1 do
        local low = Plain(flat[i].s):lower()
        if (low:find("hearthstones? brought [mu][es] home") or low:find("hearthstones? took [mu][es] home")) and flat[i + 1].s ~= "" and Any(flat[i + 1].s, HEARTH_MOVE) then
            flat[i + 1].s = ""
            -- (and "We were home again in Brill, with its tavern" after it says it a third time)
            local third = flat[i + 2]
            if third and (third.s:find("^We were home again in ") or third.s:find("^I was home again in ")) then third.s = "" end
        end
    end
end

-- 10. A cave inside a dungeon run: the paragraph took us into the dungeon already, and the cave
-- line (the mine or hollow the run passed through) says nothing more.
local CAVE = {"^[IW]e? found [mo]u?[yr] way into {p:[^}]+}%.$", "^[IW]e? followed the tunnels into {p:[^}]+}%.$", "^I went down into {p:[^}]+}%.$",
    "^I made my way into {p:[^}]+}%.$", "^I went into {p:[^}]+}%.$", "^[IW]e? went underground, into {p:[^}]+}%.$",
    "^[IW]e? spent a while underground, in {p:[^}]+}%.$", "^[IW]e? went down into {p:[^}]+} and spent a while in the dark%.$"}
local ENTER = {"went into {p:", "went down into {p:", "went back into {p:", "were back in {p:", "going into {p:", "went into the {p:",
    "went down into the {p:", "went back into the {p:", "were back in the {p:", "going into the {p:", "went down into the barrows of",
    "went into the tunnels of", "made our way down into", "made my way down into", "^Next came the {p:", "^Then we went into", "run through"}
local LEFT_RUN = {"came back out into", "came out of the dark into", "were back out in", "was back out in", "hearthstone", "came up out of", "rode the lift back up",
    "went on to {p:", "left the {p:", "left {p:", "flew to", "took the zeppelin", "took the boat", "zeppelin carried", "ship carried"}
function P.CaveInRun(flat)
    local entered = false
    for _, item in ipairs(flat) do
        local sentence = item.s
        if sentence ~= "" then
            if entered and Any(sentence, CAVE) then
                item.s = ""
            else
                local tail = sentence:match("^(Then we went into {p:[^}]+}), and I found my way into {p:[^}]+}%.$")
                if tail then item.s = tail .. "." end
                if entered and Any(sentence, LEFT_RUN) then entered = false end
                if Any(sentence, ENTER) then entered = true end
            end
        end
    end
end

-- 13b. A sight of a place told just before "We came to X for the first time, where ..." is told twice.
function P.LoreThenFirst(flat)
    for i = 1, #flat - 1 do
        local a, b = flat[i].s, flat[i + 1].s
        local place = b:match("^[IW]e? came to ({p:[^}]+}) for the first time, where ") or b:match("^[IW]e? came to the ({p:[^}]+}) for the first time, where ")
        if place and a:find(place, 1, true) and not a:match("^[IW]e? ") and not a:match("^{n:") then flat[i].s = "" end
    end
end

-- 10b. A pastime inside the run goes with the way out: "I mined eight veins. We came out of the
-- dark into Westfall again." -> "I mined eight veins before we came out of the dark into Westfall again."
local EXIT = {"^We came back out into ", "^I came back out into ", "^We came out of the dark into ", "^I came out of the dark into ",
    "^Then we were back out in ", "^Then I was back out in "}
function P.PastimeBeforeExit(a, b)
    if not b or not a:match("^I %a+ [%a%-]+ %a+%.$") then return nil end
    if not Any(Plain(a):lower(), {"^i mined ", "^i caught ", "^i picked ", "^i gathered ", "^i skinned "}) then return nil end
    if not Any(b, EXIT) then return nil end
    return a:gsub("%.$", "") .. " before " .. Lower1((b:gsub("^Then ", "")))
end

-- 10c. The way out told twice: "... before we were back out in the Barrens. Marrow was gone by then. We came
-- back out into the Barrens." keeps the first.
function P.ExitTwice(flat)
    for i = 1, #flat do
        local s = flat[i].s
        local place = s ~= "" and Any(s, EXIT) and s:match("{p:([^}]+)}%.$")
        if not place and s ~= "" then place = s:match(" before [wI]e? ?[%a ]- back out in t?h?e? ?{p:([^}]+)}%.$") or s:match(" before [wI]e? ?came [%a ]-into t?h?e? ?{p:([^}]+)}") end
        if place then
            for j = i + 1, math.min(#flat, i + 3) do
                local t = flat[j].s
                if t ~= "" and Any(t, EXIT) and (t:find("{p:" .. place .. "}%.$") or t:find("{p:" .. place .. "} again%.$")) then flat[j].s = "" end
            end
        end
    end
end

-- 9. A join straight before the same person's leaving, and a leaving before the road on.
function P.JoinThenLeave(a, b)
    local name = a:match("^({n:[^}]+}) joined us there%.$") or a:match("^({n:[^}]+}) joined me there%.$")
    if not name then return nil end
    local who = b:match("^(.-) left us%.$") or b:match("^(.-) left me%.$")
    if not who or not who:find(name, 1, true) or Words(who) > 5 then return nil end
    return a:gsub("%.$", "") .. ", and then " .. who .. " left."
end
function P.LeftThenOn(a, b)
    local who = a:match("^({n:[^}]+}) left us%.$") or a:match("^({n:[^}]+}) left me%.$")
    if not who or not b then return nil end
    if not (b:match("^I %a+ ") or b:match("^{n:[^}]+} and I %a+ ") or b:match("^We %a+ ") or b:match("^Our hearthstones ") or b:match("^My hearthstone ")) then return nil end
    if b:find("^I had ") or b:find("^We had ") or Deathly(b) or Words(b) > 28 then return nil end
    return "After " .. who .. " left, " .. Lower1(b)
end

-- 3b. "It was Shadetooth that killed me. We brought down Shadetooth." -> one sentence, for a named foe too.
function P.KilledThenFell(a, b)
    local foe = a:match("^It was ({p:[^}]+}) that killed me%.$") or a:match("^({p:[^}]+}) killed me%.$") or a:match("^It was ({p:[^}]+}) that killed me, .-%.$")
        or a:match("^({p:[^}]+}) got the better of me%.$") or a:match("^({p:[^}]+}) finished me%.$") or a:match("^({p:[^}]+}) cut me down%.$")
        or a:match("^({p:[^}]+}) struck me down%.$") or a:match("^({p:[^}]+}) brought me down%.$")
    if not foe or not b then return nil end
    -- (a foe of a kind, "the Arcane Anomaly", takes "it" in the article rule instead)
    if P.Generic(Plain(foe)) then return nil end
    if b == "We brought down " .. foe .. "." or b == "We brought down the " .. foe .. "." then return a:gsub("%.$", "") .. ", but we brought " .. foe .. " down in the end." end
    if b == foe .. " fell." or b == "The " .. foe .. " fell." then return a:gsub("%.$", "") .. ", but " .. foe .. " fell in the end." end
    if b == "We killed " .. foe .. "." or b == "We killed the " .. foe .. "." then return a:gsub("%.$", "") .. ", but we killed " .. foe .. " in the end." end
    return nil
end

-- 15. A rare beast seen, a sentence of six words, joins the plain sentence before it: "...and we
-- crossed paths with Gul'gash, a rare beast."
local RARE = {"^[IW]e? crossed paths with .-, a rare beast%.$", "^[IW]e? came on .-, which few people ever see%.$", "^[IW]e? saw .-, and few people have%.$"}
function P.RareJoin(a, b)
    if not b or not Any(b, RARE) then return nil end
    if not a:match("^[IW]e? %a+ ") or Words(a) > 18 or Deathly(a) or Quoted(a) or a:find(" and ", 1, true) then return nil end
    -- (one clause of its own at most: "..., where Argo said he had seen the thing himself, and we crossed paths...")
    local _, commas = a:gsub(",", "")
    if commas > 1 then return nil end
    if Any(Plain(a):lower(), {"hearthstone", "flew", "zeppelin", "went on to", "left .* for", "joined", "caught up"}) then return nil end
    return a:gsub("%.$", "") .. ", and " .. Lower1(b)
end

-- 13. "We went on to Hammerfall. The defense of Hammerfall had been waiting a week." -> one sentence.
function P.WaitingThere(a, b)
    local place = a:match("^We went on to ({p:[^}]+})%.$") or a:match("^I went on to ({p:[^}]+})%.$") or a:match("^From there we went to ({p:[^}]+})%.$")
        or a:match("^We left {p:[^}]+} for ({p:[^}]+})%.$") or a:match("^We left the {p:[^}]+} for ({p:[^}]+})%.$")
    if not place or not b then return nil end
    local what, rest = b:match("^The (.-) of " .. Esc(place) .. " had been waiting (.-)%.$")
    if not what then what, rest = b:match("^The (.-) of the " .. Esc(place) .. " had been waiting (.-)%.$") end
    if not what or Words(what) > 4 then return nil end
    return a:gsub("%.$", "") .. ", where the " .. what .. " had been waiting " .. rest .. "."
end

-- 11. A raise is told after the death it answers: the raise sentence of a paragraph with no
-- death told before it moves behind the first death told after it.
local RAISE = {"brought me back", "raised me", "prayed me back", "stopped to raise me", "me back from death", "me back to my feet", "me back on my feet", "stopped for me", "owed the rest of"}
local MYDEATH = {"killed me", "finished me", "struck me down", "cut me down", "brought me down", "end of me", "better of me",
    "%f[%a]I died", "%f[%a]I drowned", "%f[%a]I fell", "beat us", "beat me", "went badly", "went against", "cost me a death", "fell to %u", "%f[%a]I lost"}
function P.RaiseAfterDeath(s)
    for i = 1, #s do
        local plain = Plain(s[i])
        if Any(plain, RAISE) and not Any(plain, MYDEATH) then
            local before = false
            for j = 1, i - 1 do if Any(Plain(s[j]), MYDEATH) then before = true end end
            if not before then
                for j = i + 1, #s do
                    if Any(Plain(s[j]), MYDEATH) then
                        local raise = table.remove(s, i)
                        table.insert(s, j, raise)
                        return
                    end
                end
            end
        end
    end
end

-- 13c. "In the Wailing Caverns, Nalpak kept watch ..." inside the paragraph that is in the Wailing Caverns.
function P.InPlace(sentence, lastPlace)
    if not lastPlace then return sentence end
    for _, form in ipairs({"{p:" .. lastPlace .. "}", lastPlace}) do
        for _, art in ipairs({"the ", ""}) do
            local rest = sentence:match("^In " .. art .. Esc(form) .. ", (.+)$")
            if rest and Words(rest) >= 4 then return (rest:gsub("^%l", string.upper)) end
        end
    end
    return sentence
end

-- 13. The appositive that names the place again: "murlocs now lived in its ruins, the Vile Reef."
function P.Appositive(sentence, lastPlace)
    if not lastPlace then return sentence end
    for _, form in ipairs({"{p:" .. lastPlace .. "}", lastPlace}) do
        local head = sentence:match("^(.-), the " .. Esc(form) .. "%.$") or sentence:match("^(.-), " .. Esc(form) .. "%.$")
        if head and Words(head) >= 6 and not head:find(" and $") then return head .. "." end
    end
    return sentence
end

-- 12. Rhythm: never three short sentences in a row, never three opening on the same word.
-- Two neighbours that may join take ", and"; a sentence of three ", and" clauses ends after the
-- second. A join is made only where both halves are plain (no comma, list or quote, no death).
local SHORT = 8
local function Subject(sentence)
    return (Plain(sentence):match("^(%a+)"))
end
local function Join(a, b)
    local rest
    local sa, sb = Subject(a), Subject(b)
    if (sb == "We" or sb == "I") and sa == sb then rest = b:gsub("^%a+ ", "") -- the same subject once
    else rest = Lower1(b) end
    -- (a place both halves name, braced or plain, is "there" the second time: "I made spears from the
    -- woodpiles of Turner's Logging Camp, and took the lumberjacks' axes there")
    for name in Plain(a):gmatch("%u[%w']+[%u%w' ]*%u[%w']+") do
        if #name >= 8 then
            for _, prep in ipairs({"from", "at", "in", "to"}) do
                for _, form in ipairs({"{p:" .. name .. "}", name}) do
                    local x, y = rest:find(" " .. prep .. " " .. form, 1, true)
                    if x and (y == #rest or rest:sub(y + 1, y + 1):match("[%.,]")) then rest = rest:sub(1, x) .. "there" .. rest:sub(y + 1) end
                end
            end
        end
    end
    local comma = (Words(a) < 6 and Words(b) < 6 and sa == sb) and " and " or ", and "
    return a:gsub("%.$", "") .. comma .. rest
end
local function MayJoin(a, b, most)
    if not a or not b or a == "" or b == "" then return false end
    if not Joinable(a) or not Joinable(b) then return false end
    local sb = Subject(b)
    if sb ~= "We" and sb ~= "I" then return false end
    if b:find("^I had ") or b:find("^We had ") then return false end
    if Words(a) + Words(b) > (most or 18) then return false end
    -- (a move is its own sentence: the hearthstone, a flight, the road on never take the work after them)
    local MOVES = {"hearthstone", "flew to", "zeppelin", "went on to", "^[iw]e? left .* for ", "took the boat", "took the ship", "a flight took", "carried [mu][es] ", "^from there", "went back to", "came to the", "came into"}
    if Any(Plain(a):lower(), MOVES) or Any(Plain(b):lower(), MOVES) then return false end
    -- (a level line has its own joins in the teller; a feeling or a first stands alone)
    if Any(Plain(a):lower(), {"level %d", "level %a+%.$", "first time", "had never", "new to me", "swam", "swim"}) or Any(Plain(b):lower(), {"level %d", "level %a+%.$", "first time", "had never", "new to me", "swam", "swim"}) then return false end
    -- (an opening on the hour or the day stays its own sentence)
    if Plain(a):find("^The next day") or Plain(a):find("^The day after") or Plain(a):find("^A day later") then return false end
    return true
end
function P.Rhythm(out)
    -- three short in a row
    local i = 1
    while i <= #out - 2 do
        if Words(out[i]) <= SHORT and Words(out[i + 1]) <= SHORT and Words(out[i + 2]) <= SHORT then
            if MayJoin(out[i], out[i + 1]) then
                out[i] = Join(out[i], out[i + 1]); table.remove(out, i + 1)
            elseif MayJoin(out[i + 1], out[i + 2]) then
                out[i + 1] = Join(out[i + 1], out[i + 2]); table.remove(out, i + 2)
            end
        end
        i = i + 1
    end
    -- two very short neighbours ("Then came Mutanus the Devourer. We killed it.")
    i = 1
    while i < #out do
        if Words(out[i]) <= 5 and Words(out[i + 1]) <= 4 and MayJoin(out[i], out[i + 1]) then
            out[i] = Join(out[i], out[i + 1]); table.remove(out, i + 1)
        else i = i + 1 end
    end
    -- three opening on the same word: the second and third join when they may (a little longer than
    -- the short joins, up to twenty words)
    i = 1
    while i <= #out - 2 do
        local w = Subject(out[i])
        if w and (w == "I" or w == "We") and Subject(out[i + 1]) == w and Subject(out[i + 2]) == w and MayJoin(out[i + 1], out[i + 2], 20) then
            out[i + 1] = Join(out[i + 1], out[i + 2]); table.remove(out, i + 2)
        end
        i = i + 1
    end
    -- three ", and" clauses: the sentence ends after the second
    for k, sentence in ipairs(out) do
        local _, n = sentence:gsub(", and ", "")
        if n >= 2 and not Quoted(sentence) and not Deathly(sentence) then
            local head, tail = sentence:match("^(.-, and .-, and )(.+)$")
            if head and tail then
                -- (the last clause stands on its own: it opens on I, we, a name or a plain subject)
                local lead = tail:match("^(%a+)")
                if (tail:find("^{n:") or lead == "I" or lead == "we" or lead == "the" or lead == "all" or lead == "after" or lead == "then" or lead == "there") and Words(tail) >= 4 then
                    out[k] = head:gsub(", and $", ".") .. " " .. Cap1(tail)
                end
            end
        end
    end
end

-- 13. The chapter's last sentence, where the night ended: " in X" is " there" when X is the place
-- named last before it ("My hearthstone took me back to the Undercity. ... The night ended back in
-- the Undercity." -> "The night ended there.").
local CLOSING = {"The night ended", "stopped for the night", "stopped at last", "called it a night", "slept there", "slept at", "slept in", "stopped in"}
function P.CloseThere(sentence, lastPlace)
    if not lastPlace or not Any(sentence, CLOSING) then return sentence end
    for _, form in ipairs({"{p:" .. lastPlace .. "}", lastPlace}) do
        for _, art in ipairs({"the ", ""}) do
            local phrase = " in " .. art .. form
            local x, y = sentence:find(phrase, 1, true)
            if x and not sentence:sub(y + 1, y + 2):match("^ %u") then
                -- (nothing of the sentence before the phrase names another place)
                local before = sentence:sub(1, x - 1)
                if not before:find("{p:", 1, true) or Plain(before):find(Plain(form), 1, true) then
                    return (before:gsub(" back$", "")) .. " there" .. sentence:sub(y + 1)
                end
            end
        end
    end
    return sentence
end

-- The places a chapter names, as marked ({p:...}); a sentence that names one plain still names it.
local function KnownPlaces(text)
    local list, seen = {}, {}
    for p in text:gmatch("{p:([^}]+)}") do if not seen[p] then seen[p] = true; list[#list + 1] = p end end
    table.sort(list, function(a, b) return #a > #b end)
    return list
end
local function LastPlacePlain(sentence, places, foes)
    local plain, best, at = Plain(sentence), nil, 0
    for _, p in ipairs(places) do
        if not foes[p] then
            local from, x = 1, nil
            while true do
                local s_, e_ = plain:find(p, from, true)
                if not s_ then break end
                -- (only where the sentence puts us: "in X", "at X", "to X", "into X"; "north of X" is not X)
                local lead = plain:sub(1, s_ - 1):match("(%a+) t?h?e? ?$") or ""
                if lead == "in" or lead == "at" or lead == "to" or lead == "into" or lead == "reached" then x = s_ end
                from = e_ + 1
            end
            if x and x > at then best, at = p, x end
        end
    end
    return best
end

-- The chapter, paragraph by paragraph. `names`: the day's foes and bosses (plain names).
function P.Apply(text, names)
    if type(text) ~= "string" or text == "" then return text end
    local generic, foes = {}, {}
    for _, name in ipairs(names or {}) do
        foes[name] = true
        if P.Generic(name) and not generic[name] then generic[name] = true; generic[#generic + 1] = name end
    end
    table.sort(generic, function(a, b) return #a > #b end)
    text = P.Colons(text)
    local places = KnownPlaces(text)
    local all = {}
    for paragraph in (text .. "\n\n"):gmatch("(.-)\n\n") do
        if paragraph ~= "" then all[#all + 1] = P.Sentences(paragraph) end
    end
    -- (the chapter as one list, for the rules that look across paragraphs)
    local flat = {}
    for pi, s in ipairs(all) do for i = 1, #s do flat[#flat + 1] = {s = s[i], pi = pi, i = i} end end
    P.VoyageTwice(flat)
    P.HearthTwice(flat)
    P.CaveInRun(flat)
    P.LoreThenFirst(flat)
    P.ExitTwice(flat)
    for _, item in ipairs(flat) do all[item.pi][item.i] = item.s end
    for _, s in ipairs(all) do
        for i = #s, 1, -1 do if s[i] == "" then table.remove(s, i) end end
        P.RaiseAfterDeath(s)
    end
    local paragraphs, lastPlace, lastSentence = {}, nil, nil
    for pi, s in ipairs(all) do
        local out = {}
        local i = 1
        while i <= #s do
            local sentence = s[i]
            if i == 1 and #paragraphs == 0 and s[2] then
                local folded = P.FoldOpening(sentence, s[2])
                if folded then sentence = folded; i = i + 1 end
            end
            local nextSentence = s[i + 1] or (all[pi + 1] and all[pi + 1][1])
            -- (two neighbours that are one sentence: the join and the leaving, the leaving and the
            -- road on, the move and the work waiting there, the pastime and the way out)
            local pair = s[i + 1] and (P.JoinThenLeave(sentence, s[i + 1]) or P.LeftThenOn(sentence, s[i + 1])
                or P.WaitingThere(sentence, s[i + 1]) or P.PastimeBeforeExit(sentence, s[i + 1]) or P.KilledThenFell(sentence, s[i + 1])
                or P.RareJoin(sentence, s[i + 1]))
            if pair then sentence = pair; i = i + 1; nextSentence = s[i + 1] or (all[pi + 1] and all[pi + 1][1]) end
            sentence = P.Alone(sentence, s[i + 1], s[i + 2]) or sentence
            sentence = P.BareErrand(sentence, nextSentence)
            if sentence ~= "" then sentence = P.BareTitle(sentence, table.concat(s, " ")) end
            if sentence ~= "" and lastSentence then sentence = P.AfterPastime(lastSentence, sentence) end
            -- ("...caught up with me there. There, Marrow joined us." -> "Marrow joined us.")
            if sentence ~= "" and lastSentence and lastSentence:find(" there%.$") and sentence:find("^There, ") then
                sentence = Cap1(sentence:sub(8))
            end
            if sentence ~= "" and #out > 0 then sentence = P.There(out[#out], sentence) end
            if sentence ~= "" then sentence = P.Appositive(sentence, lastPlace) end
            if sentence ~= "" then sentence = P.InPlace(sentence, lastPlace) end
            if sentence ~= "" then sentence = P.Already(sentence, lastPlace) end
            if sentence ~= "" then
                out[#out + 1] = P.LevelClause(sentence)
                lastSentence = sentence
                lastPlace = LastPlaceOf(sentence, foes) or LastPlacePlain(sentence, places, foes) or lastPlace
            end
            i = i + 1
        end
        local joined = table.concat(out, " ")
        if #generic > 0 then joined = P.Articles(joined, generic) end
        if joined ~= "" then
            out = P.Sentences(joined)
            P.Rhythm(out)
            paragraphs[#paragraphs + 1] = table.concat(out, " ")
        end
    end
    -- (the last sentence of the chapter, where the night ended)
    if #paragraphs > 0 then
        local sentences = P.Sentences(paragraphs[#paragraphs])
        if #sentences > 1 then
            local before = table.concat(paragraphs, " ", 1, #paragraphs - 1) .. " " .. table.concat(sentences, " ", 1, #sentences - 1)
            local place
            for p in before:gmatch("{p:([^}]+)}") do if not foes[p] then place = p end end
            local closed = P.CloseThere(sentences[#sentences], place)
            if closed ~= sentences[#sentences] then
                sentences[#sentences] = closed
                paragraphs[#paragraphs] = table.concat(sentences, " ")
            end
        end
    end
    return table.concat(paragraphs, "\n\n")
end
