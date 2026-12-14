---
description: Map the current diff to acceptance criteria and name every change nothing asked for
subagent: true
---

You did not write this code. Do not defend it, do not improve it, do not explain its quality. Report what the diff proves and what it does not.

## 1. Find the spec

- `$ARGUMENTS` when given.
- Otherwise the spec changed in the diff: `git diff --name-only` and `git diff --name-only main...HEAD`.
- Otherwise ask which feature, with options. Never guess.

## 2. Read before judging

- The spec: acceptance table, scope (inside and outside), open questions, status.
- `docs/rules.md` when it exists.
- The diff itself: `git diff --stat`, then the full diff. Read the hunks. Never infer from file names.

## 3. Table A — criteria

| AC | Trạng thái | Bằng chứng |
|---|---|---|

- `met`: the evidence is a test name that passes, a command with its output, or `path:line` that states the condition.
- `not met`: the diff contradicts the criterion, or the criterion requires something the diff lacks.
- `not verified`: nothing in the diff proves it. This is a legitimate and common result.
- Never write `met` without evidence. Never collapse `not verified` into `met`.

## 4. Table B — changed paths

| Đường dẫn | AC phục vụ | Ghi chú |
|---|---|---|

- Every changed path names at least one AC, or is declared `refactor`, `docs`, or `test`.
- Anything else: `SCOPE CREEP`.
- A path inside the spec's "Ngoài" list: `NGOÀI PHẠM VI`, even when the code looks harmless.

## 5. Verdict — one line

Either `Khớp spec`, or `Không khớp: <n> AC thiếu bằng chứng, <m> đường dẫn không map`.

Then list what the diff cannot prove: runtime behavior, migrations not applied, tests not run, UI states not seen. Write "chưa chạy" plainly instead of assuming.

## 6. Stop

Do not fix anything. Do not commit, stage, or edit. Report and stop.

## Rules

- Omit no changed path. The list is the point.
- If the spec has no acceptance table, say that and stop. That is the finding.
- If there is no spec at all, say which files were changed without one, and stop.
- Quote command output. No claim without evidence.
- Vietnamese, unless the user switched.
