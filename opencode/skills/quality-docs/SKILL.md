---
name: quality-docs
description: Use when reviewing a project doc (architecture note, implementation note, runbook, decision record, lesson file, README section) or writing one. Checks the doc carries the content its type needs, follows the project format, and reads in human voice. Reports findings as file:line plus a replacement sentence. Skip for changelogs, generated API dumps, and inline comments.
---

# Quality Docs

A doc is good when a reader who does not know the system can act on it without asking. This skill audits that, and supplies the same rules at write time.

- Sentence and word rules: `references/wording.md`.
- Content rubric by doc type: `references/rubric-architecture.md`, `references/rubric-implementation.md`, `references/rubric-runbook.md`, `references/rubric-decision.md`, `references/rubric-lesson.md`, `references/rubric-roadmap.md`.
- Worked report: `references/example-report.md`.

## Two modes

| Mode | Trigger | Output |
|---|---|---|
| Review | "kiểm doc này", "review docs", a doc handed over for feedback | Report only. Edit nothing unless asked. |
| Write | "viết doc", "cập nhật doc" | The doc, checked against the same rubrics before you stop. |

Never mix them in one turn. Reporting and editing together hides which sentence you judged wrong.

## The loop

1. Read `docs/index.md` and the project `AGENTS.md`. A project format wins where it is stricter than these rubrics. With no project format, the rubric is the floor.
2. Read the whole doc. Never audit from a sample.
3. Classify by section, not by file. A runbook with an architecture preamble gets two rubrics. Unsure: default to `rubric-implementation`, the loosest.
4. Format check, cheap and first: status in frontmatter, one paragraph of purpose within the first ten lines, scope in and out, an entry in the docs index, links resolve, no second copy of a table another file owns, and a scan for paragraphs over 200 characters holding three or more independent relations. Report each such paragraph as `nên sửa` with a bulleted replacement.
5. Content check against the rubric of each section. A missing item is a finding only when the doc type requires it. Do not invent requirements for a doc that never claimed that type.
6. Wording check. Every vague sentence needs a replacement, not a complaint.
7. Verify each finding by quoting the line. Cannot quote it, drop it.

## Format

The floor for a project doc that lives as a file, unless the project `AGENTS.md` says otherwise.

- One index at `docs/index.md`, listing every docs file and what it answers. Adding, renaming, or deleting a file updates the index in the same turn.
- The index is a map, not a rule. It does not restate what a file's content says.
- No second copy of the index table in `AGENTS.md`. The rule about keeping it current goes there; the table does not.

## Report format

Open with the count: "không có lỗi chặn" or "1 lỗi chặn, 3 nên sửa". The reader must not have to infer that.

| Mức | Dòng | Vấn đề | Sửa thành |
|---|---|---|---|
| `chặn` | `docs/queue.md:31` | "hệ thống sẽ retry": không nêu ai retry, mấy lần | "`PaymentWorker` retry 3 lần, backoff 2s, 4s, 8s" |
| `nên sửa` | `docs/queue.md:14` | thiếu mục "Biên và lỗi" | payload sai bị trả gì, log ở đâu |
| `nhỏ` | `docs/queue.md:8` | "nhằm mục đích" | "để" |

Severity:

- `chặn`: following the doc produces a wrong action, or no action at all. Missing command, missing condition, a claim the code contradicts.
- `nên sửa`: a required rubric section is missing, or a vague sentence blocks verification.
- `nhỏ`: filler, tone drift, formatting.

Present at most 12 findings in full. Beyond that, list `path:line` one per line. An unbounded report gets ignored.

## What this skill cannot check

- Truth. It checks that the doc names the command producing a number, not that the number is right. A wrong doc can be perfectly clear and pass.
- Runtime. Whether the doc describes today or a plan is text evidence only. Doubt: open the code, or mark the finding "chưa xác minh".
- A format that does not exist. No `docs/index.md`, no project convention: say so. Do not invent a standard and grade against it.

## Boundaries

- `spec-first` owns the process: spec structure, acceptance criteria, the approval loop. This skill owns the prose, including the prose inside a spec. `spec-first` points here for wording and format.
- `roadmap` owns milestone order, the MVP, `MS-n` IDs, and exit gates in `docs/roadmap.md`. This skill owns the prose through `references/rubric-roadmap.md`. Feature detail still belongs to `spec-first`.
- `claudish` handles English LLM-speak. `references/wording.md` handles sentence structure and Vietnamese vagueness.
- One rule, one home. A duplicate found in two files: fix the older copy, do not add a third.

## Rules

- Review mode edits nothing unless asked.
- Every finding carries a replacement sentence or one concrete action. Without it, the finding is an opinion; drop it.
- Docs in Vietnamese. Function names, tables, routes, and commands keep their English form.
- No scores. A score cannot tell anyone which line to fix.
- Resolved content is canonical. State the agreed behavior without "decided" or "resolved" markers and without history prose. Remove an answered item from an open-question list in the same change that writes the canonical statement and links its decision record.
- Keep three statuses apart. Decision status lives in the decision record. Implementation status and verification evidence live in the doc header or frontmatter: code state, environment, flag or migration, and the verification command with result, environment, and date. Narrative prose states behavior; it carries none of the three.
