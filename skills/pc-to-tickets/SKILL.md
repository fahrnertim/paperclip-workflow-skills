---
name: pc-to-tickets
description: Cut an approved spec on a Paperclip issue into vertical-slice child issues with native blocking links and work-type labels, after the owner approves the breakdown. Use after pc-to-spec, or when an issue asks for tickets.
---

# pc-to-tickets

Paperclip wrapper for Matt Pocock's `to-tickets` skill. Load it and follow it with the changes
below. Where they disagree, this file wins; the project's rules win over both: the repository's `AGENTS.md` and the files in its `docs/agents/`.

Loading: call the Skill tool with `to-tickets`. If it refuses because the skill is marked
user-invoked, find its `SKILL.md` among your mounted skills and read it instead.

## Source and breakdown

- **Source:** this issue's `spec` document, its comments, and the planning PR if there is one.
- **Size:** each ticket is one pull request a reviewer reads in one sitting. Sizing rules on this
  issue or its project win.
- **Epics:** this issue is the epic. Every child is a vertical slice that can be merged on its own.
  Work that only makes sense together stays one ticket or goes behind a feature flag. Never plan a
  shared integration branch; if a wide refactor seems to need one, ask the owner.

## Quiz the owner (Matt's step 4)

Write the breakdown as the issue document `tickets`: numbered, each with title, blocked by, what
it delivers, and labels (below). Ask an approval question (see "Approval questions" below) naming
its latest revision. If the answer is no, or the owner comments or edits instead, revise and ask
again.

## Publish (Matt's step 5)

- Only after the breakdown is accepted and the planning PR, if there is one, is merged. If there is
  a planning PR, the approval question says "Answer after merging #N". On yes, check the PR; if
  it is still open, comment that and ask again, so the owner's next answer wakes you again.
- The tracker is Paperclip. Create one child issue per ticket in dependency order, blockers first:
  `parentId` = this issue, the same project, `blockedByIssueIds` for the blocking edges, assigned to
  the implementing agent (Software Engineer), status `todo`. Body: Matt's issue template, a link to
  this issue's `spec` document, and the line "Implement with the `pc-implement` skill."
- **Labels:** `ui` when the ticket changes what a person sees (web screens, components, Android
  UI); `no-code` when it changes no code (docs, research, configuration only). Nothing else.
- Do not set review stages or a review policy: the review gate sets them from the assignee and
  labels.
- Leave this issue (the epic) without review stages and do not assign it to the implementer. When
  all tickets exist, comment the list and set this issue to `done`: its job (spec and tickets) is
  finished, and each ticket carries its own review and approval. Never `in_review`: it would only
  land in the owner's inbox with nothing to review.
- Check each ticket's parent after creating it. If Paperclip moved it elsewhere (its
  `max_agent_depth` rule), say so in the list comment; do not retry.

## Approval questions

Ask for every approval with one `ask_user_questions` card (resolver `human_only`, continuation
`wake_assignee`), never with `request_confirmation`: accepting a confirmation card makes Paperclip
v2026.1202.0 block the issue (see the README). The card has one required single-select question
that names the document and its revision, with the options "Yes" and "No, not yet" (free text on,
for what is missing). Then set the issue to `in_review` and end the run; you are woken with the
answer.
