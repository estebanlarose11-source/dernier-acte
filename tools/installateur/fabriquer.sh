#!/bin/sh
# Fabrique le jeu puis son installateur : sh tools/installateur/fabriquer.sh   (GODOT=chemin de Godot ; paquet Debian « nsis »)
set -e
cd "$(dirname "$0")/../.."; mkdir -p dist; V=$(sed -n 's/^const VERSION := \([0-9]*\).*/\1/p' godot/scripts/reseau.gd)
rm -f dist/Breakout.exe dist/Breakout.pck dist/libeffekseer.x86_64.dll; "${GODOT:-godot}" --headless --path godot --export-release Windows ../dist/Breakout.exe
test -f dist/libeffekseer.x86_64.dll   # les effets : Godot pose ce fichier à côté du jeu, il doit y rester
test "$(stat -c %s dist/Breakout.pck)" -lt 2147483648 || { echo "Breakout.pck dépasse 2 Go : NSIS le refuse, alléger le jeu ou couper le fichier en deux"; exit 1; }
makensis -V2 -DVERSION="$V" -DEXE="$PWD/dist/Breakout.exe" -DPCK="$PWD/dist/Breakout.pck" -DDLL="$PWD/dist/libeffekseer.x86_64.dll" -DSORTIE="$PWD/dist/Breakout-Installation.exe" tools/installateur/breakout.nsi
ls -la dist/Breakout-Installation.exe
