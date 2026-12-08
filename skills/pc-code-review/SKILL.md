---
name: pc-code-review
description: Review a Paperclip ticket's pull request on two axes, the repository's standards and the ticket's spec, and decide the review stage. Use when an issue reaches your review stage.
---

# pc-code-review

Paperclip wrapper for Matt Pocock's `code-review` skill. Load it and follow it with the changes
below. Where they disagree, this file wins; the project's rules win over both: the repository's `AGENTS.md` and the files in its `docs/agents/`, and so do your instructions.

Loading: call the Skill tool with `code-review`. If it refuses, find its `SKILL.md` among your
mounted skills and read it instead.

## Changes

- **Fixed point (step 1):** the pull request linked to this issue (its work product, or
  `gh pr list --head <branch>`). Review the branch as pushed: the diff is
  `git diff --merge-base origin/<base> origin/<head>` after a fetch, not your local working tree.
  No pull request: request changes (below) and say so.
- **Spec (step 2):** this issue's description and acceptance criteria, plus the parent issue's
  `spec` document if there is one. Not commit messages, not GitHub issues.
- **Standards (step 3):** Matt's sources and smell baseline, plus the repository's `AGENTS.md` and
  `docs/agents/review.md` with everything it points to (checklists, standards documents).
- **Sub-agents (step 4):** if your runtime cannot start sub-agents, run the two axes one after the
  other and keep their notes apart.
- **Report (step 5):** the full two-axis report goes on the issue (a comment, or the issue document
  `review` for long ones). On the pull request, only one short comment: your verdict, the number
  of findings per axis, and a link to the issue. No line comments.
- Do not fix the code yourself.

## Decision

Decide in the same update as your comment, by status, never by reassigning:

- `done` with a comment starting "Approved:" when no hard standards violation and no missing or
  wrong spec requirement remains. Judgement-call smells alone do not block; list them.
- `in_progress` with a comment starting "Changes requested:" otherwise, each finding with what
  would resolve it.

Paperclip then hands the issue to the next stage or back to the implementer.
