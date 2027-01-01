# Troubleshooting

Real issues hit while running s-ai-managed agents, and their root causes.

## omp/opencode: "legacy configuration changes were not applied: Migration target is not an omo config path"

**Symptom:** every boot of opencode/OMO toasts

```
[config-migration] legacy configuration changes were not applied: Migration target is not an omo config path: /nix/store/...-hm_.omoomo.jsonc
```

**Root cause:** an old s-ai generation left `~/.omo/omo.jsonc` behind as a
store symlink or writable copy. s-ai no longer renders anything into
`~/.omo` - OmO Native is a standalone binary and omo self-manages the
directory - so any leftover file confuses omo's migration engine, which
resolves the path and rejects `/nix/store/...`.

**Fix:** inspect `~/.omo/omo.jsonc` first. If it is a stale symlink,
save a copy of any settings you want to keep, then move the link aside.
Do not overwrite an existing backup. A regular file may already contain
your current OmO settings.

```bash
omo setup --yes
```

## pi: "server X needs either 'command' (stdio) or 'url' (streamable HTTP)"

**Symptom:**
```
Warning: MCP servers need attention:
  config: ... mcp.json: server "context7" needs either "command" (stdio) or "url" (streamable HTTP)
```

**Root cause:** the canonical MCP format uses `type = "remote"` for http
servers, but pi's validator only accepts `type = "http"`/`"streamable-http"`
or **no `type` at all** for url servers, and `"stdio"`/none for command
servers. `"remote"` matched neither, so pi rejected servers that already had
`url` present.

**Fix (in s-ai):** pi's `mcp.json` render translates remote entries to
`{ url, headers? }` (dropping `type`) before merging pi's own keys, and
strips `type` on stdio entries. Host-level additions (e.g. `bitbucket`) pass
through the same translation.

## opencode: "claude logged in but opencode denies anthropic"

**Symptom:** Claude Code works, but opencode's anthropic models 401 even
with the `opencode-claude-auth` plugin enabled.

**Root cause:** the Claude Code credential import is per machine - the
plugin adds the `/connect > Anthropic > Import Claude Code subscription`
entry, but the OAuth token itself is read from Claude Code's credential
store (macOS keychain, `~/.claude/.credentials.json` on Linux), not from
the store. A fresh machine has no import yet.

**Fix:** run the import once on that machine: `/connect` → Anthropic →
Import Claude Code subscription.

## omp: "Python eval unavailable (Python executable not found on PATH)"

**Symptom:** in the omp startup banner,
```
Warning: Python eval unavailable (Python executable not found on PATH); eval will run JavaScript only.
```

**Root cause:** omp's eval tool found no `python3` on PATH.

**Fix:** omp's module now adds `pkgs.python3` to `home.packages` so the eval
tool uses its full Python backend. Nothing to do on the consumer side.

## omp shows 128k for a model with a larger context window

**Symptom:** omp's status line / model selector shows `128k` (or `14%/128k`)
for a model whose real window is larger.

**Root cause:** omp's default context window for any openai-compatible model
is 128k. Without an explicit `contextWindow` in the model entry, it never
knows the real window.

**Fix:** set `contextWindow`/`maxTokens` on the model in `s-ai.providers.<name>.models`
using the limits published by your provider. For example:

```nix
models = [
  { id = "model-large"; contextWindow = 400000; maxTokens = 32000; }
];
```

### Check the provider's model limits

Some providers include token limits in `/v1/models`. Replace the example
URL with your provider's endpoint and use its API key. If either field
is missing, check the provider's documentation.

```bash
curl -s -H "Authorization: Bearer $API_KEY" https://grid.example/v1/models \
  | jq -r '.data[] | "\(.id): \(.max_input_tokens)/\(.max_output_tokens)"'
```
