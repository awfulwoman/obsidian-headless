#!/bin/sh
# Healthy while an `ob ... sync ... --continuous` process is running. The
# entrypoint execs it, so a failed sync ends it and the container restarts. This
# does not prove files are moving. Scans /proc instead of assuming PID 1,
# because `init: true` puts an init process there.
for f in /proc/[0-9]*/cmdline; do
  pid=${f#/proc/}
  pid=${pid%/cmdline}
  [ "$pid" = "$$" ] && continue
  case "$(tr '\0' ' ' < "$f" 2>/dev/null)" in
    *" sync "*"--continuous"*) exit 0 ;;
  esac
done
exit 1
