-- The last read of a chapter of your own book (JournalSelfPolish.lua), rule by rule, on the
-- sentences of Alberich's book that read wrong on 2026-11-24.
-- Run from the client root: lua5.1 Interface/AddOns/CompanionJournal/tests/Polish.lua
local root = "Interface/AddOns/CompanionJournal/"
local A = {}
assert(loadfile(root .. "JournalSelfPolish.lua"))("CompanionJournal", A)
local P = A.SelfPolish
local checks = 0
local function same(got, want, label)
    checks = checks + 1
    if got ~= want then error(label .. "\n  got:  " .. tostring(got) .. "\n  want: " .. tostring(want), 2) end
end

-- 1. An opening that only says where you were, then leaving it: one sentence, yours.
same(P.Apply("Monday evening I set out again in the {p:Undercity}. We left the {p:Undercity} for the {p:Arathi Highlands}, where {n:Dahlia} caught up with me."),
    "Monday evening, I left the {p:Undercity} for the {p:Arathi Highlands}, where {n:Dahlia} caught up with me.", "opening folded")
same(P.Apply("The next day, I was still in {p:Orgrimmar}. I spoke with Thrall."),
    "The next day, I was still in {p:Orgrimmar}. I spoke with Thrall.", "an opening with work there stays")

-- 2. Alone until someone joined.
same(P.Apply("We left {p:Thunder Bluff} for {p:Thousand Needles}, where {n:Dahlia} joined me."),
    "I left {p:Thunder Bluff} for {p:Thousand Needles}, where {n:Dahlia} joined me.", "we before the join")
same(P.Apply("We left {p:Brill} with {n:Marrow} for the {p:Undercity}, where {n:Dahlia} joined me."),
    "We left {p:Brill} with {n:Marrow} for the {p:Undercity}, where {n:Dahlia} joined me.", "someone already with me: we")

-- 3. Foes by what they are.
same(P.Apply("{p:Arcane Anomaly} killed me. {p:Arcane Anomaly} fell. We killed Relic Guardian.", {"Arcane Anomaly", "Relic Guardian"}),
    "The {p:Arcane Anomaly} killed me, but it fell in the end. We killed the Relic Guardian.", "the generic foe")
same(P.Apply("{p:Mutanus the Devourer} fell. {p:Lord Cobrahn} fell.", {"Mutanus the Devourer", "Lord Cobrahn"}),
    "{p:Mutanus the Devourer} fell. {p:Lord Cobrahn} fell.", "a name of its own keeps no article")
same(P.Apply("A {p:Rumbling Exile} ran.", {"Rumbling Exile"}), "A {p:Rumbling Exile} ran.", "an article already there")
same(P.Generic("Shade of the Archmage"), true, "a kind of someone")
same(P.Generic("Lyn the Ignored"), false, "an epithet")

-- 4. A place again in the next sentence.
same(P.Apply("We swam a long way out into the {p:Vile Reef}. We took a shard of Gri'lek's tablet from the Vile Reef."),
    "We swam a long way out into the {p:Vile Reef}. We took a shard of Gri'lek's tablet there.", "there")
same(P.Apply("Our hearthstones carried us back to {p:Brill}. We were home again in {p:Brill}, with its tavern. Next came the {p:Hillsbrad Foothills}."),
    "Our hearthstones carried us back to {p:Brill}. Next came the {p:Hillsbrad Foothills}.", "home again, said once")
same(P.Apply("We thinned the deviate spawn in the Wailing Caverns. From the {p:Wailing Caverns}, we went on to the {p:Barrens}."),
    "We thinned the deviate spawn in the Wailing Caverns. From there, we went on to the {p:Barrens}.", "from there")

-- 5. A level on someone else's words.
same(P.Apply("A woman inside pleaded with us to spare her, and level 36 came with it."),
    "A woman inside pleaded with us to spare her. I reached level 36.", "the level apart")
same(P.Apply("We brought down {p:Ghamoo-ra}, and level 23 came with it."),
    "We brought down {p:Ghamoo-ra}, and level 23 came with it.", "a deed keeps its level")

-- 6. A name with a colon.
same(P.Apply("We left {p:Tarren Mill} for {p:Excavation Site: Wetlands}. We went into Excavation Site: Wetlands."),
    "We left {p:Tarren Mill} for the {p:Wetlands Excavation Site}. We went into the Wetlands Excavation Site.", "colon names")

-- After a pastime, a join keeps no place; a bare errand to where the next sentence goes is dropped.
same(P.Apply("I fished at {p:Tarren Mill} for two hours, and caught over a hundred fish.\n\n{n:Marrow} caught up with me there."),
    "I fished at {p:Tarren Mill} for two hours, and caught over a hundred fish.\n\n{n:Marrow} caught up with me.", "join after a pastime")
same(P.Apply("We went to the {p:Alterac Mountains} on an errand.\n\nWe left the {p:Hillsbrad Foothills} for the {p:Alterac Mountains}."),
    "We left the {p:Hillsbrad Foothills} for the {p:Alterac Mountains}.", "bare errand")

same(P.Apply("{p:Brinescale Sorceress} killed me. {p:Scarlet Centurion} fell.", {"Brinescale Sorceress", "Scarlet Centurion"}),
    "The {p:Brinescale Sorceress} killed me. The {p:Scarlet Centurion} fell.", "more kinds")
same(P.Apply("Then we went into the {p:Drowned City}. We saw {q:The Drowned City} through. We left."),
    "Then we went into the {p:Drowned City}. We left.", "a quest named after the place")

-- The second read (2026-11-29): the rules of flow.
-- 7. An opening that only says where you were, then someone joining you there: one sentence.
same(P.Apply("A day later, I was still in {p:Thunder Bluff}. {n:Dahlia} joined me there. We used our hearthstones, and were back in the {p:Sepulcher}."),
    "A day later, I was still in {p:Thunder Bluff}, where {n:Dahlia} joined me. We used our hearthstones, and were back in the {p:Sepulcher}.", "opening and join")
same(P.Apply("Monday evening I set out again in the {p:Undercity}. After the {p:Undercity} came the {p:Arathi Highlands}, where {n:Dahlia} joined me."),
    "Monday evening, I left the {p:Undercity} for the {p:Arathi Highlands}, where {n:Dahlia} joined me.", "opening and after-came")
-- 8. A crossing told twice keeps the one with the port in it.
same(P.Apply("There, {n:Dahlia} joined me. We took the boat across the sea to the {p:Eastern Kingdoms}.\n\nInnkeeper Fizzgrimble gave us a sealed crate. We took the ship from Steamwheedle Port and landed in the {p:Riverglades}, a land new to me."),
    "There, {n:Dahlia} joined me.\n\nInnkeeper Fizzgrimble gave us a sealed crate. We took the ship from Steamwheedle Port and landed in the {p:Riverglades}, a land new to me.", "voyage twice")
-- 9. A join straight before the leaving; a leaving before the road on.
same(P.Apply("The pride's leader came, and we brought its hide back to her. {n:Marrow} joined us there. {n:Dahlia} and {n:Marrow} left us."),
    "The pride's leader came, and we brought its hide back to her. {n:Marrow} joined us there, and then {n:Dahlia} and {n:Marrow} left.", "join then leave")
same(P.Apply("{n:Dahlia} left us. I went on by way of the {p:Undercity} and {p:Orgrimmar}, and called it a night in {p:Tanaris}."),
    "After {n:Dahlia} left, I went on by way of the {p:Undercity} and {p:Orgrimmar}, and called it a night in {p:Tanaris}.", "left then on")
-- 10. A cave inside a run goes; a pastime inside it goes with the way out.
same(P.Apply("With {n:Dahlia} and two more, I went into the tunnels of the {p:Deadmines}. {p:Rhahk'Zor} fell first. I found my way into {p:Ironclad Cove}. The Defias Brotherhood had lost its master. I mined eight veins. We came out of the dark into {p:Westfall} again."),
    "With {n:Dahlia} and two more, I went into the tunnels of the {p:Deadmines}. {p:Rhahk'Zor} fell first. The Defias Brotherhood had lost its master. I mined eight veins before we came out of the dark into {p:Westfall} again.", "cave and pastime in the run")
-- 11. A raise after the death it answers.
same(P.Apply("We went back in and tried again. {n:Shaeula} brought me back, though we had never met. {p:Herod} beat us the first time, and fell the second. Then we were back out in {p:Tirisfal Glades}."),
    "We went back in and tried again. {p:Herod} beat us the first time, and fell the second. {n:Shaeula} brought me back, though we had never met. Then we were back out in {p:Tirisfal Glades}.", "raise after death")
-- 12. Rhythm: two very short neighbours; three on the same word; three ", and" clauses.
same(P.Apply("{p:Lord Cobrahn} fell next. Then came {p:Mutanus the Devourer}. We killed it. The thing that had haunted Naralex's sleep was dead."),
    "{p:Lord Cobrahn} fell next. Then came {p:Mutanus the Devourer}, and we killed it. The thing that had haunted Naralex's sleep was dead.", "two short")
same(P.Apply("I spent Friday evening in {p:Orgrimmar} as well. I spoke with Thrall. I carried smooth rocks for the children's game behind Grommash Hold. I spent an hour mining."),
    "I spent Friday evening in {p:Orgrimmar} as well. I spoke with Thrall, and carried smooth rocks for the children's game behind Grommash Hold. I spent an hour mining.", "three on I")
same(P.Apply("The trail ended at an old barricade, its fire newly fed and its keeper gone, and we took the pack left there, and I was level 19 by the time I stopped in {p:Silverpine Forest}."),
    "The trail ended at an old barricade, its fire newly fed and its keeper gone, and we took the pack left there. I was level 19 by the time I stopped in {p:Silverpine Forest}.", "three and-clauses")
same(P.Apply("A plains creeper killed me, and {n:Dahlia} fell there too, and {n:Marrow} brought me back."),
    "A plains creeper killed me, and {n:Dahlia} fell there too, and {n:Marrow} brought me back.", "a death keeps its shape")
-- 13. A place named again: the appositive, the waiting lead, the last sentence.
same(P.Apply("We swam a long way out into the {p:Vile Reef}. Long ago a shudder of the earth had sunk an old troll city under the coast, and murlocs now lived in its ruins, the {p:Vile Reef}."),
    "We swam a long way out into the {p:Vile Reef}. Long ago a shudder of the earth had sunk an old troll city under the coast, and murlocs now lived in its ruins.", "appositive")
same(P.Apply("We went on to {p:Hammerfall}. The defense of {p:Hammerfall} had been waiting a week. Every fight there was close."),
    "We went on to {p:Hammerfall}, where the defense had been waiting a week. Every fight there was close.", "waiting there")
same(P.Apply("My hearthstone took me back to the {p:Undercity}. The work for Lydon was done. The night ended back in the {p:Undercity}."),
    "My hearthstone took me back to the {p:Undercity}. The work for Lydon was done. The night ended there.", "the night ended there")
same(P.Apply("I spent two hours mining in the {p:Arathi Highlands}. In the {p:Arathi Highlands}, {n:Dahlia} joined me."),
    "I spent two hours mining in the {p:Arathi Highlands}. {n:Dahlia} joined me.", "in the place, after the place")
-- 3b. A named foe that killed me and fell.
same(P.Apply("We brought down {p:Saltspine}. It was {p:Shadetooth} that killed me. We brought down {p:Shadetooth}. The {p:Relic Guardian} fell.", {"Shadetooth", "Relic Guardian"}),
    "We brought down {p:Saltspine}. It was {p:Shadetooth} that killed me, but we brought {p:Shadetooth} down in the end. The {p:Relic Guardian} fell.", "killed then fell")
-- 14. The hearthstone home, told once.
same(P.Apply("From the {p:Wetlands} our hearthstones brought us home, little more than an hour after we had set out.\n\nOur hearthstones carried us back to {p:Brill}. Next came the {p:Hillsbrad Foothills}."),
    "From the {p:Wetlands} our hearthstones brought us home, little more than an hour after we had set out.\n\nNext came the {p:Hillsbrad Foothills}.", "hearth twice")
same(P.Apply("I mined seven veins. Then we were back out in the {p:Barrens}. {n:Marrow} was gone by then. We came back out into the {p:Barrens}. We flew to {p:Thunder Bluff}."),
    "I mined seven veins before we were back out in the {p:Barrens}. {n:Marrow} was gone by then. We flew to {p:Thunder Bluff}.", "exit twice")
-- Round 2 (2026-11-29): a rare beast joins the sentence before it; a move never takes the work on ", and";
-- a marked name after "kept" is no place.
same(P.Apply("We carried it to {p:Powderfuse Port}, where Argo said he had seen the thing himself. We crossed paths with {p:Gul'gash}, a rare beast."),
    "We carried it to {p:Powderfuse Port}, where Argo said he had seen the thing himself, and we crossed paths with {p:Gul'gash}, a rare beast.", "rare beast joins")
same(P.Apply("We spent a good while at work there. We went on to the {p:Undercity}. A horse of my own came when I called."),
    "We spent a good while at work there. We went on to the {p:Undercity}. A horse of my own came when I called.", "a move stays its own sentence")
same(P.Apply("For once the {p:Wailing Caverns} kept {p:Mutanus} from us. In the {p:Wailing Caverns}, Nalpak kept watch over the caverns."),
    "For once the {p:Wailing Caverns} kept {p:Mutanus} from us. Nalpak kept watch over the caverns.", "a foe named is no place")
print("Polish: " .. checks .. " checks passed")
