# Run record

`~/.gman-skills/runs/<repo-name>/<SPEC-ID>/run-record.json`, outside the repository. `<repo-name>` is
the repository folder's name. Figures sit beside it in `fig/`. The board renders from this one
file; the maintainer edits only the JSON and rebuilds. This file is the schema's single source of
truth; other skills point here.

```text
schema   1
run      id (stable per run: <SPEC-ID>-<Completion's UTC time, YYYYMMDDTHHMMSSZ>),
         spec, title, branch, head, suiteHead (HEAD the full suite passed on), round,
         repo (repository root), worktree (integration worktree),
         mergeRequest (URL; empty until the work is pushed), board (path of board.html),
         maintainer ("firstmate" | "agent"),
         app (URL), appStop (command or PID),
         appStart (recipe: command run in the integration worktree, gitignored local
         settings to copy from the main checkout, address to open, what to avoid),
         snapshot (optional one-line context)
areas    [area]                       required; order of the area headings under To review
items    [{id, ticket, area, kind, title, steps, fixedIn?, state?, stateNote?, figures?}]
decisions    [{id, ticket, title, whatIsBuilt, options[{key, label, cost}], recommendation, steps, figures?}]
rulingsTaken [{id, ticket, title, why, alternative, recommendation, steps?, figures?}]
questions    [{id, source, text, options?[{key, label, cost?}], figures?}]
log          [{id, at (YYYY-MM-DD), outcome, source, figures?}]   newest first
```

A missing list counts as empty.

## Items

- `kind`: `behaviour` or `look` (checkable in the app, under **To review** by area), or
  `architecture` (nothing to see; collapsed under **Under the hood**).
- `area`: one of `areas`. An item whose area is not listed shows under **Other**.
- `steps`: template, then the clicks, then what to look for: `Suitcase front → drag a latch →
  it stops at the margin`.
- State: no `state` and no `fixedIn` is **to verify**. `fixedIn: N` is **fixed in round N**,
  verify again. `state: "being-fixed"` shows no buttons; `stateNote` says who is fixing it.
- Ids: `<AREA>-<n>` for run items (`DRG-3`); a finding the user raised keeps the user's id.

## Decisions, rulings, questions

- A **decision** waits for the user's ruling: what is built, lettered options each with its cost,
  a recommendation, and steps to see it.
- A **ruling taken** was made during the run and is already built: why, the alternative, the
  recommendation. A `recommendation` that starts with `Change` or `Must`, or names a follow-up
  or own ticket, is badged **recommend change**.
- A **question** shows option picks plus a note when it has `options`, a free-text answer
  otherwise; `source` names who raised it.

## Settling and the log

Settling = remove the entry from its list and push one log line at the top:
`{id, at, outcome, source}`. `outcome` starts with what was chosen (`Verified: …`, `b: …`,
`Superseded: …`). No status field: settled means "in the log". A log line may keep its figures
(shown behind "show drawing").

## Figures

`figures: [{file, caption}]`, `file` relative to the run folder (`fig/r1-delete-all.svg`).
SVG is inlined as markup, PNG/JPEG/GIF/WebP as base64. Draw an SVG by hand per
`lavish-axi playbook diagram`; take a screenshot from the running app. Add one only where text
alone leaves the situation hard to grasp.

## Answers

Send queues one Lavish tracked batch `{round, items[{id, label, answer, note}]}`, read with
`lavish-axi poll`. `answer`: `verify` | `change` (items), an option key | `discuss`
(decisions), `agree` | `wrong` (rulings), an option key or `note` (questions), `note` (a
note with no choice). Outside Lavish the user pastes the Copy all answers text: one
`<id>: <answer> (<note>)` per line.
