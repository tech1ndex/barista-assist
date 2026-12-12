#!/bin/sh
set -eu

# The Nginx entrypoint runs every executable script in /docker-entrypoint.d/ before
# starting nginx. This one writes credentials.js from the environment, so the
# image ships with no credentials baked in.
#
# What this does NOT do: hide the key from users. Whatever is written here is
# served to the browser and visible in devtools. The publishable key is
# designed for that, and row-level security is what protects the data. This
# keeps the key out of git and out of the image.

target=/tmp/credentials.js

url="${SUPABASE_URL:-}"
key="${SUPABASE_ANON_KEY:-}"

# Both empty selects local-only mode. Always regenerate the file on restart.
if [ -z "$url$key" ]; then
  echo "$0: local-only mode"
elif [ -z "$url" ] || [ -z "$key" ]; then
  echo "$0: set both SUPABASE_URL and SUPABASE_ANON_KEY, or neither" >&2
  exit 1
fi

# These are interpolated into single-quoted JS string literals. Refuse anything
# that could terminate the literal rather than attempting to escape it.
case "$url$key" in
  *\'*|*\\*)
    echo "$0: SUPABASE_URL and SUPABASE_ANON_KEY must not contain quotes or backslashes" >&2
    exit 1
    ;;
esac

cat > "$target" <<EOF
// Generated at container start by 40-write-config.sh. Do not edit.
export const SUPABASE_URL = '$url';
export const SUPABASE_ANON_KEY = '$key';
EOF

echo "$0: wrote credentials.js"
