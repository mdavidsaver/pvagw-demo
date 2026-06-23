#!/bin/sh
set -e -x

/config/cms-wrapper.sh --run-while /config/bootstrap-inner.sh

chown -R cms /persist/cms
