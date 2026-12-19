# plankenau.com lives on plankenau2 (server repo: ~/workspace/private/plankenau-server).
# `just deploy` publishes the COMMITTED files plus the built blog, over Tailscale SSH.
#
# The server also holds files that aren't in this repo (i/, img/, docs/, digdown/, llama.usdz, …), so a
# deploy never deletes anything it doesn't know: only the generated blog/ is mirrored, and files you
# deleted from git since the last deploy (the local `deployed` tag) are removed.

set shell := ["bash", "-euo", "pipefail", "-c"]

server := env("PLANKENAU_SERVER", "plankenau2")
site := "/srv/plankenau/data/sites/plankenau.com"
rsync := if path_exists("/opt/homebrew/bin/rsync") == "true" { "/opt/homebrew/bin/rsync" } else { "rsync" }
# run the installed jekyll gem directly: works even when `bundle` itself is broken
jekyll := "JEKYLL_NO_BUNDLER_REQUIRE=true ruby -e 'load Gem.bin_path(\"jekyll\", \"jekyll\")'"

default:
    @just --list

# Blog with live reload at http://127.0.0.1:4000/blog/ (includes uncommitted posts)
preview:
    cd blog_jekyll && {{jekyll}} serve

# Show what a deploy would change, without changing anything
diff: (_publish "diff")

# Publish the committed site and blog to plankenau.com (shows the changes, asks first)
deploy: (_publish "deploy")

_publish mode:
    #!/usr/bin/env bash
    set -euo pipefail
    [ -z "$(git status --porcelain)" ] || { echo "⚠ not committed, so not published:"; git status --short; }
    tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    mkdir "$tmp/site"
    git archive HEAD | tar x -C "$tmp/site"
    {{jekyll}} build --quiet --disable-disk-cache --source "$tmp/site/blog_jekyll" --destination "$tmp/blog" 2>"$tmp/log" \
      || { cat "$tmp/log"; echo "✗ blog build failed: nothing published"; exit 1; }
    [ -s "$tmp/blog/index.html" ] || { echo "✗ the built blog has no index.html: nothing published"; exit 1; }
    # compare by content (-c), not date: every file in the temp folder is new
    opts=(-rlc --chmod=D755,F644 --itemize-changes)
    skip=(--exclude=/.gitignore --exclude=/justfile --exclude=/CLAUDE.md --exclude=/.claude)
    gone=()
    if git rev-parse -q --verify refs/tags/deployed >/dev/null; then
      while IFS= read -r -d '' f; do gone+=("$f"); done < <(git diff -z --no-renames --diff-filter=D --name-only deployed HEAD)
    fi
    sync() { {{rsync}} "${opts[@]}" "$@" "${skip[@]}" "$tmp/site/" "{{server}}:{{site}}/"
             {{rsync}} "${opts[@]}" "$@" --delete "$tmp/blog/" "{{server}}:{{site}}/blog/"; }
    echo "changes ({{server}}:{{site}}):"
    changes=$(sync --dry-run | grep -v '^\.d' || true)
    for f in ${gone[@]+"${gone[@]}"}; do changes+=$'\n'"*deleting   $f (deleted from git)"; done
    if [ -z "$changes" ]; then echo "  none: already live"; exit 0; fi
    sed 's/^/  /' <<<"$changes"
    [ {{mode}} = deploy ] || exit 0
    read -rp "publish? [y/N] " a; [ "$a" = y ] || exit 1
    sync >/dev/null
    if [ ${#gone[@]} -gt 0 ]; then
      printf '%s\0' "${gone[@]}" | ssh {{server}} 'cd {{site}} && xargs -0 rm -f --'
    fi
    code=$(curl -s -o /dev/null -w '%{http_code}' https://plankenau.com/blog/)
    [ "$code" = 200 ] || { echo "✗ published, but https://plankenau.com/blog/ answers $code"; exit 1; }
    git tag -f deployed HEAD >/dev/null
    echo "✓ published $(git rev-parse --short HEAD): https://plankenau.com/"
