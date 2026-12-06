# Companion Journal: changes

## 1.60.3 (2026-12-06)

- Each character's record carries its owner (the character's GUID). A record copied onto another character by another tool is never taken as theirs: they get a fresh record of their own, and nothing is written into the copy. Existing journals are only stamped, never rewritten.
- A companion kept by another character opens on that character's live journal: with two records of the same name (the beta Alberich and the live one), the one with the newest line comes first. Mime read Dahlia's 2 beta days instead of Alberich's book.

## 1.60.2 (2026-12-06)

- Faster login: lore notes are built when first read, in the background.
- Less work in fights: cheaper checks on health, casts, auras, mouseover and boss kills.
- Lore notes open faster.
- Same chapters, same notes.

## 1.60.1 (2026-12-03)

- Smoother play: a new line in your own journal no longer re-tells the whole book in the background. Finished chapters are kept as intended (the dungeon-run join wrote into the days, so they never matched). About 4x less background work per line.
- Fixed: a book told twice from the same days told a dungeon run twice over ("the deviate spawn ... and the deviate spawn").
- Less memory: two tellings kept per book instead of up to twelve.
- Settings labels in a few words ("Display names", "Tooltip notes", "Last seen", "Replay sounds").

## 1.60.0 (2026-11-29)

- Pictures in the page are photo prints glued in: a warm paper border, a soft shadow, a slight slant, held by glue, album corners or old tape, the same every time. The large card shows the same print. Setting: "Pictures glued in".
- The Atlas replay sounds like a pen on paper: the nib scratches while the road draws, dots for flights, and a quiet sound for deaths, levels, campfires, firsts, dungeons, inns, hearths and voyages. Same "Sounds" switch.
- The new-chapter notice is a slip torn from the book's paper, with the chapter's title, its first words and an ink Read.
- Your own book: smoother joins and paragraphs, a crossing told once, joins where the party began, the Drowned City as one run, a boss told once, the errand's giver named, no flat one-line sentences.
- Companion journals: the day line first, runs in order, two deaths in one sentence, places not named twice, chapters named for where the work was, the goblin boat to the Riverglades.

## 1.59.1 (2026-11-28)

- Fixed: the book stopped with an error after a /reload and at each fishing cast, on days where an errand closed a hand-over told earlier that day.

## 1.59.0 (2026-11-28)

- Gamepad: the page itself is a stop after the right-hand bookmarks (D-pad right from them). There a gold ring moves over its controls: the contents, Retell, Write and notes, every setting, a companion's card, the Add someone steps. A picks, B goes back to the bookmarks. On a setting with choices, left/right change the value. Every bookmark hop and button works as before (see docs/PAD.md)

## 1.58.0 (2026-11-28)

- The Riverglades told: 159 of its quests have their stories now (Whizzbuzz and the Eastsea pirates, Argo's sea monster, Neza's lion hunt, Scoutmaster Vargas, Friz Frazzlespark's crates, Tan'jani, Bolder'ok, Farholde and more), from Lore Forever's facts
- A stay of three errands or more the book has no words for keeps its place ("We found plenty of work in the Riverglades") instead of "by way of" it
- The goblin boat from Steamwheedle Port to the Riverglades is a boat, not a zeppelin (past crossings too)
- More foes take "the" (the Brinescale Sorceress, the Scarlet Centurion); a quest named after its place is not said twice

## 1.57.0 (2026-11-28)

- Level-up pictures show even when the chapter says the level in words ("level forty-two") or sums levels up; a picture with no mention goes at the chapter's end
- Pictures of the road, without interface (Frame Gambit's clean screenshot, never in combat): each campfire, a first visit to a land, and now and then a place found (at most one each half hour). Click the campfire or the first's mark on the Atlas for its card. Setting: "Pictures of campfires and new places"
- Gamepad: D-pad moves along the bookmarks (left/right to the other side, or the Companions/NPCs list), A opens; LT/RT the journal before or after; X opens or closes the Atlas; Y adds someone; B goes back. On the Atlas: D-pad picks a day, A opens it; on a day, LB/RB the day before or after, D-pad from mark to mark, A its picture or play

## 1.56.0 (2026-11-24)

- Your book, after a read of all of it:
  - an hour and more spent fishing, mining or gathering is told, with the place and the time ("I spent three hours fishing at Shadowprey Village, and caught nearly three hundred fish")
  - an opening that only said where you still were folds into leaving it ("Monday evening, I left the Undercity for ...")
  - "I", not "we", on a road travelled before anyone joined
  - foes that are only what they are take "the" (the Relic Guardian, the Arcane Anomaly); "X killed me. X fell." is one sentence
  - a place said again in the next sentence is "there"; "home again in Brill" after arriving in Brill is dropped
  - a level is never tacked onto someone else's words
  - dungeon names with a colon read as prose ("the Wetlands Excavation Site")
  - no more "took a lot of killing" or "on an errand" filler
  - "new to me" only on a first visit
  - numbers to 999 in words; a thing made twice is named once

## 1.55.10 (2026-11-24)

- Without WoW Helper, pictures leave no trace: no screenshot taken, no links in chapters, no cards

## 1.55.9 (2026-11-22)

- A moment's photo opens as large as the Atlas map, the whole screenshot over the paper (needs WoW Helper's large copies; the thumbnail until then)

## 1.55.9 (2026-11-22)

- Your own book: two errors while telling some days fixed (a level after several hand-ins, a walk with no stop after)

## 1.55.8 (2026-11-21)

- Minimap button: a red glass bead in the ring for something new, softly glowing (was a flat red square)

## 1.55.7 (2026-11-21)

- Pinned journals kept when someone is missing a moment; the companions lost on 20 Nov are pinned again (close ones seen this week)
- Map: a first says which ("First zeppelin", "First sight of ...")

## 1.55.6 (2026-11-20)

- No stutter with companions near: their "last seen", their journals, your level or continent no longer make the book tell every chapter again
- No book telling during combat: it waits for the fight to end
- Keeping chapters takes short pauses too

## 1.55.5 (2026-11-20)

- No more stutter every few seconds while you play: finished chapters (three days back) are told once and kept for the session, and a new line tells only the days after them. The kept chapters stay word for word; an update, Retell or a changed setting tells the whole book again
- Book telling in the background takes shorter pauses on long days

## 1.55.4 (2026-11-20)

- A chapter ends on "the night" only after you logged out 4½ hours or more; today's chapter while you play ends on its last deed
- A logout while resting counts as a sleep after 4½ hours away (was 2)

## 1.55.3 (2026-11-20)

- Fixed: journal and companions gone when the game gives no realm name. Your record keeps your first + last name, the last realm is kept, and entries written meanwhile go back into your journal
- Another character with the same first name gets a journal of his own

## 1.55.2 (2026-11-20)

- First crafted epic recorded
- "Last seen" kept without Forever Names (icons on)
- Map recording starts again when the journal is turned back on
- Two death photos in one paragraph: in text order
- Faster: unread dot, storyteller, set and spell checks, map replay
- Dead code removed; the text is the same as before
- Own book: a zone or town is never kept as a "promised" name
- Colour wheel: a drag redraws plates and the book at most 20 times a second

## 1.55.1 (2026-11-20)

- Storyteller: dungeon returns counted and told after the run
- Deaths, night stops, hearthstones: varied wording
- A place, a new land, a full name: not repeated
- Lore lines for Mutanus, Rath'mael, Renferrel reworded

## 1.55.0 (2026-11-20)

- Pictures of level-ups, as of deaths
- A small photo in the chapter; click for its card

## 1.54.0 (2026-11-20)

- The book opens and turns pages without freezing the game
- Books are written in the background, a few ms a frame; the page shows the last version at once
- A book not written yet this session says "The pages are being written..." for a moment
- Companion books are written in the background too
- Faster lore links, death links and boss pronouns; the text is the same as before

## 1.53.1 (2026-11-20)

- No hitch after a new entry: your book is prepared in the background, a few ms a frame

## 1.53.0 (2026-11-19)

- Storyteller: no quest or move told twice; no going "to" where you already are
- Fewer repeated lines (danger, rare beasts, guard deaths, level)
- Hearthstone then zeppelin reads as one trip
- Lore lines follow the fight they belong to
- Grammar fixes ("It went badly from.", "brought the long road")

## 1.52.2 (2026-11-19)

- Forever lore: Dalaran's barrier is down; the Kirin Tor rebuild and hold the roads
- Kirin Tor in the Alliance; skycutters to Dalaran

## 1.52.1 (2026-11-19)

- Maps show all you explored, as your world map does
- Inn marks only for real rests (half an hour or more)

## 1.52.0 (2026-11-19)

- Opens on your own journal; within five minutes, where you left it
- A companion's newer chapter still opens first; acquaintances never do
- Your book is told ahead while you play: opens at once

## 1.51.2 (2026-11-19)

- No more holes where the game flips maps at a zone border

## 1.51.1 (2026-11-19)

- The timeline takes the map to the zone you were in

## 1.51.0 (2026-11-19)

- Map: click to play or pause
- Deaths on the replay's timeline
- A death's card: cause, hour, place, picture
- Death links in chapters open the card
- Pictures of deaths: Frame Gambit's clean shot, WoW Helper's thumbnail

## 1.50.6 (2026-11-15)

- Replay: your crest glides between steps
- It flies, sails and hearths along the drawn curves
- Zooming is instant; the map redraws when the wheel rests
- Lighter replay frames

## 1.50.5 (2026-11-15)

- Zeppelins and boats drawn from coast to coast
- Hearthstones drawn, from the cast to where you land
- Travel in its own inks: blue at sea and in the air, violet by hearth

## 1.50.4 (2026-11-15)

- Map art: explored areas in their right place
- Short breaks in the road joined by a dotted curve

## 1.50.3 (2026-11-15)

- One road line; the companion line is gone
- Story: the lighter, more fluid road again
- Replay: each frame touches only what changes
- Hover: lighter on the map

## 1.50.2 (2026-11-15)

- Story: one road where you passed many times
- Hero path: every pass, early hours paler
- A companion's trace: thin, beside the road, with a key
- Out-and-back roads keep their far end

## 1.50.1 (2026-11-14)

- Replay: Play and Pause always answer
- The slider lets go when you do, anywhere
- The slider and the replay move together
- A day of zones only plays for its minute

## 1.50.0 (2026-11-14)

- Map: the wheel zooms, drag to move; pages stay put
- Zoom in from world to continent to zone, and out again
- Day arrows beside the date
- Atlas Play: every day replayed in turn
- Lore notes: long text no longer runs under the links

## 1.49.3 (2026-11-14)

- Record the road: on by default

## 1.49.2 (2026-11-14)

- Only recipes count as things made, not spells cast
- A sleep is a night away, not a /reload

## 1.49.1 (2026-11-14)

- The map lies above the book; no page shows through
- Going elsewhere in the book folds the map away
- The Atlas ribbon shows when it is open

## 1.49.0 (2026-11-14)

- The Road: a map for each chapter, from the map mark
- Story view and Hero path, with replay and sounds
- Deaths, levels, stays, flights and voyages on the map
- The road walked with a companion drawn double
- The Atlas bookmark: every road, played day by day
- Record the road: off until you turn it on

## 1.48.0 (2026-11-14)

- Settings > Keys: Open the book (new), Add target
- Page in Options > AddOns: Open, minimap icon, keys

## 1.47.0 (2026-11-14)

- Six painted papers for lore notes, in Try styles
- Each keeps its edges and fold at any height

## 1.46.1 (2026-11-14)

- Lore note footer sits below the text
- Softer shadow and creases on the folded paper

## 1.46.0 (2026-11-14)

- Lore notes on folded paper, sized to their words
- Class icons round, in a thin ink ring
- Companion icons outlined in ink
- One heading font for every title

## 1.45.3 (2026-11-14)

- Level-ups written only when together and close by
- Companion books: a level alone is not a day

## 1.45.2 (2026-11-13)

- Settings menu centred under its title

## 1.45.1 (2026-11-13)

- Companions and NPCs pages keep the journal's margins

## 1.45.0 (2026-11-13)

- Adding someone: the ribbon only (target, or name and groupmates)
- Companions and NPCs pages titled like Settings
- Every button and field written in ink on the paper
- Red ink for Remove and Never add again
- Softer hover in the settings menu

## 1.44.1 (2026-11-13)

- Quests shared only with companions close by
- Companion books: a day with no time together is not told
- Crafting and cap-level errands are never "hard work"

## 1.44.0 (2026-11-13)

- Settings redesigned: a grouped menu, titled pages, label and switch columns
- Switches written in ink on the paper
- Shorter setting notes
- Reading view removed
- No page holding only a chapter's closing flourish

## 1.43.1 (2026-11-13)

- The book opens faster; told books are kept in memory
- Same text, word for word

## 1.43.0 (2026-11-13)

- Levels at their minute; killers named only for their own victim
- A first seen only in passing is not a moment or a title
- Chapter titles come from the story, not quest names
- Each chapter ends where the night really ended
- Companion books: counts and "we" checked against the companion's own record

## 1.42.0 (2026-11-13)

- A level is told after what came just before it
- Companion books: a bad stretch of deaths in one sentence, with its cause

## 1.41.0 (2026-11-13)

- "Us" in a death only when a companion fell then too
- Places only as precise as the record
- Companion books: every death of the companion counted right

## 1.40.0 (2026-11-12)

- Every line sits at the minute it happened
- Class quests stay "I" even in a group
- Each chapter starts where the night really began

## 1.39.0 (2026-11-12)

- Chapters end on the outcome of their goal
- Travel lines only from what you really did, each once
- "New to me" unless the book knows it was new to both

## 1.38.0 (2026-11-12)

- Companions join and leave at their real times
- While grouped, hearthstones and flights are "we"
- Companion books: a friend is named a friend once, threads closed

## 1.37.0 (2026-11-12)

- Each night ends on its goal, the late road folded into the close
- A companion leaving and coming back is told
- Open threads are closed or said to wait
- Companion books keep the step a later scene needs

## 1.36.0 (2026-11-12)

- Steps a later chapter depends on are kept
- Trips with no quest are told as what they were
- Companion books: threads closed, her falls in the worst stretches told

## 1.35.0 (2026-11-12)

- Each night is told to its true end
- Deaths and rescues in the order they happened
- Companion books: "we" only while together, late joins told as joins

## 1.34.0 (2026-11-12)

- Chapters close on where you ended, with whom, and what is left open
- Shorter paragraphs; hand-ins told as handing over
- Companion books: long chapters keep what you two did together

## 1.33.0 (2026-11-12)

- Deaths in one place are one sentence about the danger
- An item is told where it came from the first time
- Companion books: real quest stories, the whole party, record order

## 1.32.0 (2026-11-12)

- One adventure per paragraph
- Deaths are worded differently each time
- Every new land is reached, never jumped to
- Companion books: no quest titles, "we" only while grouped

## 1.31.0 (2026-11-12)

- Journeys are told leg by leg, before where they led
- Kills are told with the reason we went
- Companion books follow your own book's adventures while they were there

## 1.30.0 (2026-11-12)

- Companions are named from the first night they were with you
- A trail of quests is told as one goal
- Companion books: the road back as you walked it, partings where they happened

## 1.29.0 (2026-11-12)

- Everyone is introduced once, when they first appear
- Threads the book opens are closed
- Journeys follow the road you really took, zeppelin or on foot
- Companion books: people in their real places, a friend's own falls told

## 1.28.0 (2026-11-12)

- Named kills and story-moving quests are kept
- Several deaths in one place are one sentence about that place
- Companions appear when they joined, introduced once
- An object found once is told once
- Companion books: her levels and deeds beside yours, in words of her own
- Two companions' books never share a sentence

## 1.27.0 (2026-11-12)

- Records everyone in your group, and how long they stayed
- Records elite fights in the open world
- Short groups with strangers are told as small adventures
- Long walks through many lands are told as journeys
- Danger changes the words, from our level against the land's
- Companion books: "we", the bond, and shared firsts lead each chapter
- A quest is told in the place and order it happened

## 1.26.0 (2026-11-11)

- A bad stretch of deaths is told in a few sentences, in order
- A killer met again is named once ("the Rot Hides")
- People are introduced when they arrive, before anything they do
- Levels and counts go to the chapter's close, not mid-paragraph
- Bosses get the right pronoun, or none when unknown
- A run never says a boss died when it did not
- "Dahlia and Grosh were", not "was"

## 1.25.0 (2026-11-11)

- Deaths, levels and rare sightings join the sentence where they happened
- A dungeon run keeps its bosses as one progression, losses in one sentence
- Zones you only cross are named, not described
- Lifts, bats and zeppelins appear only when they lead somewhere
- A chapter closes where it began
- Items and people a later chapter needs are kept
- Meeting someone the book already named earns a feeling again
- Campfire people: shorter tooltip; README on one screen, history in docs

## 1.24.0 (2026-11-11)

- The Current book picks which quests to tell, like the Planned storyteller.
- No more bare acts chained with "then" and "also".
- Each quest gets its own account, one line, or nothing.
- A setup stays with its payoff; what leads nowhere goes first.
- Switch it off: Settings > Testing, book variant `select`.

## 1.23.0 (2026-11-11)

**Changed**
- The evening is told as episodes, one paragraph each, in order.
- A dungeon run is one adventure: who went, why, the wipes, the bosses.
- A stretch of deaths is one passage; the count said once.
- A quick zone crossing and back is not told; lifts and flights make one journey.
- A companion is never "a stranger"; "we" only when someone was with you.
- The level is said once a chapter, where it came.
- Campfire people keep no journal and leave your list two hours after the fire.
- Restart the game once after updating; `/reload` is not enough.

## 1.22.0 (2026-11-11)

- A fresh install starts with the author's settings; existing installs keep theirs.
- People: display names, nameplate icons, tooltips, last seen, menu and campfire start on.
- Book: large size, two pages, style B, story voice and the new-chapter notice start on.

## 1.21.0 (2026-11-10)

Planned storyteller (Settings > Testing), still off by default:

**Changed**
- A planned chapter of your own book holds 340 words at most.
- Each deed is told in full, in one line, or not at all; two bare acts at most.
- Work is told in the order it happened; a quest chain stays in one paragraph.
- People, places and things are introduced once in full, then by short name.
- The last level of the night closes the chapter.
- A feeling always ends its paragraph.
- Companion chapters: "died again" only after an earlier death; one opener a chapter.
- Restart the game once after updating.

## 1.20.0 (2026-11-09)

Planned storyteller (Settings > Testing), still off by default:

**New**
- Your own book is told in sittings, each opened by its hour or place.
- Feelings in your own voice, earned; two a chapter at most.

**Changed**
- Routine work is cut to what mattered; an evening at the forge is one sentence.
- A great figure is told at the hour you met them.
- A companion's death and the fire after it are one sentence.
- A land first reached at the night's end closes the chapter.
- Restart the game once after updating.

## 1.19.0 (2026-11-09)

- New storyteller "Planned" (Settings > Testing), off by default.
- A companion's chapter told as a story, in movements opened by hour or place.
- A quest's payoff gets its setup; a death opens its movement.
- Now and then the character reacts, where the book set it up.
- Your own book and Highlights keep the current storyteller.

## 1.18.1 (2026-11-09)

- A companion's chapter tells each moment where it happened in the evening.
- The hour you stopped always closes the chapter.

## 1.18.0 (2026-11-09)

- "Companion card" is gone from Settings > Testing.
- A companion's card opens from the cog beside their pin ribbon.
- The Edit, Card and Journal / About / Notes buttons are removed.
- Adding someone opens their new card, ready to fill in.
- Gamepad: LT/RT open the shown companion's card.

## 1.17.0 (2026-11-09)

- Skin A is gone; the book always has the spellbook look.
- The "Book skin" setting and `/cj skin` are removed.
- Journals and settings are unchanged.

## 1.16.0 (2026-11-09)

- The list window is gone; the book is the only window.
- `/cj`, the minimap button and Forever Names' People link open the book.
- The "/cj opens" choice, `/cj layout` and the list's right-click menu are removed.
- If you used the list, the minimap button appears; Settings > Reading turns it off.

## 1.15.0 (2026-11-07)

**New**
- Every quest stage (about 2,700) told from your character's side.
- Your voice grows with level: fledgling, seasoned traveller, someone people send for.

**Changed**
- Each chapter tells a few quests as scenes; the rest fold into a line or two.
- Events keep their order; a quest done twice is told as an "again".
- The companion book no longer counts quests or repeats the companion's name.

**Fixed**
- The full edition no longer drops a level line Highlights keeps.
- A companion's stale level is no longer compared with yours.
- Toggling Find Minerals no longer reads as smelting.

## 1.14.1 (2026-11-06)

- A companion re-added at a lower level is taken as a new character.
- "Record our adventures" starts on from the first login.

## 1.14.0 (2026-11-06)

**New**
- Chapters open by how long you were away and where you stood last.
- Battlegrounds and milestones (first mount, first epic, ranks, level sixty) told as moments.
- 2,722 quest scenes in all, levels 1 to 60; about 380 more lore notes.

**Changed**
- A dungeon return is never a first descent; an unfinished run says so.
- Every zone, dungeon and raid has more arrival and return lines; every boss its own fall.
- Fewer repeated phrases ("again", "together", "by then").

## 1.13.0 (2026-11-05)

**New**
- Battleground results are kept and told as an evening of matches.
- "Record more moments" (Settings > Recording, off): books read, areas, flight paths, duels, ranks.
- Big moments told as moments: levels ten to sixty, first mount, first epic, raid lords, exalted.
- Your book remembers: a foe that killed you before, a boss finally beaten, a tenth day together.
- About 330 new lore notes; 70 put behind the quests that reveal them.

**Changed**
- Quest scenes went from 930 to about 2,260: every race, zone and dungeon chain.
- Companion books read as a shared history; your firsts reach their book too.
- Chapters a few days apart open on the place; role lines never repeat.

## 1.12.5 (2026-11-05)

- Right-click on a person in the People list opens the addon's own menu.
- The menu works with the gamepad; Whisper stays off there.
- Gamepad A and B no longer go dead after using the menu.

## 1.12.4 (2026-11-02)

- The open book redraws only for its own journal.
- Lore notes no longer break in combat; Escape may then close the book too.
- The classic page groups a day's quests by evening, like the chapter headings.

## 1.12.3

**New**
- Click a note on the page to edit it; Enter keeps, Esc cancels.
- Click the name on the title page to give it a last name.
- Skin B: the journal opens on a title page with name, portrait and first chapter.
- Skin B: Pin is a cloth bookmark; the quill beside it opens the card.

**Changed**
- Companions and NPCs pages keep their size at book sizes B and C; more people per page.
- Margins keep lists and buttons clear of the pages' corners.
- Settings notes no longer run into the next setting.
- Skin B: no header over the pages; the window title names the journal.

## 1.12.0

- 334 more lore notes, 854 in all: settlements, districts, figures, wars, battlegrounds.
- Every zone, dungeon, boss and town the book names opens a note.
- More names in plain prose become links; companion names keep priority.

## 1.11.0

- 249 more quest scenes, 878 in all, from the first roads to the raids.
- 354 more lore notes, 476 in all; 328 dungeon and raid bosses have notes.
- Majordomo's surrender and Celebras's release no longer read as kills.
- The companion selection highlight covers both lines of the row.
- Unpinned companions no longer come back as bookmarks.

## 1.10.1

- Companions bookmark: category buttons, seven rows a page, the whole card without scrolling.
- Icon and colour pickers open over the book in Layout B.
- The wooden strip above the pages is gone in Layout B.

## 1.10.0

- Layout B has a Companions bookmark: search, read, edit cards, import people.
- Settings live in the book: Reading, Testing, People in the world, Adding people, Recording.
- Other characters' journals are read only in Layout B.
- Reload once after updating.

## 1.9.2

- The minimap button follows the map's real size, including resizing.

## 1.9.1

- The reading window keeps one size across pages and editions.
- Its title, edition tabs and chapter selector have their own rows.
- A thin border and plain close button replace the heavy frame.

## 1.9.0

- Reading view has four editions: Original, Your tale, Our story, By the fire.
- Your tale and Our story arrange the prose into chapters.
- Top arrows jump chapters; bottom arrows and the wheel turn pages.
- Each edition remembers its page; the choice is saved.

## 1.8.0

- 207 more quest scenes, 629 in all.
- Highlights keeps a chain's beginning and its resolution.
- Paragraphs turn with a change of purpose, place or time.
- Lore slips have an opaque background; clicking the book closes them.
- 70 more lore notes, 120 in all; names in old prose can gain links.

## 1.7.0

**New**
- 422 quest stages across Horde, Alliance and all nine classes.
- Long chapters turn pages; the mouse wheel and arrows turn them.
- Parchment lore notes: click a known name for a short note with Related, Back and Sources.

**Changed**
- Reading a note never records a visit or meeting.
- Reload once after updating.

## 1.6.0

**New**
- Targeting a known leader (Lady Sylvanas and others) is recorded.

**Changed**
- Highlights keeps first outings, town stops and quiet moments beside the victories.
- Paragraphs break on place changes; a return recalls an earlier campfire or sunset.
- Earlier unrecorded history is never reconstructed.
- Companion settings (names, pronouns, bonds) refresh open journals at once.
- Reading view: larger type, an opening capital, a running title.
- Companion names are violet links with a tooltip.

## 1.3.0 (a list per character)

**New**
- Each character has their own list and journals; cards are shared.
- Your other characters' people show a chain link: gold companion, silver acquaintance, red rival.
- People > My characters: add anyone your other characters know, or all companions at once.
- Kept by: switch between your characters' journals with the same person.
- `/cj movelist` moves the list to the right character.

**Changed**
- NPCs are shared by all characters unless "Only on this character" is ticked.
- The storyteller rewritten: plain sentences, the day in order, nothing not recorded.
- Chapters open in more ways than "You and Vex".

## 1.5.1

- Book skin B (Settings > Testing or `/cj skin b`): spellbook pages, cloth ribbons, ink.
- Scroll bars hide when there is nothing to scroll.
- A new Settings section opens at its top; notes no longer run into the next setting.
- The contents page's add buttons wear the window's plate.

## 1.5.0

**New**
- The book (layout B): `/cj layout b` makes `/cj` open it; `/cj book` always does.
- Contents on the left page, the open journal on the right, one or two pages.
- Bookmarks on the right edge: your journal, sections, pinned companions, NPCs, Settings.
- Settings is a page of the book; Testing switches every design variant.
- Unread chapters get a red ribbon; a minimap button with a red dot.
- Extras: Today so far, names open journals, Reading view, Timeline.
- Portraits from Wardrobe Time Capsule (off by default).
- Gamepad: D-pad moves, A opens, B back, LB/RB chapters, Y adds, X settings.

## 1.4.1

- With Forever Names, your people's icon is placed among its icons.
- A Names | Journal switch in the footer when Forever Names is installed.
- Play after midnight belongs to the evening before.

## 1.4.0

**New**
- Big moments kept: first battleground, joining a guild, first blue, class milestones, the Faire.
- Small wonders: first snow, a rare creature, a night at the inn, the ghost walk back.
- Ninety famous quests carry their story (Mankrik's wife, Hogger, the Defias).
- Your own storyteller tells whole lives: first page, first death, reunions, level sixty.
- Companion chapters tell what your own journal saw while together.

**Changed**
- Longer, smoother sentences; fewer repeated openings and "first time"s.
- Dungeon and zone lore rechecked against the quest texts.
- Your mount told by its kind; "home" only where your people begin.

## 1.3.0 (your own journal)

**New**
- My journal (`/cj me`): what this character lives through, in the first person.
- Quests, dungeons, deaths, caves, levels, inns, crafting, firsts and voyages.
- Your own storyteller: a chapter a day; towns told by who you are.
- A companion chapter can say where you were before they joined.
- Your level-ups are kept in your companions' journals too.
- Journals are kept whole: no limit on days or lines.
