#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <main-ns> <binary-name>" >&2
    echo "  e.g. $0 clojure-mcp-light.nrepl-eval clj-nrepl-eval" >&2
    exit 1
fi

readonly MAIN_NS="$1"
readonly BIN_NAME="$2"
readonly MAIN_CLASS="${MAIN_NS//-/_}"

logger -st "${BIN_NAME}" "Starting build"

rm -rf classes "${BIN_NAME}"
mkdir -p classes bin

logger -st "${BIN_NAME}" "Compiling ${MAIN_NS}"
clojure -M -e "(compile '${MAIN_NS})"

logger -st "${BIN_NAME}" "Compiled - $(du -sh classes | cut -f1) of class files"

logger -st "${BIN_NAME}" "Starting native image build"

mise exec -- native-image \
    -cp "$(clojure -Spath):classes" \
    -march=native \
    -H:Name="${BIN_NAME}" \
    -H:+ReportExceptionStackTraces \
    -H:+UnlockExperimentalVMOptions \
    -H:-AddAllFileSystemProviders \
    --features=clj_easy.graal_build_time.InitClojureClasses \
    --enable-url-protocols=http,https \
    --initialize-at-build-time \
    --verbose \
    --no-fallback \
    "${MAIN_CLASS}"

mv "./${BIN_NAME}" "./bin/${BIN_NAME}"
logger -st "${BIN_NAME}" "Done - binary size $(du -sh "bin/${BIN_NAME}" | cut -f1)"
