#!/bin/bash
# Grava a cutscene em vídeo (saída: cutscene/facef_cutscene.ogv)
R="$(cd "$(dirname "$0")/.." && pwd)"; mkdir -p "$R/cutscene"; cd "$R/projeto"
"$R/ferramentas/godot/Godot_v4.8-stable_linux.x86_64" --path . res://cenas/cutscene.tscn --write-movie "$R/cutscene/facef_cutscene.${1:-ogv}" --fixed-fps 24 -- --teste --qualidade=2
