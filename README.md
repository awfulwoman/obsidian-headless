# obsidian-headless

A small container image for [obsidian-headless](https://github.com/obsidianmd/obsidian-headless),
the official headless client for [Obsidian Sync](https://obsidian.md/sync).
It links one directory to one remote vault on the first start, then runs
`ob sync --continuous`. Upstream publishes no image; this one pins the client
version and does nothing else.

## Run it

```bash
docker run -d --init --name obsidian-headless --restart unless-stopped \
  -e OBSIDIAN_AUTH_TOKEN=... \
  -e VAULT_NAME="My Vault" \
  -e VAULT_PASSWORD=...        `# only if the vault has end-to-end encryption` \
  -v /path/to/vault:/vault \
  -v /path/to/config:/config \
  ghcr.io/awfulwoman/obsidian-headless:latest
```

| Variable | Required | Description |
|---|---|---|
| `OBSIDIAN_AUTH_TOKEN` | yes | The login token (below) |
| `VAULT_NAME` | yes | Exact name of the remote vault (`ob sync-list-remote`) |
| `VAULT_PASSWORD` | if E2E | End-to-end encryption password |
| `DEVICE_NAME` | no | Name in Obsidian Sync's version history (default `obsidian-headless`) |
| `VAULT_PATH` | no | In-container vault directory (default `/vault`) |

`/vault` must be writable by uid 1000 (the image's `node` user). `/config` keeps
the vault link and sync state (`state.db`); keep it, or the next start links
the vault again and merges it with the remote.

## Getting the token

`ob login` asks for your email, password and 2FA, then stores a token in
`~/.config/obsidian-headless/auth_token`. That file's content is the
`OBSIDIAN_AUTH_TOKEN`. Do this once, anywhere with Node 22:

```bash
npm install -g obsidian-headless && ob login
cat ~/.config/obsidian-headless/auth_token    # the token: treat it like a password
```

The token lasts until you log out or revoke it in your Obsidian account.

## Behaviour

- **First start with a non-empty directory merges it** with the remote vault:
  files only on one side are copied across.
- **If sync fails** (bad token, expired subscription), `ob` exits and the
  container restarts; check `docker logs`.
- The healthcheck only confirms `ob sync --continuous` is still running. It
  does not prove files are moving.
- Don't also sync the directory with Syncthing or another tool.
