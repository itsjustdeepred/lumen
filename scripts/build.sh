#!/usr/bin/env bash
# Builds dist/lumen-<version>.vplugin (the Shard, with Vetro's own packer) and dist/Lumen.wgt (unsigned:
# Apps2Samsung signs it while installing).
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
SHARD=shard/lumen
VETRO_SRC=${VETRO_SRC:-$HOME/.cache/vetro-src}
mkdir -p dist

# fonts.css: the subset WOFF2 files inlined, since a Shard bundle holds text files only
{
  for spec in "Outfit 300 Outfit-Light" "Outfit 400 Outfit-Regular" "Manrope 400 Manrope-Regular" "Manrope 600 Manrope-SemiBold"; do
    set -- $spec
    printf "@font-face{font-family:'%s';font-weight:%s;font-style:normal;src:url(data:font/woff2;base64,%s) format('woff2')}\n" "$1" "$2" "$(base64 -w0 assets/fonts/$3.woff2)"
  done
} > $SHARD/fonts.css

# audio-helper.json: the sound output helper (helper/, .NET for the TV's own dotnet), as base64 text for the same reason
# Built only with the exact SDK in helper/global.json (DOTNET can point at it), so the DLL matches the catalog's CI.
DOTNET=${DOTNET:-dotnet}
SDK=$(python3 -c 'import json;print(json.load(open("helper/global.json"))["sdk"]["version"])')
if command -v "$DOTNET" >/dev/null && (cd helper && "$DOTNET" --version 2>/dev/null) | grep -qx "$SDK"; then
  (cd helper && "$DOTNET" build -c Release -v q --nologo -p:UseSharedCompilation=false LumenAudio.csproj >/dev/null)
  OUT=helper/bin/Release/netcoreapp3.1
  python3 -c 'import json,sys,base64,hashlib
d=open(sys.argv[1],"rb").read(); c=open(sys.argv[2],"rb").read()
json.dump({"sha256":hashlib.sha256(d).hexdigest(),"dll":base64.b64encode(d).decode(),"runtimeconfig":base64.b64encode(c).decode()},open(sys.argv[3],"w"))' \
    $OUT/lumen-audio.dll $OUT/lumen-audio.runtimeconfig.json $SHARD/audio-helper.json
else
  echo "no .NET SDK $SDK: keeping the committed $SHARD/audio-helper.json"
fi

if [ ! -d "$VETRO_SRC/.git" ]; then git clone -q --depth 1 https://github.com/andrearicci93/vetro.git "$VETRO_SRC"; fi
node "$VETRO_SRC/app/scripts/vetro-plugin.cjs" check "$SHARD"
node "$VETRO_SRC/app/scripts/vetro-plugin.cjs" pack "$SHARD" dist

# The TV app. LUMEN_TV_IP adds one fixed address to try, for a TV whose Tizen does not report its own.
rm -rf dist/wgt dist/Lumen.wgt; cp -r wgt dist/wgt
if [ -n "${LUMEN_TV_IP:-}" ]; then
  [[ $LUMEN_TV_IP =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "LUMEN_TV_IP is not an IPv4 address"; exit 1; }
  sed -i "s/FALLBACK_IP = ''/FALLBACK_IP = '$LUMEN_TV_IP'/" dist/wgt/loader.js
fi
sed -i "s/version=\"[0-9.]*\" viewmodes/version=\"$(python3 -c 'import json;print(json.load(open("shard/lumen/manifest.json"))["version"])')\" viewmodes/" dist/wgt/config.xml
find dist/wgt -exec touch -h -d "2026-01-01 00:00:00 UTC" {} +   # fixed dates: the same .wgt from the same files
(cd dist/wgt && TZ=UTC zip -q -X -r "$ROOT/dist/Lumen.wgt" config.xml index.html loader.js loader.css icon.png)
rm -rf dist/wgt
ls -la dist
