#!/bin/bash
set -e

# runs against the new parent repo (`jnr/release`)
git rm -f */
rm -rf .git/modules/*
git rm -f .gitmodules
rm -f .gitmodules
git commit -m "Move jnr-release to clean state for JNR 4.0 monorepo"
