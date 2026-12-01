---
name: rbs-workflow
description: Branch-per-plan workflow for reboot-scripting-sequence: create .plans/<branch>/ (plan + blast radius), delegate analysis to rbs-analyst (Haiku 5.5, medium) and implementation to rbs-executor (Haiku 5.5, low), then verify, commit and open a PR from the main session with no AI attribution. Use when starting, executing, or finishing a branch or feature in this repo.
when_to_use: User starts a new feature/fix, asks to run/execute a plan, or asks to commit/push/PR.
---

# rbs-workflow

Subagents are only `rbs-analyst` (medium) and `rbs-executor` (low), both `claude-haiku-5-5`. No `general-purpose`/`Explore`, no Sonnet/Opus subagents. The main session plans, judges, verifies, and ships.

## Steps
1. **Branch + plan folder.** `git switch -c feat/<name>` from `main`, then `.plans/new.sh feat/<name>` (creates `.plans/feat-<name>/plan.md` and `blast-radius.md` from `_template/`). Add a row to `.plans/master.md` (status `draft`).
2. **Analyse** (only if the change is not obvious): spawn `rbs-analyst` with the goal and the plan path; it drafts `plan.md` + `blast-radius.md` and marks unconfirmed claims `(?)`.
3. **Gate 1, main session:** read both files, resolve every `(?)`, fix scope. Set status `ready`. If the change touches NVRAM/GRUB/BCD, confirm with the user how it will be tested.
4. **Execute:** spawn `rbs-executor` with the plan path only (do not paste code or rules). One executor at a time.
5. **Verify, main session (never delegated):**
   - `.claude/helpers/check.sh` yourself; do not trust the executor's report.
   - `git status` + `git diff --stat` against `blast-radius.md`: any file outside it is either added to the blast radius (with a reason) or reverted.
   - Read the real diff; run `ponytail:ponytail-review` on it; send findings back to the executor via `SendMessage`, or fix 1-2 lines inline.
   - Update `blast-radius.md` to what actually happened; update `docs/verification.md` for any claim tested.
6. **Ship, only with the user's go in this conversation:** commit (imperative, no attribution), push, `gh pr create`. Title and body are plain text written as the user: no `Co-Authored-By`, "Generated with", claude.ai links. The `no-attribution.sh` hook and `.githooks/commit-msg` will reject them; never bypass with `--no-verify`.
7. **After merge:** set the row in `.plans/master.md` to `merged` (PR number, date). The folder stays as history.

## Never
- Let a subagent commit/push, decide scope, or run boot-changing commands (`efibootmgr -n/-o`, `grub-reboot`, `bcdedit /set`, `reboot`).
- Run two subagents at once on the same files.
- Mark a docs/verification.md claim `ok` without having seen it work on a real machine.
