#!/usr/bin/env bash
# Plays every paper-cutout cutscene, one after another, at normal speed in a window, then quits.
# A screenshot of each is saved in .tour/ (cut_<kind>.png). Click or press a key to skip one.
set -u
cd "$(dirname "$0")/.."
/snap/bin/godot-4 --path . -- "--tour=$PWD/.tour" "--part=cutscenes"
