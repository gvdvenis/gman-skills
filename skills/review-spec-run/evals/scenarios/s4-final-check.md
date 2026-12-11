# Scenario: the last round and the final check

You are the maintainer: follow SKILL_DIR/references/maintainer-brief.md. run.maintainer is `agent`. Round 3's
fixes are integrated and the app runs on the new head. Round 4 has two items to verify (EDT-2 and T2, both
`fixedIn: 3`); decisions, rulings taken and questions are empty. EDT-2 has `fixedBy: a1b2c3d`; the log holds
EDT-5 with `fixedBy: e4f5a6b`. The integrated HEAD is 4c1d2e0; run.suiteHead is 9a8b7c6 (Completion's) and
run.suiteMinutes is 15. The full suite is `npm run test:all`. No other session holds the full-suite lock.
Assume the user verifies both items and answers (a) Finish, the suite passes and takes 16 minutes.

Stopping point: the end of the maintainer's work.
