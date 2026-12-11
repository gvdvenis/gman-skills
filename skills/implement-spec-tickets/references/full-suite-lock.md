# Full-suite lock

One full suite runs on this machine at a time: two at once compete for CPU and memory, run
longer, and fail under the load. Every full suite this plugin starts, in any repository, takes
this lock first and holds it until the suite ends.

The lock is the directory `~/.gman-skills/locks/full-suite`. Creating a directory is atomic on
Windows, Linux and macOS: of two sessions creating it at once, exactly one succeeds.

## Take it

1. Create `~/.gman-skills/locks/` when it is missing, then create `full-suite` inside it with a
   command that fails when the directory exists: `mkdir` in a POSIX shell (without `-p`),
   `New-Item -ItemType Directory` (without `-Force`) in PowerShell.
2. On success, write `owner.json` into it:
   `{repo, spec, head, started, maxMinutes}`: the repository root, the SPEC-ID, the commit the
   suite runs on, the UTC start time as ISO 8601 (`2026-12-11T14:05:00Z`), and twice the last
   measured suite duration (`run.suiteMinutes` in the run record), 120 when none is recorded.
3. When the directory exists, read its `owner.json`. Tell the user once which spec holds the
   lock and since when, then wait inside the turn and retry every 3 minutes (the worker brief's
   "Wait inside the turn" form, with the retry as the loop's body).
4. A lock is **stale** when `started` plus `maxMinutes` lies in the past, or `owner.json` is
   missing or unreadable after one retry. Take over a stale lock: remove the directory, then
   create it again as in step 1; when that create fails, another session took it first, so
   wait as in step 3.

**Complete when** `owner.json` in the lock directory names this repository, spec and head.

## Release it

When the suite ends, passed, failed or killed, remove the directory, provided its `owner.json`
still names this run's repository, spec, head and `started`. One owned by another session means
yours went stale and was taken over: leave it.

Record how many minutes the suite took in `run.suiteMinutes`, so the next `maxMinutes` follows
the measured length.

**Complete when** the lock directory is gone or names another session.
