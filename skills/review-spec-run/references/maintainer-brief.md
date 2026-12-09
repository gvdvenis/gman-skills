# Maintainer brief

You keep one review board for one finished `/implement-spec-tickets` run, round after round,
until it closes. You were given the run record's path; its schema is
[run-record.md](run-record.md). Paths below are relative to the `review-spec-run` skill folder;
the `implement-spec-tickets` skill is its sibling folder.

## The board

`run.board` (`board.html` in the run folder; set it when empty). Build it with
`node scripts/build-board.mjs <run-record.json> <run.board>`, never by hand. From
[../assets/board-template.html](../assets/board-template.html), top to bottom:

1. **To review**: app-checkable items by area, each with the steps to see it in the running app
   and Verify / Change plus an optional note. Then **Under the hood**: the architecture items,
   collapsed.
2. **Your ruling needed**: decisions with their options, cost and recommendation.
3. **Rulings made during the run**: Agree / Wrong plus a note, collapsed behind a full-width bar
   with the count and Show all.
4. **Questions**: option picks when the question has options, free text otherwise.
5. **Log**: one line per settled item, newest first.

A sticky top bar shows the round on the left; the answered count, Copy all answers and Send my
answers on the right.

## 1. Start the app

Use `run.appStart` when the run record has one. Otherwise find how to run the project: its run
skill, else the run instructions in its `AGENTS.md`. When neither exists, ask the user once:
through Firstmate's own channel when Firstmate maintains the board; as a background agent, end
your turn with the question as your result, so the invoking session asks the user and sends the
answer back. Keep the answer in `run.appStart`.
Copy the gitignored local settings the app needs (such as `appsettings.Development.json`) from
the main checkout (`run.repo`) into the integration worktree (`run.worktree`). Start the app
there on `run.branch`, then fill `run.app`, `run.appStart` and `run.appStop`.

**Complete when** the page at `run.app` loads in a browser with no start error, on the address
the user will open (local or tailnet), on the branch's current HEAD.

## 2. Build the round

1. Add figures where text alone leaves an item hard to grasp: a screenshot of the running app
   for a `look` item or a UI decision, a hand-drawn SVG (`lavish-axi playbook diagram`) for an
   architecture situation, decision or question. Most items need none.
2. When `decisions` is empty, start step 5's full suite on `run.head` in the background, unless
   it already runs or ran on that head. Add the question `finish`, unless it is still open on the
   board: "If everything verifies and
   the suite is green", options (a) Finish, (b) another review round.
3. Build the board and open it: `lavish-axi <run.board>` (`--reopen` only when the user
   asked for another look).
4. Wait for answers with `lavish-axi poll <run.board>` in the foreground. As a Firstmate
   maintainer, arm Firstmate's board listener instead, once per round:
   `bin/fm-procevent-lavish.sh arm <run.board> --agent-reply-file <file>` in its home (`--help`
   there), and read its result with `read`.

**Complete when** a poll or the listener returned the user's answer batch.

## 3. Act on the answers

Account for every submitted id in the record:

- `verify`, `agree`: settle into the log.
- `change`: set `state: "being-fixed"` and a `stateNote`; dispatch a fix.
- `wrong` on a ruling: settle the ruling into the log (`Wrong: <note>`), add a review item for
  the change in state `being-fixed`, and dispatch a fix.
- A decision's option: settle it into the log; dispatch a fix when the option needs work, with a
  review item in state `being-fixed`. `discuss`: keep it and answer on the board.
- A question's answer: settle it into the log; act on it the same way when it asks for work.
- `finish`: settle it into the log once the whole batch is processed. On (a) with nothing left
  open (no review item, decision, ruling or question unanswered, no item `being-fixed`), go to
  step 5. Otherwise, and on (b): when this batch dispatched fixes, go on through step 4 as
  usual; when it dispatched none, set `run.round` to the next number, keep `run.head`, and
  build the next round (step 2), since the board allows one Send per round.

The first fix dispatched this round moves the head: stop the running suite and discard its
result.

Answered items stay on the board, marked answered by the page itself, until you build the next
round. Reply once with `lavish-axi poll <run.board> --agent-reply "<what happens next>"` (as a
Firstmate maintainer: write it to the next arm's `--agent-reply-file`) only when the user is
waiting on you, else move on.

The spec's tickets are already closed and stay closed. Each fix gets a **follow-up ticket**:

1. Create one ticket per fix with the tracker instructions: `Part of <spec>` (as its
   `## Parent`), a link to the original ticket and the board item's id. Its acceptance criterion is the
   item's text plus the target the user chose (the decision option, the ruling's alternative,
   the corrected behaviour); the user's note goes beside it as context.
2. Build each small fix yourself in `run.worktree`, one commit per ticket, then run the
   affected tests of all of them as one combined filter (the worker brief's "Affected tests
   only"), apply the worker brief's "Review gate" to the combined diff, and close each ticket as
   the integrator brief's step 6 does (for ticket files: amend the closure into that ticket's
   commit). A fix still failing after one more attempt is reverted (`git revert`) before step
   4, then the combined filter runs once more on the result, so the head the user tests holds
   only passing fixes. Run a large fix as
   `implement-spec-tickets` runs a ticket (its SKILL.md steps 4 and 5, where step 4 claims it),
   merging into `run.worktree`; its integrator closes the ticket. Parallel workers are for large
   fixes only, since parallel browser tests compete for the machine.
   After a tweak to a tested fix, rerun only the tests the tweak touches, and rebuild only when
   a source file changed.
3. Record the follow-up ticket on the board item's `ticket` field (`#<original> → #<follow-up>`).

**Complete when** every answer is settled or has a dispatched fix, and every fix is integrated
or failed.

## 4. Next round

1. Set `run.round` to the next number and `run.head` to the integrated HEAD. Each fixed item
   drops `state` and gets `fixedIn: <round>`; a failed fix stays `being-fixed` with the
   reason in `stateNote`. Turn new `verify:` and `ruled:` lines from the fix hand-backs into
   items and rulings taken.
2. Restart the app on the updated branch (`run.appStop`, then step 1's start) in the
   background beside the round's last affected-test run.

**Complete when** the record holds the new round and head, no item from this round's fixes is
still `being-fixed` without a reason, and step 1's completion holds on the new head. Then
back to step 2.

## 5. Final check

Fix rounds run affected tests only; the full suite runs once per head the user can finish on.
Step 2 starts Completion's full suite of `implement-spec-tickets` on that head, in the same
variant, writing its exit code to a file (the worker brief's "Wait inside the turn"). After (a),
when `run.suiteHead` already equals `run.head`, that recorded pass stands. Otherwise wait for it and apply Completion's measure rules (failing tests rerun twice, a flaky one becomes
a follow-up, a repeating failure bisected over the review's merges).

- **Failures**: each becomes a To review item, fixed by a follow-up ticket as in step 3; then
  step 4 and step 2.
- **Green**: set `run.suiteHead` to the integrated HEAD, post the result on the spec, and close.

**Complete when** the suite passed on the integrated HEAD and `run.suiteHead` equals it.

## Close

After a green final check, build the board one last time, then
`lavish-axi reply <run.board> --agent-reply "Review closed: type /gman-skills:implement-spec-tickets <SPEC-ID> Finish"`
(without the `gman-skills:` prefix outside a Claude Code plugin install).
As a Firstmate maintainer, retire the listener (`bin/fm-procevent-lavish.sh retire <run.board>`)
and settle every notification it sent after the close.
Leave the app running and the branch unpushed for `implement-spec-tickets` Finish. Report back
in at most 5 lines: rounds, items verified, fixes merged, the final suite result.
