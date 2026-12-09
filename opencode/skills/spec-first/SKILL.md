---
name: spec-first
description: Use when a change alters behavior: a new feature, a rewritten flow, a changed API or data contract, or a new business rule. Turns a discussion into a written spec the human approves before any code exists, and keeps code mapped to numbered acceptance criteria. Skip for typos, formatting, refactors with no behavior change, dependency bumps, and docs-only edits.
---

# Spec-first

The spec is the review surface. The human cannot audit code line by line; they can audit a table. Everything here exists to keep that table small and true.

- Skeleton to copy: `templates/feature-spec.md`. Copy the file, never retype it from memory.
- Worked examples: `references/example-spec.md` and `references/anti-patterns.md`.

## When this applies

- A new feature, a new or rewritten flow, a changed API or data contract, a new or changed business rule.
- Not this: typo, formatting, refactor with no behavior change, dependency bump, docs-only edit. Those must still preserve meaning.
- Unsure: ask one question with options.

## Three kinds of ID

| ID | Scope | Lives in | Example |
|---|---|---|---|
| `BR-n` | the whole product | `docs/rules.md` | `BR-4: Email là duy nhất trên toàn hệ thống` |
| `AC-n` | one feature | the acceptance table of the feature spec | `AC-2: Lọc theo cấp độ trả về đúng số kết quả` |
| `UC-n` | one flow | the feature spec, only when the feature has more than one flow | `UC-3: Người chưa đăng nhập mở link chia sẻ` |

A business rule never lives inside a feature spec. It holds across features, so it gets one home in `docs/rules.md` and features cite it as `(BR-4)`. A rule buried in one screen's spec gets violated by the second screen, and nobody notices.

IDs are stable. Never renumber. Remove a rule only when nothing cites it, and say which commits cited it.

## The acceptance table

| ID | Điều kiện | Cách kiểm |
|---|---|---|
| `AC-1` | Đăng ký với email đã tồn tại trả 409 | `AuthTest#duplicateEmail` |

- Điều kiện is a constraint in the present tense, checkable by someone who does not know the code.
- Cách kiểm is a test name, a command, or an exact manual step with input. Cannot fill it means the criterion does not exist yet. Say so; do not write a vague line.
- No checkboxes in docs. The checklist belongs in the PR or the issue.

## The loop

1. Discuss. Write nothing.
2. List your assumptions, numbered. Ask the human to correct them.
3. Present an outline: the sections, the point of each, and what you deliberately leave out. Wait for approval.
4. Write. Stop at the end of the turn. Approval and the next step happen in the following turn; never roll into code in the same turn.
5. Implement 1:1 with the spec. No feature, flow, or behavior the spec does not state. A gap or a contradiction: stop, ask, fix the spec first.
6. Converge: run `/verify` in a fresh session. It maps the diff to AC IDs and names every change nothing asked for.
7. Record: the commit subject cites the AC IDs it satisfies. `git log --grep 'AC-12'` is then the implementation record. No separate changelog file.

## What a spec must contain

- One paragraph: what this is and why it exists, for whom.
- Scope: what is inside, and explicitly what is outside. The outside list is what stops scope creep. An empty one means the feature is unbounded.
- The acceptance table.
- Open questions, written down so they do not get decided silently during implementation.
- Status in frontmatter: `draft` / `approved` / `implemented`.

## Writing the spec

Structure, IDs, and the approval loop are this skill's job. Wording is not.

Load skill `quality-docs` before writing prose. It owns the seven sentence rules, the docs index rule, and the rubric for each doc type. Do not copy its rules here.

Mechanical edits (spelling, formatting) only have to preserve meaning; content edits go through those rules.

## Honest limits

- A spec the human approved without reading is worse than no spec: it launders the agent's decisions as the human's. Keep the acceptance table to one screen; if it does not fit, split the feature.
- `/verify` proves evidence exists, not that the behavior is correct.
- If the same agent writes both the spec and its tests, a wrong interpretation passes both. The cheapest defence is the human editing the Cách kiểm column before approving.

## Rules

- Never write a rule, a flow, or a number the human has not agreed to.
- Mechanical edits (typo, format) skip this process and must preserve meaning.
- Do not repeat what `AGENTS.md` already says. One rule, one home.
- Vietnamese for docs and discussion; English for code identifiers and commit subjects.
