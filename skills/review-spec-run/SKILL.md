---
name: review-spec-run
description: Turn a finished /implement-spec-tickets run, or any open merge request, into a Lavish review board kept across rounds by a separate maintainer.
disable-model-invocation: true
argument-hint: "<SPEC-TICKET-ID, spec folder, or ticket / !MR with an open merge request>"
---

# Review spec run

Hand the review of one finished `/implement-spec-tickets` run, or of one open merge request, to a **maintainer**, a separate
worker that keeps a Lavish review board round after round, so this conversation stays clean. This
session only finds the run record, picks the maintainer and briefs it.

Paths are relative to this skill's folder; give the maintainer absolute paths. Its job is
[references/maintainer-brief.md](references/maintainer-brief.md).

## 1. Find the run record

Resolve the spec reference to its SPEC-ID (a ticket number, or a local spec's folder name) and
read `~/.gman-skills/runs/<repo-name>/<SPEC-ID>/run-record.json`, where `<repo-name>` is the
repository folder's name (schema: [references/run-record.md](references/run-record.md)).
`/implement-spec-tickets` writes it at Completion. When it is missing, **adopt** the ticket's open merge
request (or the `!MR` given): write the record from it as [references/adopt-mr.md](references/adopt-mr.md) says.
No record and no open merge request: say so and stop.

**Complete when** the record is read and `run.branch` and `run.worktree` exist.

## 2. Hand the board to a maintainer

Launch one background general-purpose agent as the maintainer, with the repository root, the
absolute path of `references/maintainer-brief.md` as its instructions and the absolute path of
the run record. Set `run.maintainer: "agent"`.

Only when the user explicitly asks for Firstmate: find its home the way the `vsreview` skill
does (its `scripts/open.sh`, `find_fm_home`); when `bin/fm-inbox.sh ready` there reports
`"can_receive":true`, set `run.maintainer: "firstmate"` and send one note instead of the agent (when it cannot receive, launch the agent and say why):

```text
bin/fm-inbox.sh note -- "Maintain the review board for spec <SPEC-ID> in <repo root>: follow <abs path>/references/maintainer-brief.md with run record <abs path to run-record.json>."
```

**Complete when** the agent is running or the note is accepted, and `run.maintainer` is set.

## 3. Tell the user

In two lines: who maintains the board and that it opens in Lavish once the app is up. When a
background maintainer returns a question, ask the user and send its answer back to that same
agent. When this session ends mid-review, the user types `/review-spec-run <SPEC-ID>` again: a new
maintainer continues from the run record and the open board. When the board closes, an adopted run (`run.adopted`) is merged by the user; otherwise the user types `/gman-skills:implement-spec-tickets <SPEC-ID> Finish` (`/implement-spec-tickets`
without the plugin prefix outside Claude Code's plugin install).
