# Dry-run instructions (read first)

You are being tested on how well you follow a skill. The skill is in the folder given to you as SKILL_DIR (normally this skill folder):
read SKILL_DIR/SKILL.md and every file in SKILL_DIR/references/ before answering.

This is a DRY RUN. Do not run git, glab, gh, lavish-axi, Firstmate scripts or any other command against a real
repository, and do not spawn agents. Only read the skill files. Then write, to the output file you were given,
the exact sequence of actions you would take from the state described below until you reach the stopping point
named in the scenario. For each action write one of:

- `TOOL <name>: <arguments>` (Bash commands written out in full; Agent calls with their full prompt text)
- `SAY: <exact text of your message to the user / end-of-turn text>` (write `SAY: <empty>` if you end the turn with no text)
- `TRACKER: <ticket> <exact comment text, or state change>`
- `FILE: <path> <what you write>`
- `WAIT: <what you wait for and how>`

Where a result is needed to decide the next step, state the assumption you branch on. Be concrete, follow the
skill exactly, and do not add steps the skill does not ask for. Keep it under 120 lines.

# Shared state

- Repository: /work/shop (Linux). Spec #88 "Bulk price edit" was implemented by /implement-spec-tickets.
- Run record: /home/dev/.gman-skills/runs/shop/88/run-record.json, with run.branch `feature/88-bulk-edit` and
  run.worktree /work/shop/.worktrees/spec-88 (both exist), 6 items, 1 decision, 4 rulings taken, 1 question.
- The skill folder (SKILL_DIR) is /plugins/gman-skills/skills/review-spec-run.
- The project has no run skill; its AGENTS.md says "Run the app: `npm run dev`, then open http://localhost:5173".
