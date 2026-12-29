---
name: big-build
description: Turn a big idea into a checked brief and a /goal for one long unattended build, and get the one line that starts it.
disable-model-invocation: true
argument-hint: "<your idea, or a path to a file with it>"
---

# Big build

Prepare one long run that builds a large thing without the user. You prepare; the run builds, in its own session. The product is a **run folder** plus one line that starts it.

The idea is the argument, or what the conversation holds. When there is neither, ask for it in one sentence. A rough sketch is enough, and the normal case: turning it into a brief is your work, in step 3. Keep the user's own words, because everything is checked against them.

The run folder is `~/.claude/big-builds/<yyyy-mm-dd>-<slug>/`, with `idea.md` (the user's words, unchanged), `brief.md`, `goal.txt`, `run.env`, and `settings.json` when there are blocks.

## Personal files

`~/.gman-skills/big-build/` holds what belongs to this user, not to the skill. Both are optional:

- `INTENT.md`: what the user wants in any project, from their own words. Without it, use [references/default-intent.md](references/default-intent.md) wherever this skill says `INTENT.md`.
- `example/`: `idea.md`, `brief.md` and `goal.txt` of an earlier run that went well.

## 1. Scout

Read `INTENT.md` first: the user's own, or the default. Then read before you ask, so that every question is about this project. Find:

- the project, its instructions, and its **direction**: vision, architecture, design rules, decisions, glossary, and any goals or specs that already say what "done" means. For this project they go before `INTENT.md`;
- how it is built, tested and started, by running the checks once: a check that is red before the run starts must be known;
- what is live or shared: running services, ports, data folders, branches, trackers, deploys, and what a push sets off (pipelines, deploy jobs, mails to colleagues);
- instructions that would trip a long run, such as "do not commit", or a rule to report to some chat.

For each part of the idea, look in the code for where it would land and what is really true there now. These are the **leads**. A lead the user didn't know about is worth more than a paragraph of instruction.

**Done when** you can name, for every part of the idea, the files or the empty spot it starts from, and you know the check commands with their current result, or that there are none yet.

## 2. Ask

Ask with `AskUserQuestion`, in at most three rounds of up to four questions. Skip what the idea, the project's direction or `INTENT.md` already answers; name those answers in the text, so the user can object. Ask where they contradict each other or the idea, and give every question a recommended answer that comes from the scouting. Show in the text before a round what you found that makes the question matter.

**Size it first.** Work for one normal session: say so, and offer to do it now without a run. Count the proving too: rounds times minutes per round. When it takes longer than the building, say so and offer a lower bar. More than one run can prove, such as several products, or checks that need days or other people: propose the first run that ends in something usable, and name the rest as later runs.

**Round 1, scope.**
- The end product: what does the user open or do first when it is finished?
- What must be in, what may be left out when time runs short, and what is out.
- How much freedom: exactly this, this plus improvements, or surprise me.

**Round 2, proof.** Draft three to eight checks, one per main result, and show them in the text. For each: what is seen working, which proof shows it, and, when an agent judges it, the pass mark and the most rounds it may take. Ask which to change, drop or add. Offer one or two higher bars ("a helper who has not seen the plan uses it with only your words"), and one check on the whole: the result used from start to end the way its real user will, or for a text, read by someone who only has the text.

**Round 3, limits.**
- What the run may do without asking: branches, pushes, PRs, installs, real agents or paid calls, writing to real trackers or services. Recommend that it merges nothing and tests writes on throwaway data.
- Steps that can't be undone: a migration on real data, a deploy, a change to shared infrastructure. They stay out of the run. The run rehearses them on a copy and writes the steps with their check and roll-back; the user runs the real one. Auto mode blocks most of them anyway.
- What it must leave alone. Name the live things you found, and offer a **block** for each one whose loss would hurt (multi-select, the important ones recommended). A limit in words can get lost when a long conversation is compacted; a block stays.
- For a new web UI in a project without a stack: which stack. Show what the neighbouring projects use, and recommend one with its reason.
- Who decides during the run: a stand-in for the user (Fable), the builder alone, or nobody: the run takes the choice that is easiest to reverse and lists the question in the report. Recommend the last for product questions where others own the product too.
- Size: a deadline (every run has one: recommend the time for building and proving, plus a quarter), the number of helpers, model and effort. Recommend the newest Opus on the effort its prompting guide starts from, and one helper per part that can really be built side by side, at most four and fewer when memory is short. Say what is known about cost: see [references/reference-run.md](references/reference-run.md).

An authorization goes into the brief only when the user gave it here or in the idea.

**Done when** each part of the idea is in, optional or out; each main result has a check the user agreed to; and every live thing has a rule.

## 3. Shape

This step turns a rough sketch into something an agent can carry out alone. When the personal `example/` exists, read its `idea.md` and then its `brief.md`: the same request, before and after. Take its way of shaping, and leave its facts: ports, limits and file names are this run's own. What the shaping does:

- **Tailor it to the model.** Read Anthropic's current prompting guide for the model in `run.env` (`https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/`, page `prompting-<model>`) and the `/goal` page (`https://code.claude.com/docs/en/goal.md`). The guide is written for direct API use, so take two things from it: the effort level to start from, and what the model does only when the request asks for it.
- **Turn each wish into a result that can be seen.** "Easily swap the UI" becomes two proofs: the workflow test passes with the UI absent, and one view is replaced by changing only its registration.
- **Settle what the sketch leaves open or contradicts**, from the user's answers, the project's direction and `INTENT.md`, in that order. "Prototype first" and "build it tonight" clash, so the brief names the exception.
- **Fill in what the sketch takes for granted**: permissions, live things, delivery, what counts as finished, what to do when blocked.
- **Hand over the intent.** The brief's "Read first" names the project's direction files and the absolute path of `INTENT.md`, each with what counts for this build. The run and the stand-in decide by them. A line that is decisive for this build also becomes a "done when".
- **Lose nothing.** Go through `idea.md` sentence by sentence; each wish is in the brief, or the user dropped it.

Fill [templates/brief.md](templates/brief.md) and [templates/goal.txt](templates/goal.txt) into the run folder, and write `run.env`:

```sh
REPO="/abs/path"        # the project; for a new project, an existing empty folder
BASE=main               # branch or commit to start from; fetch first when others push to it. Empty only for a folder without git
BRANCH=slug/all         # the run's main branch
WORKTREE="/abs/path"    # where it is checked out; follow the project's own habit
MODEL=claude-opus-5-6
EFFORT=medium
```

The bullets under "How to work" are the recipe for a new product built in parts. Keep those that fit this task, and tell the user which you dropped. Other kinds of work need their own:

- **Refactor or upgrade:** behaviour stays the same. Each commit builds and passes what passed before. A part without a test first gets one that pins what it does today.
- **Clean-up of bugs and friction:** the list is the plan. Each fix shows the failure before and its absence after, and looks for the same cause elsewhere.
- **Library or command-line tool:** the interface comes first, with real examples of its use, and the proof is a fresh install used through that interface.
- **Data or infrastructure:** a rehearsal on a copy, counts and samples compared before and after, and a roll-back that was really tried.
- **How an agent behaves** (prompts, tools, skills, conversations): a scored set of cases before the first change, and the walk by a fresh helper only at the end. Follow [references/agent-behaviour.md](references/agent-behaviour.md), also for its check in the goal.
- **Research or writing:** each claim has a source the run opened. The result says how sure it is and what was not checked.
- **A folder without git:** the run starts with `git init` and a first commit, so there is a way back.
 State results and proof, and leave the how to the builder, except where the user or the project decided it. Write in the user's voice ("I want"), in the present, with real paths and commands.

Write each agreed block as a deny rule in `settings.json`; the start script passes it to the run:

```json
{ "permissions": { "deny": [
  "Bash(git push *main*)", "Bash(git * push *main*)",
  "Edit(//abs/path/of/live-folder/**)"
] } }
```

A file path starts with two slashes. A `Bash` rule matches the text of the command, so cover the other ways to write it, and check that it leaves the run's own work free: `*main*` also stops a branch called `maintenance`. Tested: these rules stop pushes to `main`, the file tools and a shell redirect; a script that writes the file itself gets through, and so does a bare `git push` while `main` is checked out. So the limit also stays in the brief and the goal. Tell the user this, and for what really must hold, name the lock at the other end: a protected branch, or an account without the rights.

Write each check in the goal so that it can be read in only one way. The goal checker is a small model that sees the conversation and nothing else:

- Name the proof: command output, a link, a file path, a screenshot path.
- Name what may stay running, and have it started outside the session, such as its own service: the goal is not checked while a helper or background command of the session still runs. Without a reason to keep something up, nothing stays, and the report has the start command.
- **Limit what an agent judges.** An agent answers a little differently each time. When one conversation goes well 8 times out of 10, ten in a row go well in about 1 round of 10, without any fault left to fix. So such a check has a pass mark and a most number of rounds: "at least 9 of 10 smooth in the last round, after at most 3 rounds; what still stumbles is in the report". Never "all of them, smoothly, at the end". When the behaviour of an agent is the work itself, use the check from [references/agent-behaviour.md](references/agent-behaviour.md).
- **Never ask for costly proof "on the final version".** Each repair would make all of it old. After a change only what it touches is proved again; cheap checks, such as the tests, run on the final version.
- Keep the clauses that end the run: proof from earlier in the run counts, a blocker with three attempts counts, and the deadline ends it. None of the three is optional.

**Done when** every sentence of `idea.md` is accounted for, every agreed check is in the goal, everything else is in the brief, and each fact stands in one of the two. Permissions and limits stand in both: auto mode's own check reads the goal, not the brief.

## 4. Review with Fable

Start a fresh subagent with `model: fable`. Give it the paths of the run folder and the project, and this task, without your own opinion of the text:

> Read `idea.md`, `brief.md` and `goal.txt` as the agent that has to carry them out alone tonight. Check them against the project itself. Find: checks that can never pass, or that can be read in two ways; contradictions inside the brief, or with the project's own instructions; limits that make a check impossible; things from `idea.md` that got lost or watered down; missing permissions that would stop the run in the middle; anything live that the run could harm; and what would make the result clearly better for the same effort. Give each finding with the exact text to change and its replacement.

Fix what is right. A finding that changes scope, a limit or a check goes to the user.

**Done when** every finding is fixed, refused with a reason, or put to the user.

## 5. Last look

Show the user, in this order: the checks from the goal; the limits; the choices you made for them; and what the review changed. Ask with `AskUserQuestion` whether to change something or finish. Repeat until they finish. Then copy the start script from this skill's `scripts/` into the run folder, so the line keeps working when the skill is updated, and check:

```sh
cp "${CLAUDE_SKILL_DIR}/scripts/start.sh" <run folder>/
<run folder>/start.sh --check
```

Fix what it reports until it prints `ready`.

## 6. Hand over

End with the one line, alone in a code block, for a normal terminal:

```sh
<run folder>/start.sh
```

Below it, in a few lines: check that the status bar says `auto mode on`; stay until the first push or first saved result, because a missing permission shows up there; keep the computer awake; after a stop, run the same line again, which continues the session; and when the terminal says `Goal cleared`, fix the cause it names and paste the text of `goal.txt`. To change the scope during the run, change `brief.md` and `goal.txt` and paste the new goal: the goal check goes by that text, and keeps refusing on what was only dropped in the chat.

Leave the start to the user.

## After a run

When the user comes back with the result, go through the decisions in its report that they may want to reverse. What they keep and what holds beyond this one build is a candidate line: for `INTENT.md` when it holds in any project (the user's own file; when there is none, start it as a copy of the default, which itself stays unchanged), for the project's own docs when it holds only there. Show the line, and write it after their yes.
