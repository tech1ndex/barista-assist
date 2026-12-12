#!/bin/sh
# Run from the repository root with an already-built image.
set -eu
image=${1:?Pass the image to test}
tmp=$(mktemp -d)
id=
cleanup() {
  if [ -n "$id" ]; then docker stop -t 2 "$id" >/dev/null; fi
  rm -rf "$tmp"
}
trap cleanup EXIT
run() {
  docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges \
    --tmpfs /tmp:rw,size=16m "$@" "$image"
}
for key in '' sb_publishable_test; do
  url=
  if [ -n "$key" ]; then url=https://example.invalid; fi
  id=$(run -d -p 127.0.0.1::8080 -e SUPABASE_URL="$url" -e SUPABASE_ANON_KEY="$key")
  base=http://$(docker port "$id" 8080/tcp)
  curl -fsS --retry 5 --retry-all-errors --retry-delay 1 -D "$tmp/headers" \
    "$base/credentials.js" -o "$tmp/config"
  grep -qi '^Cache-Control: no-cache' "$tmp/headers"
  grep -Fx "export const SUPABASE_URL = '$url';" "$tmp/config"
  grep -Fx "export const SUPABASE_ANON_KEY = '$key';" "$tmp/config"
  test "$(docker exec "$id" id -u)" = 101
  for file in web/*; do
    [ "$file" = web/credentials.js ] && continue
    curl -fsS "$base/${file#web/}" -o "$tmp/asset"
    cmp "$file" "$tmp/asset"
  done
  docker stop -t 2 "$id" >/dev/null
  id=
done
if run --entrypoint /docker-entrypoint.d/40-write-config.sh -e SUPABASE_URL=https://example.invalid >"$tmp/log" 2>&1; then exit 1; fi
grep -F 'set both SUPABASE_URL and SUPABASE_ANON_KEY' "$tmp/log"
