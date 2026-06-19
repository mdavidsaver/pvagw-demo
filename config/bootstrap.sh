#!/bin/sh
set -e -x

trap "echo $0 error" QUIT TERM INT

/config/cms-wrapper.sh --run-while /config/bootstrap-inner.sh

chown -R cms /persist/cms

echo "$0 complete"
