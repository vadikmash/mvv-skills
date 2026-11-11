---
name: chrome-tab-groups
description: >-
  Organize Google Chrome tabs into named vertical-tab groups on macOS using
  Accessibility (AX) + Swift helpers, with Browser MCP / Computer Use as backup.
  Use when the user asks to group Chrome tabs, clean up tab groups, close junk
  tabs, merge duplicate groups, or organize their browsing into themed groups.
---

# Chrome Tab Groups (macOS)

Requires macOS, Chrome with **vertical tabs** enabled, and Accessibility permission for the host app (Terminal / Claude / Cursor).

Organize Chrome vertical tabs into **one group per category**. Prefer reuse over create. Never Escape to commit a group name.

## Standing rules

- **Confirm junk** before closing; then close and group the rest.
- **Do not reassign tabs already in a group** (including YouTube) unless the user explicitly asks. Only file **ungrouped** tabs (`title` has no `Part of`).
- **One name → one group.** Before `New Group`, scan the window for an existing AX group with that exact name and add to it. At the end, merge any duplicates.
- **Name groups** via the name field + **color swatch** (or More Options → color). **Never press Escape** to “commit” — Escape cancels naming.

## Personal categories

Category definitions, colour hints, include/exclude rules and keyword seeds are personal and live in `user-context.local.md` next to this file (gitignored; template: `user-context.example.md`). Read it first and treat its rules as standing rules. If it is missing, propose categories from the inventory, ask once, then batch.

Ask once if category mapping is ambiguous; then batch.

## Tooling preference

1. **Swift + AX** (primary) — radio buttons in the vertical strip, `AXPress`, `AXShowMenu`, menu-item `AXPress`. No helper ships with this skill yet; write a small throwaway Swift script per session (run with `swift script.swift`) following the inventory sketch in [pitfalls.md](pitfalls.md).
2. **AppleScript** — list titles/URLs, close junk, raise windows. **Never** `move tab` between windows (resets tabs to `chrome://newtab/`).
3. **Browser MCP / Computer Use** — when AX menus fail or for visual confirm.

## Reliable workflow

```
Progress:
- [ ] 1. Inventory windows + groups
- [ ] 2. Propose junk list → wait for confirm → close
- [ ] 3. Classify only UNGROUPED tabs
- [ ] 4. For each category: add to EXISTING group, else create once
- [ ] 5. Merge duplicate same-name groups
- [ ] 6. Final dump; report counts
```

### 1. Inventory

Dump per window: group name → count, plus ungrouped titles. Identify groups by radio titles containing `Part of group <Name>`.

Raise the correct window carefully: probe strings must be **unique** (`Claude` not `Upgrade` — the latter matched “Upgrades…”).

### 2. Junk

List candidates with titles; **only close after explicit confirm**.

### 3. Classify ungrouped only

Match by stable title prefixes / keywords. Skip any tab whose AX title contains `Part of`.

### 4. Add to group (non-flaky pattern)

For each batch of a category:

1. Find matching **ungrouped** `AXRadioButton`s (`p.x` in vertical strip).
2. `AXPress` the first to scroll it into view; only multi-select **visible** tabs (`y` roughly on-screen). **Do not scroll after multi-select** — selection drops.
3. Open context menu with **`AXShowMenu`** on a selected tab (more reliable than CGEvent right-click). Fallback: right-click center of tab bounds; retry small x offsets. If the menu is Apple’s menu bar items, the click missed.
4. `AXPress` **Add Tab to Group** / **Add Tabs to Group**.
5. If an exact **`<GroupName>`** menu item exists → `AXPress` it. Else **New Group** → set text field value → `AXPress` a **color** radio/button (not Escape, not only Return if a swatch exists).
6. **Verify** ungrouped matching count **decreased**. If unchanged → treat as NO-OP; do not increment “moved”; retry with New Group only if no local group exists, or fix targeting.

Batch size: ~3–6 visible tabs.

### 5. Merge duplicate groups

If two `AXTabGroup`s share a name (or one unnamed + one named with same contents intent):

1. Select tabs from the smaller/unnamed group (ungroup first if context menu lacks Add — huge groups often block Add).
2. Add them into the canonical named group.
3. Ungroup/delete the empty duplicate via **More Options → Ungroup** and click the **Ungroup** confirm dialog (required; coordinates vary — find the dialog button by AX title).

Same-named groups can **move tabs across windows**. Prefer operating on the window that already owns the canonical group. After cross-window add, re-inventory both windows.

### 6. Finish

Report per-window: each group count + remaining ungrouped (and whether any look miscategorized). Do not create a second YouTube or second Tech “to finish faster.”

## Hard no / failure modes

See [pitfalls.md](pitfalls.md) for the full list. Critical:

- Escape while naming → cancelled group / unnamed leftover
- `osascript` `move tab` across windows → blank New Tabs; restore with ⌘⇧T
- Creating `New Group` when `<Name>` already exists → duplicates the user must fix
- Scrolling the strip after Cmd-select → lost multi-select
- Right-click while probe window wrong → endless “no add menu”
- Re-filing tabs already in YouTube/other groups against standing rule
