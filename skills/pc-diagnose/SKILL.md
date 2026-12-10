---
name: pc-diagnose
description: Diagnose a hard bug or performance regression on a Paperclip issue with a reproducible feedback loop, without a person at the keyboard. Use when an issue reports something broken, throwing, failing or slow.
---

# pc-diagnose

Paperclip wrapper for Matt Pocock's `diagnosing-bugs` skill. Load it and follow it with the changes
below. Where they disagree, this file wins; the project's rules win over both: the repository's `AGENTS.md` and the files in its `docs/agents/`, and so do your instructions.

Loading: call the Skill tool with `diagnosing-bugs`. If it refuses, find its `SKILL.md` among your
mounted skills and read it instead.

## Nobody is at the keyboard

- The owner is away by default. Do not wait for them to rank hypotheses: post your ranked list as a
  comment and carry on with it.
- Where the skill says to ask the user (missing access, a captured artifact, permission for
  temporary instrumentation), ask the owner with one `ask_user_questions` card (resolver
  `human_only`, continuation `wake_assignee`), **leave the issue `in_progress`**, and end the run.
  Never `in_review` (with review stages it hands the issue to the reviewer) and never `blocked`
  without a blocking issue (an answered card only continues while the issue is `in_progress`).
- No human-in-the-loop scripts: nobody can click while you wait.
- **Device:** a bug that only reproduces on a phone needs the QA Engineer, the only agent with the
  device. Create a sub-issue for it naming exactly what to run and capture (steps, logcat filter,
  screenshots), set this issue to `blocked` with `blockedByIssueIds`, and end the run.
- No loop at all: list what you tried and what would unblock it, and ask the owner as above.

## Environment hypotheses

A hypothesis that blames the environment (load, other runs, the network, the machine, CI) is
ruled in only by command output, quoted in the `diagnosis` document or a comment. For a failure
that comes and goes, rank "the test or the code depends on wall-clock timing" above it: check
whether it fails reliably with fake timers or a slowed clock before looking at the machine.

## Diagnosis document

Before you change any product code, write the issue document `diagnosis` and keep it current:

- **Reproduction:** how to trigger the bug, and the failing test or command that shows it.
- **Root cause:** what is wrong and where (files, functions), with the evidence that confirmed it and the
  hypotheses you ruled out.
- **Fix plan:** what you will change and why there, what stays untouched, and the regression test.
- **Risks:** data already affected, other callers of the changed code, anything the reviewer should look at.

It is a record for the owner and the reviewer, not an approval step: carry on with the fix without waiting. Link it
in the pull request description. If the fix turns out different from the plan, update the document.

**Exception: a fix that contradicts a decision.** If the fix plan changes behaviour that an ADR or the spec lays down
(check both for the code you will touch), it is no longer just a fix: the bug may be in the decision, or the decision
may need a finer rule. Write the `diagnosis` document, then ask the owner with one card as above, naming the ADR or
spec section and the options, and do not change product code until the answer is in.

## The fix

The fix is ordinary work under `pc-implement`: a regression test at the agreed seam first, this
issue's branch, a pull request, then review.
