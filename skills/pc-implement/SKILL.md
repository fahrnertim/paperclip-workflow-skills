---
name: pc-implement
description: Implement one Paperclip ticket test-first on its own branch and hand it to review with a pull request. Use when an issue assigned to you is a ticket to implement, or says to implement with pc-implement.
---

# pc-implement

Paperclip wrapper for Matt Pocock's `implement` and `tdd` skills. Load both and follow them with the
changes below. Where they disagree, this file wins; the repository's own rules (its `AGENTS.md`,
its skill overrides such as `docs/skills.md`, and your instructions) win over both.

Loading: call the Skill tool with `implement`, then `tdd`. If it refuses one because the skill is
marked user-invoked, find that skill's `SKILL.md` among your mounted skills and read it instead.

## Changes

- **Ticket and spec:** the ticket is this issue. The spec is the parent issue's `spec` document, if
  there is one. State the ticket's title before starting.
- **Branch:** work in the workspace Paperclip gave this issue, on its branch. One issue = one branch
  = one pull request. Never build on another issue's unmerged branch: if you need its change, set
  this issue to `blocked` with `blockedByIssueIds` and end the run.
- **Seams:** the pre-agreed seams are the spec's testing decisions. Do not ask again. If the work
  needs a seam the spec does not cover, use the highest existing one and say so in the PR; if none
  fits, ask the owner with an `ask_user_questions` card (resolver `human_only`, continuation `wake_assignee`), set the issue to `in_review`, end the run.
- **Checks:** run the repository's own check command (its `AGENTS.md` names it). Commit and push
  after every green milestone: pushed work is the only state that survives a timed-out run.
- **No review step:** skip `implement`'s final call to `code-review`. Review is a separate stage
  in Paperclip, done by another agent.

## Hand-off

1. Green checks, everything pushed.
2. Open the pull request under the repository's rules.
3. Only then set the issue to `in_review`. Without an open pull request the review gate sends it
   straight back.

If you cannot finish (a failing check you cannot fix, a missing tool, an unclear requirement), set
the issue to `blocked`, explain on the issue what is missing, and never move it to review. Never
skip a check or hook to get there.
