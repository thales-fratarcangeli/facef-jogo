#!/bin/bash
# Refaz a gente do jogo: tudo.sh [--so-textura] ids...
cd "$(dirname "$0")"; P="$(realpath ../../projeto)"; export BLENDER_USER_RESOURCES="$PWD/perfil"; SO=0; [ "$1" = "--so-textura" ] && { SO=1; shift; }
IDS=("$@"); [ $# = 0 ] && IDS=(talao liro apu china ceo positanga wilson povo1 povo2 povo3 povo4)
if [ $SO = 0 ]; then for i in "${IDS[@]}"; do while [ $(jobs -r | wc -l) -ge 3 ]; do sleep .2; done; timeout 60 blender/blender --background --python fabrica.py -- $i > saida/log_$i.txt 2>&1 & done; wait; for i in "${IDS[@]}"; do grep -hE "Error|SEM ALVO|VAZIO|Traceback" saida/log_$i.txt; done; fi
../venv/bin/python -I texturas.py "$P" "${IDS[@]}" 2>&1 | grep -v Runtime | tail -4
timeout 60 ../godot/Godot_v4.8-stable_linux.x86_64 --headless --path "$P" --script ferramentas/montar_gente.gd -- "$PWD/saida" "${IDS[@]}" 2>&1 | grep -E "ERROR|sup"
timeout 80 ../godot/Godot_v4.8-stable_linux.x86_64 --headless --path "$P" --import 2>&1 | grep -E "ERROR" | head -4
python3 ../scripts/comprimir.py "$P" && timeout 110 ../godot/Godot_v4.8-stable_linux.x86_64 --headless --path "$P" --import 2>&1 | grep -E "ERROR" | head -4
