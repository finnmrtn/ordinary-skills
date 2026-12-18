# Taste

Rules that came from the user's own corrections. Read this at the start of any build or restyle. Where a rule here disagrees with another reference file, this file wins.

This file starts empty on purpose. Nothing goes in unless the user said it, edited it by hand, or confirmed it.

## How to add a rule

1. **Collect.** At the end of a task, list each correction with the user's words or the diff: outright corrections, values they changed by hand, repeated nudges (record where they ended up, not the steps), reverts, and a variant picked over another.
2. **Filter.** Keep a correction only if a fresh agent building a different component in the same project would plausibly make the same mistake. Skip bugs, content specific to one screen, and misunderstandings of the task.
3. **Generalise to the class, not the instance and not the universe.** "The pricing card gets a shadow" is too narrow. "Never use borders" is too broad. "Raised surfaces (cards, popovers, menus) separate from the background with a shadow, not a solid border" is the level to write.
4. **Record the why.** If the user gave no reason, propose one marked *inferred* and ask before writing it. A wrong reason is worse than none, because the next agent extends it to cases it does not fit.
5. **Prefer a check to a sentence.** If a violation can be found by matching code (a banned value, a raw hex where a token exists), also propose a lint rule or token restriction. A check runs every time; a sentence can be skipped.
6. **Propose, then wait.** Show the candidate rules and write only the ones the user approves.

## Format

```md
### <Class of thing the rule governs>
**Rule:** <what to do, with the exact value or token>
**Why:** <the user's reason, or "inferred: ..." once confirmed>
**Scope:** all projects | <project name>
**Source:** <date>, <the user's words or the change they made>
```

## Rules

_None yet._
