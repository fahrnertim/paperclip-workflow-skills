# Domain docs

How the engineering skills use this repository's domain documentation. Replaces the defaults in
Matt Pocock's skills (`GLOSSARY.md` at the root, ADRs in `docs/adr/`).

## Where they are

- **Glossary:** `<path, e.g. GLOSSARY.md>`
- **ADRs:** `<directory, e.g. docs/adr/>`, new ones from `<template, if any>`, numbered `NNNN-title.md`
- **Who decides:** `<e.g. ADRs need the owner's review (CODEOWNERS)>`

## Before exploring, read these

The glossary, and the ADRs that touch the area you are about to work in. If a file does not exist,
proceed silently; `domain-modeling` creates it when a term or decision is first resolved.

## Use the glossary's vocabulary

Name domain concepts (issue titles, proposals, hypotheses, test names) with the glossary's terms.
A concept missing from it is either invented language (reconsider) or a real gap (note it for
`domain-modeling`).

## Flag ADR conflicts

If your output contradicts an ADR, say so explicitly ("contradicts ADR NNNN, but worth reopening
because …") instead of silently overriding it.

## When to write an ADR

Only for a decision that is hard to reverse, surprising without context, and the result of a real
trade-off.
