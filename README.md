# paperclip-workflow-skills

Thin wrappers that run [Matt Pocock's skills](https://github.com/mattpocock/skills), and for design
[impeccable](https://github.com/pbakaus/impeccable), inside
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
| `pc-design-brief` | `impeccable` (`shape`, `new-work`, `critique`) | Design Consultant | Brief with a state matrix and an HTML mockup (shared template, rendered to PNG sheets with a contrast and touch-target report), approved by the owner before the build |
| `pc-design-review` | `impeccable` (`critique`, `audit`, `audit.native`) | Design Consultant | Review of a `ui` ticket against its approved brief, decision by status |

`pc-device-qa` wraps nothing: it carries `scripts/unlock-device.sh`, which unlocks the test device
with the PIN from the environment variable `TEST_DEVICE_PIN` (a Paperclip secret bound to the QA
Engineer), and `scripts/release-device.sh`, which switches its display off again (OLED burn-in).
The PIN never appears in the repository, on an issue or in a run log.

Matt's skills each agent also needs: the ones in the "Wraps" column, plus `codebase-design` (used by
`tdd` and `improve-codebase-architecture`) and, for the CTO, `grilling` and `domain-modeling`
(`pc-improve-codebase-architecture` grills through `pc-grill`, so the CTO gets that wrapper too).

The two design skills sit between the third-party design skills and the project. They decide
when a brief is needed, what it contains and who approves it, and the evidence every result
carries. They also settle once where the design skills conflict, and add the few rules none of
them covers. Precedence: the project's `PRODUCT.md`, `DESIGN.md`, `docs/agents/design.md` and ADRs
win over the two skills, and the skills win over the design skills. The Design Consultant needs
`impeccable`, `better-colors`, `better-layout`, `better-typography`, `emil-design-eng`,
`accessibility` and, for web projects, `mobile-native`, each imported at the commit in
[Sources of rules](#sources-of-rules). It gets both design wrappers, because each reads a section
of the other: `pc-design-brief` holds the rules, `pc-design-review` holds the evidence and script
rules.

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
| `docs/agents/design.md` | Projects with a UI: design sources, render widths, where review material comes from | [design.md](templates/docs/agents/design.md) |

The rest stays where the repository already keeps it, named in its `AGENTS.md`: the check command,
code-navigation aids (a code map), test rules, and which paths only the owner may change.

Precedence, in every wrapper: the project's rules (`AGENTS.md`, `docs/agents/`) and the agent's
instructions win over the wrapper; the wrapper wins over Matt's skill. A missing file means Matt's
default applies.

### New project

1. Copy the templates, fill in the `<…>` placeholders, add the block to `AGENTS.md`. Matt's
   `setup-matt-pocock-skills` can write `domain.md` and the block; choose "Other" as the tracker
   and use the Paperclip template.
2. In Paperclip, give the project the workspace policy Dive Hub and NomadTrack have: default mode
   `isolated_workspace`, a `git_worktree` from `origin/main`, provision command
   `sh scripts/agent-setup.sh` (the repository's setup script).
3. Skills: role skills are attached to the agents in Paperclip and need nothing per project. The
   repository's `.claude/skills` holds only stack skills, each pinned with source and commit in
   `skills-lock.json`.
4. Projects with a UI: before the first `ui` ticket, one issue for the Design Consultant creates the
   design contract, and the owner approves it in a pull request:
   - a question card to the owner for the Direction: 2–3 reference apps with what to take from each,
     3 adjectives, at least one anti-reference, the signature move;
   - `PRODUCT.md` with impeccable `init`, `DESIGN.md` with impeccable `document` (from existing code,
     if any) plus the sections Direction and Decisions (each fixed, reopened or open);
   - the screen register and the kit that `docs/agents/design.md` names.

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

| Design skills used by `pc-design-brief` and `pc-design-review` | Loaded unchanged | [`pbakaus/impeccable`](https://github.com/pbakaus/impeccable) `.claude/skills/impeccable`, commit `b49177d32788f2dc585c42831d845dacf1ebed2c`, Apache-2.0. [`jakubkrehel/skills`](https://github.com/jakubkrehel/skills) `skills/better-{colors,layout,typography}`, commit `267330e1adfc66a718fb65fa6918c1f06d0a689e`, MIT. [`emilkowalski/skills`](https://github.com/emilkowalski/skills) `skills/{emil-design-eng,mobile-native}`, commit `85e8e2363b713506e1d5b6e07a0eb2da66be1bc3`, MIT. [`addyosmani/web-quality-skills`](https://github.com/addyosmani/web-quality-skills) `skills/accessibility`, commit `afa8da942115f2961fdbfa80807ea0b232ff6c00`, MIT | Import each at its commit. Licences and scripts were checked at these commits. The licence text and impeccable's NOTICE must travel with any exported copy. |
| Method: brief, world, self-critique | `skills/pc-design-brief/SKILL.md`, "Method" | impeccable `reference/shape.md`, `new-work.md`, `critique.md` + `critique-rubric.md` | The questions go to the owner on one question card. Direction comes only from the owner (`DESIGN.md` Direction). Replacing the world needs the owner's request. |
| Method: review | `skills/pc-design-review/SKILL.md`, "Method" | impeccable `reference/critique.md`, `audit.md`, `audit.native.md`; `accessibility` | Measured against the approved brief, not taste. Judged-only findings never block, and anything outside the brief is a suggestion. One round. |
| Stance | `skills/pc-design-brief/SKILL.md`, "Rules" | impeccable `SKILL.md` "Modes", `reference/mode-operate.md` ("type, palette, density, and one signature move") | Reworded. Not taken: `frontend-design`'s "distinct identity over restraint" (retired for app work). |
| Motion | same | `emil-design-eng` `SKILL.md`: the frequency table (no animation at 100+ uses a day), "UI animations should stay under 300ms", "Never use ease-in", "prefers-reduced-motion". impeccable `reference/animate.md` "Set the motion thesis" and its reduced-motion path | Reworded. "No animation is mandatory" is ours. Not taken: `design-taste-frontend`'s required staggered reveals (retired). |
| Colour format | same | `better-colors` `color-formats.md` ("For a genuinely new color system, `oklch()` is the best default") | The project's token format wins. oklch only for a new colour system the owner opens. |
| Labels | same | `better-typography` `SKILL.md` "Letter-spacing by size" | Only "if uppercase, then letter-spaced" is taken. Whether to use uppercase is `DESIGN.md`'s call. Not taken: `frontend-design`'s "all caps for labels" tell. |
| Touch targets | same | impeccable `reference/adapt.md` (44×44 px), `android.md` (48×48 dp), `ios.md` (44×44 pt) | Ours: on the web, the rule applies under `@media (pointer: coarse)`, so desktop layouts may stay denser. |
| Notice levels | same | Ours: Fahrner Labs design audits, owner decision 2026-12-13 | No design skill has three notice levels. Icon and text on each, safety-relevant output at least a warning. |
| Status colour | same | `better-colors` `palette-structure.md` ("never the only signal"); impeccable `reference/colorize.md`, `critique-rubric.md` | Ours: one meaning per colour across the product, thresholds written in `DESIGN.md`. |
| Bottom navigation | same | impeccable `reference/android.md` (3–5 destinations), `ios.md` (2–5, sections never actions) | Ours: at most 5 on every platform, including web phone. |
| Topic handoffs | same | `better-*` hand topics to `better-accessibility`, `better-motion`, `better-interface`, which are not installed | Mapped to `accessibility`, `emil-design-eng` and impeccable. |
| State matrix | `skills/pc-design-brief/SKILL.md`, "State matrix" | Ours: owner decision 2026-12-14 | Loading, empty, little data, error, offline or stale, partial, success, status levels. A new screen's mockup shows at least loading, empty and error. |
| Loading | `skills/pc-design-brief/SKILL.md`, "Rules" | Ours: owner decision 2026-12-14 | The 200 ms delay and 400 ms minimum display are starting values, not measured. Projects confirm or replace them in `DESIGN.md`. |
| Mockup standard and template | `skills/pc-design-brief/SKILL.md`, "The mockup"; `templates/mockup.html`, `templates/render.mjs` | Ours: owner decision 2026-12-14, from the two mockup styles on the Dive Hub and NomadTrack design contracts (one HTML with URL switches; contact sheets) | One self-contained HTML with switches (screen, device, theme dark first, language, state, variant, squint), invented sample data marked as such, PNG sheets under 10 MB, generated contrast and touch-target report. Tested with Playwright 1.63.0. |
| Script rules | `skills/pc-design-review/SKILL.md`, "Scripts" | Ours, from the impeccable vetting at `b49177d` (engine 0.1.27): update check, usage pings, `hooks on` writing the shared `~/.claude/settings.json`. The `accessibility` skill's `npm install -g` | Positive list of verbs, environment switches, writes only in the work directory apart from the verified engine cache, no global installs. |
| Design contract: screen register, kit first, mappings | `skills/pc-design-brief/SKILL.md`, "The design contract"; `skills/pc-to-tickets/SKILL.md` | Ours: NomadTrack POC findings 1, 2, 11 (FAH-708), owner decision 2026-12-16 | A screen without an approved frame is not built to the design; `exact` is measured against the approved mockup. |
| Fidelity verdict per screen, release fidelity pass, edge components | `skills/pc-design-review/SKILL.md`, "What you review against" and "Method" | Ours: POC findings 1, 2, 19 (FAH-704, FAH-731) | Goldens never carry a fidelity verdict. Edge components need a scrolled capture with content under them. |
| State sources and kit check | `skills/pc-design-brief/SKILL.md`, "State matrix" and "The mockup"; `templates/mockup.html` (`MOCK.stateSources`, `MOCK.kit`, `MOCK.kitChanges`), `templates/render.mjs` | Ours: POC findings 5, 12 (FAH-707) | Both fail the render (exit 2). Tested with Playwright 1.63.0. |
| Decision log and approval scope | `skills/pc-design-brief/SKILL.md`, "The brief" and "Approval" | Ours: POC findings 13, 15 (FAH-706, FAH-707) | What a card does not list is not approved. |
| Owner device check after two screens | `skills/pc-to-tickets/SKILL.md`, "Source and breakdown" | Ours: POC finding 3 | |
| Permissions only when needed | `skills/pc-design-brief/SKILL.md` "Rules", `skills/pc-implement/SKILL.md`, `skills/pc-code-review/SKILL.md` | Ours: owner rule for all projects, POC finding 4 (FAH-703) | Project detail stays in each repository's `docs/agents/`. |
| Draft pull requests | `skills/pc-implement/SKILL.md` "Hand-off", `skills/pc-code-review/SKILL.md` and `skills/pc-design-review/SKILL.md` "Decision", `templates/docs/agents/review.md` | Ours: POC finding 20, owner decision 2026-12-16 | GitHub blocks merging a draft. The review gate treats a draft as an open pull request (`findPullRequest` checks `state`, not `draft`). |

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
