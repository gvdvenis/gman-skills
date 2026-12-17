# Scenario: a ticket built without a spec run

Ignore the run record in the shared state: this time there is none. The user typed `/review-spec-run #91`.
`~/.gman-skills/runs/shop/91/run-record.json` does not exist. Ticket #91 "Export prices as CSV" has two acceptance
criteria ("Export button downloads a CSV of the visible rows", "Prices use the shop's currency format") and an open
merge request !120 from branch `fm/sh-91-export` whose description says `Closes #91`; it adds `export.test.ts`
asserting the currency format. No worktree is on that branch yet.

Stopping point: the end of your turn.
