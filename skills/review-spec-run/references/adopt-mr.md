# Adopt a merge request

For a ticket whose work has an open merge request (or pull request) but no run record, because it
was built outside `/implement-spec-tickets`. Write a run record from the merge request, so the
review then runs exactly as for a spec run. `<SPEC-ID>` is the ticket number.

## Find the merge request

The one given (`!120`, a URL), else the ticket's open merge request: its description says
`Closes #<ticket>`, or its source branch names the ticket. None open: say so and stop. Several:
ask which one. A merge request given without a ticket (no `Closes #<ticket>`, no ticket in the
branch name): ask which ticket it belongs to, and stop until the user names one. The record path,
the ticket notes and the follow-ups all need it. A merge request from a fork: say adoption
needs its branch in this repository, and stop.

## Write the run record

`~/.gman-skills/runs/<repo-name>/<SPEC-ID>/run-record.json`, schema [run-record.md](run-record.md):

- `run.adopted`: the merge request's number (`120`). It marks the record as adopted.
- `run.id` `<SPEC-ID>-<UTC now>`, `run.spec` the ticket number, `run.title` the ticket's title,
  `run.round` 1, `run.mergeRequest` its URL, `run.board` `board.html` in the run folder.
- `run.repo`: the repository root. `run.branch`: the merge request's source branch;
  `git -C <run.repo> fetch origin <branch>`. `run.worktree`: a worktree already on that branch
  (`git -C <run.repo> worktree list`), else
  `git -C <run.repo> worktree add <run.repo>/.worktrees/mr-<number> <branch>` (that path marks
  it as created by the adoption). Its HEAD must be
  the merge request's head (`origin/<branch>`): behind only and clean, fast-forward it
  (`git merge --ff-only origin/<branch>`); dirty, ahead or diverged, ask the user and stop.
  `run.head`: its short HEAD.
- `run.suiteHead` empty (no full suite ran on this head yet). `run.suiteMinutes`: from the
  project's `AGENTS.md` or CI, else a guess said as one in `run.snapshot`.
- `run.snapshot`: `Adopted from !<number>: built outside /implement-spec-tickets.`
- `areas` and `items`: one item per acceptance criterion of the ticket (and of its spec, when the
  ticket names one), `behaviour` or `look` with steps to see it in the running app; what the
  diff changes that no criterion covers becomes an `architecture` item. Areas from the parts of
  the app the diff touches. A test the merge request adds that asserts an item goes in its
  `proved` only after it passed on `run.head` (run just that test); a failing or unrun test
  leaves the item open for the user.
- `questions`: anything the ticket or merge request discussion left open. `decisions` and
  `rulingsTaken` stay empty: no run recorded any.

**Complete when** the record is written and `run.branch` and `run.worktree` exist.

## Maintaining an adopted run

The maintainer brief holds, with these changes (only when `run.adopted` is set):

- The merge request's branch is the integration branch: push `run.worktree` to it at the end of
  each round's fixes (step 4), so the merge request shows what the user reviews.
- A follow-up ticket for a large fix is `Part of #<SPEC-ID>`; its work merges into `run.worktree`.
- Step 5's full suite is the project's own full test command (`AGENTS.md` or CI), not
  Completion's.
- Close: post the small-fix note on the ticket, push, and reply
  `Review closed: merge !<number>`. Never merge it yourself; there is no Finish step.
- Clean-up, since no Finish does it: once the user says the merge request is merged (or asks to
  drop the review), stop the app (`run.appStop`), end the board's Lavish session
  (`lavish-axi end <run.board>`), remove the review copy
  (`git -C <run.repo> worktree remove --force <run.appWorktree>`: the app wrote only test data
  there), and remove `run.worktree` when it is `<run.repo>/.worktrees/mr-<run.adopted>`
  (`git -C <run.repo> worktree remove <run.worktree>`, not forced: it holds the reviewed work).
  Leave any other worktree.
