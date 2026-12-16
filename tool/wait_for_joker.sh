#!/usr/bin/env bash
# Waits until pub.dev serves the version of joker in this repository.
# joker_http and joker_dio depend on it, so they must be published later.
set -euo pipefail

version=$(sed -n 's/^version: *//p' packages/joker/pubspec.yaml)
until curl -fsS "https://pub.dev/api/packages/joker" |
  jq -e --arg version "$version" 'any(.versions[]; .version == $version)' >/dev/null; do
  echo "Waiting for joker $version on pub.dev..."
  sleep "${WAIT_SECONDS:-30}"
done
echo "joker $version is available on pub.dev."
