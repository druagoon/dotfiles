#!/usr/bin/env bash

set -euo pipefail

dependencies=(
    ca-certificates
    libssh2
    libtiff
    little-cms2
    openjpeg
    openssl@3
    webp
)

brew tab --formula --no-installed-on-request "${dependencies[@]}"
