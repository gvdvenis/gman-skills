# Run record

`~/.gman-skills/runs/<repo-name>/<SPEC-ID>/run-record.json`, outside the repository. `<repo-name>` is
the repository folder's name. Figures sit beside it in `fig/`. The board renders from this one
file; the maintainer edits only the JSON and rebuilds. This file is the schema's single source of
truth; other skills point here.

```text
schema   1
run      id (stable per run: <SPEC-ID>-<Completion's UTC time, YYYYMMDDTHHMMSSZ>),
         spec, title, branch, head, suiteHead (HEAD the full suite passed on),
         suiteMinutes (how long that suite took; sets the full-suite lock's maxMinutes), round,
         repo (repository root), worktree (integration worktree),
         mergeRequest (URL; empty until the work is pushed), board (path of board.html),
         maintainer ("firstmate" | "agent"),
         app (URL), appStop (command or PID),
         appWorktree (review copy the app runs in, detached at head; never the integration worktree),
         appStart (recipe: command run in the review copy, gitignored local
         settings to copy from the main checkout, address to open, what to avoid),
         snapshot (optional one-line context),
         adopted (optional: the merge request number, when the record was written from a merge
         request instead of a spec run; references/adopt-mr.md)
areas    [area]                       required; order of the area headings under To review
items    [{id, ticket, area, kind, title, steps, proved?, fixedIn?, fixedBy?, state?, stateNote?, figures?}]
decisions    [{id, ticket, title, whatIsBuilt, options[{key, label, cost}], recommendation, recommended?, steps, figures?}]
rulingsTaken [{id, ticket, title, why, alternative, recommendation, deviates?, steps?, figures?}]
questions    [{id, source, text, options?[{key, label, cost?}], recommended?, figures?}]
log          [{id, at (YYYY-MM-DD), outcome, source, fixedBy?, figures?}]   newest first
```

A missing list counts as empty.

## Items

- `kind`: `behaviour` or `look` (checkable in the app, under **To review** by area), or
  `architecture` (nothing to see; collapsed under **Under the hood**).
- `proved`: the names of the automated tests that assert the item (from a hand-back's
  `proved:` line). A proved item is already checked: it shows in its area's collapsed
  **Checked by tests** list with its test names and figures, has no buttons and never counts as
  open. `steps` is optional on it. An item without `proved` is a to-do the user verifies.
- `area`: one of `areas`. An item whose area is not listed shows under **Other**.
- `steps`: template, then the clicks, then what to look for: `Suitcase front → drag a latch →
  it stops at the margin`.
- State: no `state` and no `fixedIn` is **to verify**. `fixedIn: N` is **fixed in round N**,
  verify again. `state: "being-fixed"` shows no buttons; `stateNote` says who is fixing it.
- `ticket`: the ticket the item came from; a large fix appends its follow-up ticket
  (`#<original> → #<follow-up>`). `fixedBy`: the short SHA of a small fix's commit, made
  without a ticket; its message starts with the item's id (`DIM-8: …`).
- Ids: `<AREA>-<n>` for run items (`DRG-3`); an item made from the user's finding gets the next id of its area.

## Decisions, rulings, questions

- A **decision** waits for the user's ruling: what is built, lettered options each with its cost,
  a recommendation, and steps to see it. `recommended` is the recommended option's key; the
  board's **Pick all recommended** fills it in.
- A **ruling taken** was made during the run and is already built: why, the alternative, the
  recommendation. A `recommendation` that starts with `Change` or `Must`, or names a follow-up
  or own ticket, is badged **recommend change**. `deviates: true` marks a ruling whose build
  differs from the prototype or spec. Rulings that recommend a change or deviate show open;
  the rest sit in a collapsed list, still answerable. **Agree to all** covers both.
- A **question** shows option picks plus a note when it has `options`, a free-text answer
  otherwise; `source` names who raised it. `recommended` works as on a decision.

## Settling and the log

Settling = remove the entry from its list and push one log line at the top:
`{id, at, outcome, source}`, plus the item's `fixedBy` when it has one. `outcome` starts with what was chosen (`Verified: …`, `b: …`,
`Superseded: …`). No status field: settled means "in the log". A log line may keep its figures
(shown behind "show drawing").

## Figures

`figures: [{file, caption}]`, `file` relative to the run folder (`fig/r1-delete-all.svg`).
SVG is inlined as markup, PNG/JPEG/GIF/WebP as base64. Draw an SVG by hand per
`lavish-axi playbook diagram`; take a screenshot from the running app. Add one only where text
alone leaves the situation hard to grasp.

## Answers

Send queues one Lavish tracked batch `{round, items[{id, label, answer, note, area?}]}`, read with
`lavish-axi poll`. `answer`: `verify` | `change` (items), an option key | `discuss`
(decisions), `agree` | `wrong` (rulings), an option key or `note` (questions), `note` (a
note with no choice), `finding` (the user's own finding: `note` holds its text, `area` the
area it was written under, empty for the general box; `id` is `finding-<n>` and names no
entry). Bulk buttons fill only unanswered entries; the user can change any before Send.
Outside Lavish the user pastes the Copy all answers text: one `<id>: <answer> (<note>)` per
line, `finding (<area or general>): <text>` for a finding.
