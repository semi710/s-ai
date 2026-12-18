# Plan: <title>

| | |
|---|---|
| **Status** | draft / approved / in progress / done |
| **Base branch** | `main` (clean: yes/no) |
| **Feature branch** | `<type>/<slug>` |
| **Worktree** | `workmux` / plain checkout |
| **Owner** | <name> |
| **Input** | <prompt summary or file path> |

## Goal

One sentence, in the requester's terms.

## Non-goals

- ...

## Constraints

- must: ...
- must not: ...
- limits: offline/cache, platforms, hosts, secrets ...

## Definition of done

- [ ] observable, checkable statement
- [ ] ...

## Recon findings

- how the area works today (files, entry points)
- conventions that apply (AGENTS.md, docs, tests)
- doc-vs-code drift discovered
- existing plan/branch overlap

## Approaches

### A. <name>
- how it works, tradeoffs

### B. <name>
- how it works, tradeoffs

**Recommended:** <A|B> - why. Smallest change that makes the cause impossible.

## Open questions

| question | resolved by |
|---|---|
| ... | spike / read source / ask |

## Tasks

Each task is independently verifiable; note its commit boundary.

### Task 1 - <name> (`<type>: <summary>`)
- [ ] changes: files/areas
- [ ] verify: command or check
- [ ] DoD covered: ...

### Task 2 - <name> (`<type>: <summary>`)
- [ ] ...

### Task N - tests
- [ ] unit: ...
- [ ] integration/e2e: ...

### Task N+1 - security pass
- [ ] walk `assets/SECURITY_CHECKLIST.md`, note each item pass/n-a

### Task N+2 - docs
- [ ] docs page(s) updated in the same commit as the behavior change
- [ ] memory files updated (decisions/context) if architectural

### Task N+3 - cleanup + PR
- [ ] leftovers removed, FIXMEs re-checked
- [ ] PR opened: title from Goal, body links this plan
