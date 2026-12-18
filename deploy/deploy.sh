#!/usr/bin/env bash
# Upload the website into the MAIN domain's public_html, and nothing else.
#
#   WEBSITE_PATH=/home/u123456789/domains/shaheengroupoftravels.com/public_html \
#   SSH_TARGET=deploy-target  deploy/deploy.sh
#
# SSH_TARGET is an ssh host alias (set up by the GitHub workflow). Leave it empty
# to "deploy" into a local folder, which is how this script is tested.
#
# Safety:
#  - Only the site's own files are uploaded (the list below). No --delete:
#    files that are not the website's (e.g. a portal/ subdomain folder that
#    hPanel put inside public_html, or Hostinger's own files) are never touched.
#  - Files the website itself uploaded before and no longer has are removed,
#    using the list it left last time (.website-manifest). Only plain file paths
#    from that list are removed, never folders.
#  - Refuses to run if the target does not end in /public_html, mentions
#    "portal", or holds a Laravel app (artisan or a Laravel index.php).
set -euo pipefail

cd "$(dirname "$0")/.."
WEBSITE_PATH="${WEBSITE_PATH:-}"
SSH_TARGET="${SSH_TARGET:-}"
SITE_FILES=(index.html 404.html robots.txt sitemap.xml .htaccess favicon.ico favicon-32x32.png apple-touch-icon.png assets)

fail() { echo "::error::$*" >&2; exit 1; }
remote() { if [ -n "$SSH_TARGET" ]; then ssh "$SSH_TARGET" "$1"; else bash -c "$1"; fi; }

# 1. Check the target path
WEBSITE_PATH="${WEBSITE_PATH%/}"
[ -n "$WEBSITE_PATH" ] || fail "WEBSITE_PATH is not set."
case "$WEBSITE_PATH" in
  */public_html) ;;
  *) fail "WEBSITE_PATH must end in /public_html (got: $WEBSITE_PATH)." ;;
esac
case "$WEBSITE_PATH" in
  *portal*|*..*) fail "WEBSITE_PATH looks like the portal's folder or is not a clean path: $WEBSITE_PATH" ;;
esac
remote "test -d '$WEBSITE_PATH'" || fail "Folder not found on the server: $WEBSITE_PATH"
if remote "test -e '$WEBSITE_PATH/artisan' || grep -qs 'bootstrap/app.php' '$WEBSITE_PATH/index.php'"; then
  fail "$WEBSITE_PATH holds a Laravel app (the portal?). Refusing to upload the website there."
fi

# 2. Stage the site and list its files
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/site"
cp -R "${SITE_FILES[@]}" "$STAGE/site/"
(cd "$STAGE/site" && find . -type f ! -name '.DS_Store' | sed 's|^\./||' | LC_ALL=C sort) > "$STAGE/new-manifest"
find "$STAGE/site" -name '.DS_Store' -delete
cp "$STAGE/new-manifest" "$STAGE/site/.website-manifest"
echo "Uploading $(wc -l < "$STAGE/new-manifest" | tr -d ' ') files to $WEBSITE_PATH"

# 3. Remember what the last deploy uploaded
remote "cat '$WEBSITE_PATH/.website-manifest' 2>/dev/null || true" | LC_ALL=C sort > "$STAGE/old-manifest"

# 4. Upload (adds and updates only)
if [ -n "$SSH_TARGET" ]; then DEST="$SSH_TARGET:$WEBSITE_PATH/"; else DEST="$WEBSITE_PATH/"; fi
rsync -rltz --chmod=Du=rwx,Dgo=rx,Fu=rw,Fgo=r "$STAGE/site/" "$DEST"

# 5. Remove files that an earlier deploy uploaded and the site no longer has
#    Only paths that start with one of the site's own names (SITE_FILES) qualify,
#    so even a damaged manifest can never reach portal/ or anything else.
OWN="$(printf '%s|' "${SITE_FILES[@]}" | sed 's/\./\\./g; s/|$//')"
LC_ALL=C comm -23 "$STAGE/old-manifest" "$STAGE/new-manifest" \
  | grep -E '^[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)*$' | grep -v -E '(^|/)\.\.?(/|$)' \
  | grep -E "^($OWN)(/|$)" > "$STAGE/stale" || true
if [ -s "$STAGE/stale" ]; then
  echo "Removing old files:"; sed 's/^/  /' "$STAGE/stale"
  remote "cd '$WEBSITE_PATH' && while IFS= read -r f; do [ -f \"./\$f\" ] && rm -f -- \"./\$f\"; done; true" < "$STAGE/stale"
fi
echo "Done."
