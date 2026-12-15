#!/bin/sh
# Unpacks the model from model.deb (Atoll's atoll-speech-model-en) offline, at install time, into extra/tiny-streaming-en,
# with the maker's licence next to it. Nothing else from the package is kept.
set -eu
export LC_ALL=C

log() { echo "org.atollos.Speech.Recognizer.Model.en apply_extra: $*" >&2; }

rm -rf stage tiny-streaming-en
mkdir stage
bsdtar -xOf model.deb 'data.tar*' | bsdtar --no-same-owner -xf - -C stage
if [ ! -d stage/usr/share/atoll-speech/models/tiny-streaming-en ]; then
	log "model.deb has no usr/share/atoll-speech/models/tiny-streaming-en"
	exit 1
fi
mv stage/usr/share/atoll-speech/models/tiny-streaming-en tiny-streaming-en
mv stage/usr/share/doc/atoll-speech-model-en/LICENSE LICENSE
rm -rf stage model.deb
[ -n "$(ls -A tiny-streaming-en)" ] || { log "tiny-streaming-en is empty"; exit 1; }
chmod -R u=rwX,go=rX tiny-streaming-en LICENSE
