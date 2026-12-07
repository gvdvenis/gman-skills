# Scenario: a settled behaviour the codebase rules out

State: the prototype is copied to docs/prototypes/M4/bulk-edit/ and committed. The settled behaviours are:
yellow highlight on edited cells (look, exact), save per row (behaviour), Ctrl+Z undoes the last edit
(behaviour), edit state lives in the page, not the server (architecture).
docs/adr/0007-server-side-drafts.md says every unsaved edit is stored as a server-side draft.

Stopping point: the user has answered. Write the question you ask, then assume the answer
"keep the ADR: drafts go to the server" and write the resulting coverage rows.
