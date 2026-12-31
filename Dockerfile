FROM node:22-slim

# obsidian-headless needs Node 22 or later. Bump the version here on purpose:
# a new client version is a behaviour change for the vault's sync.
ARG OBSIDIAN_HEADLESS_VERSION=0.0.14
RUN npm install -g "obsidian-headless@${OBSIDIAN_HEADLESS_VERSION}" \
 && npm cache clean --force

# The login token, the vault link and the sync state (state.db) live under
# $XDG_CONFIG_HOME/obsidian-headless. Mount a volume here to keep them.
ENV XDG_CONFIG_HOME=/config
RUN mkdir -p /config /vault && chown node:node /config /vault

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

# uid/gid 1000 (the `node` user), so a bind-mounted vault owned by the first
# user on the host is writable without any chown.
USER node
VOLUME ["/config", "/vault"]

# Running means PID 1 is `ob sync --continuous`: the entrypoint execs it, and
# it exits (so the container restarts) when sync fails, e.g. on a bad token.
HEALTHCHECK --interval=60s --timeout=10s --start-period=60s --retries=3 \
  CMD grep -aq -- --continuous /proc/1/cmdline

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
