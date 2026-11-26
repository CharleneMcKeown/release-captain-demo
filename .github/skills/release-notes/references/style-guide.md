# Release notes style guide

## Tone

- Write for people who use the CLI, not people who maintain it.
- One line per PR, under 100 characters, starting with a verb: Add, Fix, Rename, Show.
- Plain words. No emoji, no exclamation marks, no PR-title prefixes such as `feat:` or `fix!:`.
- Wrap flags and commands in backticks.

## Sections

| PR label            | Section          |
| ------------------- | ---------------- |
| `breaking`          | Breaking changes |
| `feature`           | Features         |
| `bug`               | Fixes            |
| `chore`, `internal` | Leave out        |

- A PR labelled `breaking` goes under Breaking changes only, even if it also has `feature` or `bug`.
- A breaking line ends with what to do instead: "Use `--output` instead."
- Delete any section that has no entries.
- Never invent a PR. Every line comes from the `collect-prs.sh` output.

## Example

```markdown
# quicknotes v0.9.0

Adds tags to notes and fixes a crash on empty input.

## Breaking changes

- Rename `qn list --tag` to `--label`. Use `--label` instead. ([#12](https://github.com/example/quicknotes/pull/12))

## Features

- Add tags to notes ([#10](https://github.com/example/quicknotes/pull/10))

## Fixes

- Fix a crash when the notes file is empty ([#11](https://github.com/example/quicknotes/pull/11))
```
