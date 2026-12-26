cd "$(dirname "$0")/baixados"; B=https://files.makehumancommunity.org/asset_packs
for x in makehuman_system_assets/makehuman_system_assets_cc0 hats03/hats03_cc-by shirts02/shirts02_ccby shirts01/shirts01_cc0 suits01/suits01_cc0 hair01/hair01_cc0 skins01 skins02 skins03 shoes01 pants01 pants02 equipment01 equipment02 hair02 hats01/hats01_cc0 shirts03/shirts03_ccby; do
 p=${x%%/*}; f=${x##*/}; [ "$p" = "$x" ] && f=$(curl -s -m 30 $B/$p/ | grep -oE 'href="[^"]+\.zip"' | head -1 | cut -d'"' -f2 | sed 's/\.zip//')
 while [ $(jobs -r | wc -l) -ge 4 ]; do sleep .5; done; { curl -sfL --retry 3 -o $p.parte $B/$p/$f.zip && mv $p.parte $p.zip; } &
done; wait; touch pacotes_ok
