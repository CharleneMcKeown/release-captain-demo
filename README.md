# quicknotes

A tiny command-line notes app. It exists so the `release-notes` skill and the `release-captain` agent in `.github/` have something to release.

Presenting the demo from the talk? Start with [DEMO.md](DEMO.md).

## Usage

```bash
qn add "buy milk"
qn list --page 2
qn list --json
qn export --output notes.md
```

Notes live in `notes.json`. Set `QN_FILE` to use another file.

## Develop

```bash
npm test
```
