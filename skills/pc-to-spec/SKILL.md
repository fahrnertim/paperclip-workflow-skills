---
name: pc-to-spec
description: Turn a grilled Paperclip issue into a spec, stored as the issue's spec document and approved by the owner through a confirmation card. Use after pc-grill, or when an issue asks for a spec.
---

# pc-to-spec

Paperclip wrapper for Matt Pocock's `to-spec` skill. Load it and follow it with the changes below.
Where they disagree, this file wins; the repository's own rules (its `AGENTS.md` and its skill
overrides, e.g. `docs/skills.md`) win over both.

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
- **Approval:** post one `request_confirmation` card targeting the latest `spec` revision, with
  continuation `wake_assignee_on_accept`, and set the issue to `in_review`. If the owner comments
  or edits instead, revise the document and post a fresh card.
- Glossary terms and ADR locations come from the repository's overrides.

## Done

On accept, comment that the spec is approved. Cutting it into tickets is a separate step
(`pc-to-tickets`); do not start it here unless the issue asks.
