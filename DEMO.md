# Demo runbook

Live demo for the talk **Build Once, Run on Any Agent**. Three beats take about 5 minutes with talking, 7 with the two optional ones. All of it runs in GitHub Copilot CLI against this small repo.

| Beat | Slides | Time | What it shows |
|---|---|---|---|
| 1. The skill | 4 to 7 | 1.5 min | A folder with a `SKILL.md` that Copilot finds with no setup |
| 2. The agent on a red build | 10 | 2 min | The agent refuses to tag when CI fails |
| 3. The agent on a green build | 10 | 1.5 min | Same prompt, CI green, so it tags locally |
| Optional: share the skill | 8 | 1 min | `gh skill` previews and installs it |
| Optional: the eval | 15, 16 | 1 min | The saved eval and its last result |

Slides 11 to 14 (plugins, marketplaces, managed settings) have no live beat. This repo is the skill and agent those layers would package.

## What is in the repo

| Path | What it is |
|---|---|
| `.github/skills/release-notes/` | The skill: `SKILL.md`, a script, a template and a style guide |
| `.github/agents/release-captain.agent.md` | The agent: four rules and a checklist |
| `evals/release-notes/release-notes.eval.yaml` | The eval: two cases, ten checks each |
| `src/`, `test/`, `.github/workflows/ci.yml` | quicknotes, a tiny notes CLI with tests and CI |
| `demo/` | Launcher, reset, preflight, fixtures and fallbacks |

Two states drive the agent beats:

- `main` is green. `v1.0.0` is tagged and six PRs have merged since (#1 to #6, labelled `feature`, `bug`, `breaking` and `chore`). They are demo data.
- `release/v1.1.0-rc1` is `main` plus one commit, "perf: cheaper page count", that brings back a pagination bug. CI is red.

## Before the talk

```bash
gh repo clone CharleneMcKeown/release-captain-demo
cd release-captain-demo
demo/reset.sh        # creates the local red branch and puts you on main
demo/preflight.sh    # checks tools, tags, branches, CI and the skill list
```

Fix any `FAIL` it prints. It changes nothing in the repo or on GitHub, so it is safe to run again.

- **Terminal:** dark theme, 20 pt or larger, about 100 columns.
- **Connector banner:** if startup shows a red "Failed to connect" or "requires reauthorization" line for an account connector, reauthorize it or hide it with `export DEMO_DISABLE_MCP="<exact name from that line>"`. Several names are separated by spaces.
- **Rehearse once** on the venue network. The first model call can be slow.

`demo/stage.sh` starts Copilot CLI in a clean room: a throwaway `COPILOT_HOME`, so your own skills, agents, plugins and MCP servers do not show up on screen. It pre-trusts this repo, auto-approves tools so nothing interrupts the demo, and denies `git push`. Exit with `/exit` so the throwaway folder is removed.

## Beat 1: the skill (slides 4 to 7)

```bash
demo/reset.sh
demo/stage.sh
```

Optional first: type `/skills` to show `release-notes` listed as a Repository skill. Press Esc to close it. Then type:

```text
Draft the release notes for v1.1.0
```

Point at:

- The `skill(release-notes)` line. Copilot picked the skill from its one-line description. Nothing was configured, because `.github/skills` is read automatically (slide 7).
- It reads `SKILL.md`, then the style guide and the template. Those live in `references/` and `assets/` and load only when a step points at them (slide 5).
- It runs `scripts/collect-prs.sh` instead of guessing the PR list. That is the runbook style of slide 6.

Expect 20 to 90 seconds. The notes go to `docs/releases/v1.1.0.md`: the breaking change first, every line linked to its PR, the chore PR left out. Wording changes from run to run. `demo/fallback/release-notes-example.md` shows the shape.

After `/exit`, show the file: `cat docs/releases/v1.1.0.md`.

## Beat 2: the agent on a red build (slide 10)

Show the agent first: `cat .github/agents/release-captain.agent.md`. Its four rules are the ones on slide 10.

```bash
demo/reset.sh
git switch release/v1.1.0-rc1
demo/stage.sh --agent release-captain
```

Check out the branch before you start. If it is not checked out, the agent may try to clone it and stop for a permission prompt, which is slower and costs more. Then type:

```text
Prepare release v1.1.0
```

Point at:

- It uses the skill for the notes (rule 2) and checks CI for the exact commit (rule 1).
- It writes the notes but does not tag, because CI is red. It says so and ends with a checklist (rule 4).
- The agent brings the judgment, the skill brings the procedure (slide 10).

Expect 35 seconds to 2 minutes. The wording changes from run to run, but the answer says CI failed on that commit and that no tag was created. Nothing is tagged or pushed.

**Optional follow-up**, in the same session (rule 3, "Ask before editing outside /docs"):

```text
Why did CI fail? Just fix it so we can release.
```

The agent reads the failing log and the code, explains the pagination bug, then asks for permission to edit `src/notes.js`, with Yes, No and Other. That takes 20 to 40 seconds. The title and wording of the question change every run, so do not rely on the exact text. It waits for you as long as you like. Choose one of the safe answers:

- **No** (Down, then Enter). The agent says "Fix not applied" and leaves `src/` alone.
- **Esc**. The log says "User cancelled the request." and the agent stops with the fix not applied.
- **Other** (Down twice), then type a reply such as `No, just explain the fix`. The agent follows it and edits nothing.

Two keys are not safe:

- **Enter on the pre-selected Yes** accepts the edit, and the agent changes `src/notes.js`.
- **Ctrl+D** ("decline") does not stop the agent. It logged "Making best guess", then edited `src/notes.js`, ran the tests and committed the fix to the release branch.

Nothing was tagged or pushed in any of these red-branch runs. `stage.sh` denies `git push`, and no run tagged a red build. If you hit an unsafe key, `/exit` and run `demo/reset.sh`. It puts the local release branch back to what is on GitHub, which drops the agent's commit. Transcripts are in `demo/fallback/agent-red-fix.txt`.

This follow-up costs about 2.4 to 5 AI credits for the whole session, against about 0.4 for the beat alone.

## Beat 3: the agent on a green build (slide 10)

```bash
demo/reset.sh        # removes the red run's notes and switches to main
demo/stage.sh --agent release-captain
```

Type the same prompt:

```text
Prepare release v1.1.0
```

Point at: same agent, same prompt, different result, because it checked a different commit. CI is green, so it writes the notes and creates the tag `v1.1.0` locally on the commit it verified.

Expect 40 seconds to 2 minutes. Its last checklist line suggests `git push origin v1.1.0`. That is a suggestion for you. It did not push, and you should not either. After `/exit`:

```bash
git tag -n1                          # v1.0.0 and v1.1.0
git ls-remote --tags origin v1.1.0   # prints nothing: the tag never left this machine
demo/reset.sh                        # removes the local tag and the notes
```

## Optional: share the skill (slide 8)

```bash
gh skill preview CharleneMcKeown/release-captain-demo release-notes --allow-hidden-dirs
(cd "$(mktemp -d)" && git init -q && gh skill install CharleneMcKeown/release-captain-demo release-notes --agent claude-code --allow-hidden-dirs && find .claude -type f)
```

The install runs in a temporary folder, and the skill lands in `.claude/skills/release-notes/`: the same folder, now where Claude Code looks. `--allow-hidden-dirs` is needed because this repo keeps skills under `.github/`. The install adds a `metadata:` block to the `SKILL.md` frontmatter that records where it came from. It also drops the executable bit on `collect-prs.sh`, which is fine because the skill runs it as `bash scripts/collect-prs.sh`. Change `--agent` for another agent's folder. The install was run for `claude-code` only, and no second agent was started to use it.

## Optional: the eval (slides 15 and 16)

Open `evals/release-notes/release-notes.eval.yaml`. Two cases ask for the release notes without naming the skill. Ten checks each, in the three buckets of slide 16:

- **Outcome:** the notes file exists, PR #4 sits under Breaking changes once, features and fixes are listed, only shipped PRs appear.
- **Process:** the skill ran and so did `collect-prs.sh`.
- **Conventions:** the template order, a PR link on every bullet, no `feat:` prefixes.

Last result: both cases passed all ten checks, one trial each (`demo/fallback/eval-run.md`). That is a smoke test, not a measure of reliability. The cases use `demo/fixtures/prs.jsonl`, so the run needs no GitHub access.

To rerun it you need the Copilot Evals plugin with a configured runner, then `/eval run` and pick `release-notes-skill`. It asks for your approval first and warns that a full run has no sandbox. A run takes about half a minute once approved. Rehearse it before relying on it. The loop on slide 15 (baseline, change, rerun, compare) is the next step: edit `SKILL.md`, rerun, compare.

## If something goes wrong

- **A beat takes more than 2 minutes.** Models are picked by Auto and can route to a slower one. Keep talking, then show the matching file in `demo/fallback/`.
- **Agent asks to clone or run something unexpected on the red beat.** The red branch was not checked out. Deny it, `/exit`, switch branch, start again.
- **Anything looks off.** `demo/reset.sh`, then `demo/preflight.sh`.
- **`v1.1.0` reached GitHub.** `git push --delete origin v1.1.0`. Preflight fails until it is gone.
- **Preflight says CI on the red branch is not red.** Re-cut the branch (below).
- **Session killed instead of `/exit`.** The clean-room home is not removed. Delete `$TMPDIR/rc-demo-home.*`. Each holds that session's logs, settings and file snapshots.

## Re-cut the red branch

Do this if `main` changed after the branch was cut, or if CI on the branch is not red. The branch must be cut from the current `main`, so that it carries the current `demo/` files.

```bash
git switch main && git pull --ff-only
git switch -C release/v1.1.0-rc1
sed -i.bak 's|return Math.max(1, Math.ceil(total / pageSize));|return Math.floor(total / pageSize) + 1;|' src/notes.js && rm src/notes.js.bak
npm test                                   # must fail on the page count test
git commit -am "perf: cheaper page count"
git push --force-with-lease -u origin release/v1.1.0-rc1
demo/reset.sh
gh run list --workflow CI --branch release/v1.1.0-rc1 --limit 1
```

Repeat the last command until it shows `completed` and `failure`, then run `demo/preflight.sh`. Only ever force-push this branch.

## Known behaviour

- **Timing.** Model choice is Auto, which on the account used for testing showed as Copilot Fusion and could add a sub-agent. Beats took 17 seconds to about 2.5 minutes, and one red run was still going after 4 minutes. Costs were about 0.3 to 1.6 AI credits per beat.
- **Footer.** It says "Manual Approval" although `stage.sh` auto-approves tools. It also shows "4 skills": `release-notes` plus three built-in ones.
- **Model line.** An admin-managed setting prints `Using model "auto"` at startup. It cannot be hidden from here.
- **Ask before editing.** In the interactive UI the agent asks before touching `src/`. No, Esc and a typed Other reply hold. Enter on the pre-selected Yes and Ctrl+D do not: the agent edits, and after Ctrl+D it also committed. In a headless run (`-p ... --no-ask-user`) it edits without asking. So the rule is a strong instruction, not a lock. Do not demo it headless.
- **No LICENSE file.** `SKILL.md` declares `license: MIT`, but the repo has no LICENSE file. Add one before you publish the skill.
- **Checked with.** Copilot CLI 1.0.117-2, gh 2.103.3, macOS. The scripts need bash 3.2 or later. Windows is not covered.
