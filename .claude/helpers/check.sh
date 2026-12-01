#!/usr/bin/env bash
# Static checks only; never touches boot state. Run from anywhere.
set -u
cd "$(dirname "$0")/../.."
rc=0
for f in $(git ls-files -co --exclude-standard 'linux/*.sh' '.claude/helpers/*.sh' '.githooks/*' '.plans/*.sh' 2>/dev/null); do
  bash -n "$f" || { echo "FAIL bash -n $f"; rc=1; }
done
command -v shellcheck >/dev/null && git ls-files -co --exclude-standard 'linux/*.sh' | xargs -r shellcheck || echo "skip shellcheck (not installed)"
if command -v pwsh >/dev/null; then
  for f in $(git ls-files -co --exclude-standard 'windows/*.ps1'); do
    pwsh -NoProfile -Command "\$e=\$null;[void][System.Management.Automation.Language.Parser]::ParseFile('$f',[ref]\$null,[ref]\$e);if(\$e){\$e;exit 1}" || { echo "FAIL parse $f"; rc=1; }
  done
else echo "skip pwsh parse (not installed)"; fi
grep -rIliE 'co-authored-by|generated with claude' --exclude-dir=.git --exclude=check.sh --exclude=no-attribution.sh --exclude=commit-msg --exclude=CLAUDE.md --exclude=AGENTS.md --exclude=SKILL.md . && { echo "FAIL attribution text found"; rc=1; }
[ $rc -eq 0 ] && echo "check: OK"
exit $rc
