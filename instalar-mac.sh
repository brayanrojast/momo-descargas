#!/usr/bin/env bash
# Instalador de plugins MOMÖ por Terminal (Mac). Descarga la última versión, revisa su huella sha256 y la instala.
# Lo que se descarga con curl no lleva la marca de "descargado de internet", así que macOS no lo bloquea.
# Uso:  curl -fsSL https://raw.githubusercontent.com/brayanrojast/momo-descargas/main/instalar-mac.sh | bash -s rise
#       (sin nada después de "bash" instala MOMÖ REV; con "-s rise" MOMÖ RISE, etc.)
set -euo pipefail
P="${1:-rev}"
case "$P" in *[!a-z0-9-]*|"") echo "Producto no válido: $P"; exit 1;; esac
MANIFIESTO="https://raw.githubusercontent.com/brayanrojast/momo-descargas/main/$P/latest.json?t=$(date +%s)"
echo "MOMÖ — buscando la última versión de $P…"
JSON=$(curl -fsSL "$MANIFIESTO") || { echo "No encontré el producto «$P» (¿hay internet?)."; exit 1; }
leer() { printf '%s' "$JSON" | /usr/bin/plutil -extract "$1" raw -o - - 2>/dev/null; }
URL=$(leer mac.url); SHA=$(leer mac.sha256); VERSION=$(leer version); NOMBRE=$(leer nombre)
[ -n "$URL" ] && [ -n "$SHA" ] || { echo "No se pudo leer la versión. ¿Hay internet?"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
echo "Descargando $NOMBRE $VERSION…"
curl -fL --progress-bar "$URL" -o "$T/momo.zip"
[ "$(shasum -a 256 "$T/momo.zip" | cut -d' ' -f1)" = "$SHA" ] || { echo "La descarga llegó dañada (la huella no coincide). Vuelve a intentarlo."; exit 1; }
/usr/bin/ditto -x -k "$T/momo.zip" "$T/x"
PKG=$(ls "$T"/x/*.pkg | head -1)
echo "Instalando (macOS te pide tu contraseña)…"
sudo /usr/sbin/installer -pkg "$PKG" -target /
echo "¡Listo! Cierra y abre tu programa de música y busca $NOMBRE. Para actualizar después: abre MOMÖ Hub."
