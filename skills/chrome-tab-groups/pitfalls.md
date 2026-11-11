# Chrome tab grouping — pitfalls & recipes

## Duplicate groups (the #1 user complaint)

**Cause:** Script pressed **New Group** while a group with that name already existed (this window or another), or naming was cancelled with Escape leaving an unnamed group that later got renamed separately.

**Prevention:**
- Before create: walk AX for `AXTabGroup` / radio titles `Part of group <Name>` and menu item exact `<Name>`.
- Always prefer menu **existing name** over New Group.
- After every batch: if remaining count did not drop, do **not** assume success.
- End-of-job: dump groups; if any name appears twice, merge into one.

**Merge recipe:** Select tabs in the duplicate → Add to the canonical group → Ungroup empty shell via More Options + confirm dialog.

## Window targeting

- AX window order ≠ AppleScript window index. Prefer: find window whose tree contains a unique tab title, then `AXRaise`.
- Substring probes lie: `Upgrade` matched `Making 20 Upgrades…`. Use distinctive tokens (a rare product or channel name, not a common word).
- After moving tabs, the active title changes — refresh the probe every batch.

## Selection & scrolling

- Vertical strip radios can have **negative `y`** (off-screen). `AXPress` first, then scroll until `y` is on-screen (~90–920), then Cmd-click peers.
- **Never scroll the strip after building a multi-select** — Chrome drops the selection.
- Collapse/expand vertical tabs: ⇧⌘L or the Expand/Collapse Tabs button if radio count is ~0.

## Context menu

- Preferred: `AXUIElementPerformAction(tab, "AXShowMenu")` then find `AXMenuItem`.
- CGEvent right-click often hits chrome chrome or misses → menu dump shows “About This Mac…”; treat as miss and retry on tab mid-bounds.
- Inside a **huge** group (e.g. mega YouTube), “Add Tabs to Group” may be missing → ungroup first (user must allow), or only operate on ungrouped tabs.
- Ungroup confirm is a separate dialog — must click **Ungroup** in the dialog (AX or known button), not only choose Ungroup in the menu.

## Cross-window behavior

- Adding to an existing same-named group may **teleport tabs** into the window that owns that group. That can be desirable; always re-count both windows.
- AppleScript `move tab N of window A to window B` is **unsafe** here — produced dozens of `chrome://newtab/` shells. Recover with repeated ⌘⇧T; then close extra New Tabs.

## Naming

- Set `AXTextField` value to the group name, then activate a **color** control (Blue/Cyan/Green/Orange/Pink/Purple/Red/Yellow/Grey).
- Escape cancels. Return alone is a weaker fallback if no swatch is found.

## Verification helpers

Inventory sketch (Swift/AX):

- Walk windows → `AXRadioButton` with small `x` (strip).
- If title contains `Part of group X` → count toward X.
- Else → ungrouped; classify with keyword/prefix lists.
- Print `groups={...} NONE=N` per window before claiming done.

Success condition for a batch: `ungrouped_matching_after < ungrouped_matching_before`.

## Permissions

Needs Accessibility (and usually Screen Recording) for CGEvent/AX control of Chrome. If menus never appear and radio counts are 0, check TCC + that vertical tabs are expanded.
