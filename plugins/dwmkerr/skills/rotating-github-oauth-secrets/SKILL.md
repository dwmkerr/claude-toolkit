---
name: rotating-github-oauth-secrets
description: This skill should be used when the user asks to rotate, distribute, fan out, audit, or update the CLAUDE_CODE_OAUTH_TOKEN GitHub Actions secret across dwmkerr repositories. It finds repositories that already contain the secret and safely updates only those repositories.
allowed-tools: Read, Bash(bash:*), Bash(claude:*), Bash(gh:*), Bash(security:*)
compatibility: Requires Bash and the GitHub CLI. macOS Keychain support is optional.
---

# Rotating GitHub OAuth Secrets

Rotate the `CLAUDE_CODE_OAUTH_TOKEN` GitHub Actions secret across repositories that already use it.

## Use Cases

1. Audit which repositories contain `CLAUDE_CODE_OAUTH_TOKEN` without changing anything.
2. Rotate the token across every matching repository after generating a replacement.
3. Reuse one token safely from an environment variable or dedicated macOS Keychain item.

## Critical Security Rules

- GitHub secret values are write-only. `gh secret list` reveals names and timestamps, never the existing value.
- Never print, log, echo, commit, or paste the token into chat.
- Never enable shell tracing with `set -x` while handling the token.
- Pass the token to `gh secret set` through standard input, not a command-line argument.
- Update only repositories where the exact Actions secret name already exists. Do not add it elsewhere unless the user explicitly requests that broader scope.
- Do not read or modify Claude Code's internal credential storage. Use a dedicated environment variable, Keychain item, or hidden prompt.

## Locate the Script

For a Claude Code plugin installation:

```bash
script="${CLAUDE_PLUGIN_ROOT}/skills/rotating-github-oauth-secrets/scripts/rotate-github-oauth-secret.sh"
```

For a standalone skill installation, resolve `scripts/rotate-github-oauth-secret.sh` relative to this `SKILL.md`.

## Workflow

### 1. Check Authentication

```bash
gh auth status
claude --version
```

Stop if GitHub authentication is missing. The GitHub token needs permission to list and update Actions secrets in the target repositories.

### 2. Audit First

The script is read-only unless `--apply` is supplied:

```bash
bash "$script" --owner dwmkerr
```

Report the matching repositories and any repositories that could not be inspected. Do not acquire or request the OAuth token during an audit.

### 3. Obtain a Long-Lived Token

Run this directly in the user's terminal:

```bash
claude setup-token
```

This requires a Claude subscription. The generated value is a Claude Code OAuth token, not a GitHub OIDC token.

Token sources supported by the rotation script:

- `auto` (default): `CLAUDE_CODE_OAUTH_TOKEN`, then Keychain, then a hidden prompt.
- `env`: require the `CLAUDE_CODE_OAUTH_TOKEN` environment variable.
- `keychain`: require a dedicated Keychain item.
- `prompt`: always request the token with terminal echo disabled.

To store the generated value in a dedicated macOS Keychain item, run the following command and paste the token at its password prompt. Keep `-w` last so `security` prompts instead of receiving the token as a command-line argument.

```bash
security add-generic-password -U -a dwmkerr -s CLAUDE_CODE_OAUTH_TOKEN -w
```

### 4. Apply After Approval

Interactive use shows the targets again and asks for confirmation:

```bash
bash "$script" --owner dwmkerr --apply
```

When the user has already approved the displayed target list, an agent may use `--yes`. Select the known token source explicitly:

```bash
bash "$script" --owner dwmkerr --apply --yes --token-source keychain
```

### 5. Report Results

Report:

- repositories inspected;
- repositories matched;
- repositories updated;
- repositories skipped or failed.

Never include the token or any fragment of it in the report.

## Troubleshooting

- **No repositories matched:** Confirm the secret is an Actions repository secret named exactly `CLAUDE_CODE_OAUTH_TOKEN`.
- **Repository inspection failed:** Confirm `gh auth status` and repository admin access, then retry only the failed repositories.
- **Keychain item missing:** Store it with the command above or use `--token-source prompt`.
- **Token rejected in a workflow:** Generate a fresh value with `claude setup-token`, rotate it, and rerun the workflow. GitHub App credentials are separate from Claude authentication.
