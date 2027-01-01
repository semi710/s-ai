# Agent workflows

## Example: fix a retry that sends a notification twice

A developer starts a session with a bug report: a timeout causes a second
notification even though the first send succeeded. The goal is to reproduce
the duplicate, fix it and leave enough evidence for someone else to review.

**The trigger is the developer's request.** s-ai supplies the configuration.
It does not listen for issues, start background jobs or merge changes.

### 1. Plan before editing

With the default `core` plugin, ask the agent to use `task-spec`:

```text
Use task-spec to trace the timeout and retry paths. Identify the smallest
test that reproduces a duplicate send. Do not change code yet.
```

Check the proposed boundary. A retry after a successful send and a retry
after a failed send need different tests.

### 2. Split independent work

One session can trace how the sender records success while another writes
the regression test. Agree on the observable behavior first. If both tasks
need to edit the same interface, finish that change before splitting the work.

```nix
s-ai.plugins.workmux.enable = true;
```

This adds the workmux binary and workflow skills. Use separate Git worktrees
and tmux sessions for concurrent edits. Worktrees isolate files, not network
access, credentials or shared databases. Review each diff before integrating.

### 3. Choose who implements and reviews

For a **single oh-my-pi session**, you can also assign model roles. This is
independent of workmux. The example uses the provider from
[Installation](installation.md#configure-home-manager).

```nix
s-ai.agents.omp = {
  prewalk = true;
  smolModel = "example/model-fast";
  advisor = true;
  advisorModel = "example/model-large";
};
```

The default model plans. With prewalk, the first edit hands implementation
to the `smol` role. The handoff is one-way. Set `prewalk = false` when the
planning model should also implement the change. The advisor can give a
second opinion on stop. Both model roles default to `null`; enabling the
toggles alone does not assign models.

### 4. Verify and hand off

Run the regression test before and after the fix, then run the suite on the
integrated branch. Record what failed, what passed and what remains untested.
For example, a handoff might read:

```text
Before: the timeout test observed two sends.
After: one send. The failed-send case still retries.
Not verified: behavior against the live notification provider.
Next: review the retry policy before deployment.
```

With the [shared vault](vault.md) enabled, use `/journal` in OpenCode to
record the result. Keep project-specific tests and release gates in the
repository so reviewers can check them independently.
