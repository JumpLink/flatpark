#!/bin/sh
# Unpacks the model from model.deb (Atoll's atoll-speech-model-fr) offline, at install time, into extra/vosk-small-fr,
# with the maker's licence next to it. Nothing else from the package is kept.
set -eu
export LC_ALL=C

log() { echo "org.atollos.Speech.Recognizer.Model.fr apply_extra: $*" >&2; }

rm -rf stage vosk-small-fr
mkdir stage
bsdtar -xOf model.deb 'data.tar*' | bsdtar --no-same-owner -xf - -C stage
if [ ! -d stage/usr/share/atoll-speech/models/vosk-small-fr ]; then
	log "model.deb has no usr/share/atoll-speech/models/vosk-small-fr"
	exit 1
fi
mv stage/usr/share/atoll-speech/models/vosk-small-fr vosk-small-fr
mv stage/usr/share/doc/atoll-speech-model-fr/LICENSE LICENSE
rm -rf stage model.deb
[ -n "$(ls -A vosk-small-fr)" ] || { log "vosk-small-fr is empty"; exit 1; }
chmod -R u=rwX,go=rX vosk-small-fr LICENSE
