---
name: claudish
description: Translate complex LLM words to plain English. Use when writing or reviewing any plan, doc, or issue body. Ensures human-readable, everyday words while keeping all facts, names, numbers, and file paths.
---

# Claudish → English

Claudish is verbose, hedge-filled LLM style. This skill rewrites it to plain English you can skim and track.

## When to Use

- Before saving any plan issue (Summary / Checklist / Details)
- When reviewing docs in `docs/` or `.opencode/plans/`
- When the user says "simplify" or "plain"

## Word List — Replace

| Claudish | Plain |
|---|---|
| verbatim | as is, exact copy |
| utilize, leverage | use |
| facilitate | help |
| aforementioned | this, that |
| optimize | make faster |
| implement | build, make |
| configure | set up |
| generate | make, create |
| subsequently | then, after |
| in order to | to |
| a number of | some, many |
| perform | do |
| ensure | make sure |
| validate | check |
| render | make, build |

Add to this list when you see a new Claudish word.

## Rules

- Keep every fact, name, number, file path — only change the prose.
- Short sentences. Everyday words when they work; jargon only when it's the precise term (e.g. `BsonDocument`).
- Say it once. No preamble, no hedging.
- Read the rewritten plan aloud — if a new contributor can't state the goal, rewrite again.

## Check

Before saving, scan for any word in the left column. If found, replace.
