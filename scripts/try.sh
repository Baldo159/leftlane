#!/bin/sh
# Uses this repository like a user: sets up a small project and lets verify.sh look at it.
cd "$(dirname "$0")/.." || exit 1
exec sh tests/verify.test.sh other
