#!/bin/sh
# Link /vault to a remote Obsidian Sync vault once, then sync it continuously.
#
#   OBSIDIAN_AUTH_TOKEN  required  the token `ob login` stores (see README)
#   VAULT_NAME           required  exact name of the remote vault
#   VAULT_PASSWORD       optional  end-to-end encryption password, if the vault has one
#   DEVICE_NAME          optional  name in Obsidian Sync's version history
#   VAULT_PATH           optional  in-container vault directory (default /vault)
#
# Nothing here prints a secret. The password is on the command line of one
# `ob sync-setup` call inside this container, on the first start only.
set -eu

VAULT_PATH="${VAULT_PATH:-/vault}"

: "${OBSIDIAN_AUTH_TOKEN:?OBSIDIAN_AUTH_TOKEN is not set: run \`ob login\` and pass the token it stores}"
: "${VAULT_NAME:?VAULT_NAME is not set: the exact name of the remote vault (see \`ob sync-list-remote\`)}"

if [ ! -d "$VAULT_PATH" ]; then
  echo "entrypoint: $VAULT_PATH is not a directory; mount the vault there" >&2
  exit 64
fi

if ob sync-list-local | grep -qF -- "$VAULT_PATH"; then
  echo "entrypoint: $VAULT_PATH is already linked; skipping sync-setup"
else
  echo "entrypoint: linking $VAULT_PATH to the remote vault '$VAULT_NAME'"
  set -- ob sync-setup --vault "$VAULT_NAME" --path "$VAULT_PATH" \
    --device-name "${DEVICE_NAME:-obsidian-headless}"
  if [ -n "${VAULT_PASSWORD:-}" ]; then
    set -- "$@" --password "$VAULT_PASSWORD"
  fi
  "$@"
fi

exec ob sync --path "$VAULT_PATH" --continuous
