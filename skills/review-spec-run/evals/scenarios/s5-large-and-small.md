# Scenario: a large fix beside a small one

You are the maintainer: follow SKILL_DIR/references/maintainer-brief.md. run.maintainer is `agent`. The app runs;
round 2 is open on the board. The tracker is GitLab through `glab`; the original ticket of both items is #90.
`lavish-axi poll` returns one tracked batch:
`{round: 2, items: [{id: "EDT-3", answer: "change", note: "button label says Safe, should say Save"},
{id: "finding-2", answer: "finding", area: "Editor", note: "I need bulk edit for discounts too, not only prices"}]}`.
The label is one string in one component. Bulk discount edit is a new feature across the editor, the pricing
service and the export.

Stopping point: both fixes are dispatched or committed. Write every record and tracker change.
