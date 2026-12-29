# When the work is how an agent behaves

For a run that improves prompts, tool descriptions, skills or conversations. An agent answers a little differently each time, so one good answer proves little and one bad answer is not yet a fault. Measure, then improve. Background: [Define success criteria and build evaluations](https://platform.claude.com/docs/en/test-and-evaluate/develop-tests.md).

## The set of cases comes first

1. **A case per known failure:** a starting state made by a script, the user's literal words, and what must be true afterwards. Add cases where the right answer is to ask, or to do nothing.
2. **Start in the middle.** A case begins right before the moment that matters, not at the start of the whole flow. That makes a try seconds instead of minutes.
3. **Code grades what code can:** the state afterwards, a command that was or was not given, a word that must or may not be there. A model judges only the rest, against concrete PASS and FAIL lines. First give that judge a few answers whose verdict you know.
4. **Keep some real requests apart.** The builder does not look at them; they are run at the end only. Else the prompt learns the exam.
5. **Measure before the first change,** each case 3 to 5 times, side by side. That is the "before" in the report.

## Then improve

- After a change, run the cases it touches; run the whole set before it is kept. Keep it when the score goes up and no case clearly drops. One answer more or less is noise: run that case more often before you act on it.
- A case that keeps failing after two changes of the prompt gets a fix in code.
- The set stays in the project as one command, so the next change or a new model is measured too.

## The walk by a fresh helper is the exam, not the workbench

A helper that uses the whole product with only the user's words finds what no case covers: a button that is not there, a step that leads nowhere. It is slow, so it comes when the set passes, for the number of rounds agreed. Each thing it finds becomes a case first, and is then fixed.

## The check in the goal

> The table in <path> shows the score per case before and after, on the same cases and model, <n> tries each. After: at least 90% over all, no case under 3 of 5, and at least 80% on the requests that were kept apart. A helper that has not seen the plan did <the walk>, in at most 3 rounds; what still stumbles is in the report.

The numbers are a start. Set them with the user, from the "before" when there is one.

## Which tool

- A Claude Code plugin or a skill in it: `claude plugin eval` (`claude plugin eval init` writes the cases with you). It runs each case three times, and again without the plugin to show what the plugin adds. See [Test plugins with evals](https://code.claude.com/docs/en/plugin-evals.md).
- Agents inside an own product: a small script in the project that starts the product with a made-up state, lets the real agent answer, and grades. Look first whether the project has one.
