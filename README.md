# Skills

Personal skills for Claude Code. Private.

| Skill | What it does | Source |
|---|---|---|
| `ordinary-craft` | One process plus topic references for building, polishing and reviewing interfaces across web apps, landing pages, native mobile and desktop. | this repository |
| `ordinary-mobile-interaction` | Builds, applies or specifies native iOS motion in SwiftUI, reasoned from principles, with compile-checked examples. | this repository |
| `ordinary-interfaces` | Evidence-graded UI rules with concrete numbers. | copied from `Board-ly/ordinary-interfaces` |
| `scan`, `a11y`, `review`, `build`, `contrast`, `space`, `rule`, `beyond-screen` | The ordinary-interfaces commands. | copied from `Board-ly/ordinary-interfaces` |

## Install

```bash
npx skills add finnmrtn/skills
```

Or by hand:

```bash
gh repo clone finnmrtn/skills /tmp/skills && cp -R /tmp/skills/skills/* ~/.claude/skills/
```

## Two sources

The ordinary-interfaces skills are a copy, last taken at commit `4d7ec62`. Their own repository stays the source. Edit there, then refresh this copy:

```bash
./scripts/sync-ordinary-interfaces.sh
```

`ordinary-craft` and `ordinary-mobile-interaction` live only here.

## Keep this private

Parts of the `ordinary-craft` references are distilled from paid course material and are for personal use only. The ordinary-interfaces skills are MIT licensed; see `licenses/`.
