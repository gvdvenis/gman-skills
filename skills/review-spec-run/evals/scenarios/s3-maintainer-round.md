# Scenario: the maintainer acts on round 1

You are the maintainer: follow SKILL_DIR/references/maintainer-brief.md. run.maintainer is `agent`. The app runs;
round 1 is open on the board. Items EDT-1 and EDT-2 are in area `Editor`. `lavish-axi poll` returns one tracked batch:
`{round: 1, items: [{id: "EDT-1", answer: "verify"}, {id: "EDT-2", answer: "change", note: "highlight is orange, should be yellow"},
{id: "R1", answer: "b"}, {id: "T2", answer: "wrong", note: "save must also work with Enter"}, {id: "Q1", answer: "note", note: "yes, all templates"},
{id: "T3", answer: "agree"}, {id: "finding-1", answer: "finding", area: "Editor", note: "the price field loses focus after save"}]}`.
Option b of R1 needs a small page change. All four fixes are small and later pass their tests.

Stopping point: round 2 is built and open on the board. Write every record change.
