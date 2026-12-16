#!/usr/bin/env bash
# Creates the missing tags and GitHub releases of the current commit.
set -euo pipefail

notes=$(mktemp)
while read -r package version tag <&3; do
  if git rev-parse --verify --quiet "refs/tags/$tag" >/dev/null; then
    echo "$tag already exists."
  else
    git tag "$tag"
    # One push per tag: GitHub starts no workflows if more than three tags
    # are pushed at once.
    git push origin "refs/tags/$tag"
  fi

  if gh release view "$tag" >/dev/null 2>&1; then
    echo "The release of $tag already exists."
    continue
  fi

  dart tool/release.dart notes "$package" >"$notes"
  options=(--verify-tag --title "$package $version" --notes-file "$notes")
  if [[ "$version" == *-* ]]; then
    options+=(--prerelease)
  elif [[ "$package" != joker ]]; then
    options+=(--latest=false) # The latest release of the repository is joker
  fi
  gh release create "$tag" "${options[@]}"
done 3< <(dart tool/release.dart plan)
