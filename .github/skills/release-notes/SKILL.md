---
name: release-notes
description: Draft release notes from merged PRs. Use when asked for a changelog or a release summary.
license: MIT
---

# Release notes

1. Run `scripts/collect-prs.sh <last-tag>`
2. Group changes: Features, Fixes, Breaking
3. Fill `assets/template.md`, one line per PR
4. Put any PR labelled `breaking` at the top
5. Link every line to its PR number

Save the result to `docs/releases/<version>.md`.
See references/style-guide.md for tone.
