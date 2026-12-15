#!/bin/sh
# Unpacks the model from model.deb (Atoll's atoll-speech-model-it) offline, at install time, into extra/vosk-small-it,
# with the maker's licence next to it. Nothing else from the package is kept.
set -eu
export LC_ALL=C

log() { echo "org.atollos.Speech.Recognizer.Model.it apply_extra: $*" >&2; }

rm -rf stage vosk-small-it
mkdir stage
bsdtar -xOf model.deb 'data.tar*' | bsdtar --no-same-owner -xf - -C stage
if [ ! -d stage/usr/share/atoll-speech/models/vosk-small-it ]; then
	log "model.deb has no usr/share/atoll-speech/models/vosk-small-it"
	exit 1
fi
mv stage/usr/share/atoll-speech/models/vosk-small-it vosk-small-it
mv stage/usr/share/doc/atoll-speech-model-it/LICENSE LICENSE
rm -rf stage model.deb
[ -n "$(ls -A vosk-small-it)" ] || { log "vosk-small-it is empty"; exit 1; }
chmod -R u=rwX,go=rX vosk-small-it LICENSE
