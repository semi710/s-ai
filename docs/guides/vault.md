# Shared memory

The vault gives agents a common set of Markdown notes. Use it for decisions,
queued tasks and handoffs that should survive a new session. It does not
copy conversations or share an agent's internal database.

## Enable the vault

```nix
s-ai.vault.enable = true;
```

Create the directory on each participating machine, or let your existing
sync service create it. The default path is `~/.notes/opencode`:

```bash
mkdir -p ~/.notes/opencode/{tasks,work}
touch ~/.notes/opencode/{memory,tasks}.md
```

After Home Manager activation, the shared prompts ask agents to skip vault
work when the directory is absent. To use another location, set
`s-ai.vault.path` and create the matching directory. Choose a trusted path
without spaces or shell metacharacters because commands interpolate it into shell snippets.

## What a session reads and writes

| File | Purpose |
| --- | --- |
| `memory.md` | Durable facts, conventions and corrections |
| `tasks.md` | Global inbox for work that arrives mid-session |
| `tasks/<project>.md` | A project's queue, with completed entries checked off |
| `work/YYYY-MM-DD-<slug>.md` | Problem, root cause, change and verification |

At the start of work, the prompts ask the agent to read memory and open
tasks. Before a substantial change, the agent should search earlier journals.
At the end, it should update tasks and record verified results. These are
instructions, not enforced hooks. Check the files before relying on a handoff.

## Try a handoff

With OpenCode enabled, s-ai also installs these commands:

| Command | Effect |
| --- | --- |
| `/queue Add a timeout regression test` | Queue work without interrupting the current task. Use the project queue if it exists, otherwise the global inbox. |
| `/tasks` | Show the current project's queue. The project name comes from the Git remote or directory name. |
| `/tasks-global` | Read the first 200 lines of each queue and summarize open work. |
| `/memory Run integration tests against a disposable database` | Save a short convention. |
| `/journal` | Ask for a journal entry about the current change and its verification. |

Run `/queue`, then `/tasks-global`. Confirm the entry in Markdown. Open
another enabled agent and ask it to list the open tasks without starting any.
The other agent can read the same files without OpenCode's slash commands.

## Across machines

Configure Syncthing or another sync tool separately. s-ai does not install
sync, configure peers or resolve concurrent edits. Sync the Markdown vault,
not live SQLite databases. Keep credentials, tokens and sensitive logs out
of shared notes. Review access on every peer.

oh-my-pi's `s-ai.agents.omp.memory` controls local, per-project SQLite
memory. It is independent of `s-ai.vault.enable`.
