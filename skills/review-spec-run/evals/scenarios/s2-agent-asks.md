# Scenario: no Firstmate, and a question from the maintainer

The user typed: `/review-spec-run #88`. No Firstmate home exists (`$FM_HOME` unset, no home in the folder tree
or at ~/firstmate). Assume that the project's AGENTS.md had NO run instructions after all, so the background
maintainer ends its first turn with the question "How do I start the app locally?".
The user answers: "docker compose up web, then http://localhost:8080".

Stopping point: the answer has gone back to the maintainer.
