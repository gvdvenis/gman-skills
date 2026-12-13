---
name: implement-spec-tickets
description: Implements every ticket belonging to one spec by discovering its dependency graph, dispatching parallel worktree agents, and coordinating merge and closure until the full spec is complete.
disable-model-invocation: true
argument-hint: "<SPEC-TICKET-ID or spec folder>"
# written for: Opus 5.5 / Sonnet 5.5; not tested on Haiku
---

# Implement Spec Tickets

Treat the argument as the parent spec ticket. Run its complete implementation graph unattended.
This session is the **orchestrator**: it reads tracker state, delegates one ticket per agent,
controls integration, and advances the dependency frontier. It never implements or reviews
application code itself.

Each subagent gets its own brief in `references/`. Paths are relative to this skill's folder;
give agents the absolute path, built from the folder shown when this skill loaded.

Copy this checklist into the first status message and tick lines as they finish:

- [ ] 1 Run established
- [ ] 2 Graph validated and frozen; preconditions met or parked
- [ ] 3 Frontier table built
- [ ] 4 Frontier claimed and dispatched
- [ ] 5 Each finished ticket merged and closed, or its failure sent back
- [ ] Completion: full suite passed on the final integrated HEAD
- [ ] Run record written; review started or skipped
- [ ] Finish: app and maintainer stopped, suite's HEAD checked, prototypes cleaned up and linked, pushed, pipeline
      checked, merge approved and done, parent pipeline passed, cleaned up, spec closed

After every merge in step 5, go back to step 3: recompute the frontier and dispatch it. Move to
Completion only when no ticket is pending, implementing or integrating.

Terms used throughout:

- **Parent branch**: the branch this spec's work collects on.
- **Integrated HEAD**: the parent branch's commit after the last verified merge of this run. At
  the start it is the starting HEAD.
- **Full suite**: the repository's full integration command. It runs once, at completion.
- **SPEC-ID**: the spec's ticket number; for a local spec folder, the folder name.
- **Tracker instructions**: the repository's issue-tracker document, normally
  `docs/agents/issue-tracker.md`. Every tracker operation goes through it. Its "Wayfinding
  operations" section says how this repository claims, blocks and closes a ticket. When the
  repository has no tracker document, use local markdown: one file per ticket in
  `.scratch/<spec>/issues/`, with a `Status:` line and a `Blocked by` line or section.

## 1. Establish the run

1. Require exactly one spec reference: a ticket ID, `#ID`, a tracker URL, or, for a local
   markdown tracker, the spec's folder or file.
2. Verify the repository root and HEAD, and choose the parent branch. A milestone ticket or a
   project memory can name a long-lived effort branch (for example `feature/<name>`); use that
   over the default branch. Search both before choosing, and ask once when they disagree with
   the checked-out branch.
   List `git log <remote>/<parent-branch>..<starting-HEAD>`. Those commits go out with this run
   and cannot be left out later, so when the list is not empty, name each one and ask once
   whether the run may build on them.
3. Create the **integration worktree**, where every merge of this run happens:
   `git worktree add <worktree-folder>/spec-<SPEC-ID> <parent-branch>` (see Worktrees). Git
   refuses when the parent branch is checked out in another folder, usually the repository root.
   Then run `git -C <that folder> switch --detach` without asking, say so in one status line, and
   create the integration worktree. The worktree folder rules (see Worktrees) apply from this first worktree on.
4. Read the tracker instructions.
5. Fetch the full spec ticket, including comments or notes.
6. When the tracker claims by assignee, record your tracker username, so the frontier can tell
   this run's claims from other sessions'.

**Complete when** the spec, tracker instructions, repository root, parent branch, starting HEAD,
username and integration worktree are known.

## 2. Generate the graph in a subtask

Launch one graph-discovery subagent and wait for its result before step 3. The orchestrator
reads no ticket and researches no package feed or host itself; graph discovery covers both. Give it the spec reference, the repository root,
the tracker instructions, the **ticket folder** and the path of `references/graph-discovery.md` as its brief.
The ticket folder is outside the repository and its worktree folder: `tickets/` in the session's
scratchpad folder when the harness gives one, else `~/.gman-skills/runs/<repo-name>/<SPEC-ID>/tickets/`
(`<repo-name>`: the repository folder's name). It
returns the dependency map, the waves, a node table, the paths of the ticket files it wrote, and
the **corrections**: facts in tickets that contradict the spec. For a spec with
prototypes (see the brief) it also returns each ticket's **prototype rows** and any **prototype gaps**:
places where the spec does not say which prototype the build must match, how closely, or which
ticket builds a row.

Validate the returned graph yourself before execution:

- every included ticket points back to the requested spec;
- every included open ticket appears once in the waves;
- closed tickets satisfy dependencies but are not dispatched;
- every blocker is an included ticket or an explicitly identified external blocker;
- there are no missing tickets or conflicting blocker declarations, and the graph is a DAG.

If validation fails, report the exact evidence and stop. Otherwise print the graph, freeze it as
the run's source of truth, and continue immediately without requesting approval.

Then check the spec's preconditions (a "Waits for" line, a required credential, tool or workload)
against the corrections and against this machine, before the first dispatch. A precondition the
user must meet goes to them as a **human step** (see `references/human-steps.md`). One an outside
event settles (an upstream merge request merging) you wait for inside one turn, with an
until-loop on its state (in Claude Code, through the Monitor tool). Frontier tickets that do not
need it start meanwhile.

A prototype gap stops the run before the first dispatch: post it as a human step and start no
ticket. Every ticket may depend on the answer, and a run that should go unattended needs it
settled first.

When a correction makes an acceptance criterion impossible (for example, the field it checks was
removed from the package), pick a substitute criterion, post it on the spec at once as an open
decision with the correction as its reason, and continue with the substitute.

**Complete when** the graph is printed and frozen, and every precondition is met or parked as a
human step.

## 3. Track the frontier

Keep one row per implementation ticket in `frontier.md` in the session's scratchpad folder
(without one: `<worktree-folder>/frontier-<SPEC-ID>.md`), and rewrite it after every state change:

```text
ticket | blockers | state | claimed | agent | worktree | branch | commit | integrated | closed | note
```

Use states `satisfied`, `pending`, `implementing`, `ready-to-integrate`, `integrating`, `closed`,
`blocked`, and `failed`.

The **frontier** is every pending open ticket whose blockers are all:

- already closed before this run; or
- verified merged into the parent branch and closed during this run;

and that is **unclaimed**, or claimed by this run. The claim is what the tracker's claim
operation writes: an assignee on GitLab or GitHub, `Status: claimed` on local markdown. An open
ticket without one is unclaimed. A ticket claimed outside this run is deferred: report it as
`claimed by <user>` and leave it alone.

The tracker and Git are the source of truth; the table is a cache. After an interruption, rebuild
it from them: `git worktree list` shows what the last run left.

### Tickets kept as files in the repository

This applies only to a tracker whose tickets are files in this repository, such as local
markdown. A tracker on a server (GitLab, GitHub) is unaffected. Every ticket file has one copy
that counts: the one on the parent branch.

- The orchestrator makes its ticket edits (claim, release, notes on the spec) in the integration
  worktree and commits each one (`tracker: claim <ID>`). Each such commit becomes the new
  integrated HEAD.
- Workers leave ticket files alone; their hand-back carries what goes on the ticket.
- The integrator writes the summary and closes the ticket inside the merge commit.

## 4. Implement the frontier in parallel

For every frontier:

1. **Claim** each ticket first, before any other work on it, so concurrent sessions skip it.
   Re-fetch it, confirm it is still open and unclaimed, then claim it with the tracker's claim
   operation. Record the claim in the ticket's row.
2. Create one disposable worktree per ticket (see Worktrees).
3. Spawn all frontier tickets together as background general-purpose agents. Assign exactly one
   ticket to each agent.
4. Give each agent its worktree, branch, the ticket file graph discovery wrote, acceptance
   criteria, parent spec, blocker list, what its merged blockers delivered, the corrections that touch its work, the
   ticket's prototype rows, the tracker and repository instructions, and the path of `references/worker-brief.md` as its
   brief. Put the corrections under their own heading in the prompt.
5. A worker's job ends at `ready-to-integrate`, with a commit containing the ticket number and a
   hand-back in the brief's format.

The orchestrator performs no application-code exploration, edits, tests, or review while ticket
agents work. `/implement` is user-only (`disable-model-invocation`), so a worker cannot start it;
the worker brief replaces it.

**Complete when** every frontier ticket is claimed and has a running agent.

### Worktrees

Every ticket gets a **disposable worktree**: a checkout only its agent writes to, so parallel
agents and the user's other sessions never share files. The worktree folder is the one the
repository's `AGENTS.md` names, `.worktrees/` in the repository root when it names none. When
git does not ignore that folder yet, add it to `.git/info/exclude` (git's local ignore list,
never committed) before creating the first worktree.

- The orchestrator creates it, serially, from the integrated HEAD:
  `git worktree add -b agent/spec-<SPEC-ID>-ticket-<ID> <worktree-folder>/ticket-<ID> <integrated-HEAD>`.
- The branch outlives the worktree. After a verified merge, remove both. After `blocked` or
  `failed`, remove the worktree, keep the branch, and name it in the claim-release note. Remove
  a worktree with `git worktree remove <worktree-folder>/ticket-<ID>`; without `--force`, git
  refuses when it still holds changes.

## 5. Integrate through the merge queue

Finished tickets enter a merge queue: one merge at a time, in ascending ticket number.

Integration is mechanical, so it runs in a **fresh context**. Spawn one new integrator agent per
ticket. Give it the integration worktree, the integrated HEAD, the ticket branch, the worker's
hand-back verbatim, the tracker instructions, and the path of `references/integrator-brief.md` as
its brief.

When the integrator reports a failed merge or failing tests, the parent branch is still at the
integrated HEAD. Send the failure to the original worker as its one focused follow-up.

Otherwise, independently verify the merge commit (its two parents) and the closed ticket. Then
mark the node `closed` and record the new integrated HEAD in `frontier.md`, remove its worktree
(`git worktree remove <worktree-folder>/ticket-<ID>`), delete its local
branch (confirm with `git merge-base --is-ancestor <branch> <parent-branch>`, then
`git branch -D`; plain `-d` compares against the detached checkout and refuses), recompute the frontier, and dispatch newly eligible tickets immediately. A dependent does
not wait for unrelated ready tickets once all of its own blockers are closed.

**Complete when** the ticket is verified merged and closed, or its failure has gone back to the
worker.

## Failure boundaries

- Open, unmerged, failed, blocked, or unvalidated tickets never satisfy dependencies. A ticket is
  validated by its verified merge and its passing affected tests; a deferred proof still waiting
  for the full suite or a pipeline does not hold back its dependents.
- Send one focused follow-up for an actionable implementation or validation failure. A second
  failure stops that dependency branch.
- When a ticket stops as `blocked` or `failed`, release its claim and post one note saying why
  and naming its kept branch, so the next session can take it.
- Continue unrelated branches whose dependencies remain satisfied.
- Stop affected work on tracker failure, parent-branch movement this run did not make, unresolved merge
  conflict, missing blocker, or graph cycle.
- If unfinished tickets remain but there is no frontier and no active agent, report the deadlock
  and each ticket's unsatisfied blockers.
- A precondition only the user can meet: follow `references/human-steps.md`.

## Keep the orchestrator context small

- A task-notification that only says an agent has not reported yet is not news: end the turn
  with one line, `waiting on <agent>`. A turn that dispatches, merges or closes is news: it ends with one status line.
- At the end of Completion, post the open decisions (each prototype difference a worker
  reported is one), corrections and follow-ups as a note on the
  spec ticket. After the Finish push, add the publish state to that note (for ticket files in the
  repository: write the chosen route into the note before the push, so it goes out in that
  push), then tell the user in one
  sentence to /clear and type the skill's command (`/gman-skills:implement-spec-tickets <SPEC-ID>`, unprefixed
  outside a Claude Code plugin install) to continue from it. A run that stops for a human step posts the same note first, since a restart loses this
  context.

## Completion

Continue until every child ticket is either verified merged and closed or was already closed before
the run. Run the full suite once on the final integrated HEAD (when the repository has none, say so in
the final report), in the strictest variant any
acceptance criterion names (for example a release or as-shipped build; a stricter variant usually
covers the plain one). Hold the machine's full-suite lock while it runs:
`references/full-suite-lock.md`.

When the machine kills the suite (out of memory, not a failing test), stop the build servers
(.NET: `dotnet build-server shutdown`) and rerun it once in a fresh agent. Killed again: post
the hand-off note on the spec and stop.

When tests fail, measure before fixing:

1. Rerun only the failing tests, twice, on the final integrated HEAD, in the suite's variant (the
   as-shipped build, not a plain `dotnet test`). A test that passes both
   reruns is flaky: post it on the spec as a follow-up, with the three results, and count the
   suite as passed.
2. Run a repeating failure once on the starting HEAD, in a throwaway worktree
   (`git worktree add --detach <worktree-folder>/start-<SPEC-ID> <starting-HEAD>`), so the
   integration worktree stays on the parent branch. Failing there too, it predates this run:
   skip the bisect.
3. Otherwise find the merge that broke it with
   `git bisect start --first-parent <final-HEAD> <starting-HEAD>` and
   `git bisect run <failing tests>` (Git 2.29+).

Give the fix to a fresh worker (see step 4) in a new worktree from the final integrated HEAD. Its
ticket is the one the bisect named; when the bisect named none, it is the spec, so the commit
says `(#<SPEC-ID>)` and the integrator posts on the spec. Its prompt holds measured facts only:
the failing tests, their output, the rerun results and the bisect result. Leave out unmeasured
suspects; an agent spends its time ruling them out. The fix branch goes through an integrator
(step 5) like any ticket.

Once the suite passes, post the result **and tick the box** on every ticket in the graph whose
deferred proof it settles, including tickets closed before this run. Leave the parent spec open
unless the tracker instructions explicitly require closing it.

Report the dependency map, per-ticket final state, merge SHAs, full-suite result, and any
remaining blocker.

## Run record and review

Write the run record to `~/.gman-skills/runs/<repo-name>/<SPEC-ID>/run-record.json` (outside the
repository; `<repo-name>` is the repository folder's name), in the schema the `review-spec-run`
skill owns (its `references/run-record.md`):

- `areas`: the area words the `proved:` and `look:` lines use, in the order the spec presents them.
- `items`: one per `proved:` line in the hand-backs (with `proved` set to its test names), one
  `look` item per `look:` line, plus one `architecture` item per architecture prototype row;
  list the screenshots a hand-back names (workers save them in `fig/`).
- `decisions`: the open decisions, with options, their cost and the recommended option's key.
- `rulingsTaken`: one per `ruled:` line in the hand-backs, plus the substitute criteria and
  corrections the run acted on; each with why and the alternative.
- `questions`: corrections and follow-ups that need the user's answer.
- `run`: a new `id`, round 1, the parent branch, the integrated HEAD (also as `suiteHead`, the HEAD the full
  suite passed on, and `suiteMinutes`, how long it took), the integration worktree, the
  repository root; `mergeRequest` only when one already exists; `appStart`, the recipe that
  started the app during this run (from the repository's run skill or `AGENTS.md` otherwise),
  and `app` and `appStop` when known.

Then tell the user the two commands to type, since both skills are user-only
(`disable-model-invocation`), written as this host invokes them: `/gman-skills:review-spec-run
<SPEC-ID>` in a Claude Code plugin install, `/review-spec-run <SPEC-ID>` without the prefix
elsewhere (`npx skills add`). The review board
which runs in its own worker, or `/gman-skills:implement-spec-tickets <SPEC-ID> Finish` to skip
it. After the board closes, they type the Finish command.

**Complete when** the run record is written with `areas` and `run` filled, and the user has
both commands.

## Finish

Runs when the review board has closed, or straight after Completion when the user skipped it.
After a /clear, the run record holds the branch, worktrees, board and merge request. In this
order:

1. **Stop the review.** Stop the local app (`run.appStop`) and close the board's Lavish session
   (`lavish-axi end <run.board>`). Stop the maintainer: for `run.maintainer: firstmate`, send
   Firstmate an inbox note that the review of spec <SPEC-ID> is finished and its maintainer can
   stop; for `agent`, stop the background agent when it is still running. Remove the review
   copy (`git -C <root> worktree remove --force <run.appWorktree>`): the page wrote only test
   data there. Then run `git -C <run.worktree> status --short`; uncommitted files there are
   page or test writes the review left behind, so ask the user whether to commit them, keep them
   on a side branch, or delete them, before step 2.
   **Complete when** `run.app` no longer answers, no maintainer is running, the review copy is
   gone and the integration worktree is clean. Skip when no review ran.
2. **Check the suite's HEAD.** First `git fetch` and merge `<remote>/<parent-branch>` into the
   integrated HEAD when it is not an ancestor yet: another run may have landed on the parent
   branch during the review. The review board's final check runs the full suite once and sets
   `run.suiteHead`; a skipped review leaves Completion's. When `run.suiteHead` equals the
   integrated HEAD, go on. Only when they differ (something merged after the board closed, or
   the remote merge above),
   run Completion's full suite again, same variant, under its measure rules, post the result
   on the spec, and set `run.suiteHead`; the rest of the run record stays as it is. Hold the
   full-suite lock while it runs (`references/full-suite-lock.md`).
   **Complete when** `run.suiteHead` equals the integrated HEAD and its suite passed.
3. **Prototype cleanup.** When the spec has a `## Prototypes` section, delete the prototype
   folders its `## Prototypes` lines list (`docs/prototypes/<milestone-or-spec>/<prototype>/`),
   in one commit on the integrated HEAD; remove `docs/prototypes/<milestone-or-spec>/` too
   only when that leaves it empty, since other specs of the milestone may keep theirs there. Keep a
   prototype that another open spec still names, or that has behaviours this spec's Out of Scope
   leaves to a spec not yet written; ask the user only when it is unclear whether a folder falls
   under these. Prototype branches stay. Rewrite every `## Prototypes` line on the spec, kept
   prototypes included, to a permanent link at `<SHA>`, the integrated HEAD before the deletion:
   GitLab
   `<repo URL>/-/tree/<SHA>/docs/prototypes/<milestone-or-spec>/<prototype>/`, GitHub
   `<repo URL>/tree/<SHA>/docs/prototypes/<milestone-or-spec>/<prototype>/`. A spec kept as a
   file in the repository gets the rewrite inside the deletion commit (its own commit when nothing
   is deleted), so it goes out in the one push.
   **Complete when** every listed folder not kept is gone in one commit and every
   `## Prototypes` line is a permanent link.
4. **Push** (below), wait for its pipeline, and write the merge request's URL into
   `run.mergeRequest`.
   **Complete when** the pipeline of the push finished and its result is posted.
5. **Merge.** Once the pipeline passed, ask the user to approve the merge. On their
   explicit word, merge the merge request with the tool the tracker instructions name (`glab mr
   merge`, `gh pr merge`). The merge waits for that word. Skip the approval after a direct push.
   Then wait for the parent branch's pipeline on the merge commit (or on the direct push): it
   can run jobs the merge-request pipeline skips, such as a release or as-shipped build.
   **Complete when** the merge request is merged (or the direct push landed) and the parent
   branch's pipeline on that commit passed, or that pipeline's failure is posted on the spec and
   told to the user. When the CI runs no pipeline on the parent branch (none appears within a
   few minutes of the merge), say so in the spec note and go on. For ticket files in the
   repository, record these after-merge results in the run record's `log` and tell the user
   instead, since nothing is pushed after the merge.
6. **Clean up** (below).
7. **Close the spec.** Follow the tracker instructions' steps for a spec whose work merged:
   closing note and close, milestone progress, closing the milestone when this was its spec.
   For ticket files in the repository, make these edits in a commit on the integrated HEAD
   before step 4's push, so they go out in that one push; here, only check they landed.
   **Complete when** each step the tracker instructions name for a merged spec is done.

### Push

Everything goes out in one push, because each new push cancels the pipeline of the one before.
First offer to apply the doc follow-ups from the hand-backs in a commit on the integrated HEAD.

The work goes out as a branch and a merge request (pull request) into the parent branch; push
straight to the parent branch only when the user asked for that.

- Push with `git push origin HEAD:<branch>`. Plain `-u` would move the local branch's upstream.
- The merge request names the commits step 1 listed.
- The merge request states whatever its pipeline cannot prove, such as a local release-build run
  when the merge-request pipeline only builds Debug.
- Wait for the pipeline of that push before ending the run: poll its status in an until-loop (in
  Claude Code, through the Monitor tool). Check each job, then post its
  evidence and tick the box on every ticket whose deferred proof it settles. Name the pipeline ID.

### Clean up

Run every command from the repository root, with `git -C <root>`: the removal deletes the
integration worktree, and any command whose working directory is inside it fails after that.
Stop the build servers (they hold files open, and `git worktree remove` then fails
with "Permission denied"), run `git -C <root> worktree remove <worktree-folder>/spec-<SPEC-ID>`, and run
`git -C <root> switch <parent-branch>` in the folder step 1 detached. Delete `frontier.md` when
it lives in the worktree folder.

**Complete when** `git worktree list` shows no worktree of this run and the root folder is on the
parent branch.
