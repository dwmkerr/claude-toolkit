#!/usr/bin/env bash

set -e -o pipefail

green='\033[0;32m'
red='\033[0;31m'
yellow='\033[1;33m'
blue='\033[0;34m'
nc='\033[0m'

owner='dwmkerr'
secret_name='CLAUDE_CODE_OAUTH_TOKEN'
token_source='auto'
keychain_account=''
keychain_service='CLAUDE_CODE_OAUTH_TOKEN'
apply='false'
assume_yes='false'
token=''

usage() {
  cat <<'EOF'
Usage: rotate-github-oauth-secret.sh [options]

Audit repositories owned by a GitHub account and rotate the
CLAUDE_CODE_OAUTH_TOKEN Actions secret only where it already exists.

Options:
  --owner OWNER                 GitHub account to inspect (default: dwmkerr)
  --apply                       Update matching repositories (default: audit only)
  --yes                         Skip the apply confirmation
  --token-source SOURCE         auto, env, keychain, or prompt (default: auto)
  --keychain-account ACCOUNT    Keychain account (default: OWNER)
  --keychain-service SERVICE    Keychain service (default: CLAUDE_CODE_OAUTH_TOKEN)
  -h, --help                    Show this help

Token source precedence for auto: CLAUDE_CODE_OAUTH_TOKEN environment
variable, macOS Keychain, then a hidden terminal prompt.
EOF
}

info() {
  echo -e "${blue}info${nc}: $*"
}

warning() {
  echo -e "${yellow}warning${nc}: $*" >&2
}

error() {
  echo -e "${red}error${nc}: $*" >&2
}

success() {
  echo -e "${green}✔${nc} $*"
}

require_command() {
  local command_name="$1"
  if ! command -v "$command_name" >/dev/null 2>&1; then
    error "required command not found: $command_name"
    exit 1
  fi
}

read_token_from_prompt() {
  if [[ ! -t 0 ]]; then
    error 'a terminal is required for the hidden token prompt; use env or keychain instead'
    exit 1
  fi

  printf 'Paste CLAUDE_CODE_OAUTH_TOKEN (input hidden): ' >&2
  IFS= read -r -s token
  printf '\n' >&2
}

clear_token() {
  token=''
  unset token
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --owner)
      [[ $# -ge 2 ]] || { error '--owner requires a value'; exit 1; }
      owner="$2"
      shift 2
      ;;
    --apply)
      apply='true'
      shift
      ;;
    --yes)
      assume_yes='true'
      shift
      ;;
    --token-source)
      [[ $# -ge 2 ]] || { error '--token-source requires a value'; exit 1; }
      token_source="$2"
      shift 2
      ;;
    --keychain-account)
      [[ $# -ge 2 ]] || { error '--keychain-account requires a value'; exit 1; }
      keychain_account="$2"
      shift 2
      ;;
    --keychain-service)
      [[ $# -ge 2 ]] || { error '--keychain-service requires a value'; exit 1; }
      keychain_service="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      error "unknown option: $1"
      usage >&2
      exit 1
      ;;
  esac
done

case "$token_source" in
  auto|env|keychain|prompt) ;;
  *)
    error '--token-source must be auto, env, keychain, or prompt'
    exit 1
    ;;
esac

if [[ -z "$keychain_account" ]]; then
  keychain_account="$owner"
fi

require_command gh

if ! gh auth status >/dev/null 2>&1; then
  error 'GitHub CLI is not authenticated; run gh auth login'
  exit 1
fi

info "inspecting non-archived repositories owned by $owner"
repo_names="$(gh repo list "$owner" --no-archived --limit 1000 --json nameWithOwner --jq '.[].nameWithOwner')"

if [[ -z "$repo_names" ]]; then
  warning "no repositories found for $owner"
  exit 0
fi

matching_repos=()
unreadable_repos=()
inspected=0

while IFS= read -r repo; do
  [[ -n "$repo" ]] || continue
  inspected=$((inspected + 1))

  if secret_names="$(gh secret list --repo "$repo" --app actions --json name --jq '.[].name' 2>/dev/null)"; then
    if printf '%s\n' "$secret_names" | grep -Fxq "$secret_name"; then
      matching_repos+=("$repo")
    fi
  else
    unreadable_repos+=("$repo")
  fi
done <<< "$repo_names"

echo
info "inspected $inspected repositories; matched ${#matching_repos[@]}"
for repo in "${matching_repos[@]}"; do
  printf '  - %s\n' "$repo"
done

if [[ ${#unreadable_repos[@]} -gt 0 ]]; then
  warning "could not inspect ${#unreadable_repos[@]} repositories"
  for repo in "${unreadable_repos[@]}"; do
    printf '  - %s\n' "$repo" >&2
  done
fi

if [[ "$apply" != 'true' ]]; then
  echo
  success 'audit complete; no secrets were changed'
  exit 0
fi

if [[ ${#matching_repos[@]} -eq 0 ]]; then
  success 'no matching repositories to update'
  exit 0
fi

if [[ "$assume_yes" != 'true' ]]; then
  if [[ ! -t 0 ]]; then
    error 'confirmation requires a terminal; rerun with --yes after reviewing the audit'
    exit 1
  fi

  printf 'Update %d repositories? [y/N] ' "${#matching_repos[@]}" >&2
  IFS= read -r response
  case "$response" in
    y|Y|yes|YES) ;;
    *)
      warning 'rotation cancelled'
      exit 0
      ;;
  esac
fi

case "$token_source" in
  env)
    token="${CLAUDE_CODE_OAUTH_TOKEN:-}"
    [[ -n "$token" ]] || { error 'CLAUDE_CODE_OAUTH_TOKEN is not set'; exit 1; }
    info 'using token from CLAUDE_CODE_OAUTH_TOKEN environment variable'
    ;;
  keychain)
    require_command security
    if ! token="$(security find-generic-password -a "$keychain_account" -s "$keychain_service" -w 2>/dev/null)" || [[ -z "$token" ]]; then
      error "Keychain item not found for account $keychain_account and service $keychain_service"
      exit 1
    fi
    info 'using token from macOS Keychain'
    ;;
  prompt)
    read_token_from_prompt
    ;;
  auto)
    if [[ -n "${CLAUDE_CODE_OAUTH_TOKEN:-}" ]]; then
      token="$CLAUDE_CODE_OAUTH_TOKEN"
      info 'using token from CLAUDE_CODE_OAUTH_TOKEN environment variable'
    elif command -v security >/dev/null 2>&1 && token="$(security find-generic-password -a "$keychain_account" -s "$keychain_service" -w 2>/dev/null)" && [[ -n "$token" ]]; then
      info 'using token from macOS Keychain'
    else
      token=''
      read_token_from_prompt
    fi
    ;;
esac

[[ -n "$token" ]] || { error 'token is empty'; exit 1; }
trap clear_token EXIT

updated=0
failed_repos=()

for repo in "${matching_repos[@]}"; do
  if printf '%s' "$token" | gh secret set "$secret_name" --repo "$repo" --app actions >/dev/null; then
    updated=$((updated + 1))
    success "updated $repo"
  else
    failed_repos+=("$repo")
    error "failed to update $repo"
  fi
done

echo
if [[ ${#failed_repos[@]} -gt 0 ]]; then
  error "updated $updated repositories; failed ${#failed_repos[@]}"
  exit 1
fi

success "updated $updated repositories"
