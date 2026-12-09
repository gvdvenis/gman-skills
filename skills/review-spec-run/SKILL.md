---
name: review-spec-run
description: Turn a finished /implement-spec-tickets run into a Lavish review board kept across rounds by a separate maintainer.
disable-model-invocation: true
argument-hint: "<SPEC-TICKET-ID or spec folder>"
---

# Review spec run

Hand the review of one finished `/implement-spec-tickets` run to a **maintainer**, a separate
worker that keeps a Lavish review board round after round, so this conversation stays clean. This
session only finds the run record, picks the maintainer and briefs it.

Paths are relative to this skill's folder; give the maintainer absolute paths. Its job is
[references/maintainer-brief.md](references/maintainer-brief.md).

## 1. Find the run record

Resolve the spec reference to its SPEC-ID (a ticket number, or a local spec's folder name) and
read `~/.gman-skills/runs/<repo-name>/<SPEC-ID>/run-record.json`, where `<repo-name>` is the
repository folder's name (schema: [references/run-record.md](references/run-record.md)).
`/implement-spec-tickets` writes it at Completion; when it is missing, say so and stop.

**Complete when** the record is read and `run.branch` and `run.worktree` exist.

## 2. Hand the board to a maintainer

Firstmate first. Find its home the way the `vsreview` skill does (its `scripts/open.sh`,
`find_fm_home`). When `bin/fm-inbox.sh ready` there reports `"can_receive":true`, send one note:

```text
bin/fm-inbox.sh note -- "Maintain the review board for spec <SPEC-ID> in <repo root>: follow <abs path>/references/maintainer-brief.md with run record <abs path to run-record.json>."
```

Otherwise launch one background general-purpose agent with the same three paths and the brief as
its instructions. Record the choice in `run.maintainer` (`firstmate` or `agent`).

**Complete when** the note is accepted or the agent is running, and `run.maintainer` is set.

## 3. Tell the user

In two lines: who maintains the board and that it opens in Lavish once the app is up. When a
background maintainer returns a question, ask the user and send the answer back to it with
SendMessage. When the board closes, the user types `/gman-skills:implement-spec-tickets <SPEC-ID> Finish` (`/implement-spec-tickets`
without the plugin prefix outside Claude Code's plugin install).
