#!/usr/bin/env bash
# Update resolver for Speech Recognizer: atoll-os/atoll's newest pkg/atoll-speech/<version> release, built in the
# GNOME 51 SDK by its Speech Flatpak workflow, one archive per arch. Prints
#   { "version": "<version>", "releaseDate": "YYYY-MM-DD", "sources": [ x86_64, aarch64 ] }
# Logs go to stderr. The same repository releases the rest of the Atoll distribution, so the release is picked by
# its tag, not as the repository's latest. A move to another runtime needs a reviewed manifest change: the archive's
# name says nothing about it.
set -euo pipefail

repo="atoll-os/atoll"

need() { command -v "$1" >/dev/null 2>&1 || { echo "missing command: $1" >&2; exit 1; }; }
need curl; need jq

releases="$(curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
	"https://api.github.com/repos/$repo/releases?per_page=100")"

jq -e '
  [.[] | select(.draft | not) | select(.prerelease | not) | select(.tag_name | startswith("pkg/atoll-speech/"))]
  | if length == 0 then error("no pkg/atoll-speech/<version> release") else . end
  | max_by(.tag_name | ltrimstr("pkg/atoll-speech/") | split(".") | map(tonumber)) as $r
  | ($r.tag_name | ltrimstr("pkg/atoll-speech/")) as $v
  | def asset($arch): [$r.assets[] | select(.name == "atoll-speech-\($v)-linux-\($arch).tar.xz")]
      | if length != 1 then error("expected one \($arch) archive in \($r.tag_name)") else .[0].browser_download_url end;
  {version: $v, releaseDate: $r.published_at[0:10],
   sources: [{filename: "atoll-speech.tar.xz", arch: "x86_64", url: asset("x86_64")},
             {filename: "atoll-speech.tar.xz", arch: "aarch64", url: asset("aarch64")}]}
' <<<"$releases"
