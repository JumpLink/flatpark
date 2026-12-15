#!/bin/sh
# Unpacks the three downloads offline, at install time, in /app/extra:
#   atoll-speech.tar.xz  atoll-os/atoll's release: atoll-speech/ with the service (libexec/atoll-speech) and the client
#   moonshine.tar.gz     Moonshine's release: libmoonshine.so and the ONNX Runtime it is built against (it finds that
#                        one next to itself, RUNPATH $ORIGIN)
#   vosk.zip             Vosk's release: libvosk.so
# The libraries go to lib/, where ATOLL_SPEECH_LIBRARY_PATH (the manifest) points the service. Nothing else from the
# libraries' archives is kept (headers).
set -eu
export LC_ALL=C

log() { echo "atoll-speech apply_extra: $*" >&2; }
# one PATTERN: the one path the pattern matches, or fail
one() {
	set -- $1
	if [ $# -ne 1 ] || [ ! -e "$1" ]; then
		log "expected one match, got: $*"
		exit 1
	fi
	echo "$1"
}

rm -rf atoll-speech lib stage
mkdir lib stage

bsdtar --no-same-owner -xf atoll-speech.tar.xz
if [ ! -x atoll-speech/libexec/atoll-speech ] || [ ! -x atoll-speech/bin/atoll-speech-recognize ]; then
	log "atoll-speech.tar.xz has no atoll-speech/libexec/atoll-speech or atoll-speech/bin/atoll-speech-recognize"
	exit 1
fi

bsdtar --no-same-owner -xf moonshine.tar.gz -C stage
moonshine=$(one 'stage/moonshine-voice-linux-*/lib')
mv "$moonshine/libmoonshine.so" "$moonshine/libonnxruntime.so.1" lib/

bsdtar --no-same-owner -xf vosk.zip -C stage
mv "$(one 'stage/vosk-linux-*/libvosk.so')" lib/

rm -rf stage atoll-speech.tar.xz moonshine.tar.gz vosk.zip
for f in lib/libmoonshine.so lib/libonnxruntime.so.1 lib/libvosk.so; do
	[ -s "$f" ] || { log "$f is missing"; exit 1; }
done
chmod 644 lib/*
