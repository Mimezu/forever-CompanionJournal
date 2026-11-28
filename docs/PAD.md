# Companion Journal on the pad (2026-11-28)

Contract: `WowHelper/work/pad-nav/PAD-NAV.md`. The book's own pad (`A.BookPad`, `JournalBookUI.lua`;
`Map.Pad`, `RoadMap.lua`) stays exactly as it is. The library only fills what it cannot reach.

## The book (`CompanionJournalBookB`), every view
Kept as today: D-pad up/down the bookmark column, left/right the next column; A opens the bookmark;
L1/R1 turn pages (Companions/NPCs: the list's pages); L2/R2 the journal before/after; X opens or
closes the Atlas; Y Add someone; B: lore note > picture card > map > wizard > back to the journal > close.
In the page column B first goes back to the bookmarks; X/Y/L1/R1/L2/R2 stay the book's there.
New: a **page** column between the two bookmark columns (D-pad right from the left marks, left from
the right ones), as the Companions list already is. Inside it the library's ring moves spatially;
D-pad off the page's edge goes back to the bookmark column. B in the page column leaves it first.

| View | Page column (library ring) | L2/R2 | X / Y / R3 |
|---|---|---|---|
| Journal | contents rows (left) + Retell, road crest, notes (right) | journals (kept) | X Atlas (kept) |
| Companions | list (kept) then the card form: circle, pin, notes, name, colour, icon | journals (kept) | - |
| NPCs | same as Companions | journals (kept) | - |
| Settings | the menu (Pages, Extras, In the world, Adding, Recording, Keys, Try styles) + the section's controls; choices and sizes are value rows (left/right) | journals (kept) | Y Add someone (kept) |
| Add someone (wizard) | Who (edit box, target, group), Circle, Bond, Back / Next / Cancel | - | - |
| Keys section | the key button captures: library `busy` while capturing | - | - |

Edit boxes (name, note, search) are never in the ring (library rule): the keyboard's.

## Popups and other windows
- **Map / Atlas** (`CompanionJournalRoad`): `Map.Pad` kept (left/right day or mark, L1/R1 day, A open/play, B close).
- **Picture card** (`CompanionJournalDeathCard`): A or B puts it away (kept).
- **Lore note** (`CompanionJournalLoreNote`): the book's, as today (B closes; the ring waits under it).
- **Group prompt** (`CompanionJournalGroupPrompt_*`): **not attached tonight**. It opens by itself
  in the world; woken at once, the ring would take A (jump) and the D-pad mid-run. For the user.
- **Colour and icon popovers** and the note popup: the book's `popup`; ring on them; B closes.
- Not attached: `/cj artboard` (a dev tool), the new-chapter notice (no buttons), the minimap
  button, the game's AddOns settings panel (Blizzard's).

## How it is wired (MimezuPad v2)
The book keeps its own catcher. `MimezuPad.Attach(book, {catcher = false, ...})`; in the page column
the book calls `pad:Press(button)` for the D-pad, A and B, after `pad:Enter(book)`; `pad:Leave()` on
the bookmarks. `controls` (the page's frames), `edge` (off the side: the bookmarks), `back`, `popup`,
`busy` (a key being set). Settings choices carry `padNudge` (one stop: the chosen value).

## Where the book differs from the contract (unchanged; for the user)
- Focus by bookmark columns, not a spatial ring; the highlight is a gold wash, not GPC's ring.
- L1/R1 turn pages, not tabs (the bookmarks are the book's tabs, reached by D-pad).
- X opens the Atlas and Y adds someone: window-wide, not the row's second action / menu.
- On only when `C_GamePad.IsEnabled()`; no per-press `SetPropagateKeyboardInput`, so presses it
  ignores (Start, L3) may not reach the game (unchecked in game); does not let go in combat. No legend. `CLAUDE.md` still says "X settings, LT/RT the card": outdated.
- What the library's own catcher would have given (not taken tonight, for the user): letting go
  of the pad in combat, and passing on the buttons the book does not use.
