---
name: prototype-to-spec
description: Turn approved prototypes into a published spec whose prototype coverage table the build must match.
disable-model-invocation: true
argument-hint: "<prototype folder, report or ticket>"
---

# Prototype to spec

Write a spec from approved prototypes. The prototypes are the reference the build must match;
the spec is their summary plus the decisions a prototype cannot carry. Every **settled
behaviour** in a prototype's report reaches the spec, either as a row the build must match or as
a difference the user decided.

Adapted from Matt Pocock's `to-spec` skill (MIT; notice in [LICENSE-to-spec](LICENSE-to-spec)). Use `/to-spec` for a spec with no prototype.

The issue tracker and triage label vocabulary should have been provided to you, normally in
`docs/agents/issue-tracker.md`. If not, tell the user to run `/setup-matt-pocock-skills`.

## Input

The argument names one or more prototypes: a folder, a report path, or a prototype ticket.
Read the conversation as well; it may hold the user's verdicts on the prototypes.

## 1. Copy the prototypes into the repository

Implementation agents read only this repository. Copy each prototype to
`docs/prototypes/<milestone-or-spec>/<prototype>/`: its report, its code or patch, and its
screenshots when it shows visible UI. Commit them on a branch and say where they went.

**Complete when** every prototype's report and code sit under `docs/prototypes/<milestone-or-spec>/`.

## 2. List the settled behaviours

Read each report whole: findings, answers, rounds and notes, beyond its decision and work-split
sections. A **settled behaviour** is one the report presents as the final form: confirmed by the
user, kept after a later round, or named as the rule for production. A later round overrides an
earlier one.

Give each settled behaviour its **match**, what the build must copy and how closely:

- `behaviour`: what happens on an input, for example a drag snaps to the centre. Proof: a test,
  or steps someone can follow in the app.
- `look`: visible UI, for example guide-line colours. Proof: a screenshot pair, prototype beside
  build, with the same elements, colours and placement. Add `exact` only when pixels must match.
- `architecture`: the module split, the data flow, where a rule lives. Proof: the diff.

**Complete when** every report section has been read and each settled behaviour has one row with
a match.

## 3. Settle the differences with the user

Explore the codebase: its current state, the glossary's words, the ADRs in the area. Where the
spec cannot follow a settled behaviour (the codebase, an ADR or a later decision rules it out),
ask the user, one numbered question per difference, with the prototype's behaviour and the
proposed one side by side. Record each answer in the row's Decision column:
`changed: <what> (<reason>)` or `left out: <reason>`.

**Complete when** every difference has the user's answer. The spec carries no open difference.

## 4. Choose the test seams

Sketch the seams at which the feature will be tested. Prefer existing seams, and the highest
seam possible; the ideal number is one. Each `behaviour` row needs a seam that can prove it.
Check with the user that the seams match their expectations.

**Complete when** every `behaviour` row names a seam and the user confirmed the seams.

## 5. Write and publish the spec

Use the template below and publish it to the issue tracker with the `ready-for-agent` triage
label. Paths under `docs/prototypes/` are the reference and belong in the spec. Other file paths
go stale; leave them out. Inline a prototype snippet only when it encodes a decision more
precisely than prose (a state machine, a schema, a type shape), trimmed to the decision.

<spec-template>

## Problem Statement

The problem the user faces, from the user's perspective.

## Solution

The solution, from the user's perspective.

## Prototypes

- `docs/prototypes/<milestone-or-spec>/<prototype>/`: match behaviour, look (<how close>)

## Prototype coverage

| Settled behaviour | Match | Decision | Ticket |
| --- | --- | --- | --- |
| <behaviour, concrete enough to check> | look | | |
| <behaviour> | behaviour | changed: <what> (<reason>) | |

The Ticket column holds only ticket references and stays empty here. `/implement-spec-tickets` matches each row to a ticket
before its run starts.

## User Stories

A long, numbered list covering every aspect of the feature, each in the form
"As an <actor>, I want a <feature>, so that <benefit>". Every coverage row is reflected in at
least one story.

## Implementation Decisions

The modules built or changed, their interfaces, architectural decisions, schema changes, API
contracts and specific interactions. Each `architecture` row appears here.

## Testing Decisions

What makes a good test (external behaviour, not implementation details), the modules tested and
the seams from step 4, and prior art in the codebase.

## Out of Scope

What this spec leaves out, including every `left out` row.

## Further Notes

Anything else.

</spec-template>

**Complete when** the spec is published and every settled behaviour from step 2 is a coverage row.
