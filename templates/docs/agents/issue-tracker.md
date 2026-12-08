# Issue tracker: Paperclip

Work for this repository is tracked in Paperclip, not in GitHub Issues.

## Conventions

- A feature or epic is one Paperclip issue. Its spec is that issue's document `spec`; the grilling
  notes are its document `grill`, the ticket breakdown its document `tickets`.
- Tickets are child issues of that issue, with Paperclip's native blocking links
  (`blockedByIssueIds`). One ticket = one branch = one pull request.
- Labels describe the kind of work, nothing else: `ui` (changes what a person sees), `no-code`
  (no code change). Review stages are set by the review gate, never by hand or by a skill.
- No triage labels.

## When a skill says "publish to the issue tracker"

Write the issue document or create the child issues through the Paperclip API (the `paperclip`
skill). In a local session without Paperclip access, write the text to a file and tell the person
where it is, so they can add it to the issue.

## When a skill says "fetch the relevant ticket"

Read the Paperclip issue (description, comments) and, for a ticket, its parent's `spec` document.
