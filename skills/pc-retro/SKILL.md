---
name: pc-retro
description: Run a retrospective over the last week of Paperclip work and propose improvements to the agents' environment as one issue for the owner. Use for the weekly retro routine, or when an issue asks for a retro.
---

# pc-retro

Paperclip wrapper for Matt Pocock's `retro` skill. Load it (it loads `writing-for-agents` itself)
and follow it with the changes below. Where they disagree, this file wins.

Loading: call the Skill tool with `retro`. If it refuses because the skill is marked user-invoked,
find its `SKILL.md` among your mounted skills and read it instead; do the same for
`writing-for-agents`.

## Changes

- **Sessions (step 2):** the Paperclip work of the last seven days in this project, unless the
  issue names another range: issues closed or cancelled, their comments and review rounds, issues
  sent back by the review gate or left `blocked`, and the runs behind them (see the `paperclip`
  skill on run diagnostics). Pull requests and CI results on GitHub belong to it too.
- **Candidates (step 3):** Matt's categories, plus where the Paperclip setup itself got in the way:
  agent instructions, skills, review stages, the review gate. Every candidate cites its evidence: an
  issue, a run, or a pull request.
- **Result (step 4):** one issue assigned to the owner, titled "Retro <first day>–<last day>":
  candidates by severity, each with its evidence, the proposed change, and where it would go (a
  repository file, an agent's instructions, a skill, the review gate's config).
- **Nothing changes automatically.** No commits, no instruction or configuration edits. The owner
  decides each candidate.
