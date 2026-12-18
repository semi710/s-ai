# Security checklist

Walk every item during the security phase of a task-spec plan. Mark each
`pass`, `fail` (with a task to fix), or `n/a` (with the reason).

## Secrets

- [ ] No secret literal in the diff: keys, tokens, passwords, private keys,
      connection strings with credentials
- [ ] Secrets enter via the repo's mechanism only (sops path, env var name
      rendered - value never in the store or git)
- [ ] New secret = new sops entry wired for exactly the hosts that need it;
      no broad file sharing
- [ ] Logs/error messages cannot print secret values (`set -x`, debug dumps)

## Input boundaries

- [ ] Untrusted input is validated at the edge (filenames, args, pasted
      content, network payloads)
- [ ] No shell interpolation of untrusted values (quote, or `exec`/argv)
- [ ] Paths from input can't escape their root (`..`, absolute paths)

## Privilege

- [ ] New sudo/system service justified; runs as the least-privileged user
- [ ] systemd hardening where it applies: `DynamicUser`, `ProtectSystem`,
      `PrivateTmp`, `NoNewPrivileges`
- [ ] File permissions: secret files 0400/0600, dirs 0700, ownership explicit
- [ ] No `chmod 777`, no world-writable additions

## Network exposure

- [ ] New listeners bind where intended (localhost vs mesh vs public) -
      default deny, Tailscale-only for private services
- [ ] TLS/auth on anything beyond localhost
- [ ] Firewall rules reviewed if ports change

## Supply chain

- [ ] New flake inputs pinned by lock; branch pins named (e.g. `cachix`)
- [ ] New skills/plugins/packages read before use - they are executable
      instructions or code
- [ ] Dependency additions have a reason and a cache story (does it build
      from source on every deploy?)

## Data

- [ ] Destructive operations (delete, overwrite, GC, migration) are
      recoverable or confirmed; backups exist where the repo promises them
- [ ] Migrations are reversible or have a tested rollback
