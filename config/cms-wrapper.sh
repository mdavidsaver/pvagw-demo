#!/bin/sh
set -e -x

exec pvacms \
 --cert-auth-name "Demo Authority" \
 --pvacms-name "CMS" \
 --cert_validity 1y \
 --cert-pv-prefix ACC \
 "$@"
