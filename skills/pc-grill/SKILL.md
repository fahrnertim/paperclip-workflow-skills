---
name: pc-grill
description: Grill the owner about a feature or plan on a Paperclip issue, one round of question cards at a time, and record the glossary terms and ADRs that settle along the way. Use when an issue asks to grill, sharpen or stress-test an idea before a spec is written.
---

# pc-grill

Paperclip wrapper for Matt Pocock's `grilling` and `domain-modeling` skills (together his
`grill-with-docs`). Load both and follow them with the changes below. Where they disagree, this
file wins; the project's rules win over both: the repository's `AGENTS.md` and the files in its `docs/agents/`.

Loading: call the Skill tool with `grilling`, then `domain-modeling`. If it refuses one because
the skill is marked user-invoked, find that skill's `SKILL.md` among your mounted skills and read
it instead.

## The user is on the issue, not in a chat

- "The user" is the issue's responsible person (the owner). Each run is one fresh context: you
  cannot wait mid-run for an answer.
- One round = one `ask_user_questions` card (resolver `human_only`, continuation `wake_assignee`) on this issue (see the `paperclip` skill): one question
  per frontier decision, your recommended answer as the first option, worded so that accepting it
  is one click. Then set the issue to `in_review` without changing the assignee, and end the run.
  You are woken when the card is answered.
- A comment from the owner between rounds is an answer too.
- Keep the design tree in the issue document `grill`: settled decisions with the answer that
  settled them, and the open frontier. Update it every round before you ask, so the next run can
  resume from it.
- Facts are yours to find (repository, earlier issues, documents); never ask the owner for one.

## Docs as you go

- Glossary and ADR locations and format come from `docs/agents/domain.md`, not from the skill's
  defaults.
- ADRs only for decisions that are hard to reverse, surprising and a real trade-off.
- Write the changes on one branch, `grill/<issue identifier>`, in the issue's workspace, committed
  under the repository's rules, and open it as a pull request for the owner (the planning PR).
  Keep grilling while it waits; the owner merges it.

## Done

When the frontier is empty, ask for the go with an approval question (see "Approval questions"
below): "Shared understanding reached?", naming the latest `grill` revision. If the answer is yes,
comment a short summary with a link to the planning PR; if no, the reason is the next round. Writing the spec is a separate step (`pc-to-spec`); do not start it here unless the issue asks.

## Approval questions

Ask for every approval with one `ask_user_questions` card (resolver `human_only`, continuation
`wake_assignee`), never with `request_confirmation`: accepting a confirmation card makes Paperclip
v2026.1202.0 block the issue (see the README). The card has one required single-select question
that names the document and its revision, with the options "Yes" and "No, not yet" (free text on,
for what is missing). Then set the issue to `in_review` and end the run; you are woken with the
answer.
