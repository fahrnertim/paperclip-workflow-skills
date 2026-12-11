# paperclip-workflow-skills

Thin wrappers that run [Matt Pocock's skills](https://github.com/mattpocock/skills) inside
[Paperclip](https://github.com/paperclipai/paperclip). Each `pc-*` skill loads one or two of Matt's
skills unchanged and only says what differs when the work happens on a Paperclip issue instead of
in a chat: the "user" answers through question cards, the tracker is Paperclip
(issue documents, child issues, blocking links), review is a separate stage, and the repository's
own rules win over the skills' defaults.

The wrappers are project-independent: they name no project, path or tool of a particular
repository. Everything project-specific comes from the repository itself, in one fixed place (see
[Project setup](#project-setup)).

The upstream commits the wrappers are written against are listed in
[Sources of rules](#sources-of-rules).

## Skills

| Wrapper | Wraps | Agent | Step |
|---|---|---|---|
| `pc-grill` | `grilling`, `domain-modeling` | Product Manager | Interview the owner, glossary and ADRs as a planning PR |
| `pc-to-spec` | `to-spec` | Product Manager | `spec` document, approved by the owner |
| `pc-to-tickets` | `to-tickets` | Product Manager | Child issues with blocking links and labels `ui` / `no-code` |
| `pc-implement` | `implement`, `tdd` | Software Engineer | One ticket, one branch, one PR, then review |
| `pc-diagnose` | `diagnosing-bugs` | Software Engineer | Bugs without a person at the keyboard; device via QA |
| `pc-code-review` | `code-review` | Staff Engineer | Two-axis review, decision by status |
| `pc-improve-codebase-architecture` | `improve-codebase-architecture` | CTO | Report as artifact, owner picks, then grill |
| `pc-retro` | `retro` (+ `writing-for-agents`) | CTO | Weekly, proposals as one issue to the owner |
| `pc-device-qa` | none (own scripts) | QA Engineer | Unlock the Android test device for device work, display off afterwards |

`pc-device-qa` wraps nothing: it carries `scripts/unlock-device.sh`, which unlocks the test device
with the PIN from the environment variable `TEST_DEVICE_PIN` (a Paperclip secret bound to the QA
Engineer), and `scripts/release-device.sh`, which switches its display off again (OLED burn-in).
The PIN never appears in the repository, on an issue or in a run log.

Matt's skills each agent also needs: the ones in the "Wraps" column, plus `codebase-design` (used by
`tdd` and `improve-codebase-architecture`) and, for the CTO, `grilling` and `domain-modeling`
(`pc-improve-codebase-architecture` grills through `pc-grill`, so the CTO gets that wrapper too).

Review stages are not set by any skill: the review gate
([homelab-stacks `paperclip-vps/review-gate`](https://github.com/fahrnertim/homelab-stacks/tree/main/paperclip-vps/review-gate))
sets them from the assignee and the labels.

Many of Matt's skills are marked `disable-model-invocation`. Every wrapper therefore says to read
the skill's `SKILL.md` directly when the Skill tool refuses it.

## Project setup

Every repository worked on through these wrappers follows the layout of Matt's
`setup-matt-pocock-skills`, plus one file of ours. The wrappers read it; Matt's skills read the same
files when you use them directly in a local session, so both behave alike.

| Where | What | Template |
|---|---|---|
| `AGENTS.md`, section `## Agent skills` | One line per file below, pointing to it | [AGENTS-block.md](templates/AGENTS-block.md) |
| `docs/agents/issue-tracker.md` | Paperclip as the tracker: specs as issue documents, tickets as child issues, labels | [issue-tracker.md](templates/docs/agents/issue-tracker.md) |
| `docs/agents/domain.md` | Where the glossary and ADRs live, their format, who decides them | [domain.md](templates/docs/agents/domain.md) |
| `docs/agents/review.md` | Standards and checklists a review checks against (ours, not Matt's) | [review.md](templates/docs/agents/review.md) |

The rest stays where the repository already keeps it, named in its `AGENTS.md`: the check command,
code-navigation aids (a code map), test rules, and which paths only the owner may change.

Precedence, in every wrapper: the project's rules (`AGENTS.md`, `docs/agents/`) and the agent's
instructions win over the wrapper; the wrapper wins over Matt's skill. A missing file means Matt's
default applies.

New project: copy the templates, fill in the `<…>` placeholders, add the block to `AGENTS.md`.
Matt's `setup-matt-pocock-skills` can write `domain.md` and the block; choose "Other" as the
tracker and use the Paperclip template.

A description of the whole process follows once it has run end to end.

## Sources of rules

Every rule taken from outside this repository, with the commit it was read at. This is the one
place for upstream pins.

| Rule | Lives in | Origin | Changed or left out |
|---|---|---|---|
| The wrapped skills (all `pc-*` except `pc-device-qa`) | Imported unchanged; each wrapper's `SKILL.md` says what differs | [`mattpocock/skills`](https://github.com/mattpocock/skills), commit `9169c92` (2026-12-08) | Import Matt's skills pinned to this commit. The wrappers refer to their step numbers and names. |
| Simplicity | `skills/pc-implement/SKILL.md`, section "Changes" | [`forrestchang/andrej-karpathy-skills`](https://github.com/forrestchang/andrej-karpathy-skills), `skills/karpathy-guidelines/SKILL.md`, commit `2c60614`, section 2 "Simplicity First". MIT (declared in the skill's frontmatter) | Reworded, not copied. Measured against the ticket's acceptance instead of "what was asked". |
| Surgical changes | `skills/pc-implement/SKILL.md`, section "Changes" | Same file and commit, section 3 "Surgical Changes" | Reworded, not copied. Dead code is mentioned in the pull request. Added: what a check or hook reports in a touched file is still ours to fix, and so is a small flaky test, because the project's rules win. "Match existing style" is left to the project's lint and rules. |
| Not taken: Think Before Coding | none | Same file and commit, section 1 | Asking when unclear is already covered by the question card in `pc-implement` and the ticket's acceptance. "Ask the user in chat" does not apply: in Paperclip the question goes to the owner as a question card. |
| Not taken: Goal-Driven Execution | none | Same file and commit, section 4 | Covered by Matt's `tdd` (a failing test first) and the ticket's acceptance criteria. |

`karpathy-guidelines` itself is not installed as a skill anywhere; only the two rules above are
taken over.

To update a source: reread the origin at the new commit, diff it against the recorded commit
(`git diff <old>..<new> -- <path>` in a clone of the origin), carry any change over into the rule
where it lives, and update the commit in this table in the same pull request. For
`mattpocock/skills`, also check the wrapped skills for changed step numbers or names.

## Known Paperclip issues (v2026.1202.0)

- **No `request_confirmation` for approvals.** Accepting a confirmation card flips the issue back
  to `todo` before the agent is woken; a recovery sweep in that window schedules a "disposition
  repair" that is later suppressed, and the suppression blocks the issue until a server restart.
  The wrappers therefore ask for approvals with a yes/no `ask_user_questions` card.
- **Lost handoff wakes.** With an execution policy, the next participant's wake is dropped when it
  arrives while the previous agent's run is still being cleaned up. Nothing retries it; an
  external poller has to re-wake the assignee (the homelab review gate does this).
