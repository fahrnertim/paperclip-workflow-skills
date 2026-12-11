---
name: pc-implement
description: Implement one Paperclip ticket test-first on its own branch and hand it to review with a pull request. Use when an issue assigned to you is a ticket to implement, or says to implement with pc-implement.
---

# pc-implement

Paperclip wrapper for Matt Pocock's `implement` and `tdd` skills. Load both and follow them with the
changes below. Where they disagree, this file wins; the project's rules win over both: the repository's `AGENTS.md` and the files in its `docs/agents/`, and so do your instructions.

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
  fits, ask the owner (see "Questions to the owner" below).
- **Checks:** run the check command the repository's `AGENTS.md` names. Commit and push
  after every green milestone: pushed work is the only state that survives a timed-out run.
- **No review step:** skip `implement`'s final call to `code-review`. Review is a separate stage
  in Paperclip, done by another agent.
- **No real waiting in tests:** tests you write never wait on wall-clock time (sleeps, fixed
  `setTimeout` waits, polling with a fixed delay). Time logic in our code (retries, backoff,
  expiry, queues) is tested with fake timers. Code that also does real I/O takes its clock as a
  dependency, and the test waits for the event or condition, not for a duration.
- **Simplicity:** write the least code that meets the ticket's acceptance. No feature,
  abstraction, option or error handling the ticket does not need.
- **Surgical changes:** every changed line traces to the ticket. Leave adjacent code, comments and
  formatting as they are. Unrelated dead code you notice goes into the pull request description,
  not into the diff; remove only what your own change made unused. Two exceptions: whatever a
  check or hook reports in a file you touched is yours to fix (the project's rules win), and so is
  a small flaky test (see "Failing or flaky checks").
- **Origin of these rules:** the upstream sources and pinned commits are listed in the skills
  repository's README, section "Sources of rules".

## Failing or flaky checks

A failing check is a bug in the code or in the test until you have evidence otherwise.

- **Evidence before blaming the environment:** do not attribute a failure to load, other runs,
  the network or the machine unless a comment on the issue shows the command output that proves
  it (for example `uptime`, `nproc`, `ps -eo pid,etime,%cpu,cmd --sort=-%cpu | head`). Your own
  test run is part of the load.
- **Fix the test, not how it runs:** do not get to green by running checks with fewer workers,
  running lanes one after the other, adding retries, raising timeouts or skipping tests. A test
  that fails under load depends on timing: fix it as above.
- **Outside the ticket:** if the flaky test is not part of this ticket and the fix is small, fix it
  on this branch and say so in the pull request. If it is not small, ask the owner (below).

## Hand-off

1. Green checks, everything pushed.
2. Open the pull request under the repository's rules.
3. Only then set the issue to `in_review`. Without an open pull request the review gate sends it
   straight back.

If you cannot finish (a failing check you cannot fix, a missing tool, an unclear requirement), ask
the owner (below) and never move the issue to review. Never skip a check or hook to get there.

## Questions to the owner

One `ask_user_questions` card (resolver `human_only`, continuation `wake_assignee`) with what you
need and your recommended answer first, then **leave the issue `in_progress`** and end the run. You
are woken with the answer. Never `in_review`: with review stages it hands the issue to the
reviewer. Never `blocked`: Paperclip continues an answered card only while the issue is
`in_progress`. `blocked` is only for a blocking issue in `blockedByIssueIds`.
