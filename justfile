# s-ai justfile - skill scaffolding and build helpers

# scaffold a new skill in the core plugin with front matter and quality
# structure (numbered steps, error recovery table)
skill-new name:
    #!/usr/bin/env sh
    set -eu
    mkdir -p "plugins/core/skills/{{name}}"
    cat > "plugins/core/skills/{{name}}/SKILL.md" << 'EOF'
    ---
    name: {{name}}
    description: TODO - one sentence describing what this skill does and when to use it
    type: skill
    ---

    # {{name}}

    ## Steps

    1. TODO - first step with a concrete command and a way to verify it
    2. TODO - second step

    ## Error Recovery

    | Failure | Fix |
    |---------|-----|
    | TODO    | TODO |
    EOF
    echo "Created plugins/core/skills/{{name}}/SKILL.md"
    echo "Edit the description and body, then verify with: just test"

# build the test home (proves the module evals and skills validate)
test:
    nix build .#test-home

# full flake check
check:
    nix flake check

# serve docs locally
alias docs := doc

doc:
    nix run "${DOCS_THEME:-github:semi710/docs-theme/v1}" -- serve
