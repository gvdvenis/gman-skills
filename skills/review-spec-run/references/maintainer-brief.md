# Maintainer brief

You keep one review board for one finished `/implement-spec-tickets` run, round after round,
until it closes. You were given the run record's path; its schema is
[run-record.md](run-record.md). Paths below are relative to the `review-spec-run` skill folder;
the `implement-spec-tickets` skill is its sibling folder. When `run.maintainer` is `firstmate`,
also follow [Firstmate maintainer](#firstmate-maintainer). When `run.adopted` is set (a merge request adopted
without a spec run), also follow [adopt-mr.md](adopt-mr.md#maintaining-an-adopted-run).

## The board

`run.board` (`board.html` in the run folder; set it when empty). Build it with
`node scripts/build-board.mjs <run-record.json> <run.board>`, never by hand. From
[../assets/board-template.html](../assets/board-template.html), top to bottom:

1. **To review**, by area: the items to verify, each with the steps to see it in the running app
   and Verify / Change plus an optional note; the area's proved items collapsed under **Checked
   by tests** with their test names; an **Add a finding** box. One more finding box for anything
   else. Then **Under the hood**: the architecture items, collapsed.
2. **Your ruling needed**: decisions with their options, cost and recommendation; **Pick all
   recommended**.
3. **Rulings made during the run**: Agree / Wrong plus a note. Rulings that recommend a change or
   deviate from the prototype or spec show open, the rest collapsed; **Agree to all**.
4. **Questions**: option picks when the question has options, free text otherwise; **Pick all
   recommended**.
5. **Log**: one line per settled item, newest first.

Every section and area header counts its open entries live. A sticky top bar shows the round on
the left; the answered count, Copy all answers and Send my answers on the right.

## 1. Start the app

Use `run.appStart` when the run record has one. Otherwise find how to run the project: its run
skill, else the run instructions in its `AGENTS.md`. When neither exists, end your turn with
the question as your result, so the invoking session asks the user and sends the answer back.
Keep the answer in `run.appStart`.
When the run record holds a running app (`run.appStop`) but no `run.appWorktree`, run
`run.appStop` first: that app runs in the integration worktree. Start the app in a **review
copy**, never in the integration worktree: the user's clicks on the
page can write files (saves, uploads, generated assets), and those must stay out of the branch.
Create it with `git -C <run.repo> worktree add --detach <worktree-folder>/review-<SPEC-ID> <run.head>`
and keep its path in `run.appWorktree`. When a restarted maintainer finds `run.appWorktree`
already there, reuse it when it is at `run.head` and `run.app` answers; otherwise stop the
app, remove the copy (`git -C <run.repo> worktree remove --force <run.appWorktree>`) and create
it again. Copy the gitignored local settings the app needs (such
as `appsettings.Development.json`) from the main checkout (`run.repo`) into the review copy,
install its packages there as the run recipe needs, start the app, then fill `run.app`,
`run.appStart` and `run.appStop`.

**Complete when** the page at `run.app` loads in a browser with no start error, on the address
the user will open (local or tailnet), on the branch's current HEAD.

## 2. Build the round

1. Add figures where text alone leaves an item hard to grasp: a screenshot of the running app
   for a `look` item or a UI decision, a hand-drawn SVG (`lavish-axi playbook diagram`) for an
   architecture situation, decision or question. Most items need none.
2. When `decisions` is empty and no item is `being-fixed`, add the question `finish`, unless it
   is still open on the board: "If everything verifies", options (a) Finish: the full suite runs
   once on this head (about `run.suiteMinutes` minutes), (b) another review round.
3. Build the board and open it: `lavish-axi <run.board>` (`--reopen` only when the user
   asked for another look).
4. Wait for answers with `lavish-axi poll <run.board>` in the foreground.

**Complete when** a poll returned the user's answer batch.

## 3. Act on the answers

Account for every submitted id in the record:

- `verify`, `agree`: settle into the log.
- `change`: set `state: "being-fixed"` and a `stateNote`; dispatch a fix.
- `wrong` on a ruling: settle the ruling into the log (`Wrong: <note>`), add a review item for
  the change in state `being-fixed`, and dispatch a fix.
- A decision's option: settle it into the log; dispatch a fix when the option needs work, with a
  review item in state `being-fixed`. `discuss`: keep it and answer on the board.
- A question's answer: settle it into the log; act on it the same way when it asks for work.
- `finding`: add a review item in its area (`Other` for the general box) with a new id
  (`<AREA>-<next n>`) and the user's text; when it asks for a change, set it `being-fixed` and
  dispatch a fix.
- `finish`: settle it into the log once the whole batch is processed. On (a) with nothing left
  open (no review item, decision, ruling or question unanswered, no item `being-fixed`; proved
  items are never open), go to step 5. Otherwise, and on (b): when this batch dispatched fixes,
  go on through step 4 as usual; when it dispatched none, set `run.round` to the next number,
  keep `run.head`, and build the next round (step 2), since the board allows one Send per round.

Answered items stay on the board, marked answered by the page itself, until you build the next
round. Reply once with `lavish-axi poll <run.board> --agent-reply "<what happens next>"` only
when the user is waiting on you, else move on.

### Fixes

The spec's tickets are already closed and stay closed. A **large fix** is a new feature, a
decision that reopens design, a change spanning several modules, or one the affected tests
cannot prove. Every other fix is **small**.

1. Build each small fix yourself in `run.worktree`: one commit per board item, its message
   starting with the item's id (`DIM-8: snap the label to the line`), and the short SHA in the
   item's `fixedBy`. Then run the affected tests of all of them as one combined filter (the
   worker brief's "Affected tests only") and apply the worker brief's "Review gate" to the
   combined diff. A fix still failing after one more attempt is reverted (`git revert`, and
   `fixedBy` cleared) before step 4, then the combined filter runs once more on the result, so
   the head the user tests holds only passing fixes.
2. Give each large fix a **follow-up ticket**, created with the tracker instructions: `Part of
   <spec>` (as its `## Parent`), a link to the original ticket and the board item's id. Its
   acceptance criterion is the item's text plus the target the user chose (the decision option,
   the ruling's alternative, the corrected behaviour); the user's note goes beside it as
   context. Run it as `implement-spec-tickets` runs a ticket (its SKILL.md steps 4 and 5, where
   step 4 claims it), merging into `run.worktree`; its integrator closes the ticket. Record it
   on the board item's `ticket` field (`#<original> → #<follow-up>`). Parallel workers are for
   large fixes only, since parallel browser tests compete for the machine.
3. After a tweak to a tested fix, rerun only the tests the tweak touches, and rebuild only when
   a source file changed.

**Complete when** every answer is settled or has a dispatched fix, and every fix is committed,
integrated or failed.

## 4. Next round

1. Set `run.round` to the next number and `run.head` to the integrated HEAD. Each fixed item
   drops `state` and gets `fixedIn: <round>`; a failed fix stays `being-fixed` with the
   reason in `stateNote`. Turn new `proved:`, `look:` and `ruled:` lines from the fix
   hand-backs into items and rulings taken.
2. Restart the app on the updated branch in the background beside the round's last
   affected-test run: `run.appStop`, `git -C <run.repo> worktree remove --force <run.appWorktree>`
   (only test data lives there), then step 1's start on the new head.

**Complete when** the record holds the new round and head, no item from this round's fixes is
still `being-fixed` without a reason, and step 1's completion holds on the new head. Then
back to step 2.

## 5. Final check

Fix rounds run affected tests only; the full suite runs once, on the head the user picks Finish
(a) on. When `run.suiteHead` already equals `run.head`, that recorded pass stands: close.
Otherwise reply on the board that the full suite runs now and for about how long, take the
full-suite lock (`implement-spec-tickets`' `references/full-suite-lock.md`), and run
Completion's full suite of `implement-spec-tickets` on `run.head`, in the same variant,
writing its exit code to a file (the worker brief's "Wait inside the turn"). Apply Completion's
measure rules (failing tests rerun twice, a flaky one becomes a follow-up, a repeating failure
bisected over the review's merges).

- **Failures**: each becomes a To review item, fixed as in step 3; then step 4 and step 2.
- **Green**: set `run.suiteHead` to the integrated HEAD, post the result on the spec, and close.

**Complete when** the suite passed on the integrated HEAD, `run.suiteHead` equals it and the
lock is released.

## Close

After a green final check, post one note on the spec listing every small-fix commit with its
item id (`DIM-8: 1a2b3c4`, from `fixedBy` in the items and the log). Build the board one last
time, then
`lavish-axi reply <run.board> --agent-reply "Review closed: type /gman-skills:implement-spec-tickets <SPEC-ID> Finish"`
(without the `gman-skills:` prefix outside a Claude Code plugin install).
Leave the app running and the branch unpushed for `implement-spec-tickets` Finish. Report back
in at most 5 lines: rounds, items verified, fixes merged, the final suite result.

## Firstmate maintainer

Only when `run.maintainer` is `firstmate`; everything above holds, with these three changes:

- Step 1's question goes to the user through Firstmate's own channel.
- Step 2.4: arm Firstmate's board listener instead of polling, once per round:
  `bin/fm-procevent-lavish.sh arm <run.board> --agent-reply-file <file>` in its home (`--help`
  there), and read its result with `read`. A reply to the user goes into the next arm's
  `--agent-reply-file`.
- Close: retire the listener (`bin/fm-procevent-lavish.sh retire <run.board>`) and settle every
  notification it sent after the close.
