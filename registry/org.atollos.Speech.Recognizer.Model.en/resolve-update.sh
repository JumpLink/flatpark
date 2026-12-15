#!/usr/bin/env bash
# Update resolver for the English model: atoll-os/atoll's newest pkg/atoll-speech-models/<n> release, which
# carries atoll-speech-model-en_<version>_all.deb. Prints { "version", "releaseDate", "sources" }; the version is
# the package's. Logs go to stderr.
set -euo pipefail

repo="atoll-os/atoll"

need() { command -v "$1" >/dev/null 2>&1 || { echo "missing command: $1" >&2; exit 1; }; }
need curl; need jq

releases="$(curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
	"https://api.github.com/repos/$repo/releases?per_page=100")"

jq -e '
  [.[] | select(.draft | not) | select(.tag_name | startswith("pkg/atoll-speech-models/"))]
  | if length == 0 then error("no pkg/atoll-speech-models/<n> release") else . end
  | max_by(.tag_name | ltrimstr("pkg/atoll-speech-models/") | tonumber) as $r
  | [$r.assets[] | select(.name | test("^atoll-speech-model-en_[^_]+_all\\.deb$"))]
  | if length != 1 then error("expected one atoll-speech-model-en in \($r.tag_name)") else .[0] end
  | {version: (.name | capture("^atoll-speech-model-en_(?<v>[^_]+)_all").v), releaseDate: $r.published_at[0:10],
     sources: [{filename: "model.deb", url: .browser_download_url}]}
' <<<"$releases"
