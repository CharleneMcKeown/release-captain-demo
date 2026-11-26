Eval fallback: last run of evals/release-notes/release-notes.eval.yaml

Both cases passed all ten checks. One trial per case, so read it as a smoke test.

Engine: Vally 0.21.0, copilot-sdk executor, model claude-sonnet-5.5 (runner default).
The cases give the agent the merged PRs from demo/fixtures/prs.jsonl, so no network is needed.

| Case | Checks | Time | Tokens | Tool calls |
|---|---|---|---|---|
| changelog-from-merged-prs | 10/10 | 16.0 s | 137,891 | 5 (bash 2, create 2, skill 1) |
| release-summary-from-merged-prs | 10/10 | 12.1 s | 114,582 | 5 (bash 2, create 2, skill 1) |

The ten checks per case, in the three buckets from slide 16:

| Bucket | Check | What it looks for |
|---|---|---|
| Outcome | notes-file-exists | docs/releases/v1.1.0.md was written |
| Outcome | breaking-pr-under-breaking-once | PR #4 is under Breaking changes, once |
| Outcome | features-listed | PRs #1 and #3 are under Features |
| Outcome | fixes-listed | PRs #2 and #5 are under Fixes |
| Outcome | only-shipped-prs | Links only to PRs #1 to #5, and no mention of EditorConfig (the chore, #6) |
| Process | skill-invoked | The release-notes skill was used |
| Process | ran-collect-script | A shell command containing collect-prs.sh was issued |
| Conventions | template-followed | The title, then Breaking changes, Features and Fixes, in that order |
| Conventions | every-bullet-linked | Every bullet links its PR |
| Conventions | no-title-prefixes | No feat:, fix: or similar prefixes on a bullet |

Not checked: wording quality, the one-sentence intro, the 100 character limit and
"start with a verb". Those need an LLM judge, which this eval does not use. The script
check shows the command was issued, not that it succeeded.
