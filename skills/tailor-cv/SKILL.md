---
name: tailor-cv
description: Pick the best-fitting CV for a job posting and, when none fits well enough, build a tailored company variant from the closest one - mapped to the posting's must-haves, with no new claims, exported and logged. Use when the user pastes a vacancy or job link and says they are applying, asks which CV to send, or asks for a CV tailored to a role.
---

# Tailor CV

The user is applying for a role and pastes the posting. They may name the CV they think fits. Your job: judge which existing focus CV fits best, say why (agree or disagree with their guess), and if none fits well enough, copy the closest into a company variant tailored to this posting.

## User context

Read `user-context.local.md` next to this file for `<CV_ROOT>`, `<CV_GUIDE>`, `<TRACKER>`, `<EXPORT>`, `<VERIFY>` and `<ANONYMIZE>`. If it is missing, ask for the CV workspace path and stop.

## 1. Load the rules before touching a CV

- Read `<CV_GUIDE>`: hierarchy (master → focus → company), facts that must stay consistent, layout budget, tailoring workflow, export steps, and the focus-CV specs with their "target roles" and "watch out" lines. Its rules override this skill.
- Read the user's saved memories about CVs; they hold corrections the guide may not have yet.
- Work in the main checkout of `<CV_ROOT>`. If you are in a git worktree, compare it with the main checkout first: the main checkout often has uncommitted, newer edits to the master, the guide and the tracker.
- Search `companies/` and `<TRACKER>` for the same company or a similar earlier posting. Reuse its notes; never overwrite a CV that was already sent.

## 2. Map the posting to evidence

- List the must-haves and nice-to-haves, in the posting's own words.
- For each, find evidence in the master: a bullet, a stack line, a skill. Mark it **strong** (a bullet with a result), **weak** (stack line or skill only) or **gap** (nothing).
- Gaps never go on the CV. No domain experience the user does not have, no invented metrics or baselines. Record gaps in the variant's README so the user is ready for interview questions.

## 3. Choose: send a focus CV as is, or build a variant

- Score each focus CV against the must-haves: how many it shows on page one, and how much it spends on things the posting does not care about.
- Answer the user's guess directly. If the CV they named does not exist, or another fits better, say so in one line with the reason.
- Send the focus CV unchanged when it already leads with the must-haves. Build a company variant when the subtitle, summary or skill order would hide a must-have, or the posting's vocabulary differs (for example "high-load", "Kafka", "Go").

## 4. Build the variant

- Copy the chosen focus CV to `companies/<slug>/` (slug from the company, or `<domain>-<role>` when unnamed). Never edit the master or a focus CV for one job unless the user asks.
- Levers, in order of payoff:
  1. Subtitle and summary in the posting's vocabulary, where true. Follow the guide's summary rules.
  2. Skills: reorder rows to match the must-haves; put the posting's terms first inside a row; add a term only when an existing bullet or stack line backs it.
  3. Bullet order inside each role. Keep the text verbatim from the master; focus and company bullets are master bullets filtered and reordered.
  4. New bullets only with verifiable evidence and the user's confirmation, and they go into the master first.
- Update `<title>` and the footer date. Produce the anonymous twin with `<ANONYMIZE>` if the workspace keeps them.
- Script the edits (exact-match replacements that fail when the text is not found) instead of hand-editing, then diff the variant against its base and read the diff.

## 5. Export and verify

- Run `<EXPORT>` on both full and anonymous HTML, then `<VERIFY>` with `--expect` for the key must-have terms.
- Check the page count against the guide's layout budget, the link count against the base, and that each page starts on a whole block. When unsure about layout, look at the HTML in print preview.

## 6. Log it

- Variant `README.md`: status, current PDFs, the posting's must-haves, why this base, changes vs base, gaps.
- `<CV_GUIDE>`: header date, company-bases table, Variants log row, Changelog line.
- `<TRACKER>`: add a row. Status "CV built" until the user confirms it was sent; never mark it submitted on your own.

## 7. Report

In the user's language: which CV and why (including the answer to their guess), what changed, the gaps to prepare for, and the full paths of the PDFs to send. Do not send or upload anything; the user applies.
