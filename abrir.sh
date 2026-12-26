#!/bin/bash
# Abre o jogo neste notebook. A versão nova só entra com o jogo fechado: trocar o arquivo durante a partida trava o jogo.
cd "$(dirname "$(readlink -f "$0")")/teste" || exit 1
trocar(){ [ -s Facef_novo.x86_64 ] && ! pgrep -f "/teste/Facef\.x86_64" >/dev/null && mv -f Facef_novo.x86_64 Facef.x86_64; }
trocar; [ "$1" = "--so-trocar" ] && exit 0
exec "$PWD/Facef.x86_64" "$@"
