#!/bin/bash
# testar.sh saida [ck|todos]: confere os scripts e roda os roteiros, no máximo 3 jogos por vez e com limite de memória.
D="$(dirname "$(readlink -f "$0")")"; cd "$D/../../projeto"; S="$1"; mkdir -p "$S"; G="nice -n 15 timeout"; X="../ferramentas/godot/Godot_v4.8-stable_linux.x86_64"; A="--headless --audio-driver Dummy --path . res://cenas/ambiente.tscn -- --teste --qualidade=0"
nice -n 15 timeout 40 $X --headless --path . res://ferramentas/checar.tscn > "$S/k.txt" 2>&1; grep -h -A1 "SCRIPT ERROR: Parse" "$S/k.txt" | head -20; grep RUI "$S/k.txt"; [ "$2" = ck ] && exit
rm -f "$S"/t_*.txt "$S/fim"
dupla(){ $G 175 $X $A --porta=$2 --sala --personagem=$4 $5 > "$S/t_$1_host.txt" 2>&1 & local h=$!; sleep 2; $G 172 $X $A --entrar=ws://127.0.0.1:$2 --personagem=$3 $5 > "$S/t_$1_cli.txt" 2>&1; wait $h; }
so(){ $G 172 $X $A $2 > "$S/t_$1.txt" 2>&1; }
ab(){ $G 130 $X ${A/ambiente.tscn/cutscene.tscn} --explorar $2 > "$S/t_$1.txt" 2>&1; }
abrede(){ ab $1_host "--rede --passeio --pular --sala --porta=$2 --personagem=ceo" & local h=$!; sleep 1; ab $1_amigo "--rede --passeio --pular --entrar=ws://127.0.0.1:$2 --personagem=apu"; wait $h; }
# três filas independentes ao mesmo tempo (portas diferentes)
( so bus "--onibus --curto --personagem=liro" & so corrida --corrida & wait
dupla bus2 27998 talao positanga "--onibus --curto" & so motos "--motos --personagem=ceo" & wait
dupla povo 27997 apu ceo & so apu --personagem=apu & wait
so chegada "--posto --chegada --personagem=apu" & so cenas "--posto --luta --filma --personagem=ceo" & wait
dupla final 27991 china talao "--posto --final" & wait
so luae "--especiais --estrada --personagem=positanga" & so livroe "--especiais --estrada --personagem=china" & so colapsoe "--especiais --estrada --personagem=ceo" & wait
so colapso "--especiais --personagem=ceo" & so grafico --grafico & wait ) &
( so mapa "--mapa --personagem=apu" & so protesto "--protesto --personagem=apu" & so protestoe "--protesto --estrada --personagem=apu" & wait
so katana "--katana --personagem=liro" & so reator_so "--reator --personagem=liro" & so estrada "--reator --estrada --personagem=apu" & wait
abrede abonline 27994 & so talao --personagem=talao & wait
dupla reator 27993 ceo talao --reator & so final "--posto --final --personagem=liro" & wait ) &
( dupla posto 27995 china liro "--posto --luta" & so posto "--posto --luta --personagem=talao" & wait
so terceira "--visao3 --personagem=positanga" & so terceira_doze "--visao3 --personagem=liro" & wait
dupla explorar 27992 china talao --explorar & so explorar "--explorar --personagem=liro" & wait
so heli "--heli --personagem=liro" & ab abertura "" & ab pulada --pular & wait
dupla motos 27996 china liro --motos & wait
dupla escola 27999 talao liro & wait
dupla lua 27990 talao positanga & so luaso "--especiais --personagem=positanga" & wait
dupla livro 27989 apu china & so livroso "--especiais --personagem=china" & wait ) &
wait
python3 ../ferramentas/scripts/armadilha_elif.py . > "$S/t_armadilha.txt"; sed -i 's/^ARMADILHAS/FALHAS/' "$S/t_armadilha.txt"
R=0; for f in "$S"/t_*.txt; do echo "$(basename $f .txt): $(grep -c ^OK $f) ok"; grep -E "^FALHA |SCRIPT ERROR" $f | sort | uniq -c; grep -qE "^FALHAS.* 0$" $f && ! grep -qE "^FALHA |SCRIPT ERROR|^FALHAS.* [1-9]" $f || R=1; done
[ $R = 0 ] && echo LIMPO || echo COM_FALHA; touch "$S/fim"
