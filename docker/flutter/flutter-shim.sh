#!/bin/bash
# Runs `flutter` or `dart` with the version in the project's .fvmrc.
if [ -n "$FVM_SHIM" ]; then
  echo "No Flutter version is set here. Run this in a folder with a .fvmrc file." >&2
  exit 1
fi
export FVM_SHIM=1
exec fvm "$(basename "$0")" "$@"
