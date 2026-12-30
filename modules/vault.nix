# Shared vault memory: a syncthing-synced directory every agent treats as
# its own persistent notes - durable facts, interruption-safe task queues
# and session journals. Rules render into every agent's AGENTS.md through
# the prompts pipeline; opencode additionally gets slash commands.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.s-ai.vault;

  # writeTextDir so the configurable path can flow into the rules text
  promptDir = pkgs.writeTextDir "50-vault.md" ''
    ## Shared vault memory

    `${cfg.path}` is agent-owned persistent memory, synced across machines. Skip all of this silently when it does not exist on the current machine.

    ### Reading
    - Session start (first real task): read `${cfg.path}/memory.md` and the open items in `tasks.md` plus `tasks/*.md`.
    - Before non-trivial work, grep `work/` and `memory.md` for prior art on the same machines, repos or pitfalls; reuse what already worked.

    ### Task queues
    - `tasks.md` is the global interruption inbox. When a new task arrives mid-conversation, append it there as `- [ ] <one line> (YYYY-MM-DD, <context>)`, tell the user it is queued, finish the current work, then work the queues top-down and change entries to `- [x]` when done.
    - A project with more than a few open items gets its own `tasks/<project>.md` (same format); move that project's items out of the global inbox so it stays short. Create as many project queues, note files and subdirectories under `${cfg.path}` as the work needs - grow the structure freely, keep every file terse, dated and discoverable.

    ### Writing - never end a session without updating the vault
    Before sending the reply that finishes a task, run this checklist without being asked:
    1. Anything durable learned this session (pitfall, machine quirk, convention, user preference) that `memory.md` lacks gets one line under the right heading now.
    2. Multi-step work that changed something has its `work/YYYY-MM-DD-<slug>.md` journal (problem, root cause, change, verification); write it if it does not exist yet.
    3. Task files reflect reality: finished items ticked, new items captured, project queues moved or created as needed.

    A correction from the user is always a memory candidate - record it, do not just fix the code. Entries stay terse and grep-first. Never write secrets, tokens or credentials into the vault.
  '';
in
{
  options.s-ai.vault = {
    enable = lib.mkEnableOption "shared vault memory (rules in every agent's AGENTS.md plus opencode slash commands)";

    path = lib.mkOption {
      type = lib.types.str;
      default = "~/.notes/opencode";
      description = "vault directory synced across machines: memory.md durable facts, tasks.md global inbox, tasks/ per-project queues, work/ session journals";
    };
  };

  config = lib.mkIf cfg.enable {
    s-ai.prompts.dirs = [ promptDir ];

    home.file = lib.mkIf config.s-ai.agents.opencode.enable {
      ".config/opencode/commands/queue.md".text = ''
        ---
        description: queue a task for later without interrupting current work
        ---
        Queue the task below in the shared vault without starting it:

        - append it to the global inbox `${cfg.path}/tasks.md` as one line in the format `- [ ] <one line> (YYYY-MM-DD, <context>)`, using today's date (!`date +%F`) and the current repo or conversation as context
        - if a project queue in `${cfg.path}/tasks/*.md` already matches, append there instead
        - reply with just the exact line written, then resume whatever you were doing

        Task: $ARGUMENTS
      '';
      ".config/opencode/commands/tasks.md".text = ''
        ---
        description: open tasks for the current project
        ---
        !`r=$(git config --get remote.origin.url 2>/dev/null); p=$(basename "$r" .git 2>/dev/null); [ -n "$p" ] || p=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"); f=${cfg.path}/tasks/$p.md; echo "project: $p"; if [ -f "$f" ]; then cat "$f"; else echo "no project queue yet - $f does not exist"; fi`

        Show the open tasks above as a short list, oldest first, then ask which one to start. If the output says there is no project queue yet, say so and offer to create one for this project with a first task.

        Queues live in ${cfg.path}: tasks.md is the global inbox, tasks/<project>.md are per-project.
      '';
      ".config/opencode/commands/tasks-global.md".text = ''
        ---
        description: every open task across the vault (global inbox + all project queues)
        ---
        !`head -200 ${cfg.path}/tasks.md ${cfg.path}/tasks/*.md 2>/dev/null`

        Show the open tasks above grouped by queue, global inbox first, then per-project queues, oldest first, then ask which one to start. If nothing appeared, say there are no open tasks.
      '';
      ".config/opencode/commands/memory.md".text = ''
        ---
        description: add a durable fact to shared vault memory
        ---
        Append the fact below under the most fitting heading in ${cfg.path}/memory.md (create the heading if missing) as one terse line, then confirm with the exact line you wrote.

        $ARGUMENTS
      '';
      ".config/opencode/commands/journal.md".text = ''
        ---
        description: write a session journal into the shared vault
        ---
        Journal this session into ${cfg.path}/work/ as YYYY-MM-DD-<short-slug>.md with four sections - problem, root cause, change, verification - one to three lines each, only for work that actually changed something. If the session produced no durable lesson, say so and write nothing.
      '';
    };
  };
}
