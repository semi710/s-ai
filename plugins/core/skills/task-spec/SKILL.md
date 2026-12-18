---
name: task-spec
description: Turns a prompt, ticket, or file to read into a complete implementation plan - requirements, codebase recon, approach options, ordered build tasks, test plan, security checklist, docs updates, and the git workflow (base branch, feature branch, worktree, atomic commits, PR). Use when the user gives you a task, feature request, or file and wants to know everything that needs doing before any code is written.
type: skill
---

# Task Spec

Turn an input (prompt text, ticket paste, or a file path to read) into a
task specification complete enough that anyone could execute it. Plan first,
code later - do not write implementation code in this skill.

## Inputs

- A prompt or description of the work, and/or
- One or more files to read (the spec, the issue, the offending config).

If the request is ambiguous in a way that changes the plan (scope, target
host, breaking vs additive), ask before planning. One question, not ten.

## Phase 0 - recon (before any plan text)

1. Search the codebase for how this area works today: entry points, existing
   utilities, call sites. Prefer reusing what exists over proposing new code.
2. Read the repo's conventions: AGENTS.md, README, docs/, justfile - naming,
   error handling, test patterns, commit style.
3. Note what the docs claim vs what the code does. Any drift is a finding.
4. Check for an existing plan or branch touching the same area.

Write findings down; a plan without recon is a guess.

## Phase 1 - the spec block

- **Goal** - one sentence, in the user's terms.
- **Non-goals** - what this explicitly does not do (scope guard).
- **Constraints** - must/must-not: platforms, hosts, secrets handling,
  offline/cache limits, backwards compatibility, performance budgets.
- **Definition of done** - observable, checkable statements, not vibes.

## Phase 2 - approach

- 2-3 viable approaches with tradeoffs, when they exist.
- Recommend one with justification. Prefer the smallest change that makes
  the cause impossible over patching symptoms.
- Call out unknowns and how you'd resolve each (spike, read source, ask).

## Phase 3 - task breakdown

Ordered, independently testable tasks. Each task states: what changes,
which files/areas, how it's verified, and its commit boundary. Order:

1. Prereqs (data, secrets, config surface, renames)
2. Build the change (one task per coherent unit)
3. Tests - unit, then integration/e2e where the repo supports them
4. Security pass (use `assets/SECURITY_CHECKLIST.md`)
5. Docs - same commit as the behavior change they describe; memory files
   (decisions/context) for anything architectural
6. Cleanup - leftovers, FIXME re-checks, changelog if the repo keeps one

Keep the plan's checkboxes granular enough that each can be marked done
independently.

## Phase 4 - git workflow

- Base branch: name it, and state whether it's clean (`git status`).
- Feature branch: `<type>/<slug>` matching the repo's conventions.
- Isolated work: worktree via `workmux` when the work touches running
  services or needs a parallel agent; say whether you're using it.
- Commits: atomic, imperative, repo's `<type>: ...` style - plan the split
  now, not at the end. Never plan a commit that mixes unrelated changes.
- PR: title from the spec goal, body linking the plan file; note required
  reviewers/checks if the repo has them.

## Phase 5 - output

1. Write the plan to `docs/plans/<slug>.md` (create the dir if missing) using
   `assets/PLAN_TEMPLATE.md` as the skeleton.
2. Post the same plan as a live task list (todo checkboxes) in session.
3. State explicitly: waiting for approval before implementing.

## Rules

- No implementation before the plan is approved.
- Every task in the breakdown maps to a definition-of-done statement, and
  vice versa. If a DoD item has no task, the plan is incomplete.
- Security and docs are phases, never "later".
- If recon contradicts the request (the feature exists, the bug is elsewhere),
  say so plainly instead of planning the wrong work.
