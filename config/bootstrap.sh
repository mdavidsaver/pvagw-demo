#!/bin/sh
set -e -x

/config/cms-wrapper.sh --run-script /config/bootstrap-inner.sh

chown -R cms /persist/cms
