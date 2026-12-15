#!/bin/sh
# Unpacks the model from model.deb (Atoll's atoll-speech-model-de) offline, at install time, into extra/tiny-streaming-de,
# with the maker's licence next to it. Nothing else from the package is kept.
set -eu
export LC_ALL=C

log() { echo "org.atollos.Speech.Recognizer.Model.de apply_extra: $*" >&2; }

rm -rf stage tiny-streaming-de
mkdir stage
bsdtar -xOf model.deb 'data.tar*' | bsdtar --no-same-owner -xf - -C stage
if [ ! -d stage/usr/share/atoll-speech/models/tiny-streaming-de ]; then
	log "model.deb has no usr/share/atoll-speech/models/tiny-streaming-de"
	exit 1
fi
mv stage/usr/share/atoll-speech/models/tiny-streaming-de tiny-streaming-de
mv stage/usr/share/doc/atoll-speech-model-de/LICENSE LICENSE
rm -rf stage model.deb
[ -n "$(ls -A tiny-streaming-de)" ] || { log "tiny-streaming-de is empty"; exit 1; }
chmod -R u=rwX,go=rX tiny-streaming-de LICENSE
