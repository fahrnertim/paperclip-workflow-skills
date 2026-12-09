---
name: pc-to-spec
description: Turn a grilled Paperclip issue into a spec, stored as the issue's spec document and approved by the owner through a question card. Use after pc-grill, or when an issue asks for a spec.
---

# pc-to-spec

Paperclip wrapper for Matt Pocock's `to-spec` skill. Load it and follow it with the changes below.
Where they disagree, this file wins; the project's rules win over both: the repository's `AGENTS.md` and the files in its `docs/agents/`.

Loading: call the Skill tool with `to-spec`. If it refuses because the skill is marked user-invoked,
find its `SKILL.md` among your mounted skills and read it instead.

## Changes

- **Source:** this issue: its description, comments, the `grill` document if there is one, and the
  planning PR's glossary and ADR changes.
- **Seams (Matt's step 2):** ask the owner with one `ask_user_questions` card (resolver `human_only`, continuation `wake_assignee`) listing the proposed
  test seams, each with a one-line note on what it catches and misses, then set the issue to
  `in_review` and end the run. Continue when woken with the answer. This is the only question.
- **Publishing:** the tracker is Paperclip. Write the spec, with Matt's template, as the issue
  document `spec` on this issue. No GitHub issue, no triage labels.
- **Approval:** ask an approval question (see "Approval questions" below) naming the latest
  `spec` revision. If the answer is no, or the owner comments or edits instead, revise the
  document and ask again.
- Glossary terms and ADR locations come from `docs/agents/domain.md`.

## Done

On yes, comment that the spec is approved, then continue on this issue with `pc-to-tickets`: this
issue becomes the epic. Do not set it to `done`. Stop after the spec only when the issue says so
("spec only"); then comment that, and leave the status to the owner.

## Approval questions

Ask for every approval with one `ask_user_questions` card (resolver `human_only`, continuation
`wake_assignee`), never with `request_confirmation`: accepting a confirmation card makes Paperclip
v2026.1202.0 block the issue (see the README). The card has one required single-select question
that names the document and its revision, with the options "Yes" and "No, not yet" (free text on,
for what is missing). Then set the issue to `in_review` and end the run; you are woken with the
answer.
