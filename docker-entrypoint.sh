#!/bin/sh
# Starts gunicorn. Started as root with chronyd's socket directory mounted, it first switches to the uid/gid that
# owns that directory: chronyd's directory is open only to its own user, and chronyc started as root switches to the
# image's "chrony" user (uid 100), which a chronyd on the host (e.g. _chrony, uid 988) does not let in.
# Started with --user, or without the directory, it runs gunicorn as it was started.
set -eu

sock=${CHRONY_SOCKET:-}
dir=${sock%/*}

if [ -n "$sock" ] && [ -n "$dir" ] && [ -d "$dir" ]; then
    if [ "$(id -u)" = 0 ]; then
        owner=$(stat -L -c '%u:%g' "$dir")  # -L: the directory a symlink points to
        if [ "${owner%%:*}" != 0 ]; then
            echo "ticc-dash: running as $owner, the owner of $dir (chronyd's socket directory)" >&2
            exec su-exec "$owner" "$0" "$@"
        fi
    fi
    # chronyc creates its reply socket in this directory. access(2) also reports a read-only mount (busybox's
    # test -w only looks at the mode bits).
    if ! python3 -c 'import os, sys; sys.exit(not os.access(sys.argv[1], os.W_OK | os.X_OK))' "$dir"; then
        echo "ticc-dash: WARNING: $dir is not writable for uid $(id -u); chronyc creates its reply socket there" \
             "and will fail. Mount it read-write (no :ro), and with --user use the owner of $dir." >&2
    fi
fi

# gunicorn creates its control socket in ~/.gunicorn. A uid without a passwd entry gets HOME=/, the image's chrony
# user HOME=/dev/null; neither works, so use /tmp then.
if [ "$(id -u)" != 0 ] && ! python3 -c 'import os, sys; h = sys.argv[1]; sys.exit(not (os.path.isdir(h) and os.access(h, os.W_OK)))' "${HOME:-/}"; then
    export HOME=/tmp
fi

exec gunicorn ticc-dash:app "$@"
