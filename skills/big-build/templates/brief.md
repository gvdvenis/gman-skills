# Brief: {{what gets built, in one line}}

{{Who I am in this project, what exists now, and why I want this. Two to four sentences, in my words from idea.md.}}

{{What I open or do first when it is finished. How much freedom you have, and how high the bar is.}}

## Read first

{{One line per file or folder: the path, and what to take from it. Rules that apply in full come first.}}
- {{absolute path of INTENT.md}}: what I want in any project. {{The parts that count here.}} The files of this project go before it.

Where this brief and a project file disagree, this brief wins for this run. Log it. {{Project instructions that don't apply to this run, by name. "Tell every helper the same."}}

## What I want

{{One section per main result:}}

### {{n. Result}}

{{What I can do with it, and what matters about it.}}

{{Leads: what is true in the code now, with paths. "Checked on <date>; a start, not the full list."}}

**Done when** {{what is seen working}}.

{{Then, in one list: what may be left out when time runs short, in the order to drop it. And what is out.}}

## How to work

- **Start with proof that you can deliver.** In the first minutes, commit a short plan (`{{path}}`) and the first small result{{, push them, and open a draft PR}}. A missing permission then shows while I'm still here. Keep the plan current: what is done, what is next. It is how you continue after a compaction.
- **Foundation first.** Fix the interface between the parts, and push it, before parts are built side by side.
- **Helpers** for parts that can run side by side, at most {{4}} at a time. You build the central part yourself. Write one rules file that all helpers read, with my Limits in it. Give each a narrow task, its own worktree and ports, the decisions already made, and what to report back. You merge and check their work.
- **Decisions.** {{Fable stands in for me: a subagent with `model: fable`. Questions that shape the product, are expensive to reverse or change my daily work go there, collected in one batch, each with options, an example and your recommendation, and with the files under "Read first" that show what I want. It answers as I would. Its answer is the decision, and it can't widen the Limits.}} Decide small things yourself. Log each decision in `{{path}}`: the question, the choice, the reason, how to reverse it.
- **Real use is the proof.** Tests come with the code; a result counts as seen working when you used it the way I will. Follow a flaky test or a strange result to its cause. Fix a failing check at its cause; list each check you changed or dropped in the report, with the reason.
- **Walk it as me.** When the parts work, go through the whole product the way I use it each day, and look for what works in one place and not in the next. Fix it at the shared cause.
- **Prove in few rounds.** Let testers work side by side from the first round, each with its own part and the starting state made by a script. Collect what a round finds and fix it together. After a fix, prove again only what it touches. The same fault for the second time: fix it in code, not with one more rule in a prompt.
- **Say when proving runs away.** After two rounds that still find something, or when proving has taken longer than building, tell me in the chat: the numbers per round, what is left, and what I could drop. Go on within the limits of the goal without waiting for me.
- **Always something that runs.** After each finished part, bring the combined version up to date.
- **When blocked**, try a different approach. After three different attempts, record what you tried and go on with the rest.
- **Time.** Write your first `date` output at the top of the plan. The deadline is {{n}} hours after it. Check `date` after each part and each round of proving. When a quarter is left, start nothing new: finish, check and report.

## Delivery

{{Where the run starts and on which branch. How work is split into branches and PRs, what can be left out, and what each PR text says. The checks that have to pass on each, as commands, with any that were already red. Files to leave unchanged because they would conflict. How the finished thing keeps running, for example as its own service outside this session.}}

## Limits

You may, without asking: {{only what I authorized}}.

Leave these alone:

{{Each live or shared thing by name, port, path or branch, with what is allowed (usually: reading). Where own test copies, data and ports go.}}

- Secrets: copy none into code, commits or reports.
- Processes and files you didn't create.

## The report

`{{path}}`, readable in ten minutes, in this order: how to open or start the result; a tour, with screenshots where there is something to see; each result with its proof; what surprised you; how to take the work over, and what can be left out; decisions I may want to reverse; questions and ideas for me; and what is unfinished or weaker than it looks. Be honest in that last part: a hidden gap costs me more than a visible one.
