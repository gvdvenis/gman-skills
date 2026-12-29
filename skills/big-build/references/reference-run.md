# The reference run

The skill comes from one `/goal` run in December 2026 that built seven goals of a web app, in ten PRs, unattended. Measured from its session logs. This is one run on one project: evidence, not proof. Helpers, the stand-in and the order of work suited that task.

| | |
|---|---|
| Time | 2 h 22 min |
| Model | Opus 5.6, effort medium: one lead that built the core itself, and five builder helpers, at most four at once |
| Requests | 353, of which 7 to Fable |
| Tokens | 0.93 million written, 78 million read, 96% of the reading from the cache |
| Goal checks | 7 at the end: refused 6 times in 3.5 minutes, then met |

How a plan counts usage is not documented, so tell the user what was measured and promise no percentage. A second run with the same recipe, on effort high with more helpers, had written more tokens after two hours and was not finished.

## Before the run

A sketch of 447 words was shaped by Opus 5.6 into a brief and a short goal in about 3.5 minutes. It read the project, Anthropic's guide for the model and the docs of `/goal` first. The user cut the scope from three UIs to one. Fable then reviewed the text against the project and fixed 13 problems, among them checks that could have kept the goal from ever ending. The final brief had 3025 words.

The project had a vision, design rules and decisions, but six of the seven goals were stubs of 46 to 111 words. The run planned those itself. So here a direction and rules to decide by were enough. In an empty project the questions of step 2 have to supply them.

## During the run

1. Its first draft PR was open within 3.5 minutes.
2. It fixed the interface between the parts first (7 minutes), and only then started helpers beside each other, each in its own worktree.
3. Helpers got one shared rules file, a narrow task, the decisions already made, and what to report.
4. Product questions went to Fable in one batch of options with a recommendation, and later in one small batch.
5. It read the brief again after each compaction.
6. It used its own product, caused a failure on purpose, and followed flaky tests to their cause.

## What it missed

Things that worked in one place and not in the next: the same input box had different features per screen. That is why the brief has a walk through the whole product as the user.

## A later run that did not end

A follow-up on the same project, whose goal was written without this skill: nine tickets, real trials, and "ten hard conversations, all ten smoothly at the end". It had no deadline and no clause that earlier proof counts.

| | |
|---|---|
| Building, with the trials | under 3.5 hours |
| Proving, nearly all of it the ten conversations | 12.5 hours |
| Smooth at the first try, over the last four versions | 26 of 32 |
| Report ready | after 11 hours; the goal check refused it, because the proof was not on the final version |

The slow walk was also used as the workbench. One stumble was at last turned into a small scripted case: four tries side by side, 35 seconds, against 47 minutes or more for a round. That is why [agent-behaviour.md](agent-behaviour.md) puts the cases first.

The rounds found real faults that the tests did not, so the check was worth having. It lacked a pass mark and a limit. A round took 47 to 64 minutes with one tester; the last one, smaller and with two side by side, 29. And when the user narrowed the scope in the chat, the goal check went on refusing until they cleared the goal.
