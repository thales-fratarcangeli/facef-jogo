#!/bin/bash
# Publica uma versão nova. Quem tem o jogo instalado passa a recebê-la sozinho.
set -e
cd "$(dirname "$(readlink -f "$0")")"; J="$PWD"; G="$J/ferramentas/godot/Godot_v4.8-stable_linux.x86_64"; PY="$J/ferramentas/venv/bin/python"; L=$(mktemp -d)
V=$(( $(python3 -c "import json;print(json.load(open('servidor/publicado/atual.json'))['v'])" 2>/dev/null || echo 0) + 1 )); D="$J/servidor/publicado/$V"; echo "Preparando a versão $V..."
volta(){ echo "{\"v\": \"$((V+1))-teste\"}" > "$J/projeto/versao.json"; }
falhou(){ echo "{\"v\": \"$V-teste\"}" > "$J/projeto/versao.json"; echo "NÃO publiquei. Registros em $L"; exit 1; }
trap falhou ERR
echo "{\"v\": \"$V\"}" > projeto/versao.json; rm -rf "${D:?}"; mkdir -p "$D/windows" "$D/linux"
"$G" --headless --path lancador --export-pack Windows "$L/lancador.pck" > "$L/lp" 2>&1; [ -s "$L/lancador.pck" ]; cp "$L/lancador.pck" projeto/lancador.pkg
"$G" --headless --path projeto res://ferramentas/checar.tscn > "$L/checar" 2>&1; grep -q "SCRIPTS RUINS: 0" "$L/checar"
"$G" --headless --path projeto --export-debug Windows "$D/windows/FacefJogo.exe" > "$L/win" 2>&1 & A=$!
"$G" --headless --path projeto --export-debug LinuxSeparado "$D/linux/FacefJogo.x86_64" > "$L/lin" 2>&1; wait $A
for f in windows/FacefJogo.exe windows/FacefJogo.pck linux/FacefJogo.x86_64 linux/FacefJogo.pck; do [ -s "$D/$f" ]; done
# Precisa vir depois do .pck e mudar a cada versão: baixar este arquivo faz o atualizador das versões 1 e 2 soltar o .pck
for p in windows linux; do echo "versao $V" > "$D/$p/FacefJogo.zfim"; done
(cd servidor && "$PY" fatiar.py "$D" "$V")
# o instalador só é refeito com --instalador: o antigo já se atualiza ao abrir
if [ "$1" = "--instalador" ] || [ ! -s servidor/publicado/Facef_Instalador.exe ]; then
B="$J/servidor/instalador"; rm -rf "$B"; mkdir -p "$B/lin/jogo"
"$G" --headless --path lancador --export-release Windows "$B/Facef.exe" > "$L/lw" 2>&1; "$G" --headless --path lancador --export-release LinuxSeparado "$B/lin/Facef.x86_64" > "$L/ll" 2>&1; [ -s "$B/Facef.pck" ] && [ -s "$B/lin/Facef.pck" ]
makensis -V2 -DVERSAO="$V" -DORIGEM="$D" -DBASE="$B" -DSAIDA="$B/Facef_Instalador.exe" -DICONE="$J/servidor/facef.ico" "$J/servidor/instalador.nsi" > "$L/nsis" 2>&1
mv -f "$B/Facef_Instalador.exe" servidor/publicado/Facef_Instalador.exe
fi
echo "{\"v\": $V}" > servidor/publicado/atual.tmp; mv -f servidor/publicado/atual.tmp servidor/publicado/atual.json
# versão para jogar neste notebook, igual à publicada
"$G" --headless --path projeto --export-debug Linux "$J/teste/Facef_prep.x86_64" > "$L/local" 2>&1; mv -f teste/Facef_prep.x86_64 teste/Facef_novo.x86_64; ./abrir.sh --so-trocar # com o jogo aberto, a troca espera a próxima abertura
for a in servidor/publicado/[0-9]*; do [ "$(basename "$a")" -lt $((V-1)) ] && rm -rf "$a"; done; trap - ERR; volta
echo "Versão $V publicada. Instalador: $J/servidor/publicado/Facef_Instalador.exe ($(du -h servidor/publicado/Facef_Instalador.exe | cut -f1))"
