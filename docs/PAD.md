# Companion Journal on the pad (plan, 2026-11-28)

Contract: `WowHelper/work/pad-nav/PAD-NAV.md`. The book's own pad (`A.BookPad`, `JournalBookUI.lua`;
`Map.Pad`, `RoadMap.lua`) stays exactly as it is. The library only fills what it cannot reach.

## The book (`CompanionJournalBookB`), every view
Kept as today: D-pad up/down the bookmark column, left/right the next column; A opens the bookmark;
L1/R1 turn pages (Companions/NPCs: the list's pages); L2/R2 the journal before/after; X opens or
closes the Atlas; Y Add someone; B: lore note > picture card > map > wizard > back to the journal > close.
New: a **page** column between the two bookmark columns (D-pad right from the left marks, left from
the right ones), as the Companions list already is. Inside it the library's ring moves spatially;
D-pad off the page's edge goes back to the bookmark column. B in the page column leaves it first.

| View | Page column (library ring) | L2/R2 | X / Y / R3 |
|---|---|---|---|
| Journal | contents rows (left) + Retell, road crest, notes (right) | journals (kept) | X Atlas (kept) |
| Companions | list (kept) then the card form: circle, pin, notes, name, colour, icon | journals (kept) | R3 pin on a list row |
| NPCs | same as Companions | journals (kept) | - |
| Settings | the menu (Pages, Extras, In the world, Adding, Recording, Keys, Try styles) + the section's controls; choices and sizes are value rows (left/right) | journals (kept) | Y Default where a setting has one |
| Add someone (wizard) | Who (edit box, target, group), Circle, Bond, Back / Next / Cancel | - | - |
| Keys section | the key button captures: library `busy` while capturing | - | - |

Edit boxes (name, note, search): A focuses, B or Enter clears focus; never while chat has focus.

## Popups and other windows
- **Map / Atlas** (`CompanionJournalRoad`): `Map.Pad` kept (left/right day or mark, L1/R1 day, A open/play, B close).
- **Picture card** (`CompanionJournalDeathCard`): A or B puts it away (kept).
- **Lore note** (`CompanionJournalLoreNote`): attach; its buttons in the ring; B closes (kept).
- **Group prompt** (`CompanionJournalGroupPrompt_*`): attach; a row per person, D-pad across
  Companion / Acquaintance / Don't add; B = Don't add anyone (its close). L2/R2 none.
- **Colour and icon popovers** (`ColorPicker.lua`): `popup` of the book; ring on swatches; B closes.
- Not attached: `/cj artboard` (a dev tool), the new-chapter notice (no buttons), the minimap
  button, the game's AddOns settings panel (Blizzard's).

## Library needs (for the orchestrator)
1. **Host-driven mode**: `own = fn(button) -> handled` run first, so `A.BookPad` keeps every button
   it has today; the library gets only what it returns false for.
2. **Region scope + edge**: `pad:Enter(region)` / `pad:Leave()`, and `edge = fn(dir)` called when no
   control lies that way, so the book can hand the focus back to its bookmarks.
3. The book draws its own focus (a gold wash on bookmarks/rows); the ring should hide while the
   focus is on a bookmark (`pad:Leave()` does it).

## Where the book differs from the contract (unchanged; for the user)
- Focus by bookmark columns, not a spatial ring; the highlight is a gold wash, not GPC's ring.
- L1/R1 turn pages, not tabs (the bookmarks are the book's tabs, reached by D-pad).
- X opens the Atlas and Y adds someone: window-wide, not the row's second action / menu.
- On only when `C_GamePad.IsEnabled()`; no per-press `SetPropagateKeyboardInput`, so presses it
  ignores (Start, L3) may not reach the game (unchecked in game); does not let go in combat. No legend. `CLAUDE.md` still says "X settings, LT/RT the card": outdated.
