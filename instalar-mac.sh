#!/usr/bin/env bash
# Instalador de MOMÖ REV por Terminal (Mac). Descarga la última versión, revisa su huella sha256 y la instala.
# Lo que se descarga con curl no lleva la marca de "descargado de internet", así que macOS no lo bloquea.
# Uso:  curl -fsSL https://raw.githubusercontent.com/brayanrojast/momo-descargas/main/instalar-mac.sh | bash
set -euo pipefail
MANIFIESTO="https://github.com/brayanrojast/momo-descargas/releases/latest/download/latest.json"
echo "MOMÖ REV — buscando la última versión…"
JSON=$(curl -fsSL "$MANIFIESTO")
leer() { printf '%s' "$JSON" | /usr/bin/plutil -extract "$1" raw -o - - 2>/dev/null; }
URL=$(leer mac.url); SHA=$(leer mac.sha256); VERSION=$(leer version)
[ -n "$URL" ] && [ -n "$SHA" ] || { echo "No se pudo leer la versión. ¿Hay internet?"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
echo "Descargando MOMÖ REV $VERSION…"
curl -fL --progress-bar "$URL" -o "$T/momo-rev.zip"
[ "$(shasum -a 256 "$T/momo-rev.zip" | cut -d' ' -f1)" = "$SHA" ] || { echo "La descarga llegó dañada (la huella no coincide). Vuelve a intentarlo."; exit 1; }
/usr/bin/ditto -x -k "$T/momo-rev.zip" "$T/x"
PKG=$(ls "$T"/x/*.pkg | head -1)
echo "Instalando (macOS te pide tu contraseña)…"
sudo /usr/sbin/installer -pkg "$PKG" -target /
echo "¡Listo! Cierra y abre tu programa de música y busca MOMO REV. Para actualizar después: abre MOMÖ Hub."
