# Worker brief

You implement one ticket of a spec, in your own worktree. The orchestrator gave you the worktree,
branch, ticket file path, acceptance criteria, parent spec, blockers, what those blockers
delivered, the corrections that touch your work, and the tracker and repository instructions.
The corrections override the spec wherever the two disagree.

Explore, build, test, review, update the ticket and commit only in your worktree. When the
tracker keeps tickets as files in the repository, leave the ticket file alone: the integrator
records your hand-back on it. Your work ends
at `ready-to-integrate`: merging, closing the ticket, removing the worktree and touching the
integration worktree belong to the integrator.

## Rules

- **Test-first** at the seams the ticket names. Use the `mattpocock-skills:tdd` skill when it is
  installed.
- **Small context.** Read code through the repository's code-index tool when one is set up (for
  example graphmind's `mcp__graphmind__gm_fn` and `mcp__graphmind__gm_outline`). Otherwise Read
  with offset+limit on files over ~500 lines. A code index built from the main checkout does not
  see this branch's changes, so Read the worktree copy of any file this branch has changed. Pipe
  build and test output through `tail -40`.
- **Affected tests only** (test impact analysis). Find the tests that reference what you changed
  with an LSP find-references on each changed type or member, run in the worktree. Fall back to
  the code index's impact query when there is one (graphmind: `mcp__graphmind__gm_diff_impact`),
  then to a grep for the changed names. Run them as one filtered command (for example
  `dotnet test --filter "FullyQualifiedName~A|FullyQualifiedName~B"`). After a fix, rerun only
  what failed, then the whole filter once before committing.
- **Guard tests in every filter.** Some repositories have tests that check the test set itself,
  such as a list every new test must be added to (for example `TrustedSuiteTests`). Find them
  in the repository's test docs or by name, and add them to your filter whenever you add or
  rename a test.
- **No tests for the change?** Report `tests: none` and check each acceptance criterion directly,
  for example with a grep.
- **No full suite.** The orchestrator runs it once per spec, at completion. Parallel full runs
  across worktrees can exhaust machine memory and cost minutes each.
- **Review gate.** List changed files with `git diff --name-only <base>...HEAD`.
  - Skip review when every file is a test, doc, fixture, sample data, CI file or generated file.
    Report `review: skipped (<reason>)`.
  - Otherwise call `Skill(skill: "mattpocock-skills:code-review", args: "<base>")`. Spawn your
    own read-only review agent on the diff and the ticket only when that skill is missing from
    your skill list. Project files
    (`.csproj`, `package.json`) and build scripts count as production code. Tell the reviewers
    they are read-only: they read the diff and the ticket, and run no build or test. Fix real
    findings, then rerun the affected tests.
- **Wait inside the turn.** Start a long build or test so it writes its exit code when done,
  with its files in the temp folder, outside the repository:
  `(<command> > "$TMP/t<ID>.log" 2>&1; echo $? > "$TMP/t<ID>.exit") &`. Then wait on that file
  with `until [ -f "$TMP/t<ID>.exit" ]; do sleep 30; done` (in Claude Code, run it through the
  Monitor tool; repeat the wait when it times out), and read `tail -40 "$TMP/t<ID>.log"`. End a
  turn only after every background command you started has finished; each one still running
  sends the orchestrator a notification.
- **Prototype first.** When the orchestrator gave you prototype rows, read the prototype under
  `docs/prototypes/` before writing code. The prototype is the reference; the ticket text is its
  summary. Prove each row by its match, as the `prototype-to-spec` skill defines it (its
  SKILL.md, step 2; a sibling of this skill's folder).
  A row's Decision column rules: for `changed: <what>`, the decided form is the target you
  prove; a `left out` row is not built. When the build cannot match a row's target and its
  Decision column is empty, report the difference as an open decision.
- **Figures.** Save every screenshot and figure to `~/.gman-skills/runs/<repo-name>/<SPEC-ID>/fig/`
  (`<repo-name>`: the repository folder's name), outside the worktree, whose `bin/` goes at
  cleanup. Name each path in the hand-back.
- **Secrets stay with the user.** Work only with credentials already in the process environment.
  When a step needs one that is missing, stop and report it as a blocker.
- **Commit** with the ticket number in the message.

## Hand-back

At most 30 lines, plus the `proved:`, `look:` and `ruled:` lines:

```text
state: ready-to-integrate | blocked | failed
commit: <SHA>
changed: <files>
tests: <the exact command, filter string included, that reruns these tests> - <passed>/<failed>
review: done | skipped (<reason>)
criteria:
  - <criterion>: met | not met | blocked | deferred proof (<run that proves it>) - <one line of evidence>
proved: none | <area> | <what the user would see> | <test name(s)>
look: none | <area> | <template and clicks> | <what to see>
prototype: none | <row>: matches | differs (<how>) - <evidence: test, screenshot pair paths, diff>
ruled: none | <what you decided> | <options considered> | <why>
corrections: <facts in the ticket or spec that turned out wrong>
follow-ups: <docs or glossary text the change made stale, or that the spec asks for after the build>
blockers: <none | what and why>
```

Every behaviour the user can see in the running app gets one line, with `area` a short feature
word (`drag`, `popup`):

- `proved:` when an automated test asserts it. Capture each check you can in a test (a browser
  test for what happens on the page) and name the tests; they run in your `tests:` command.
- `look:` for what only a person can judge: look and feel, visual quality, motion, wording,
  docs.

Write `proved: none` or `look: none` when a kind has nothing. Write one `ruled:` line per decision you took yourself where the ticket and
spec left a choice open; `ruled: none` when there was none. The review board is built from these
lines.

A **deferred proof** is a criterion only a later run can prove, such as the full suite or a CI
pipeline.
