#!/usr/bin/env bash
# Point Formula/model2primes.rb at release v<version> and commit it.
set -euo pipefail

version="${1:-}"
sha256="${2:-}"
formula=Formula/model2primes.rb
repo=corygabrielsen/homebrew-model2primes

[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || { echo "::error::Bad version: '$version'"; exit 1; }
[[ "$sha256" =~ ^[0-9a-f]{64}$ ]] || { echo "::error::Bad sha256: '$sha256'"; exit 1; }

url="https://github.com/corygabrielsen/model2primes/archive/refs/tags/v${version}.tar.gz"

# Rewrite the top-level url and the sha256 after it; resource blocks are indented deeper.
awk -v url="$url" -v sha="$sha256" '
    !done && /^  url "/                { print "  url \"" url "\""; seen = 1; next }
    seen && !done && /^  sha256 "/    { print "  sha256 \"" sha "\""; done = 1; next }
    { print }
' "$formula" > "$formula.new"
mv "$formula.new" "$formula"

if ! grep -qF "  url \"$url\"" "$formula" || ! grep -qF "  sha256 \"$sha256\"" "$formula"; then
    echo "::error::Formula rewrite failed"
    exit 1
fi

if git diff --quiet -- "$formula"; then
    echo "Formula already at v$version"
    exit 0
fi
git diff -- "$formula"

[ "${DRY_RUN:-}" = 1 ] && exit 0

# Commit via the Contents API so the commit is signed by GitHub.
file_sha=$(gh api "repos/$repo/contents/$formula" --jq .sha)
gh api --method PUT "repos/$repo/contents/$formula" \
    -f "message=Update model2primes to $version" \
    -f "content=$(base64 -w0 "$formula")" \
    -f "sha=$file_sha" --jq .commit.sha
