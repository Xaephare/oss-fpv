#!/bin/sh
printf '\033c\033]0;%s\a' oss-drone-sim
base_path="$(dirname "$(realpath "$0")")"
"$base_path/oss-drone-sim.x86_64" "$@"
