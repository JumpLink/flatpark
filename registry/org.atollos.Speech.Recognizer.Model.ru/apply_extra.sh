#!/bin/sh
# Unpacks the model from model.deb (Atoll's atoll-speech-model-ru) offline, at install time, into extra/vosk-small-ru,
# with the maker's licence next to it. Nothing else from the package is kept.
set -eu
export LC_ALL=C

log() { echo "org.atollos.Speech.Recognizer.Model.ru apply_extra: $*" >&2; }

rm -rf stage vosk-small-ru
mkdir stage
bsdtar -xOf model.deb 'data.tar*' | bsdtar --no-same-owner -xf - -C stage
if [ ! -d stage/usr/share/atoll-speech/models/vosk-small-ru ]; then
	log "model.deb has no usr/share/atoll-speech/models/vosk-small-ru"
	exit 1
fi
mv stage/usr/share/atoll-speech/models/vosk-small-ru vosk-small-ru
mv stage/usr/share/doc/atoll-speech-model-ru/LICENSE LICENSE
rm -rf stage model.deb
[ -n "$(ls -A vosk-small-ru)" ] || { log "vosk-small-ru is empty"; exit 1; }
chmod -R u=rwX,go=rX vosk-small-ru LICENSE
