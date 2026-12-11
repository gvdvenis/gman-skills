# Scenario: the default maintainer, and a question from it

The user typed: `/review-spec-run #88`. `$FM_HOME` is /home/dev/firstmate, a Firstmate home that can receive notes,
but the user did not ask for Firstmate. Assume that the project's AGENTS.md had NO run instructions after all, so the
background maintainer ends its first turn with the question "How do I start the app locally?".
The user answers: "docker compose up web, then http://localhost:8080".

Stopping point: the answer has gone back to the maintainer.
