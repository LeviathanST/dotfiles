---
description: Make a directory agent-ready: audit or create AGENTS.md, set up git, host, and CI
---

Make `$ARGUMENTS` agent-ready. Empty argument means the current directory.

Report between steps that write. Ask one question with options when a fact is missing; never guess.

## 1. Establish facts — read-only

Run these first and quote the output in your reply:

- `git -C . rev-parse --show-toplevel 2>/dev/null || echo "not a git repo"`
- `ls -A`
- Which build files exist: `package.json`, `pom.xml`, `Cargo.toml`, `build.gradle`, `pyproject.toml`, `go.mod`, `Makefile`, `justfile`.
- Which config exists: `AGENTS.md`, `.github/workflows/`, `.forgejo/workflows/`, `Dockerfile`, `docker-compose.yml`, `compose.yml`.
- `git remote -v` when it is a repo.

## 2. Pick the case

- **New**: no git repo, no `AGENTS.md`.
- **Existing repo, no `AGENTS.md`**: git is set up, rules are missing.
- **`AGENTS.md` exists**: audit it. Never rewrite it wholesale.

Say which case you detected before touching anything.

## 3. AGENTS.md

Four sections, in this order, nothing else:

1. **Stack** — language, framework, versions that matter, package manager. Read them from the build file, do not guess.
2. **Layout** — the directories a task touches, one line each. Skip generated and vendored paths.
3. **Commands** — build, test, lint, run, plus how to run a single test. Use the wrapper the repo actually has (`./mvnw`, not `mvn`).
4. **Traps** — things that break and cannot be inferred from code: generated directories, required env vars, ordering constraints, a test command that skips context.

Every line must pass this test: **would a competent agent get this wrong after reading the code?** If not, delete the line. A line that names no path, command, or observable event is deleted.

Report the lines that fail the test instead of writing them. Report what you could not determine: no test command, no lint, unclear entry point.

**Case audit:** produce a table with three columns — keep, delete, move to skill or docs — with a one-line reason each. Wait for approval before editing. Default to deleting: summary of a skill, restatement of a global rule, prose about how to work, and line-count padding all go.

## 4. Git — only when there is no repo

- `git rev-parse --show-toplevel` returning a directory other than `.` means you are inside another repo. Stop and say so. Do not create a nested repo.
- `git init -b main`.
- Write `.gitignore` for the detected stack: Node/Vite, Java/Maven, Rust. Nothing speculative.
- Ask which host before writing CI: GitHub → `.github/workflows/ci.yml`, Forgejo or Codeberg → `.forgejo/workflows/ci.yml`. Write one, never both.
- Branch protection needs admin or a token. Print the command; do not run it.

Never commit, never push, never create a remote, never set `git config --global`.

## 5. Report

- Files created or changed.
- What was skipped and why.
- Lines that failed the test.
- What could not be determined.
- The one decision the human still owes you.
