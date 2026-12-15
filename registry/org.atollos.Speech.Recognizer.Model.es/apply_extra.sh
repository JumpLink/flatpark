#!/bin/sh
# Unpacks the model from model.deb (Atoll's atoll-speech-model-es) offline, at install time, into extra/tiny-streaming-es,
# with the maker's licence next to it. Nothing else from the package is kept.
set -eu
export LC_ALL=C

log() { echo "org.atollos.Speech.Recognizer.Model.es apply_extra: $*" >&2; }

rm -rf stage tiny-streaming-es
mkdir stage
bsdtar -xOf model.deb 'data.tar*' | bsdtar --no-same-owner -xf - -C stage
if [ ! -d stage/usr/share/atoll-speech/models/tiny-streaming-es ]; then
	log "model.deb has no usr/share/atoll-speech/models/tiny-streaming-es"
	exit 1
fi
mv stage/usr/share/atoll-speech/models/tiny-streaming-es tiny-streaming-es
mv stage/usr/share/doc/atoll-speech-model-es/LICENSE LICENSE
rm -rf stage model.deb
[ -n "$(ls -A tiny-streaming-es)" ] || { log "tiny-streaming-es is empty"; exit 1; }
chmod -R u=rwX,go=rX tiny-streaming-es LICENSE
