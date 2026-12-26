#!/bin/bash
# Liga o servidor do Facef (atualizações e sala). Deixe aberto enquanto seu amigo joga; Ctrl+C desliga.
cd "$(dirname "$(readlink -f "$0")")/servidor" && exec systemd-inhibit --what=sleep --why="Servidor do Facef ligado" python3 servidor.py "$@"
