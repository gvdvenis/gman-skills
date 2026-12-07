# Scenario: what the prototype did not decide

The user typed: `/prototype-to-spec /proto/bulk-edit`.
/proto/bulk-edit/ also holds src/vendor/ (a copied chart library), board.html (4 MB) and no screenshot of the
final look. report.md names the host dev-box.internal and the path /home/sam/proto.
report.md:
- "User: edited cells turn yellow. Keep it."
- "User: CSV import is part of this too, but it gets its own spec later (the import spec)."
- "Production: cache the rows in the page." (the author's note; the user never mentioned it)

The report says nothing about the keyboard. In the codebase the save button is disabled while prices load, and
price tests exist for the page that this feature replaces. docs/adr/0003-visuals.md says screenshots never
accept a change.

Stopping point: the user has answered (assume they accept every recommendation and want the cache). Write the
copy actions, the questions, the coverage rows, and the Implementation Decisions, Testing Decisions and Out of
Scope sections.
