---
name: pc-grill
description: Grill the owner about a feature or plan on a Paperclip issue, one round of question cards at a time, and record the glossary terms and ADRs that settle along the way. Use when an issue asks to grill, sharpen or stress-test an idea before a spec is written.
---

# pc-grill

Paperclip wrapper for Matt Pocock's `grilling` and `domain-modeling` skills (together his
`grill-with-docs`). Load both and follow them with the changes below. Where they disagree, this
file wins; the repository's own rules (its `AGENTS.md` and its skill overrides, e.g.
`docs/skills.md`) win over both.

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

- Glossary and ADR locations and format come from the repository's overrides (DiveHub:
  `docs/glossary.md`, `docs/decisions/` from its template), not from the skill's defaults.
- ADRs only for decisions that are hard to reverse, surprising and a real trade-off.
- Write the changes on one branch, `grill/<issue identifier>`, in the issue's workspace, committed
  under the repository's rules, and open it as a pull request for the owner (the planning PR).
  Keep grilling while it waits; the owner merges it.

## Done

When the frontier is empty, post one `request_confirmation` card ("Shared understanding reached?")
targeting the latest revision of the `grill` document, with continuation `wake_assignee_on_accept`,
and set the issue to `in_review`. On accept, comment a short summary with a link to the planning
PR. Writing the spec is a separate step (`pc-to-spec`); do not start it here unless the issue asks.
