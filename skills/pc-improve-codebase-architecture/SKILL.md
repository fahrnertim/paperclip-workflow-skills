---
name: pc-improve-codebase-architecture
description: Scan a repository for deepening opportunities, attach the visual report to the Paperclip issue, let the owner pick one candidate, and grill it through. Use when an issue asks for an architecture review or ways to improve the codebase's structure.
---

# pc-improve-codebase-architecture

Paperclip wrapper for Matt Pocock's `improve-codebase-architecture` skill. Load it and follow it
with the changes below. Where they disagree, this file wins; the repository's own rules (its
`AGENTS.md` and its skill overrides, e.g. `docs/skills.md`) win over both.

Loading: call the Skill tool with `improve-codebase-architecture`. If it refuses because the skill
is marked user-invoked, find its `SKILL.md` among your mounted skills and read it instead.

## Changes

- **Domain docs:** glossary and ADR locations come from the repository's overrides (DiveHub:
  `docs/glossary.md`, `docs/decisions/`). Use the repository's code map first if it has one
  (DiveHub: `docs/generated/REPOMAP.md`, see its `AGENTS.md`).
- **Report (step 2):** write the HTML report to the temp directory as Matt says, then upload it to
  this issue as an artifact with the `paperclip` skill's upload script (`text/html`). Do not try to
  open it. Also write a short text version as the issue document `architecture-candidates`: per
  candidate the title, files, problem, solution and recommendation strength, and the top
  recommendation.
- **Choice:** ask "Which of these would you like to explore?" with one `ask_user_questions` card (resolver `human_only`, continuation `wake_assignee`),
  one option per candidate plus "None for now", set the issue to `in_review`, and end the run.
- **Grilling loop (step 3):** follow `pc-grill` for how rounds, the `grill` document and the planning
  PR work on an issue.

## Done

After the grilling, comment the outcome. If the owner wants the refactor built, the next step is a
spec (`pc-to-spec`), not code.
