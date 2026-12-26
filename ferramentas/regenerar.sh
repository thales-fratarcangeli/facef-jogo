#!/bin/bash
# Refaz malhas, sons e recursos gerados por código.
R="$(cd "$(dirname "$0")/.." && pwd)"; V="$R/ferramentas/venv/bin/python"; G="$R/ferramentas/godot/Godot_v4.8-stable_linux.x86_64"; S="$R/ferramentas/scripts"
"$V" "$S/gerar_criatura.py" & "$V" "$S/gerar_criatura.py" mini & "$V" "$S/gerar_boleto.py" & "$V" "$S/gerar_bichos.py" & "$V" "$S/gerar_sons.py" & "$V" "$S/gerar_personagens.py" & wait
cd "$R/projeto" && "$G" --headless --path . -s ferramentas/montar.gd && "$G" --headless --path . --import
