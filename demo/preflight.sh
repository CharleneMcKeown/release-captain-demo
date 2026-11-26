#!/usr/bin/env bash
# Check that everything the demo needs is in place. Read-only: it changes
# nothing in the repo and nothing on GitHub.
#
# Usage: demo/preflight.sh
# Exit status is 1 if any check fails. Warnings never fail the run.
set -u

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here/.." || exit 1

fails=0
warns=0
ok() { printf '  ok    %s\n' "$1"; }
warn() { printf '  warn  %s\n        fix: %s\n' "$1" "$2"; warns=$((warns + 1)); }
fail() { printf '  FAIL  %s\n        fix: %s\n' "$1" "$2"; fails=$((fails + 1)); }

red=release/v1.1.0-rc1

echo "Tools"
if command -v git >/dev/null 2>&1; then ok "git $(git --version | awk '{print $3}')"; else fail "git not found" "install git"; fi
if command -v gh >/dev/null 2>&1; then
  if gh auth token >/dev/null 2>&1; then ok "gh is signed in to github.com"; else fail "gh is not signed in to github.com" "gh auth login"; fi
else
  fail "gh not found" "brew install gh"
fi
if command -v copilot >/dev/null 2>&1; then ok "copilot: $(copilot --version 2>/dev/null | head -n 1)"; else fail "copilot not found" "install GitHub Copilot CLI"; fi
if command -v node >/dev/null 2>&1; then ok "node $(node --version)"; else warn "node not found, the agent cannot run npm test" "brew install node"; fi

echo "Repo"
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
case "$branch" in
  main) ok "on main: ready for the skill beat and the green agent beat" ;;
  "$red") ok "on $red: ready for the red agent beat" ;;
  *) warn "on '$branch'" "git switch main" ;;
esac
if [ -z "$(git status --porcelain)" ]; then ok "working tree is clean"; else fail "working tree has changes" "demo/reset.sh"; fi
if git rev-parse -q --verify refs/tags/v1.0.0 >/dev/null; then ok "tag v1.0.0 exists"; else fail "tag v1.0.0 is missing" "git fetch --tags origin"; fi
if git rev-parse -q --verify refs/tags/v1.1.0 >/dev/null; then fail "local tag v1.1.0 exists" "demo/reset.sh"; else ok "no local tag v1.1.0"; fi
if git rev-parse -q --verify "refs/heads/$red" >/dev/null; then ok "local branch $red exists"; else fail "local branch $red is missing" "demo/reset.sh"; fi

git ls-remote --exit-code --tags origin v1.1.0 >/dev/null 2>&1
case $? in
  0) fail "origin already has a v1.1.0 tag" "git push --delete origin v1.1.0" ;;
  2) ok "origin has no v1.1.0 tag" ;;
  *) warn "could not reach origin to check for a v1.1.0 tag" "check your network" ;;
esac

for b in main "$red"; do
  remote_sha="$(git ls-remote origin "refs/heads/$b" 2>/dev/null | cut -f1)"
  [ -n "$remote_sha" ] || continue
  if [ "$(git rev-parse -q --verify "refs/heads/$b" 2>/dev/null)" = "$remote_sha" ]; then
    ok "local $b matches origin"
  else
    warn "local $b differs from origin" "demo/reset.sh"
  fi
done

echo "CI"
ci_state() {
  gh run list --workflow CI --branch "$1" --limit 1 --json status,conclusion \
    --jq '.[0] | select(. != null) | "\(.status):\(.conclusion)"' 2>/dev/null
}
state="$(ci_state main)"
case "$state" in
  completed:success) ok "CI on main is green" ;;
  completed:*) fail "CI on main finished as '${state#completed:}'" "fix main before the demo" ;;
  "") warn "no CI run found for main" "gh run list --workflow CI" ;;
  *) warn "CI on main is still running" "wait for it to finish" ;;
esac
state="$(ci_state "$red")"
case "$state" in
  completed:failure) ok "CI on $red is red, as the red beat expects" ;;
  completed:*) fail "CI on $red finished as '${state#completed:}', the red beat needs a failure" "re-cut the branch, see DEMO.md" ;;
  "") warn "no CI run found for $red" "gh run list --workflow CI --branch $red" ;;
  *) warn "CI on $red is still running" "wait for it to finish" ;;
esac

echo "Skill"
count="$(bash .github/skills/release-notes/scripts/collect-prs.sh v1.0.0 2>/dev/null | wc -l | tr -d ' ')"
if [ "$count" = "6" ]; then
  ok "collect-prs.sh returns 6 merged PRs since v1.0.0"
else
  warn "collect-prs.sh returned $count PRs, expected 6" "work offline: export COLLECT_PRS_FIXTURE=demo/fixtures/prs.jsonl"
fi
listing="$("$here/stage.sh" skill list 2>&1)"
if printf '%s\n' "$listing" | grep -q '^  release-notes - '; then
  ok "clean room lists the release-notes skill"
else
  fail "clean room does not list the release-notes skill" "run demo/stage.sh skill list and read the output"
fi
extra="$(printf '%s\n' "$listing" | grep -E '^[A-Za-z][A-Za-z ]*:$' | grep -v -E '^(Project|Builtin) skills:$')"
if [ -z "$extra" ]; then
  ok "no personal or plugin skills in the clean room"
else
  fail "clean room shows extra skill groups: $(printf '%s' "$extra" | tr '\n' ' ')" "check COPILOT_HOME handling in demo/stage.sh"
fi

echo
if [ "$fails" -eq 0 ]; then
  echo "Ready. $warns warning(s). Start with: demo/stage.sh"
  exit 0
fi
echo "$fails check(s) failed, $warns warning(s)."
exit 1
