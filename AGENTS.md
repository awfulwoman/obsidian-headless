# obsidian-headless

A container image for [obsidian-headless](https://github.com/obsidianmd/obsidian-headless),
the official headless client for Obsidian Sync. One container keeps one remote
vault synced to `/vault`. It is deployed by `composition-obsidian-headless` in
the infra repo.

- The vault it syncs is Charlie's **live** notes. A sync pushes local changes
  to Obsidian's servers and every device; there is no dry-run. Never run the
  image against a vault with a real token while testing.
- Secrets arrive only as environment variables (`OBSIDIAN_AUTH_TOKEN`,
  `VAULT_PASSWORD`). Never write one into the image, a log line or a test.
- The client version is the `OBSIDIAN_HEADLESS_VERSION` build arg in the
  Dockerfile. Changing it changes how the vault syncs: read the upstream
  CHANGELOG first.
- Images are published to `ghcr.io/awfulwoman/obsidian-headless` as `latest`
  and the commit sha on every push to `main`.

## Commands
```bash
docker build -t obsidian-headless:test .
sh tests/smoke.sh obsidian-headless:test
```
